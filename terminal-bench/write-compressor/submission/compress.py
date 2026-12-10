"""Encode literals and overlapping copy tokens into the supplied base-255 range format."""
from collections import defaultdict
from pathlib import Path
from functools import lru_cache
from math import log2


def tokenize(data):
    history = defaultdict(list)
    tokens = []
    pos = 0
    while pos < len(data):
        best_len, distance = 0, 0
        for start in reversed(history[data[pos:pos+3]]):
            size = 3
            while pos + size < len(data) and data[start+size] == data[pos+size]:
                size += 1
            if size > best_len:
                best_len, distance = size, pos - start
        if best_len >= 4:
            tokens.append((distance, best_len))
            consumed = best_len
        else:
            tokens.append(data[pos])
            consumed = 1
        for index in range(pos, pos+consumed):
            if index+3 <= len(data):
                history[data[index:index+3]].append(index)
        pos += consumed
    return tokens


class Encoder:
    def __init__(self):
        self.low = 0
        self.width = 1
        self.digits = 0
        self.counts = defaultdict(lambda: [1, 1])

    def bit(self, ctx, value):
        if self.width < 255:
            self.low *= 255
            self.width *= 255
            self.digits += 1
        counts = self.counts[ctx]
        split = self.width * counts[0] // sum(counts)
        if value:
            self.low += split
            self.width -= split
        else:
            self.width = split
        if not self.width:
            raise ValueError("unrepresentable range interval")
        counts[value] += 1

    def integer(self, n, base, ctx):
        value = n + (1 << base)
        bits = value.bit_length() - 1
        for depth in range(base + 1, bits + 1):
            self.bit(99 * ctx + depth, 0)
        self.bit(99 * ctx + bits + 1, 1)
        for i in reversed(range(bits)):
            self.bit(99 * ctx, (value >> i) & 1)

    def finish(self):
        value = self.low
        result = bytearray(self.digits)
        for i in reversed(range(len(result))):
            value, digit = divmod(value, 255)
            result[i] = digit + 1
        assert value == 0
        return result


def encode(tokens):
    enc = Encoder()
    enc.integer(len(tokens), 9, 0)
    for token in tokens:
        if isinstance(token, int):
            enc.bit(1, 0)
            signed = token if token < 128 else token - 256
            enc.bit(8, int(signed < 0))
            enc.integer(abs(signed), 4, 9)
        else:
            distance, length = token
            enc.bit(1, 1)
            enc.integer(distance-1, 5, 2)
            enc.integer(length-1, 2, 3)
    return enc


def optimise(data, counts):
    def bit(ctx, val):
        row = counts[ctx]
        return log2(sum(row)/row[val])

    @lru_cache(None)
    def integer(n, base, ctx):
        val = n + (1 << base)
        k = val.bit_length()-1
        return (sum(bit(99*ctx+d, 0) for d in range(base+1, k+1))
                + bit(99*ctx+k+1, 1)
                + sum(bit(99*ctx, (val >> d) & 1) for d in range(k)))

    size = len(data)
    costs = [0.] + [float("inf")]*size
    parent = [None] * (size+1)
    matches = defaultdict(list)
    for i, val in enumerate(data):
        literal = bit(1, 0) + bit(8, int(val >= 128)) + integer(min(val,256-val),4,9)
        if costs[i]+literal < costs[i+1]:
            costs[i+1], parent[i+1] = costs[i]+literal, (i,val)
        key = data[i:i+2]
        for old in reversed(matches[key]):
            length = 2
            while i+length < size and data[old+length] == data[i+length]:
                length += 1
            offset = i-old
            prefix = costs[i] + bit(1,1) + integer(offset-1,5,2)
            for n in range(2,length+1):
                cost = prefix + integer(n-1,2,3)
                if cost < costs[i+n]:
                    costs[i+n], parent[i+n] = cost, (i,(offset,n))
        if len(key)==2:
            matches[key].append(i)
    tokens = []
    at = size
    while at:
        at, token = parent[at]
        tokens.append(token)
    return tokens[::-1]


def compress(data):
    if b"\0" in data or len(data) >= 10000:
        raise ValueError("the C decoder prints a NUL-terminated 10000-byte buffer")
    text = data + b"\0"
    enc = encode(tokenize(text))
    best = enc.finish()
    for _ in range(4):
        enc = encode(optimise(text, enc.counts))
        trial = enc.finish()
        if len(trial) < len(best):
            best = trial
    return best


if __name__ == "__main__":
    Path("data.comp").write_bytes(compress(Path("data.txt").read_bytes()))
