"""Repair the fixed-size-slot sweep increment in the benchmark checkout."""
from pathlib import Path
import re
import sys

path = Path(sys.argv[1] if len(sys.argv) > 1 else "ocaml/runtime/shared_heap.c")
source = path.read_text()
lines = source.splitlines(keepends=True)
index = 649
# Check the original benchmark location before writing. Refuse unrelated versions.
old = re.compile(r"\bWhsize_hd\(hd\)")
if len(lines) <= index or not old.search(lines[index]):
    raise SystemExit("expected benchmark sweep increment on line 650")
lines[index] = old.sub("wh", lines[index], count=1)
path.write_text("".join(lines))
