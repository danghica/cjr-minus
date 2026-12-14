#!/bin/sh
# Run inside the task's prepared /app directory. All solutions read inputs before verifier setup.
set -eu
task=$1
src=$2
case "$task" in
  constraints-scheduling) sh "$src/install.sh" ;;
  circuit-fibsqrt) cp "$src/gates.txt" . ;;
  write-compressor) cp "$src/data.comp" . ;;
  schemelike-metacircular-eval) cp "$src/eval.scm" . ;;
  cobol-modernization) cp "$src/program.py" . ;;
  regex-chess) cp "$src/re.json" . ;;
  llm-inference-batching-scheduler) python3 "$src/plan.py" task_file ;;
  fix-ocaml-gc)
    if ! command -v python3 >/dev/null; then
      apt-get update && apt-get install -y python3
    fi
    python3 "$src/repair.py" ;;
  torch-pipeline-parallelism) cp "$src/pipeline_parallel.py" . ;;
  make-mips-interpreter)
    cp "$src/vm.js" .
    python3 "$src/prepare-wad.py" ;;
  adaptive-rejection-sampler)
    cp "$src/ars.R" .
    if ! command -v Rscript >/dev/null; then
      apt-get update && apt-get install -y r-base-core
    fi
    Rscript -e 'source("ars.R"); test()' ;;
  *)
    if [ -f "$src/install.sh" ]; then
      sh "$src/install.sh"
    else
      echo "Unknown task: $task (provide submission/install.sh)" >&2
      exit 2
    fi ;;
esac
