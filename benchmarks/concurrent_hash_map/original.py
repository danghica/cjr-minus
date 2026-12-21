"""Recover the pinned monomorphic backend, with explicit comparison controls."""
import hashlib
import subprocess

REVISION = "0bf29828598592b0270106f90a0bd9067fdf8f6c"

# The same lowering as the generic extractor, without changing its tuple
# options or Int64-only layouts. The unmodified backend overflows its native
# stack on the large growth workloads used for RSS measurements.
MIGRATION_LOOP = '''  -- Same tail-loop lowering as the generic comparison backend.
  | .app (.recE (some "finishMigration") (some "migrationIndex")
      (.ifE condition (.seq visit (.app (.var "finishMigration") increment))
        (.val (.lit .unit)))) start =>
    return "var migrationIndex = " ++ (← arg start) ++ nl ++ ind ++
      "while (" ++ (← arg condition) ++ ") {\\n" ++ deeper ++ (← block visit) ++ nl ++ deeper ++
      "migrationIndex = " ++ (← arg increment) ++ nl ++ ind ++ "}"
'''


def replace_once(source, old, new):
    if source.count(old) != 1:
        raise ValueError(f"expected exactly one pinned-source match: {old!r}")
    return source.replace(old, new, 1)


def controlled_extractor(source):
    source = replace_once(source, "(newMap 2 2)", "(newMap 16 16)")
    marker = "  | .app (.recE (some f) x body) start =>\n"
    return replace_once(source, marker, MIGRATION_LOOP + marker)


def archive(root, path):
    return subprocess.check_output(["git", "show", f"{REVISION}:{path}"], cwd=root, text=True)


def extract(root, work, lake):
    term_path = "Cjr/Concurrent/Examples/ConcurrentHashMap.lean"
    terms = archive(root, term_path)
    if (root / term_path).read_text() != terms:
        raise ValueError("current Cjr− map terms differ from the pinned original; cannot reuse its imports")
    backend = archive(root, "benchmarks/concurrent_hash_map/ExtractMap.lean")
    original_snapshot = archive(root, "generated/cangjie/concurrent_hash_map.cj")
    path = work / "OriginalExtract.lean"
    path.write_text(controlled_extractor(backend))
    target = work / "original-map.cj"
    subprocess.run([lake, "env", "lean", "--run", str(path), str(target)], cwd=root, check=True)
    source = replace_once(target.read_text(), "{ key: Int64 => key }",
                          "{ key: Int64 => key.hashCode() }")
    check = archive(root, "benchmarks/concurrent_hash_map/check.cj")
    check = replace_once(check, "[(0, 20), (1, 11), (9, 90), (2, 40), (3, 50)]",
                         "[(0, 20), (1, 11), (2, 40), (3, 50), (9, 90)]")
    metadata = {
        "revision": REVISION,
        "map_terms_sha256": hashlib.sha256(terms.encode()).hexdigest(),
        "archived_snapshot_sha256": hashlib.sha256(original_snapshot.encode()).hexdigest(),
        "comparison_source_sha256": hashlib.sha256(source.encode()).hexdigest(),
        "controls": ["capacity and stripe count 16/16",
                     "Int64.hashCode(), matching the generic and standard variants",
                     "same tail-recursive migration-to-while lowering as the generic backend",
                     "integer regression iterator expectation adjusted for capacity 16"],
        "preserved": ["Int64-only layouts and method signatures", "(Bool, Int64) optional-value representation",
                      "map operations, locking and copy-on-write chains"],
    }
    return source, check, metadata
