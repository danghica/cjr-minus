#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
if [ -z "${BENCH_PLATFORM:-}" ]; then
    case "$(uname -m)" in
        arm64|aarch64) export BENCH_PLATFORM=linux/arm64 ;;
    esac
fi
export CJR_BENCH_DOCKERFILE="$task/Dockerfile.native"
export CJR_BENCH_ASSET_DIR="$(dirname "$task")/make-mips-interpreter"
exec "$(dirname "$task")/run-artifact.sh" "$task" build.sh shell
