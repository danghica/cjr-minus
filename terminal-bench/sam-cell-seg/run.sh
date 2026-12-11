#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
exec "$(dirname "$task")/run-artifact.sh" "$task" convert_masks.py file
