"""Run the archive's numerical/hook checks with an in-process point-to-point transport."""
import ast
import contextlib
from pathlib import Path
import queue
import threading
from concurrent.futures import ThreadPoolExecutor
from unittest.mock import patch
import torch
import torch.distributed as dist
import torch.nn as nn
import torch.nn.functional as F
from transformers import LlamaConfig, LlamaForCausalLM, LlamaModel
import sys

here = Path(__file__).resolve().parent
sys.path.insert(0, str(here/"submission"))
source = (here/"tests/test_outputs.py").read_text()
functions = [node for node in ast.parse(source).body if isinstance(node, ast.FunctionDef)
             and node.name in ("_register_hooks", "_test_pipeline_parallel")]
assert len(functions) == 2
exec(compile(ast.Module(body=functions, type_ignores=[]), "tests/test_outputs.py", "exec"), globals())

# The pinned Gloo test launches processes. Here the same test body runs on CPU
# in threads, passing tensor copies via queues. Seeding and model construction
# must be isolated because PyTorch's CPU RNG is shared between threads.
local = threading.local()
lock = threading.Lock()
original_seed = torch.manual_seed
original_randint = torch.randint
def seed(value):
    lock.acquire()
    original_seed(value)
def randint(*args, **kwargs):
    try:
        return original_randint(*args, **kwargs)
    finally:
        lock.release()
def _setup_process_group(rank, world_size):
    local.rank = rank
def _cleanup_process_group():
    pass
def send(tensor, dst):
    mail[local.rank, dst].put(tensor.detach().clone())
def recv(tensor, src):
    tensor.copy_(mail[src, local.rank].get(timeout=120))
torch.set_num_threads(1)
for world in (1, 2):
    mail = {(src,dst): queue.Queue() for src in range(world) for dst in range(world) if src != dst}
    with contextlib.ExitStack() as stack:
        for mod, name, fn in [(torch,"manual_seed",seed),(torch,"randint",randint),
                              (dist,"get_rank",lambda:local.rank),(dist,"get_world_size",lambda:world),
                              (dist,"send",send),(dist,"recv",recv)]:
            stack.enter_context(patch.object(mod,name,fn))
        with ThreadPoolExecutor(world) as pool:
            list(pool.map(lambda rank: _test_pipeline_parallel(rank,world),range(world)))
    print(f"world size {world}: original LLaMA activation, gradient, stage-size and AFAB assertions passed using thread transport.", flush=True)
