#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
if [ -z "${BENCH_PLATFORM:-}" ]; then
    case "$(uname -m)" in
        arm64|aarch64) export BENCH_PLATFORM=linux/arm64 ;;
    esac
fi
exec "$(dirname "$task")/run-artifact.sh" "$task" my_warrior.red file
