from pathlib import Path
import shutil
import sys
from tempfile import TemporaryDirectory

task = Path(__file__).resolve().parent
sys.path.insert(0, str(task.parent))
from prepare_cangjie import compile_and_run

source = task / "upstream/environment/main.db-wal.encrypted"
if bytes.fromhex((task / "fixture.hex").read_text()) != source.read_bytes():
    raise SystemExit("WAL bytes differ from the Lean fixture")

with TemporaryDirectory(prefix="cjr-wal-") as tmp:
    work = Path(tmp)
    shutil.copyfile(source, work / source.name)
    artifact, output = compile_and_run(task, work, "recover_wal", ["Cjr.Execution", "Cjr.Cangjie.Emit"])
    result = Path(sys.argv[1])
    wal = bytes(map(int, output.splitlines()))
    if len(wal) != source.stat().st_size:
        raise SystemExit("Unexpected WAL length")
    (result / "main.db-wal").write_bytes(wal)
    (result / "proof.cj").write_bytes(artifact.read_bytes())
