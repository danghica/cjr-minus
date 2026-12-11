#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
export CJR_BENCH_TASK_IMAGE=alexgshaw/custom-memory-heap-crash:20251031
exec "$(dirname "$task")/run-artifact.sh" "$task" setup.sh shell
