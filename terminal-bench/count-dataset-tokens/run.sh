#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$task")
results="$root/results/linux/count-dataset-tokens"
mkdir -p "$results"
result=$(mktemp -d "$results/run.XXXXXX")
echo "Results: $result"
python=${TOKEN_COUNT_PYTHON:-"$root/.runtime/token-count/bin/python"}
"$python" "$task/prepare.py" "$result"
engine=${CONTAINER_ENGINE:-docker}
platform=${BENCH_PLATFORM:-linux/amd64}
image=cjr-terminal-bench-count-dataset-tokens
{
  "$engine" build --platform "$platform" -t "$image" "$task/upstream/environment"
  "$engine" run --rm --platform "$platform" \
    -v "$result:/logs/verifier" -v "$task/upstream/tests:/tests:ro" \
    "$image" bash -ec 'cp /logs/verifier/answer.txt /app/answer.txt
      bash /tests/test.sh'
} > "$result/run.log" 2>&1
test "$(cat "$result/reward.txt")" = 1
