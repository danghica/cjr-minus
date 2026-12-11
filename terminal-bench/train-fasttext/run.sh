#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
if [ -z "${BENCH_PLATFORM:-}" ] && [ "$(uname -m)" = arm64 ]; then
    export BENCH_PLATFORM=linux/arm64
fi
exec "$(dirname "$task")/run-artifact.sh" "$task" train.sh shell
