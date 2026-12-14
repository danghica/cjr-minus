"""Check discovery and failure reporting without downloading benchmark images."""
import copy
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("check_result", ROOT / "check-harbor-result.py")
check_result = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check_result)


class ResultTests(unittest.TestCase):
    def test_only_complete_success_passes(self):
        result = dict(finished_at="done", n_total_trials=1, stats=dict(
            n_completed_trials=1, n_errored_trials=0, evals={"oracle": {
                "reward_stats": {"reward": {"1.0": ["task"]}}}}))
        self.assertTrue(check_result.successful(result))
        for field, value in [("n_completed_trials", 0), ("n_errored_trials", 1),
                             ("n_pending_trials", 1), ("n_cancelled_trials", 1)]:
            failed = copy.deepcopy(result)
            failed["stats"][field] = value
            self.assertFalse(check_result.successful(failed))
        failed = copy.deepcopy(result)
        failed["stats"]["evals"]["oracle"]["reward_stats"]["reward"] = {"0.0": ["task"]}
        self.assertFalse(check_result.successful(failed))


class RunnerTests(unittest.TestCase):
    def test_combined_runner_checks_rewards_and_still_runs_local_tests(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for name in ["run-all.sh", "check-harbor-result.py"]:
                shutil.copy(ROOT / name, root)
            runtime = root / ".runtime/harbor/bin"
            runtime.mkdir(parents=True)
            (runtime / "python").symlink_to(sys.executable)
            (root / "docker").write_text("#!/bin/sh\nexit 0\n")
            (root / "docker").chmod(0o755)
            (root / "run-linux.sh").write_text('#!/bin/sh\ntouch "$(dirname "$0")/local-ran"\n')
            (root / "run-linux.sh").chmod(0o755)
            harbor = runtime / "harbor"
            harbor.write_text('''#!/usr/bin/env python3
import json, os, pathlib, sys
args = sys.argv[1:]
folder = pathlib.Path(args[args.index('--jobs-dir') + 1])/args[args.index('--job-name') + 1]
folder.mkdir(parents=True)
result = dict(finished_at='done', n_total_trials=1, stats=dict(
    n_completed_trials=1, n_errored_trials=0, evals={'oracle': {
        'reward_stats': {'reward': {os.environ['TEST_REWARD']: ['task']}}}}))
(folder/'result.json').write_text(json.dumps(result))
''')
            harbor.chmod(0o755)
            for reward, status in [("0.0", 1), ("1.0", 0)]:
                env = dict(os.environ, PATH=str(root) + os.pathsep + os.environ["PATH"],
                           TEST_REWARD=reward)
                proc = subprocess.run(["bash", str(root / "run-all.sh")],
                                      env=env, capture_output=True, text=True)
                self.assertEqual(proc.returncode, status, proc.stderr)
                marker = root / "local-ran"
                self.assertTrue(marker.exists())
                marker.unlink()

    def test_discovers_existing_and_future_tasks_and_continues_after_failure(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            shutil.copy(ROOT / "run-linux.sh", root)
            names = [p.parent.name for p in ROOT.glob("*/task.toml")] + ["zz-future-task"]
            self.assertIn("constraints-scheduling", names)
            self.assertIn("circuit-fibsqrt", names)
            for name in names:
                task = root / name
                task.mkdir()
                (task / "task.toml").touch()
            scheduling = root / "constraints-scheduling/run.sh"
            scheduling.write_text("#!/bin/sh\nexit 0\n")
            scheduling.chmod(0o755)
            proof_task = root / "zz-proof-task"
            (proof_task / "upstream").mkdir(parents=True)
            (proof_task / "upstream/task.toml").touch()
            proof_runner = proof_task / "run.sh"
            proof_runner.write_text("#!/bin/sh\nexit 0\n")
            proof_runner.chmod(0o755)
            engine = root / "engine"
            engine.write_text('''#!/usr/bin/env python3
import json, os, pathlib, sys
args = sys.argv[1:]
with open(os.environ['CALLS'], 'a') as f:
    f.write(json.dumps(args) + '\\n')
if args[0] == 'run':
    for arg in args:
        if arg.endswith(':/logs/verifier'):
            result = pathlib.Path(arg.removesuffix(':/logs/verifier'))
            (result/'reward.txt').write_text('1')
''')
            engine.chmod(0o755)
            calls = root / "calls.jsonl"
            env = dict(os.environ, CONTAINER_ENGINE=str(engine), CALLS=str(calls))
            proc = subprocess.run(["bash", str(root / "run-linux.sh")], env=env,
                                  text=True, capture_output=True)
            self.assertEqual(proc.returncode, 0, proc.stderr)
            self.assertIn("constraints-scheduling PASS", proc.stdout)
            self.assertIn("zz-future-task PASS", proc.stdout)
            self.assertIn("zz-proof-task PASS", proc.stdout)
            invocations = [json.loads(line) for line in calls.read_text().splitlines()]
            runs = [call for call in invocations if call[0] == "run"]
            self.assertEqual(len(runs), len(names) - 1)
            self.assertFalse(any("cjr-terminal-bench-constraints-scheduling" in call for call in runs))
            circuit = next(call for call in runs if "cjr-terminal-bench-circuit-fibsqrt" in call)
            script = circuit[circuit.index("-ec") + 1]
            # Exercise the actual container command: a failed installer must still
            # run the verifier, and its failure must survive a passing verifier.
            marker = root / "verified"
            installer = root / "install.sh"
            installer.write_text("exit 7\n")
            verifier = root / "verify.sh"
            verifier.write_text(f"touch '{marker}'\n")
            script = script.replace("cd /app", f"cd '{root}'")
            script = script.replace("/install.sh", str(installer)).replace("/run-verifier.sh", str(verifier))
            checked = subprocess.run(["bash", "-ec", script, "--", "circuit-fibsqrt"])
            self.assertEqual(checked.returncode, 7)
            self.assertTrue(marker.exists())


if __name__ == "__main__":
    unittest.main()
