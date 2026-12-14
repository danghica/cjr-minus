#!/bin/bash
# Reproduce the pinned environment and test the generated CSV with its verifier.
set -eu
task=$(cd "$(dirname "$0")" && pwd)
results="$(dirname "$task")/results/linux/log-summary-date-ranges"
mkdir -p "$results"
result=$(mktemp -d "$results/run.XXXXXX")
fixtures=$(mktemp -d)
trap 'rm -rf "$fixtures"' EXIT
echo "Results: $result"
engine=${CONTAINER_ENGINE:-docker}
platform=${BENCH_PLATFORM:-linux/amd64}
image=cjr-terminal-bench-log-summary-date-ranges
{
  "$engine" build --platform "$platform" -t "$image" "$task/upstream/environment"
  "$engine" run --rm --platform "$platform" "$image" tar -cf - -C /app logs > "$fixtures/logs.tar"
  tar -xf "$fixtures/logs.tar" -C "$fixtures"
  python3 "$task/prepare.py" "$fixtures/logs" "$result"
  "$engine" run --rm --platform "$platform" \
    -v "$result:/logs/verifier" -v "$task/upstream/tests:/tests:ro" \
    "$image" bash -ec 'cp /logs/verifier/summary.csv /app/summary.csv
      bash /tests/test.sh'
} > "$result/run.log" 2>&1
test "$(cat "$result/reward.txt")" = 1
