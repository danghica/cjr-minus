#!/usr/bin/env python3
"""Compare actual emitted native functions against independent Python models."""
import os
from pathlib import Path
import random
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / '.lake/saltplayer'
sys.path.insert(0, str(ROOT/'tests'))
from native_printer import toolchain

def model_position(size, index):
    return -1 if size <= 0 else max(0, min(size-1, index))

def model_status(old, event):
    return 0 if event == 0 else 1 if event == 1 else 2 if event == 2 and old == 1 else old

def run():
    source = (OUT/'player.cj').read_text().split('\nmain(): Unit {')[0]
    checks = []
    for size in range(-2, 12):
        for index in range(-3, 16):
            checks.append(f'if (queuePosition({size}, {index}) != {model_position(size,index)}) {{ return 1 }}')
    for old in range(3):
        for event in range(-2,6):
            checks.append(f'if (playbackStatus({old}, {event}) != {model_status(old,event)}) {{ return 2 }}')
    rng = random.Random(8724)
    model = []
    checks.append('var queue = empty()')
    for step in range(120):
        if model and rng.random() < .35:
            index = rng.randrange(len(model)); model.pop(index)
            checks.append(f'queue = queueRemove(queue, {index})')
        else:
            index = rng.randrange(len(model)+1); track = rng.randrange(1,10)
            model.insert(index,track)
            checks.append(f'queue = queueInsert(queue, {index}, {track})')
        checks.append(f'if (length(queue) != {len(model)}) {{ return 3 }}')
        checks += [f'if (queueAt(queue, {i}) != {x}) {{ return 4 }}' for i,x in enumerate(model)]
    program = source + '\nmain(): Int64 {\n' + '\n'.join(checks) + '\n0\n}\n'
    path = OUT/'controller-check.cj'; path.write_text(program)
    compiler, env = toolchain(OUT)
    subprocess.run([str(compiler), str(path), '-o', str(OUT/'controller-check')], env=env, check=True, capture_output=True)
    subprocess.run([str(OUT/'controller-check')], env=env, check=True, timeout=20)
    print('PASS: 266 position cases, 24 playback transitions, 120 queue insert/remove traces against independent model')

if __name__=='__main__': run()
