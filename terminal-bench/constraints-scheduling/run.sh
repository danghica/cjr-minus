#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
engine=${CONTAINER_ENGINE:-docker}
platform=${BENCH_PLATFORM:-linux/amd64}
results="$task/../results/linux/constraints-scheduling"
mkdir -p "$results"
result=$(mktemp -d "$results/run.XXXXXX")
if {
    python3 "$task/prepare-native.py" "$result" &&
    "$engine" run --rm --platform "$platform" -w /app \
      -v "$result/app:/app:ro" -v "$task/upstream/tests:/tests:ro" \
      -v "$task/upstream/environment/inputs:/inputs:ro" -v "$result:/logs/verifier" \
      ubuntu:24.04 bash /tests/test.sh &&
    test -f "$result/reward.txt" && test "$(cat "$result/reward.txt")" = 1
  } >"$result/run.log" 2>&1; then
  echo "Original scheduling verifier passed ($result/run.log)"
else
  echo "Scheduling run failed ($result/run.log)" >&2
  exit 1
fi
