"""Compile the Lean-emitted controller with the hosted transport adapter."""
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
OUT = Path(os.environ.get('SALTPLAYER_BUILD', ROOT / '../../.lake/saltplayer')).resolve()

def build():
    OUT.mkdir(parents=True, exist_ok=True)
    generated = ROOT / 'player.cj' if (ROOT/'player.cj').exists() else OUT/'player.cj'
    if sys.platform == 'darwin':
        sys.path.insert(0, str(ROOT.parents[1]/'tests'))
        from native_printer import toolchain
        compiler, env = toolchain(OUT)
    else:
        compiler = os.environ.get('CJC', 'cjc'); env = os.environ.copy()
    binary = OUT/'cloud-controller'
    subprocess.run([str(compiler), str(generated), str(ROOT/'hosted/CloudHost.cj'), '-o', str(binary)], check=True, env=env)
    run = subprocess.run([str(binary)], input='7\t1\t1,2\t1,2\n2\t0\t1,2\t1,2\n13\t1\t1,2\t1,2\n99\t0\t1,2\t1,2\n', env=env, capture_output=True, text=True, check=True, timeout=10)
    assert run.stdout.splitlines()[2].split('\t')[2] == '1', run.stdout
    print('Built and smoke-tested hosted CJR controller')

if __name__ == '__main__': build()
