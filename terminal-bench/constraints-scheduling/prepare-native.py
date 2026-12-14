#!/usr/bin/env python3
"""Audit the proofs, extract and compile the standalone scheduler, and run it."""
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

TASK = Path(__file__).resolve().parent
ROOT = TASK.parents[1]


def prepare(result):
    subprocess.run([str(TASK / "check-formal.sh")], cwd=ROOT, check=True)
    subprocess.run(["lake", "build", "schedule"], cwd=ROOT, check=True)
    source = result / "schedule.cj"
    subprocess.run(["lake", "env", "lean", "-s", "65536", "--run", str(TASK / "Export.lean"),
                    str(TASK / "Runtime.cj"), str(source)], cwd=ROOT, check=True)

    spec = importlib.util.spec_from_file_location("native_printer", ROOT / "tests/native_printer.py")
    native = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(native)
    executable = result / "schedule-cjr"
    with tempfile.TemporaryDirectory(prefix="cjr-scheduling-build-") as build:
        compiler, env = native.toolchain(Path(build))
        subprocess.run([str(compiler), "-O2", str(source), "-o", str(executable)],
                       cwd=build, env=env, check=True)
        app = result / "app"
        shutil.copytree(TASK / "upstream/environment/inputs", app)
        roster = json.loads((TASK / "benchmark.json").read_text())
        for attendee in roster["attendees"]:
            attendee["calendar"] = "app/" + Path(attendee["calendar"]).name
        config = result / "roster.json"
        config.write_text(json.dumps(roster) + "\n")
        subprocess.run([str(ROOT / ".lake/build/bin/schedule"), "--native", str(executable),
                        "--roster", str(config), "--output", str(app / "meeting_scheduled.ics")],
                       cwd=ROOT, env=env, check=True)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: prepare-native.py RESULT-DIRECTORY")
    prepare(Path(sys.argv[1]).resolve())
