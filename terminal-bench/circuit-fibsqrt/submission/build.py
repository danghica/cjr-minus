"""Generate an acyclic, little-endian circuit for all unsigned 32-bit inputs."""
from pathlib import Path


class Circuit:
    def __init__(self):
        self.lines = [f"out{i} = out{i}" for i in range(32)]
        self.zero = self.emit("0")
        self.one = self.emit("1")
        self.known = {}

    def emit(self, expr):
        i = len(self.lines)
        self.lines.append(f"out{i} = {expr}")
        return i

    def shared(self, expr):
        if expr not in self.known:
            self.known[expr] = self.emit(expr)
        return self.known[expr]

    def inv(self, a):
        if a in (self.zero, self.one):
            return self.one if a == self.zero else self.zero
        return self.shared(f"~out{a}")

    def gate(self, op, a, b):
        if a == b:
            return self.zero if op == "^" else a
        if self.zero in (a, b):
            return self.zero if op == "&" else (b if a == self.zero else a)
        if self.one in (a, b):
            other = b if a == self.one else a
            if op == "&":
                return other
            return self.one if op == "|" else self.inv(other)
        a, b = sorted((a, b))
        return self.shared(f"out{a} {op} out{b}")

    def mux(self, bit, no, yes):
        if no == yes:
            return no
        return self.gate("^", no, self.gate("&", bit, self.gate("^", no, yes)))

    def add(self, a, b, carry):
        result = []
        for x, y in zip(a, b):
            xy = self.gate("^", x, y)
            result.append(self.gate("^", xy, carry))
            carry = self.gate("|", self.gate("&", x, y), self.gate("&", xy, carry))
        return result, carry

    def root(self):
        root, remainder = [], []
        for digit in reversed(range(16)):
            shifted = [2 * digit, 2 * digit + 1] + remainder
            trial = ([self.one, self.zero] + root)[:len(shifted)]
            trial += [self.zero] * (len(shifted) - len(trial))
            diff, fits = self.add(shifted, list(map(self.inv, trial)), self.one)
            root = [fits] + root
            # After consuming k digits, 0 <= remainder <= 2 * root.
            remainder = [self.mux(fits, old, new) for old, new in zip(shifted, diff)][:len(root) + 1]
        return root

    def rom(self, address, rows):
        result = []
        for bit in range(32):
            level = [self.one if (row >> bit) & 1 else self.zero for row in rows]
            for signal in address:
                level = [self.mux(signal, level[i], level[i + 1]) for i in range(0, len(level), 2)]
            result.append(level[0])
        return result

    def product(self, a, b):
        acc = [self.zero] * 32
        for i, bit in enumerate(b):
            row = [self.zero] * i + [self.gate("&", bit, x) for x in a[:32-i]]
            acc, _ = self.add(acc, row, self.zero)
        return acc


def generate():
    c = Circuit()
    root = c.root()
    fib = [0, 1]
    for _ in range(65535):
        fib.append((fib[-1] + fib[-2]) % 2**32)
    # The addition formula joins the high and low bytes of the root.
    high = [i * 256 for i in range(256)]
    a = c.rom(root[8:], [fib[h] for h in high])
    a_prev = c.rom(root[8:], [fib[h-1] if h else 1 for h in high])
    b = c.rom(root[:8], fib[:256])
    b_next = c.rom(root[:8], fib[1:257])
    result, _ = c.add(c.product(a, b_next), c.product(a_prev, b), c.zero)
    for wire in result:
        c.emit(f"out{wire}")
    if len(c.lines) >= 32000:
        raise ValueError(f"circuit has {len(c.lines)} gates")
    return "\n".join(c.lines) + "\n"


if __name__ == "__main__":
    Path("gates.txt").write_text(generate())
