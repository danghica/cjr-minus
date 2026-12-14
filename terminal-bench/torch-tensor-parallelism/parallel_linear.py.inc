import torch
from torch import nn
from torch.distributed import all_gather, all_reduce, get_rank, get_world_size
from torch.nn import functional as F

def partition(dim):
    size, rank = get_world_size(), get_rank()
    width, remainder = divmod(dim, size)
    if remainder:
        raise ValueError("Feature dimension must be divisible by the process count")
    return rank * width, width

class _ReplicatedInput(torch.autograd.Function):
    @staticmethod
    def forward(ctx, value):
        return value

    @staticmethod
    def backward(ctx, grad):
        if get_world_size() == 1:
            return grad
        result = grad.contiguous().clone()
        all_reduce(result)
        return result

class _GatherColumns(torch.autograd.Function):
    @staticmethod
    def forward(ctx, local):
        ctx.width = local.shape[-1]
        size = get_world_size()
        if size == 1:
            return local
        parts = [torch.empty_like(local) for _ in range(size)]
        all_gather(parts, local.contiguous())
        return torch.cat(parts, dim=-1)

    @staticmethod
    def backward(ctx, grad):
        return grad.narrow(-1, get_rank() * ctx.width, ctx.width).contiguous()

class _SumRows(torch.autograd.Function):
    @staticmethod
    def forward(ctx, local):
        if get_world_size() == 1:
            return local
        result = local.contiguous().clone()
        all_reduce(result)
        return result

    @staticmethod
    def backward(ctx, grad):
        return grad

class ColumnParallelLinear(nn.Module):
    def __init__(self, in_features, out_features, bias, master_weight):
        super().__init__()
        if master_weight.shape != (out_features, in_features):
            raise ValueError("Master weight does not match layer dimensions")
        start, width = partition(out_features)
        self.weight = nn.Parameter(master_weight.narrow(0, start, width).detach().clone())
        self.bias = nn.Parameter(master_weight.new_zeros(width)) if bias else None

    def forward(self, x):
        local = F.linear(_ReplicatedInput.apply(x), self.weight, self.bias)
        return _GatherColumns.apply(local)

class RowParallelLinear(nn.Module):
    def __init__(self, in_features, out_features, bias, master_weight):
        super().__init__()
        if master_weight.shape != (out_features, in_features):
            raise ValueError("Master weight does not match layer dimensions")
        start, width = partition(in_features)
        self.weight = nn.Parameter(master_weight.narrow(1, start, width).detach().clone().contiguous())
        self.bias = nn.Parameter(master_weight.new_zeros(out_features)) if bias else None

    def forward(self, x):
        output = _SumRows.apply(F.linear(x, self.weight))
        return output if self.bias is None else output + self.bias
