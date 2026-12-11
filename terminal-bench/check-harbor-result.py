"""Harbor can exit successfully with failed trials; enforce benchmark success."""
import json
from pathlib import Path
import sys


def successful(result):
    stats = result["stats"]
    if (not result.get("finished_at") or stats["n_completed_trials"] == 0
            or stats["n_completed_trials"] != result["n_total_trials"]):
        return False
    if any(stats.get(key, 0) for key in (
        "n_errored_trials", "n_pending_trials", "n_running_trials", "n_cancelled_trials"
    )):
        return False
    rewarded = 0
    for evaluation in stats["evals"].values():
        rewards = evaluation["reward_stats"].get("reward", {})
        for reward, trials in rewards.items():
            if float(reward) != 1:
                return False
            rewarded += len(trials)
    return rewarded == stats["n_completed_trials"]


if __name__ == "__main__":
    try:
        passed = successful(json.loads(Path(sys.argv[1]).read_text()))
    except (OSError, ValueError, KeyError, TypeError):
        passed = False
    if not passed:
        print("Upstream benchmark failed or is incomplete; see the Harbor results.", file=sys.stderr)
    raise SystemExit(0 if passed else 1)
