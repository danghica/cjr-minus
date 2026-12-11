"""Build task-specific Lean proofs before invoking a Cangjie exporter."""
import importlib.util
import os
from pathlib import Path
import subprocess
import tempfile

BENCH = Path(__file__).resolve().parent
ROOT = BENCH.parent


def check_proofs(task, work, modules):
    subprocess.run(["lake", "build", *modules], cwd=ROOT, check=True)
    subprocess.run(["lake", "env", "lean", "-DwarningAsError=true", "-o", str(work / "Proofs.olean"),
                    str(task / "Proofs.lean")], cwd=ROOT, check=True)
    export_env = dict(os.environ)
    export_env["LEAN_PATH"] = os.pathsep.join(filter(None, [str(work), export_env.get("LEAN_PATH")]))
    subprocess.run(["lake", "env", "lean", "-DwarningAsError=true", str(BENCH / "AuditProofGate.lean")],
                   cwd=ROOT, env=export_env, check=True)
    return export_env


def compile_and_run(task, work, name, modules):
    export_env = check_proofs(task, work, modules)
    artifact = work / "proof.cj"
    subprocess.run(["lake", "env", "lean", "--run", str(task / "Export.lean"), str(artifact)],
                   cwd=ROOT, env=export_env, check=True)
    spec = importlib.util.spec_from_file_location("native_printer", ROOT / "tests/native_printer.py")
    native = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(native)
    compiler, env = native.toolchain(work)
    return artifact, native.compile_and_run(compiler, env, work, name, artifact.read_text(), 0, 0)


def prepare_bytes(task, out, filename, modules=()):
    with tempfile.TemporaryDirectory(prefix="cjr-benchmark-") as tmp:
        artifact, stdout = compile_and_run(task, Path(tmp), "artifact",
                                           ["Cjr.Cangjie.ByteArtifact", *modules])
        out.mkdir(parents=True, exist_ok=True)
        (out / filename).write_bytes(bytes(int(line) for line in stdout.splitlines()))
        (out / "proof.cj").write_bytes(artifact.read_bytes())
