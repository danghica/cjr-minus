#!/bin/bash
# Set up a dedicated Colima profile on macOS when no working Docker engine exists.
set -eu
if command -v docker >/dev/null && docker info >/dev/null 2>&1; then exit 0; fi
if [ "$(uname -s)" != Darwin ]; then
  echo "Start the local Docker-compatible Linux engine, then run run-linux.sh." >&2
  exit 2
fi
if ! command -v colima >/dev/null || ! command -v docker >/dev/null; then
  brew install colima docker
fi
if [ "$(uname -m)" = arm64 ]; then
  colima start --profile terminal-bench --cpu 4 --memory 8 --disk 60 --vm-type vz --vz-rosetta
else
  colima start --profile terminal-bench --cpu 4 --memory 8 --disk 60
fi
docker --context colima-terminal-bench info
