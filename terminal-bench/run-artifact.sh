#!/bin/bash
# Build, audit and emit a task's script or file, then run its original verifier.
set -eu
root=$(cd "$(dirname "$0")" && pwd)
task=$(cd "$1" && pwd)
artifact=$2
mode=$3
name=$(basename "$task")
result_dir="$root/results/linux/$name"
mkdir -p "$result_dir"
result=$(mktemp -d "$result_dir/run.XXXXXX")
echo "Results: $result"

python3 - "$task" "$result" "$artifact" "$root" <<'PY'
from pathlib import Path
import sys
sys.path.insert(0, sys.argv[4])
from prepare_cangjie import prepare_bytes
prepare_bytes(Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3])
PY

engine=${CONTAINER_ENGINE:-docker}
platform=${BENCH_PLATFORM:-linux/amd64}
image=${CJR_BENCH_TASK_IMAGE:-"cjr-terminal-bench-$name"}
verifier=${CJR_BENCH_VERIFIER_DIR:-"$task/upstream/tests"}
asset_mount=()
if [ -n "${CJR_BENCH_ASSET_DIR:-}" ]; then
    asset_mount=(-v "$CJR_BENCH_ASSET_DIR:/benchmark-assets:ro")
fi
{
    if [ -n "${CJR_BENCH_TASK_IMAGE:-}" ]; then
        "$engine" pull --platform "$platform" "$image"
    else
        "$engine" build --platform "$platform" -t "$image" \
          -f "${CJR_BENCH_DOCKERFILE:-$task/upstream/environment/Dockerfile}" \
          "$task/upstream/environment"
    fi
    "$engine" run --rm --platform "$platform" ${asset_mount[@]+"${asset_mount[@]}"} \
      -v "$result:/logs/verifier" -v "$verifier:/verifier-source:ro" \
      "$image" bash -ec '
        case "$1" in
          shell) bash "/logs/verifier/$2" ;;
          file) cp "/logs/verifier/$2" "/app/$2" ;;
          *) exit 2 ;;
        esac
        mkdir -p /tests
        cp -a /verifier-source/. /tests/
        bash /tests/test.sh
      ' -- "$mode" "$artifact"
} > "$result/run.log" 2>&1
test "$(cat "$result/reward.txt")" = 1
