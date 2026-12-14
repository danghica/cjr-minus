#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
runner="$(dirname "$task")/run-artifact.sh"
if [ -f "$task/upstream/tests/test_outputs.py" ]; then
    exec "$runner" "$task" sanitize.sh shell
fi

verifier=$(mktemp -d)
trap 'rm -rf "$verifier"' EXIT
cp -R "$task/upstream/tests/." "$verifier/"
python3 - "$verifier/test_outputs.py" <<'PY'
from hashlib import sha256
from pathlib import Path
import sys
from urllib.request import urlopen

commit = "2fd12b88aafdd04a52c298e3940bcb189f9766d6"
url = ("https://raw.githubusercontent.com/harbor-framework/terminal-bench-2/"
       + commit + "/sanitize-git-repo/tests/test_outputs.py")
expected = "57e4904177acac5807b51f7c32444bde1968ba0445855fa4333d9eb73865b59e"
with urlopen(url, timeout=30) as response:
    source = response.read()
if sha256(source).hexdigest() != expected:
    raise SystemExit("Upstream sanitize-git-repo verifier checksum mismatch")
Path(sys.argv[1]).write_bytes(source)
PY
CJR_BENCH_VERIFIER_DIR="$verifier" "$runner" "$task" sanitize.sh shell
