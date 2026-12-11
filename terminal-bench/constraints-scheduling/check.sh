#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
lake build Scheduling schedule
lake env lean terminal-bench/constraints-scheduling/CheckProofs.lean
python3 terminal-bench/constraints-scheduling/test_cli.py
