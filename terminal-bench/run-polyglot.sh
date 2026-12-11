#!/bin/bash
set -eu
root=$(cd "$(dirname "$0")" && pwd)
case "${1:-}" in
  polyglot-c-py) filename=main.py.c ;;
  polyglot-rust-c) filename=main.rs ;;
  *) echo 'Specify polyglot-c-py or polyglot-rust-c.' >&2; exit 2 ;;
esac
name=$1
task="$root/$name"
results="$root/results/linux/$name"
mkdir -p "$results"
result=$(mktemp -d "$results/run.XXXXXX")
echo "Results: $result"
python3 - "$root" "$task" "$result" "$filename" <<'PY'
from pathlib import Path
import sys

root, task, result = map(Path, sys.argv[1:4])
sys.path.insert(0, str(root))
from prepare_cangjie import prepare_bytes
prepare_bytes(task, result, sys.argv[4], ["Cjr.Benchmarks.Fibonacci"])
PY
engine=${CONTAINER_ENGINE:-docker}
platform=${BENCH_PLATFORM:-linux/amd64}
image="cjr-terminal-bench-$name"
{
  "$engine" build --platform "$platform" -t "$image" "$task/upstream/environment"
  "$engine" run --rm --platform "$platform" \
    -v "$result:/logs/verifier" -v "$task/upstream/tests:/tests:ro" \
    "$image" bash -ec 'mkdir -p /app/polyglot
      cp "/logs/verifier/$1" "/app/polyglot/$1"
      bash /tests/test.sh' -- "$filename"
} > "$result/run.log" 2>&1
test "$(cat "$result/reward.txt")" = 1
