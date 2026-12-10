"""Compile each original proof module and have Lean report its theorem axioms."""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile

root = Path(__file__).resolve().parent
out = root/"results"/"lean"
out.mkdir(parents=True, exist_ok=True)
lean = subprocess.check_output(["lean", "--version"], text=True).strip()

def audit(source):
    content = source.read_text()
    namespace = re.search(r"^namespace (\w+)", content, re.M)[1]
    names = [namespace+"."+n for n in re.findall(r"^theorem (\w+)", content, re.M)]
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        for d in ("environment", "submission"):
            (folder/d).symlink_to(source.parent/d, target_is_directory=True)
        entry = folder/"Audit.lean"
        entry.write_text(content + "\n" + "\n".join("#print axioms "+n for n in names) + "\n")
        proc = subprocess.run(["lean", str(entry)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT,text=True)
    log = proc.stdout.replace(str(folder),source.parent.name)
    (out/(source.parent.name+".log")).write_text(log)
    passed = proc.returncode == 0 and "sorryAx" not in log and all("'"+n+"'" in log for n in names)
    print(source.parent.name, len(names), "passed" if passed else "failed", flush=True)
    return source.parent.name,{"passed":passed,"theorems":names,"sha256":hashlib.sha256(source.read_bytes()).hexdigest()}

with ThreadPoolExecutor(3) as pool:
    rows = dict(pool.map(audit,sorted(root.glob("*/Proofs.lean"))))
(out/"summary.json").write_text(json.dumps({"toolchain":lean,"tasks":rows},indent=2)+"\n")
raise SystemExit(0 if all(row["passed"] for row in rows.values()) else 1)
