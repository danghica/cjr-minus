#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
results="$(dirname "$task")/results/linux/db-wal-recovery"
mkdir -p "$results"
result=$(mktemp -d "$results/run.XXXXXX")
echo "Results: $result"
python3 "$task/prepare.py" "$result"
engine=${CONTAINER_ENGINE:-docker}
platform=${BENCH_PLATFORM:-linux/amd64}
image=cjr-terminal-bench-db-wal-recovery
{
    "$engine" build --platform "$platform" -t "$image" "$task/upstream/environment"
    "$engine" run --rm --platform "$platform" \
      -v "$result:/logs/verifier" -v "$task/upstream/tests:/tests:ro" \
      "$image" bash -ec '
        cp /logs/verifier/main.db-wal /app/main.db-wal
        sqlite3 -bail -json /app/main.db "SELECT id, name, value FROM items ORDER BY id" > /app/recovered.json
        bash /tests/test.sh
      '
} > "$result/run.log" 2>&1
test "$(cat "$result/reward.txt")" = 1
