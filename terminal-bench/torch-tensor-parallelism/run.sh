#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
export CJR_BENCH_DOCKERFILE="$task/Dockerfile.cpu"
exec "$(dirname "$task")/run-artifact.sh" "$task" parallel_linear.py file
