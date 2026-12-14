#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
results="$(dirname "$task")/results/linux/nginx-request-logging"
mkdir -p "$results"
result=$(mktemp -d "$results/run.XXXXXX")
echo "Results: $result"
python3 "$task/prepare.py" "$result"
engine=${CONTAINER_ENGINE:-docker}
platform=${BENCH_PLATFORM:-linux/amd64}
image=cjr-terminal-bench-nginx-request-logging
{
  "$engine" build --platform "$platform" -t "$image" "$task/upstream/environment"
  "$engine" run --rm --platform "$platform" \
    -v "$result:/logs/verifier" -v "$task/upstream/tests:/tests:ro" \
    "$image" bash -ec 'sh /logs/verifier/configure-nginx.sh
      bash /tests/test.sh'
} > "$result/run.log" 2>&1
test "$(cat "$result/reward.txt")" = 1
