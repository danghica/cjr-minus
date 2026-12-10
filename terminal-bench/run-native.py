"""Run the archive's pytest files on the host, relocating only container path prefixes."""
import argparse
import hashlib
import re
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent


def pytest_summary(junit):
    """Count parametrized invocations individually, including setup errors."""
    suites = list(ET.parse(junit).getroot().iter("testsuite"))
    total = sum(int(suite.attrib["tests"]) for suite in suites)
    skipped = sum(int(suite.attrib["skipped"]) for suite in suites)
    passed = sum(case.find("failure") is None and case.find("error") is None
                 and case.find("skipped") is None for suite in suites for case in suite.findall("testcase"))
    return {"tests": total, "passed": passed, "failed": total - passed - skipped,
            "skipped": skipped, "pending": 0, "other": 0}


def stage(task, app):
    env = ROOT/task/"environment"
    if task == "circuit-fibsqrt":
        shutil.copy(env/"tests/sim.c", app)
    elif task == "schemelike-metacircular-eval":
        shutil.copytree(env/"tests", app, dirs_exist_ok=True)
    elif task == "cobol-modernization":
        for name in ["src", "data"]:
            shutil.copytree(env/name, app/name)
    elif task == "write-compressor":
        for name in ["decomp.c", "data.txt"]:
            shutil.copy(env/name, app)
    elif task == "llm-inference-batching-scheduler":
        shutil.copytree(env/"task_file", app/"task_file")
    elif task == "fix-ocaml-gc":
        source = os.environ.get("TB_OCAML_SRC")
        if source:
            shutil.copytree(source, app/"ocaml", symlinks=True)
        else:
            archive = ROOT.parent/"ocaml-tag_purposefully_broken_sweeping_changes.zip"
            extractor = shutil.which("bsdtar")
            if not (archive.is_file() and extractor):
                raise RuntimeError("supply the tagged OCaml ZIP with bsdtar available, or set TB_OCAML_SRC to its extracted source tree")
            (app/"ocaml").mkdir()
            # Preserve executable bits and symlinks, including the bootstrap compiler.
            subprocess.run([extractor, "-xf", str(archive), "--strip-components", "1",
                            "-C", str(app/"ocaml")], check=True)
    elif task == "make-mips-interpreter":
        assets = Path(os.environ.get("TB_DOOM_ASSETS", ROOT/".runtime/doom"))
        for name in ["doomgeneric_mips", "doom.wad"]:
            if not (assets/name).is_file():
                raise RuntimeError(f"missing {assets/name}; prepare-host.sh builds the guest and extracts its WAD")
            shutil.copy(assets/name, app/name)
        __import__("PIL")
        if os.path.lexists("/tmp/frame.bmp"):
            raise RuntimeError("the upstream test needs /tmp/frame.bmp free so it can observe a newly rendered frame")
    elif task == "adaptive-rejection-sampler" and not shutil.which("Rscript"):
        raise RuntimeError("Rscript is unavailable")
    elif task == "regex-chess":
        __import__("chess")
    elif task == "torch-pipeline-parallelism":
        __import__("torch")
        __import__("transformers")


def run(task, results):
    target = results/task
    target.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="tb2-") as tmp:
        app = Path(tmp)/"app"
        app.mkdir()
        tests = Path(tmp)/"tests"
        shutil.copytree(ROOT/task/"tests", tests)
        ctrf = target/"ctrf.json"
        junit = target/"junit.xml"
        for previous in [ctrf, junit, target/"output.log"]:
            if previous.exists():
                previous.unlink()
        try:
            stage(task, app)
        except (RuntimeError, ImportError) as e:
            return {"status": "blocked", "reason": str(e)}
        env = dict(os.environ, PATH=str(Path(sys.executable).parent)+os.pathsep+os.environ["PATH"],
                   PYTHONDONTWRITEBYTECODE="1")
        with (target/"output.log").open("w") as log:
            p = subprocess.run(["sh", str(ROOT/"install.sh"), task, str(ROOT/task/"submission")],
                               cwd=app, env=env, stdout=log, stderr=subprocess.STDOUT)
            if p.returncode:
                return {"status":"setup-failed","returncode":p.returncode}
            if task == "fix-ocaml-gc":
                src = app/"ocaml"
                for cmd in [["./configure"], ["make","-j4"], ["make","-C","testsuite","one","DIR=tests/basic"]]:
                    build = subprocess.run(cmd, cwd=src, env=env, text=True,
                                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
                    log.write(build.stdout)
                    if build.returncode:
                        return {"status":"build-failed","returncode":build.returncode}
                (src/"tests.txt").write_text(build.stdout)
            for f in tests.rglob("*.py"):
                # Apply path relocation only to throwaway copies. Assertions, expected
                # values, fixtures and Git-tracked source remain byte-for-byte intact.
                s = f.read_text()
                s = re.sub(r'/app(?=[/"\x27])', lambda _:str(app),s)
                s = re.sub(r'/tests(?=[/"\x27])', lambda _:str(tests),s)
                f.write_text(s)
            log.flush()
            p = subprocess.run([sys.executable, "-m", "pytest", "-s", "-p", "no:cacheprovider",
                                "--ctrf", str(ctrf), "--junitxml", str(junit),
                                str(tests/"test_outputs.py"), "-q"],
                               cwd=app, env=env, stderr=subprocess.STDOUT,stdout=log)
            if task == "make-mips-interpreter" and Path("/tmp/frame.bmp").is_file():
                shutil.move("/tmp/frame.bmp", target/"frame.bmp")
            result={"status":"passed" if p.returncode==0 else "failed","returncode":p.returncode,
                    "summary":pytest_summary(junit) if junit.is_file() else {}}
            if junit.is_file():
                result["summary_source"] = "junit.xml"
            if task == "adaptive-rejection-sampler" and p.returncode == 0:
                for name in ("normal_samples.txt", "exponential_samples.txt"):
                    if (app/name).is_file():
                        shutil.copyfile(app/name, target/name)
            if task=="llm-inference-batching-scheduler" and p.returncode==0:
                digests = {}
                for name in ("plan_b1.jsonl", "plan_b2.jsonl"):
                    actual = (app/"task_file/output_data"/name).read_bytes()
                    if actual != (ROOT/task/"submission"/name).read_bytes():
                        return {"status":"artifact-mismatch", "file":name}
                    digests[name] = hashlib.sha256(actual).hexdigest()
                result["regenerated_sha256"] = digests
            return result


if __name__ == "__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tasks",nargs="*")
    args=parser.parse_args()
    tasks=args.tasks or sorted(p.parent.name for p in ROOT.glob("*/task.toml"))
    outcomes = []
    for task in tasks:
        target=ROOT/"results"/"native"
        record=run(task,target)
        (target/task/"result.json").write_text(json.dumps(record,indent=2)+"\n")
        print(task,record,flush=True)
        outcomes.append(record["status"])
    sys.exit(1 if any(s not in ("passed", "blocked") for s in outcomes)
             else 2 if "blocked" in outcomes else 0)
