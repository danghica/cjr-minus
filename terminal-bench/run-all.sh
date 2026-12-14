#!/bin/bash
# Run upstream reference solutions and this repository's submissions.
set -eu
root=$(cd "$(dirname "$0")" && pwd)
mode=${1:---all}
case "$mode" in
  --all|--upstream|--local) if [ "$#" -gt 0 ]; then shift; fi ;;
  --help|-h)
    echo 'Usage: terminal-bench/run-all.sh [--all|--upstream|--local] [task-name ...]'
    echo 'Default: all upstream Terminal-Bench 2.0 reference solutions and all local submissions.'
    echo 'BENCH_DATASET selects another published dataset; BENCH_CONCURRENCY defaults to 1.'
    exit 0 ;;
  *) echo 'Expected --all, --upstream, or --local; use --help.' >&2; exit 2 ;;
esac
if ! docker info >/dev/null 2>&1; then
  if docker --context colima-terminal-bench info >/dev/null 2>&1; then
    export DOCKER_CONTEXT=colima-terminal-bench
  else
    echo 'Start Docker or run terminal-bench/setup-harbor.sh first.' >&2
    exit 2
  fi
fi
export DOCKER_DEFAULT_PLATFORM=${BENCH_PLATFORM:-linux/amd64}
failed=0
if [ "$mode" != --local ]; then
  harbor="$root/.runtime/harbor/bin/harbor"
  if [ ! -x "$harbor" ]; then
    echo 'Run terminal-bench/setup-harbor.sh first.' >&2
    exit 2
  fi
  filters=()
  for task in "$@"; do filters+=(--include-task-name "$task"); done
  job="oracle-$(date -u +%Y%m%dT%H%M%SZ)-$$"
  "$harbor" run --dataset "${BENCH_DATASET:-terminal-bench@2.0}" \
    --agent oracle --env docker --n-concurrent "${BENCH_CONCURRENCY:-1}" \
    --jobs-dir "$root/results/harbor" --job-name "$job" ${filters[@]+"${filters[@]}"} || failed=1
  "$root/.runtime/harbor/bin/python" "$root/check-harbor-result.py" \
    "$root/results/harbor/$job/result.json" || failed=1
fi
if [ "$mode" != --upstream ]; then
  "$root/run-linux.sh" "$@" || failed=1
fi
exit "$failed"
