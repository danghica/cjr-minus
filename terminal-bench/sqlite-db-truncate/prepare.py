"""Run the proved cell layout decoder and serialize SQLite values as JSON."""
import json
import math
from pathlib import Path
import shutil
import struct
import sys
import tempfile

TASK = Path(__file__).resolve().parent
sys.path.insert(0, str(TASK.parent))
from prepare_cangjie import compile_and_run


def decoded_rows(output):
    for line in output.splitlines():
        serial, word_len, *payload = map(int, line.split(","))
        try:
            word = bytes(payload[:word_len]).decode("utf-8")
        except UnicodeDecodeError:
            continue
        data = bytes(payload[word_len:])
        if serial == 1:
            value = int.from_bytes(data, "big", signed=True)
        elif serial == 7:
            value, = struct.unpack(">d", data)
            if not math.isfinite(value):
                continue
        elif serial in (8, 9):
            value = serial - 8
        else:
            raise ValueError(f"Unexpected serial type {serial}")
        yield {"word": word, "value": value}


def prepare(source, out):
    with tempfile.TemporaryDirectory(prefix="cjr-sqlite-recover-") as tmp:
        work = Path(tmp)
        shutil.copyfile(source, work / "trunc.db")
        artifact, output = compile_and_run(TASK, work, "recover", ["Cjr.Execution", "Cjr.Cangjie.Emit"])
        out.mkdir(parents=True, exist_ok=True)
        (out / "recover.json").write_text(json.dumps(list(decoded_rows(output)), allow_nan=False) + "\n", encoding="utf-8")
        (out / "proof.cj").write_bytes(artifact.read_bytes())


if __name__ == "__main__":
    prepare(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve())
