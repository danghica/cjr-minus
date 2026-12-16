"""Lower the scalar FPCore corpus to native Cangjie statements."""
from contextlib import contextmanager
from dataclasses import dataclass
from itertools import combinations, pairwise
import json

import gmpy2 as mp

from suite import (COMPARISONS, CONTEXTS, FUNCTIONS, NATIVE_LIMIT, PRECISIONS,
                   PROOF_LIMIT, UNBOUNDED_LIMIT, properties, rational, rounded, word)

BOOLEAN = "Bool"
TYPES = {0: "Int64", 16: "Float16", 32: "Float32", 64: "Float64", 80: "Wide", BOOLEAN: BOOLEAN}
MATH = {name: fn.__code__.co_argcount if hasattr(fn, "__code__") else
        (2 if name in {"pow", "atan2", "hypot", "fmin", "fmax", "copysign"} else 1)
        for name, fn in FUNCTIONS.items() if name not in {"+", "-", "*", "/", "neg"}}


def typename(ty):
    if isinstance(ty, tuple):
        return "(" + ", ".join(map(typename, ty)) + ")"
    return TYPES[ty]


def merge(left, right):
    if left == right:
        return left
    if isinstance(left, int) and isinstance(right, int):
        return max(left, right)
    raise ValueError(f"Incompatible FPCore branches: {left} and {right}")


def infer(node, env, width):
    if isinstance(node, str):
        return env.get(node, BOOLEAN if node in ("TRUE", "FALSE") else width)
    op, *args = node
    if op in ("and", "or") or op in COMPARISONS:
        return BOOLEAN
    if op == "array":
        return tuple(infer(n, env, width) for n in args)
    if op == "!":
        return infer(args[-1], env, PRECISIONS[dict(properties(args[:-1]))[":precision"]])
    if op == "if":
        return merge(infer(args[1], env, width), infer(args[2], env, width))
    if op in ("let", "let*"):
        local = env.copy()
        for n, init in args[0]:
            local[n] = infer(init, local if op == "let*" else env, width)
        return infer(args[1], local, width)
    if op in ("while", "while*"):
        return infer(args[2], loop_types(op, args[1], env, width), width)
    if op == "cast" or op in FUNCTIONS:
        return width
    raise ValueError(f"Unknown FPCore form {op}")


def loop_types(op, bindings, env, width):
    types = env.copy()
    for name, init, _ in bindings:
        types[name] = infer(init, types if op == "while*" else env, width)
    while True:
        candidate = types.copy()
        for name, _, update in bindings:
            candidate[name] = merge(types[name], infer(update, candidate if op == "while*" else types, width))
        if candidate == types:
            return types
        types = candidate


@dataclass
class Value:
    code: str
    ty: int | str | tuple


def literal(width, val):
    if width == BOOLEAN:
        return Value(str(val).lower(), width)
    if width == 0:
        return Value(f"{int(val)}i64", width)
    if width == 80:
        head = rounded(val, 64)
        with CONTEXTS[256]:
            tail = rounded(val - head if mp.is_finite(val) else 0, 64)
        return Value(f"Wide({literal(64, head).code}, {literal(64, tail).code})", 80)
    return Value(f"Float{width}.fromBits({word(val, width)}u{width})", width)


def convert(value, ty):
    if value.ty == ty:
        return value
    if ty == 80:
        return Value(f"Wide({convert(value, 64).code}, 0.0)", ty)
    if value.ty == 80:
        return convert(Value(f"{value.code}.head", 64), ty)
    if ty == 0:
        return Value(f"Int64({value.code})", ty)
    return Value(f"{typename(ty)}({value.code})", ty)


class Compiler:
    def __init__(self):
        self.lines = []
        self.serial = 0
        self.depth = 1

    @contextmanager
    def block(self, header):
        self.line(header + " {")
        self.depth += 1
        try:
            yield
        finally:
            self.depth -= 1
            self.line("}")

    def line(self, code):
        self.lines.append("    " * self.depth + code)

    def fresh(self):
        self.serial += 1
        return f"v{self.serial}"

    def bind(self, value, mutable=False):
        name = self.fresh()
        keyword = "var" if mutable else "let"
        self.line(f"{keyword} {name}: {typename(value.ty)} = {value.code}")
        return Value(name, value.ty)

    def lower(self, node, env, width):
        types = {name: val.ty for name, val in env.items()}
        if isinstance(node, str):
            if node in env:
                return env[node]
            if node in ("TRUE", "FALSE"):
                return literal(BOOLEAN, node == "TRUE")
            if node == "PI":
                with CONTEXTS[width]:
                    return literal(width, mp.const_pi())
            return literal(width, rounded(rational(node), width))
        op, *args = node
        if op in ("let", "let*"):
            local = env.copy()
            for name, init in args[0]:
                local[name] = self.bind(self.lower(init, local if op == "let*" else env, width))
            return self.lower(args[1], local, width)
        if op in ("while", "while*"):
            cond, bindings, result = args
            sequential = op == "while*"
            bound_types = loop_types(op, bindings, types, width)
            local = env.copy()
            for name, init, _ in bindings:
                local[name] = self.bind(convert(self.lower(init, local if sequential else env, width),
                                                bound_types[name]), mutable=True)
            counter = self.bind(Value("0i64", 0), mutable=True)
            allowance = f"minBudget(limit, {UNBOUNDED_LIMIT})" if cond == "TRUE" else "limit"
            with self.block("while (true)"):
                condition = self.lower(cond, local, width)
                self.line(f"if (!{condition.code}) {{ break }}")
                with self.block(f"if ({counter.code} == {allowance})"):
                    self.line("checkpoint.unbounded = true" if cond == "TRUE" else "checkpoint.capped = true")
                    self.line("break")
                updates = {}
                for name, _, update in bindings:
                    val = convert(self.lower(update, local, width), bound_types[name])
                    if sequential:
                        self.line(f"{local[name].code} = {val.code}")
                    else:
                        updates[name] = self.bind(val)
                for name, val in updates.items():
                    self.line(f"{local[name].code} = {val.code}")
                self.line(f"{counter.code} += 1")
            return self.lower(result, local, width)
        if op == "!":
            precision = PRECISIONS[dict(properties(args[:-1]))[":precision"]]
            return self.lower(args[-1], env, precision)
        if op == "cast":
            return self.bind(convert(self.lower(args[0], env, width), width))
        if op == "if":
            condition = self.lower(args[0], env, width)
            ret = Value(self.fresh(), infer(node, types, width))
            self.line(f"var {ret.code}: {typename(ret.ty)}")
            with self.block(f"if ({condition.code})"):
                self.line(f"{ret.code} = {convert(self.lower(args[1], env, width), ret.ty).code}")
            with self.block("else"):
                self.line(f"{ret.code} = {convert(self.lower(args[2], env, width), ret.ty).code}")
            return ret
        if op in ("and", "or"):
            val = self.bind(self.lower(args[0], env, width), mutable=True)
            for expr in args[1:]:
                test = val.code if op == "and" else "!" + val.code
                with self.block(f"if ({test})"):
                    self.line(f"{val.code} = {self.lower(expr, env, width).code}")
            return val
        operands = [self.lower(arg, env, width) for arg in args]
        if op == "array":
            return self.bind(Value("(" + ", ".join(v.code for v in operands) + ")",
                                   tuple(v.ty for v in operands)))
        if op in COMPARISONS:
            pairs = combinations(operands, 2) if op == "!=" else pairwise(operands)
            pieces = []
            for a, b in pairs:
                compare_width = 0 if width == 0 else merge(a.ty, b.ty)
                if compare_width == 80:
                    raise ValueError("Wide comparison is unsupported")
                pieces.append(f"({convert(a, compare_width).code} {op} {convert(b, compare_width).code})")
            return self.bind(Value(" && ".join(pieces), BOOLEAN))
        if op in ("+", "-", "*", "/"):
            if width == 80 and op == "+":
                return self.bind(Value("wideAdd(" + ", ".join(convert(x, 80).code for x in operands) + ")", 80))
            computation = max([width] + [x.ty for x in operands]) if width != 0 else 0
            if computation == 80:
                raise ValueError("Unexpected wide operand")
            converted = [convert(x, computation).code for x in operands]
            if len(converted) == 1:
                code = "-" + converted[0]
            elif width == 0 and op == "/":
                code = f"floorDiv({', '.join(converted)})"
            else:
                code = f"({converted[0]} {op} {converted[1]})"
            return self.bind(convert(Value(code, computation), width))
        if op in MATH and width in (32, 64):
            args = ", ".join(convert(x, 64).code for x in operands)
            call = f"unsafe {{ fpbench_{op}({width}i32, {args}) }}"
            return self.bind(convert(Value(call, 64), width))
        raise ValueError(f"Cannot lower {op} at precision {width}")

    def compile(self, name, body, args, width):
        env = {n: Value(f"a{i}", ty) for i, (n, ty) in enumerate(args)}
        params = [f"{a.code}: {typename(a.ty)}" for a in env.values()]
        params.extend(["limit: Int64", "checkpoint: Checkpoint"])
        result = self.lower(body, env, width)
        self.line(result.code)
        return (f"func {name}({', '.join(params)}): {typename(result.ty)} {{\n" +
                "\n".join(self.lines) + "\n}\n", result.ty)


SUPPORT = """
class Checkpoint {
    var capped = false
    var unbounded = false
    func status(): String {
        if (capped) { "capped" } else if (unbounded) { "unbounded" } else { "returned" }
    }
}

struct Wide {
    let head: Float64
    let tail: Float64
    init(head: Float64, tail: Float64) {
        this.head = head
        this.tail = tail
    }
}

foreign func fpbench_wide_add(ah: Float64, al: Float64, bh: Float64, bl: Float64,
                             tail: CPointer<Float64>): Float64

func wideAdd(a: Wide, b: Wide): Wide {
    var tail = 0.0
    let head = unsafe { fpbench_wide_add(a.head, a.tail, b.head, b.tail, inout tail) }
    Wide(head, tail)
}

func minBudget(a: Int64, b: Int64): Int64 {
    if (a <= b) { a } else { b }
}

func floorDiv(a: Int64, b: Int64): Int64 {
    let quotient = a / b
    if (a % b != 0 && (a < 0) != (b < 0)) { quotient - 1 } else { quotient }
}
"""


def program(cases):
    decls = []
    for op, nargs in sorted(MATH.items()):
        args = ", ".join(["width: Int32", *[f"a{i}: Float64" for i in range(nargs)]])
        decls.append(f"foreign func fpbench_{op}({args}): Float64")
    funcs = []
    calls = []
    for index, (case, variant, body, inputs) in enumerate(cases):
        name = f"kernel{index}"
        source, ty = Compiler().compile(name, body, case.args, case.precision)
        funcs.append(source)
        args = [literal(w, inputs[n]).code for n, w in case.args]
        label = json.dumps(f"{case.key},{variant}")
        for limit in (PROOF_LIMIT, NATIVE_LIMIT):
            status = f"checkpoint{index}_{limit}"
            ret = f"result{index}_{limit}"
            calls.append(f"let {status} = Checkpoint()")
            invocation = ", ".join([*args, str(limit), status])
            calls.append(f"let {ret} = {name}({invocation})")
            components = [Value(f"{ret}[{i}]", w) for i, w in enumerate(ty)] if isinstance(ty, tuple) else [Value(ret, ty)]
            for i, value in enumerate(components):
                if value.ty == 80:
                    width = 80
                    rendered = f'{value.code}.head.toBits().toString() + ":" + {value.code}.tail.toBits().toString()'
                else:
                    width = value.ty
                    rendered = f"{value.code}{'.toBits()' if width else ''}.toString()"
                calls.append(f'println({label} + ",{limit},{i},{width}," + {status}.status() + "," + {rendered})')
    return "\n".join(decls) + "\n" + SUPPORT + "\n".join(funcs) + "\nmain(): Unit {\n" + \
        "\n".join("    " + line for line in calls) + "\n}\n"
