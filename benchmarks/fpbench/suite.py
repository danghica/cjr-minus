#!/usr/bin/env python3
"""Read the pinned FPCore corpus and compute floating-point reference samples."""
from dataclasses import dataclass
from fractions import Fraction
from itertools import combinations, pairwise
from pathlib import Path
import json
import operator
import random
import re
import struct

import gmpy2 as mp

DIRECTORY = Path(__file__).resolve().parent
PRECISIONS = {"binary16": 16, "binary32": 32, "binary64": 64, "binary80": 80, "integer": 0}
PROOF_LIMIT = 8
NATIVE_LIMIT = 2_000_000
UNBOUNDED_LIMIT = 32

COMPARISONS = {"<": operator.lt, "<=": operator.le, ">": operator.gt,
               ">=": operator.ge, "==": operator.eq, "!=": operator.ne}
FUNCTIONS = {
    "+": mp.add, "-": mp.sub, "*": mp.mul, "/": mp.div, "neg": operator.neg,
    "fabs": abs, "sqrt": mp.sqrt, "pow": operator.pow,
    "log": mp.log, "exp": mp.exp, "exp2": mp.exp2, "expm1": mp.expm1, "log1p": mp.log1p,
    "sin": mp.sin, "cos": mp.cos, "tan": mp.tan, "atan": mp.atan, "acos": mp.acos,
    "atan2": mp.atan2, "tanh": mp.tanh, "hypot": mp.hypot,
    "fmin": mp.minnum, "fmax": mp.maxnum, "copysign": mp.copy_sign,
}
TOKENS = re.compile(r';[^\n]*|"(?:\\.|[^"\\])*"|[()\[\]]|[^\s()[\];]+')
CONTEXTS = {w: mp.ieee(w) for w in (16, 32, 64)}
CONTEXTS[80] = mp.context(precision=64, emin=-16444, emax=16384, subnormalize=True)
CONTEXTS.update({w: mp.context(precision=w) for w in (256, 512)})
RATIONAL_OPS = {"+": operator.add, "-": operator.sub, "*": operator.mul,
                "/": operator.truediv, "neg": operator.neg, "fabs": abs}


def parse(source):
    roots = []
    stack = [(None, roots)]
    for match in TOKENS.finditer(source):
        token = match[0]
        if token.startswith(";"):
            continue
        if token in ("(", "["):
            child = []
            stack[-1][1].append(child)
            stack.append((")" if token == "(" else "]", child))
        elif token in (")", "]"):
            if token != stack[-1][0]:
                raise ValueError(f"Unexpected {token} near offset {match.start()}")
            stack.pop()
        else:
            stack[-1][1].append(token)
    if len(stack) != 1:
        raise ValueError("Unclosed FPCore list")
    return roots


def properties(items):
    if len(items) % 2 or any(not key.startswith(":") for key in items[::2]):
        raise ValueError(f"Invalid FPCore properties {items}")
    return list(zip(items[::2], items[1::2]))


def params(args, width):
    return [(arg, width) if isinstance(arg, str) else
            (arg[-1], PRECISIONS[dict(properties(arg[1:-1]))[":precision"]])
            for arg in args]


@dataclass
class Case:
    key: str
    name: str
    precision: int
    args: list
    properties: list
    body: list

    @property
    def metadata(self):
        return dict(self.properties)

    def variants(self):
        yield "original", self.body
        for n, alt in enumerate((v for k, v in self.properties if k == ":alt"), 1):
            yield f"alt{n}", alt


def corpus():
    for path in sorted((DIRECTORY / "upstream").glob("*.fpcore")):
        for index, row in enumerate(parse(path.read_text()), 1):
            head, args, *tail, body = row
            if head != "FPCore" or not isinstance(args, list):
                raise ValueError(f"Unsupported FPCore declaration in {path}:{index}")
            props = properties(tail)
            metadata = dict(props)
            width = PRECISIONS[metadata.get(":precision", "binary64")]
            yield Case(f"{path.stem}/{index}", json.loads(metadata[":name"]), width,
                       params(args, width), props, body)


def rational(token):
    if token.lower().lstrip("+-").startswith("0x"):
        mantissa, exp = token.lower().split("p")
        integral, _, frac = mantissa.partition(".")
        return Fraction(int(integral + frac, 16)) * Fraction(2) ** (int(exp) - 4 * len(frac))
    return Fraction(token)


def rounded(value, width):
    if width == 0:
        return (int(value // 1) + 2**63) % 2**64 - 2**63
    if isinstance(value, Fraction):
        value = mp.mpq(value.numerator, value.denominator)
    with CONTEXTS[width]:
        return mp.mpfr(value)


def word(value, width):
    if width in (16, 32, 64):
        size = {16: "e", 32: "f", 64: "d"}[width]
        return int.from_bytes(struct.pack(">" + size, float(value)), "big")
    if width == 80:
        # Canonical encoding without binary80's redundant explicit integer bit.
        if mp.is_nan(value):
            return 0x7FFF << 63 | 1 << 62
        sign = int(mp.is_signed(value)) << 78
        if mp.is_infinite(value):
            return sign | 0x7FFF << 63
        if mp.is_zero(value):
            return sign
        with CONTEXTS[256]:
            exp, sig = mp.frexp(abs(value))
            if exp <= -16382:
                return sign | int(mp.mul_2exp(abs(value), 16445))
            return sign | (exp + 16382) << 63 | (int(mp.mul_2exp(sig, 64)) - 2**63)
    return int(value)


class Evaluator:
    def __init__(self, limit, high=None, *, exact=False):
        self.limit = limit
        self.high = high
        self.exact = exact
        self.checkpoints = []

    def precision(self, width):
        return self.high if self.high is not None and width != 0 else width

    def evaluate(self, node, env, width):
        width = self.precision(width)
        if isinstance(node, str):
            if node in env:
                return env[node]
            if node == "TRUE" or node == "FALSE":
                return node == "TRUE"
            if node == "PI":
                if self.exact:
                    raise ValueError("A rational reference cannot evaluate PI")
                with CONTEXTS[width]:
                    return mp.const_pi()
            value = rational(node)
            return value if self.exact and width else rounded(value, width)
        op, *args = node
        if op == "let" or op == "let*":
            bindings, result = args
            local = dict(env)
            for name, init in bindings:
                local[name] = self.evaluate(init, local if op == "let*" else env, width)
            return self.evaluate(result, local, width)
        if op == "while" or op == "while*":
            cond, bindings, result = args
            if self.exact:
                bindings = live_bindings(bindings, cond, result)
            local = dict(env)
            sequential = op == "while*"
            for name, init, _ in bindings:
                local[name] = self.evaluate(init, local if sequential else env, width)
            limit = min(self.limit, UNBOUNDED_LIMIT) if cond == "TRUE" else self.limit
            index = 0
            while self.evaluate(cond, local, width):
                if index == limit:
                    self.checkpoints.append("unbounded" if cond == "TRUE" else "capped")
                    break
                if sequential:
                    for name, _, update in bindings:
                        local[name] = self.evaluate(update, local, width)
                else:
                    local.update({name: self.evaluate(update, local, width)
                                  for name, _, update in bindings})
                index += 1
            return self.evaluate(result, local, width)
        if op == "if":
            cond, yes, no = args
            return self.evaluate(yes if self.evaluate(cond, env, width) else no, env, width)
        if op == "!":
            precision = PRECISIONS[dict(properties(args[:-1]))[":precision"]]
            return self.evaluate(args[-1], env, precision)
        if op == "cast":
            value = self.evaluate(args[0], env, width)
            return value if self.exact and width else rounded(value, width)

        if op == "and":
            return all(self.evaluate(x, env, width) for x in args)
        if op == "or":
            return any(self.evaluate(x, env, width) for x in args)
        operands = [self.evaluate(item, env, width) for item in args]
        if op == "array":
            return tuple(operands)
        if op in COMPARISONS:
            compare = COMPARISONS[op]
            if width == 0:
                operands = [rounded(value, 0) for value in operands]
            pairs = list(combinations(operands, 2) if op == "!=" else pairwise(operands))
            return all(compare(a, b) for a, b in pairs)
        if op == "-" and len(operands) == 1:
            op = "neg"
        if width == 0:
            ints = [rounded(value, 0) for value in operands]
            if op == "/":
                result = rounded(ints[0] // ints[1], 0)
            else:
                integer_op = {"+": operator.add, "-": operator.sub, "*": operator.mul,
                              "neg": operator.neg}[op]
                result = rounded(integer_op(*ints), 0)
        elif self.exact:
            result = RATIONAL_OPS[op](*map(Fraction, operands))
        else:
            with CONTEXTS[width]:
                result = FUNCTIONS[op](*operands)
        return result


def atoms(node):
    if isinstance(node, str):
        return {node}
    return set().union(*(atoms(child) for child in node))


def live_bindings(bindings, cond, result):
    """Conservatively retain the loop state affecting its condition and result."""
    needed = atoms(cond) | atoms(result)
    while True:
        expanded = needed.union(*(atoms(init) | atoms(update)
                                  for name, init, update in bindings if name in needed))
        if expanded == needed:
            return [binding for binding in bindings if binding[0] in needed]
        needed = expanded


def outputs(value):
    return value if isinstance(value, tuple) else (value,)


def get_bounds(node, names, bounds):
    if isinstance(node, list) and node[0] == "and":
        for sub in node[1:]:
            get_bounds(sub, names, bounds)
    elif isinstance(node, list) and node[0] in ("<=", "<", ">", ">="):
        args = node[1:] if node[0] in ("<=", "<") else node[:0:-1]
        for left, right in pairwise(args):
            try:
                if isinstance(left, str) and left in names:
                    val = Evaluator(0, 256).evaluate(right, {}, 64)
                    hi = bounds[left][1]
                    bounds[left][1] = min(hi, Fraction(*val.as_integer_ratio()))
                if isinstance(right, str) and right in names:
                    val = Evaluator(0, 256).evaluate(left, {}, 64)
                    lo = bounds[right][0]
                    bounds[right][0] = max(lo, Fraction(*val.as_integer_ratio()))
            except (ValueError, KeyError):
                pass


def input_values(case):
    by_name = {name: width for name, width in case.args}
    pre = case.metadata.get(":pre", "TRUE")
    bug = case.metadata.get(":bug-pre", "TRUE")
    example = dict(case.metadata.get(":example", []))
    override_path = DIRECTORY / "inputs.json"
    overrides = json.loads(override_path.read_text()).get(case.name, {})
    eval_pre = Evaluator(0, 256)
    eval_native_pre = Evaluator(0)

    def candidate(values):
        env = {name: rounded(value, width) for (name, width), value in zip(case.args, values)}
        if not (eval_pre.evaluate(pre, env, case.precision)
                and eval_native_pre.evaluate(pre, env, case.precision)):
            return
        reference = Evaluator(PROOF_LIMIT, 256).evaluate(case.body, env, case.precision)
        if all(mp.is_finite(item) for item in outputs(reference)):
            return env

    base = {name: eval_pre.evaluate(value, {}, 64)
            for name, value in {**example, **overrides}.items() if name in by_name}
    if len(base) == len(by_name):
        env = candidate([base[name] for name in by_name])
        if env is not None:
            return env, "selected" if overrides else "upstream-example"

    random_source = random.Random(case.key)
    for condition in (bug, "TRUE"):
        bounds = {name: [Fraction(-10000000), Fraction(10000000)] for name in by_name}
        get_bounds(pre, by_name, bounds)
        get_bounds(condition, by_name, bounds)
        # Prefer modest inputs when an endpoint is unconstrained.
        for lo_hi in bounds.values():
            lo, hi = lo_hi
            if lo == -10000000:
                lo_hi[0] = min(Fraction(-2), hi - 2)
            if hi == 10000000:
                lo_hi[1] = max(Fraction(4), lo + 4)
        for i in range(512):
            values = []
            for name, width in case.args:
                lo, hi = bounds[name]
                t = Fraction(1, 2) if i == 0 else Fraction(random_source.randrange(1025), 1024)
                sample = lo + (hi - lo) * t
                values.append(base[name] if name in base and i < 128 else sample)
            env = candidate(values)
            if env is not None and eval_pre.evaluate(condition, env, case.precision):
                return env, "bug-domain" if condition != "TRUE" else "deterministic"
    raise ValueError(f"No valid input for {case.key} {case.name}")
