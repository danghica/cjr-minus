#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
if [ -z "${BENCH_PLATFORM:-}" ] && [ "$(uname -m)" = arm64 ]; then
    export BENCH_PLATFORM=linux/arm64
fi
if [ "${BENCH_PLATFORM:-linux/amd64}" = linux/arm64 ]; then
    export CJR_BENCH_DOCKERFILE="$(dirname "$task")/qemu-startup/Dockerfile.arm64"
else
    export CJR_BENCH_TASK_IMAGE=alexgshaw/qemu-alpine-ssh:20251031
fi
exec "$(dirname "$task")/run-artifact.sh" "$task" start.sh shell
