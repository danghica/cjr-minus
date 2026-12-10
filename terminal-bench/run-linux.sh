#!/bin/bash
# Build the archive's Dockerfiles and run each verifier in a fresh Linux container.
set -eu
root=$(cd "$(dirname "$0")" && pwd)
engine=${CONTAINER_ENGINE:-docker}
platform=${BENCH_PLATFORM:-linux/amd64}
mkdir -p "$root/results/linux"
if ! "$engine" info >"$root/results/linux/preflight.log" 2>&1; then
  cat "$root/results/linux/preflight.log" >&2
  exit 2
fi
if [ "$#" -eq 0 ]; then set -- "$root"/*/task.toml; fi
failed=0
for target in "$@"; do
  case "$target" in */task.toml) dir=$(dirname "$target"); task=$(basename "$dir");; *) task=$target; dir="$root/$task";; esac
  image="cjr-terminal-bench-$task"
  mkdir -p "$root/results/linux/$task"
  result=$(mktemp -d "$root/results/linux/$task/run.XXXXXX")
  if { "$engine" build --platform "$platform" -t "$image" "$dir/environment" &&
       "$engine" run --rm --platform "$platform" -v "$dir/submission:/submission:ro" \
         -v "$root/install.sh:/install.sh:ro" -v "$dir/tests:/tests:ro" \
         -v "$result:/logs/verifier" "$image" bash -ec \
         'cd /app; bash /install.sh "$1" /submission; bash /tests/test.sh' -- "$task" &&
       test -f "$result/reward.txt" && test "$(cat "$result/reward.txt")" = 1; } >"$result/run.log" 2>&1; then
    echo "$task PASS"
  else
    echo "$task FAILED ($result/run.log)"
    failed=1
  fi
done
exit "$failed"
