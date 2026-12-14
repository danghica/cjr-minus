#!/bin/bash
# Keep local proof/CLI checks and the unchanged upstream verifier in one result.
set -u
checks=0
(cd /opt/cjrminus && terminal-bench/constraints-scheduling/check.sh) || checks=$?
bash /opt/cjrminus/terminal-bench/constraints-scheduling/upstream/tests/test.sh
verifier=$?
if [ "$checks" -ne 0 ] || [ "$verifier" -ne 0 ]; then
  echo 0 > /logs/verifier/reward.txt
  exit 1
fi
