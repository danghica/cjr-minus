"""Translate FPCore programs and sample outcomes to CJR− Lean expressions."""
from dataclasses import dataclass
from itertools import combinations, pairwise
from functools import reduce
import json

import gmpy2 as mp

from cangjie import BOOLEAN, infer, loop_types, merge
from suite import (COMPARISONS, CONTEXTS, Evaluator, PRECISIONS, PROOF_LIMIT,
                   UNBOUNDED_LIMIT, outputs, properties, rational, rounded, word)

FORMATS = {16: ".binary16", 32: ".binary32", 64: ".binary64", 80: ".wide"}
BASE = {"+": ".plus", "-": ".minus", "*": ".mul", "/": ".div", "<=": ".le", "==": ".eq"}
EXTRA = {
    "<": ".lt", "!=": ".ne", ">=": ".ge", ">": ".gt",
    "sqrt": ".sqrt", "neg": ".neg", "fabs": ".abs", "exp": ".exp", "exp2": ".exp2",
    "expm1": ".expm1", "log": ".log", "log1p": ".log1p", "sin": ".sin",
    "cos": ".cos", "tan": ".tan", "atan": ".atan", "acos": ".acos", "tanh": ".tanh",
    "pow": ".pow", "fmin": ".min", "fmax": ".max", "copysign": ".copySign",
    "atan2": ".atan2", "hypot": ".hypot", "cast": ".cast",
    **BASE,
}


@dataclass
class Expr:
    code: str
    ty: int | str | tuple


def literal(width, val):
    if width == BOOLEAN:
        return Expr(f"(boolean {str(val).lower()})", width)
    if width in (0, 80):
        return Expr(f"(integer ({word(val, width)}))", width)
    return Expr(f"(ieee{width} {word(val, width)})", width)


def fp(op, left, right, width):
    work = max(width, left.ty, right.ty)
    out = work if op in COMPARISONS else width
    left_wide = str(left.ty == 80).lower()
    right_wide = str(right.ty == 80).lower()
    call = f".fp {EXTRA[op]} {FORMATS[work]} {FORMATS[out]} {left_wide} {right_wide}"
    return Expr(f"(.binOp ({call}) {left.code} {right.code})",
                BOOLEAN if op in COMPARISONS else width)


def convert(value, width):
    if value.ty == width:
        return value
    if width == 0:
        raise ValueError("Implicit float to integer conversion")
    return fp("cast", value, literal(0, 0), width)


def condition(left, right, op, width):
    if left.ty == right.ty and left.ty != 80 and op in BASE:
        return Expr(f"(.binOp {BASE[op]} {left.code} {right.code})", BOOLEAN)
    if width != 0:
        return fp(op, left, right, max(left.ty, right.ty))
    if left.ty != 0 or right.ty != 0:
        raise ValueError("Mixed integer comparison")
    if op == ">=":
        return condition(right, left, "<=", 0)
    if op == ">":
        return condition(right, left, "<", 0)
    equal = condition(left, right, "==", 0)
    other = condition(left, right, "<=", 0).code if op == "<" else "(boolean true)"
    return Expr(f"(.ifE {equal.code} (boolean false) {other})", BOOLEAN)


def form(head, tail, constructor):
    return reduce(lambda rest, data: constructor(*data, rest), reversed(head), tail)


class Lower:
    def __init__(self):
        self.serial = 0

    def fresh(self):
        self.serial += 1
        return f'"v{self.serial}"'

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
            binds = []
            for name, init in args[0]:
                val = self.lower(init, local if op == "let*" else env, width)
                fresh = self.fresh()
                binds.append((fresh, val.code))
                local[name] = Expr(f"(.var {fresh})", val.ty)
            result = self.lower(args[1], local, width)
            return Expr(form(binds, result.code, lambda n, a, b: f"(.letE (some {n}) {a}\n {b})"),
                        result.ty)
        if op in ("while", "while*"):
            cond, bindings, result = args
            sequential = op == "while*"
            bound_types = loop_types(op, bindings, types, width)
            local = env.copy()
            binds = []
            for name, init, _ in bindings:
                val = self.lower(init, local if sequential else env, width)
                fresh = self.fresh()
                binds.append((fresh, convert(val, bound_types[name]).code))
                local[name] = Expr(f"(.var {fresh})", bound_types[name])
            temp_binds = []
            assignments = []
            for (name, _, update), (fresh, _) in zip(bindings, binds):
                val = convert(self.lower(update, local, width), bound_types[name])
                if sequential:
                    assignments.append((fresh, val.code))
                else:
                    temp = self.fresh()
                    temp_binds.append((temp, val.code))
                    assignments.append((fresh, f"(.var {temp})"))
            body = form(assignments, "(.val (.lit .unit))",
                        lambda n, a, b: f"(.seq (.assign {n} {a})\n {b})")
            body = form(temp_binds, body, lambda n, a, b: f"(.letE (some {n}) {a}\n {b})")
            status = '"unbounded"' if cond == "TRUE" else '"capped"'
            limit = min(PROOF_LIMIT, UNBOUNDED_LIMIT) if cond == "TRUE" else PROOF_LIMIT
            test = self.lower(cond, local, width)
            result = self.lower(result, local, width)
            code = f"(loop {self.fresh()} {status} {limit} {test.code}\n {body}\n {result.code})"
            return Expr(form(binds, code, lambda n, a, b: f"(.varBind {n} {a}\n {b})"), result.ty)
        if op == "!":
            precision = PRECISIONS[dict(properties(args[:-1]))[":precision"]]
            return self.lower(args[-1], env, precision)
        if op == "cast":
            return convert(self.lower(args[0], env, width), width)
        if op == "if":
            cond, yes, no = [self.lower(x, env, width) for x in args]
            dest = merge(yes.ty, no.ty)
            return Expr(f"(.ifE {cond.code}\n {convert(yes, dest).code}\n {convert(no, dest).code})", dest)
        operands = [self.lower(arg, env, width) for arg in args]
        if op in ("and", "or"):
            fn, neutral = ("andThen", "true") if op == "and" else ("orElse", "false")
            code = form([(arg.code,) for arg in operands], f"(boolean {neutral})",
                        lambda a, b: f"({fn} {a} {b})")
            return Expr(code, BOOLEAN)
        if op == "array":
            return Expr(f"(.struct [] [{', '.join(arg.code for arg in operands)}])",
                        tuple(arg.ty for arg in operands))
        if op in COMPARISONS:
            # Evaluate each operand once, even for chained comparisons.
            binds = [(self.fresh(), expr.code) for expr in operands]
            vars = [Expr(f"(.var {name})", val.ty) for val, (name, _) in zip(operands, binds)]
            pairs = combinations(vars, 2) if op == "!=" else pairwise(vars)
            tests = [(condition(x, y, op, width).code,) for x, y in pairs]
            body = form(tests, "(boolean true)", lambda a, b: f"(andThen {a} {b})")
            return Expr(form(binds, body, lambda n, a, b: f"(.letE (some {n}) {a}\n {b})"), BOOLEAN)
        if op == "-" and len(operands) == 1:
            if width == 0:
                return Expr(f"(.binOp .minus (integer 0) {operands[0].code})", 0)
            op = "neg"
        if op in BASE and width != 80 and all(x.ty == width for x in operands):
            if op == "/" and width == 0:
                raise ValueError("Integer division differs from CJR− truncation")
            return Expr(f"(.binOp {BASE[op]} {operands[0].code} {operands[1].code})", width)
        if len(operands) == 1:
            operands.append(literal(0, 0))
        return fp(op, *operands, width)


def expected_value(width, val):
    if width in (80, 0):
        return f".lit (.int ({word(val, width)}))"
    return f".lit (.float{width} (BitVec.ofNat {width} {word(val, width)}))"


def definition(case, variant, body, inputs):
    key = label(case.key, variant)
    env = {name: literal(width, inputs[name]) for name, width in case.args}
    term = Lower().lower(body, env, case.precision)
    evaluator = Evaluator(PROOF_LIMIT)
    result = evaluator.evaluate(body, inputs, case.precision)
    values = outputs(result)
    widths = term.ty if isinstance(term.ty, tuple) else [term.ty]
    value = [expected_value(w, v) for w, v in zip(widths, values, strict=True)]
    result = f".struct [{', '.join(value)}]" if isinstance(term.ty, tuple) else value[0]
    checkpoints = ", ".join(f".lit (.bool {str(status in evaluator.checkpoints).lower()})"
                            for status in ("capped", "unbounded"))
    comment = json.dumps(case.name, ensure_ascii=False)
    return (f"-- {case.key} {variant} {comment}\n"
            f"def {key} : Expr :=\n  {term.code}\n"
            f"def {key}_expected : Val := .struct [{result}, {checkpoints}]\n")


def label(key, variant):
    return key.replace("-", "_").replace("/", "_") + ("_" + variant if variant != "original" else "")


def modules(cases, proofs=True):
    groups = {}
    for case, variant, body, inputs in cases:
        group = case.key.partition("/")[0].replace("-", "_")
        key = label(case.key, variant)
        groups.setdefault(group, []).append((key, definition(case, variant, body, inputs)))
    for group, cases in groups.items():
        source = ("import Cjr.Benchmarks.FPBenchExecution\n\n"
                  "/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/\n"
                  "namespace Cjr.Benchmarks.FPBench.Suite\n\n"
                  "set_option maxRecDepth 16384\nset_option maxHeartbeats 8000000\n\n")
        for key, definition_text in cases:
            source += definition_text
            if proofs:
                source += (f"theorem {key}_checked : checkSnapshot {key} {key}_expected = true := by\n"
                           f"  decide +kernel\n"
                           f"theorem {key}_evaluates : ∃ actual final,\n"
                           f"    Evaluates (snapshot {key}) stateInit actual final ∧\n"
                           f"      sameObservation actual {key}_expected = true :=\n"
                           f"  evaluates_of_check {key}_checked\n")
            source += "\n"
        if not proofs:
            for key, _ in cases:
                source += f'#eval ("{key}", checkSnapshot {key} {key}_expected)\n'
        yield group, source + "end Cjr.Benchmarks.FPBench.Suite\n"
