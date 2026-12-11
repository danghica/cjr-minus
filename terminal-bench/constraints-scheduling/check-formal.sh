#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
task=terminal-bench/constraints-scheduling
lake build Scheduling
lake env lean "$task/CheckProofs.lean"
lake env lean -s 65536 "$task/Scheduling/Fixture.lean"
