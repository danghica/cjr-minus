"""One all-forward/all-backward LLaMA training step over contiguous stage partitions."""
import torch
import torch.distributed as dist
from torch import nn
from torch.nn import functional as F


def train_step_pipeline_afab(model, inputs, targets, device, dtype):
    if len(inputs) != len(targets) or not inputs:
        raise ValueError("supply a nonempty list of input/target pairs")
    rank, world = dist.get_rank(), dist.get_world_size()
    base = model.model
    layers, norm = base.layers, base.norm
    q, r = divmod(len(layers), world)
    start = rank*q + min(rank, r)
    end = start + q + int(rank < r)
    last = rank + 1 == world
    saved = []
    try:
        base.layers = nn.ModuleList(layers[start:end])
        if not last:
            base.norm = nn.Identity()
        for ids, target in zip(inputs, targets):
            received = None
            if rank == 0:
                args = {"input_ids": ids.to(device)}
            else:
                received = torch.empty((*ids.shape, model.config.hidden_size), device=device, dtype=dtype)
                dist.recv(received, src=rank-1)
                received.requires_grad_()
                args = {"inputs_embeds": received}
            hidden = base(**args, use_cache=False).last_hidden_state
            if last:
                logits = model.lm_head(hidden)
                output = F.cross_entropy(logits.reshape(-1, logits.size(-1)), target.to(device).reshape(-1)) / len(inputs)
            else:
                output = hidden
                dist.send(hidden.detach().contiguous(), dst=rank+1)
            saved.append((received, output))
        for received, output in saved:
            if last:
                output.backward()
            else:
                grad = torch.empty_like(output, memory_format=torch.contiguous_format)
                dist.recv(grad, src=rank+1)
                output.backward(grad)
            if received is not None:
                dist.send(received.grad.contiguous(), dst=rank-1)
    finally:
        base.layers, base.norm = layers, norm
