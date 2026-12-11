#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
if [ -z "${BENCH_PLATFORM:-}" ] && [ "$(uname -m)" = arm64 ]; then
    export BENCH_PLATFORM=linux/arm64
fi
export CJR_BENCH_DOCKERFILE="$task/Dockerfile.native"
exec "$(dirname "$task")/run-artifact.sh" "$task" start.sh shell
