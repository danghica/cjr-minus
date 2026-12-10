#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
lake build Scheduling schedule
lake env lean Applications/constraints-scheduling/CheckProofs.lean
python3 Applications/constraints-scheduling/test_cli.py
