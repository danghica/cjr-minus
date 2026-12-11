"""Read logs at the filesystem boundary and run the proved Cangjie counter."""
from pathlib import Path
import re
import sys
import tempfile

TASK = Path(__file__).resolve().parent
sys.path.insert(0, str(TASK.parent))
from prepare_cangjie import compile_and_run
FILENAME = re.compile(r"(\d{4})-(\d{2})-(\d{2})_[^/]+\.log", re.ASCII)
EVENT = re.compile(rb"^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2} \[([^\]]+)\](?: |\r?\n|$)")


def encode_events(log_dir, output):
    with output.open("w", encoding="ascii") as dest:
        for file in sorted(log_dir.glob("*.log")):
            match = FILENAME.fullmatch(file.name)
            if match is None:
                raise ValueError(f"Invalid log filename: {file.name}")
            day = int("".join(match.groups()))
            with file.open("rb") as source:
                for number, line in enumerate(source, 1):
                    match = EVENT.match(line)
                    if match is None:
                        raise ValueError(f"Missing severity field in {file.name}:{number}")
                    label = match[1]
                    code = int.from_bytes(label, "big") if len(label) <= 7 and b"\0" not in label else -1
                    dest.write(f"{day},{code}\n")


def prepare(log_dir, out):
    with tempfile.TemporaryDirectory(prefix="cjr-log-summary-") as tmp:
        work = Path(tmp)
        encode_events(log_dir, work / "events.csv")
        artifact, csv = compile_and_run(TASK, work, "log_summary", ["Cjr.Cangjie.Emit", "Cjr.Execution"])
        out.mkdir(parents=True, exist_ok=True)
        (out / "summary.csv").write_text(csv, encoding="ascii")
        (out / "proof.cj").write_bytes(artifact.read_bytes())


if __name__ == "__main__":
    prepare(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve())
