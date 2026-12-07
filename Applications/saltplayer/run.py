#!/usr/bin/env python3
"""Launch an already built SaltPlayer with its local runtime environment."""
import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / '.lake/saltplayer'
if not (OUT/'saltplayer').exists() or not (OUT/'environment.json').exists():
    raise SystemExit('Build first: python3 Applications/saltplayer/build.py --check')
env = dict(os.environ, **json.loads((OUT/'environment.json').read_text()))
os.execve(OUT/'saltplayer', [str(OUT/'saltplayer')], env)
