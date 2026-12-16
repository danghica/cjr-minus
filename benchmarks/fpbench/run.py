#!/usr/bin/env python3
"""Generate, compile, and check the Cangjie and Lean FPBench corpus."""
import argparse
from collections import Counter
import csv
from fractions import Fraction
import io
import os
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile

import gmpy2 as mp

from cangjie import program
from lean import modules
from suite import (CONTEXTS, DIRECTORY, Evaluator, NATIVE_LIMIT, PROOF_LIMIT,
                   corpus, input_values, outputs, rounded, word)

ROOT = DIRECTORY.parents[1]
GENERATED = ROOT / "generated/cangjie/fpbench_suite.cj"
LEAN_GROUPS = ROOT / "Cjr/Benchmarks/FPBenchCases"
LEAN_SUITE = LEAN_GROUPS.with_name("FPBenchSuite.lean")
EXPONENT = {16: (5, 10), 32: (8, 23), 64: (11, 52), 80: (15, 63)}


def cases():
    upstream = list(corpus())
    entries = []
    for case in upstream:
        inputs, selection = input_values(case)
        entries.extend((case, variant, body, inputs, selection) for variant, body in case.variants())
    if len(upstream) != 153 or len(entries) != 174:
        raise ValueError("FPBench corpus differs from the pinned release")
    return entries


def sources(entries):
    rows = [(case, variant, body, inputs) for case, variant, body, inputs, _ in entries]
    yield GENERATED, program(rows)
    groups = list(modules(rows))
    for group, text in groups:
        yield LEAN_GROUPS / (group + ".lean"), text
    yield LEAN_SUITE, "".join(f"import Cjr.Benchmarks.FPBenchCases.{group}\n" for group, _ in groups)


def check_sources(entries, write):
    for path, contents in sources(entries):
        if write:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(contents)
        elif not path.exists() or path.read_text() != contents:
            raise ValueError(f"Regenerate {path.relative_to(ROOT)} with run.py generate")


def build_native(work):
    sys.path.insert(0, str(ROOT / "tests"))
    from native_printer import toolchain

    cjc, env = toolchain(work)
    # CJC 1.0.5 rejects some newer SDK linker stub spellings. toolchain()
    # picks compatible stubs. An explicitly selected SDK works here too.
    flags = shlex.split(subprocess.check_output(["pkg-config", "--cflags", "mpfr", "gmp"], text=True))
    libs = shlex.split(subprocess.check_output(["pkg-config", "--libs", "mpfr", "gmp"], text=True))
    obj = work / "primitives.o"
    archive = work / "libcjr_fpbench.a"
    exe = work / "fpbench"
    subprocess.run([os.environ.get("CC", "cc"), "-O2", "-Wall", "-Wextra", "-Werror", *flags, "-c",
                    str(DIRECTORY / "native.c"), "-o", str(obj)], check=True, cwd=work)
    subprocess.run(["ar", "rcs", str(archive), str(obj)], check=True, cwd=work)
    subprocess.run([str(cjc), "-O2", "-Woff", "unused", str(GENERATED),
                    f"-L{work}", "-lcjr_fpbench", *libs, "-o", str(exe)],
                   check=True, cwd=work, env=env, timeout=180)
    return exe, env


def cached_reference(cache, case, inputs, limit, precision):
    key = case.key, limit, precision
    if key not in cache:
        eval_ref = Evaluator(limit, precision)
        value = eval_ref.evaluate(case.metadata.get(":spec", case.body), inputs, case.precision)
        cache[key] = outputs(value), eval_ref.checkpoints
    return cache[key]


def exact_reference(case, inputs, limit, component):
    env = {name: value if isinstance(value, int) else Fraction(*value.as_integer_ratio())
           for name, value in inputs.items()}
    evaluator = Evaluator(limit, exact=True)
    try:
        value = evaluator.evaluate(case.metadata.get(":spec", case.body), env, case.precision)
    except (ValueError, ZeroDivisionError, KeyError):
        return None
    return outputs(value)[component], evaluator.checkpoints


def decode(bits, width):
    if width == 0:
        return bits
    exp_bits, fraction_bits = EXPONENT[width]
    scale = 1 << fraction_bits
    sign = -1 if bits & (1 << (exp_bits + fraction_bits)) else 1
    exponent = (bits // scale) % (1 << exp_bits)
    fraction = bits % scale
    bias = (1 << (exp_bits - 1)) - 1

    def scale_by_power_of_two(mantissa, exponent):
        value = mp.mpfr(mantissa)
        return mp.mul_2exp(value, exponent) if exponent >= 0 else mp.div_2exp(value, -exponent)

    with CONTEXTS[512]:
        if exponent == 0:
            value = scale_by_power_of_two(fraction, 1 - bias - fraction_bits)
        elif exponent == (1 << exp_bits) - 1:
            value = mp.mpfr("nan" if fraction else "inf")
        else:
            value = scale_by_power_of_two(scale + fraction, exponent - bias - fraction_bits)
        return value if sign > 0 else -value


def native_value(raw, width):
    if width != 80:
        return decode(int(raw), width)
    hi, lo = map(int, raw.split(":"))
    head, tail = decode(hi, 64), decode(lo, 64)
    with CONTEXTS[512]:
        return head + tail


def ulp_distance(left, right, width):
    if width == 0:
        return abs(left - right)
    exp, frac = EXPONENT[width]
    sign = 1 << (exp + frac)

    def rank(bits):
        return -(bits ^ sign) if bits & sign else bits

    return abs(rank(left) - rank(right))


def same_word(a, b, width):
    return word(a, width) == word(b, width) or (mp.is_nan(a) and mp.is_nan(b))


def run_native(entries, destination, quick_reference):
    with tempfile.TemporaryDirectory(prefix="cjr-fpbench-suite-") as tmp:
        work = Path(tmp)
        exe, env = build_native(work)
        result = subprocess.run([str(exe)], check=True, capture_output=True, text=True,
                                cwd=work, env=env, timeout=180)
    rows = {}
    for case, variant, limit, index, width, status, raw in csv.reader(io.StringIO(result.stdout)):
        key = (case, variant, int(limit), int(index))
        if key in rows:
            raise ValueError(f"Duplicate native result in {key}")
        rows[key] = (int(width), status, raw)

    counts = Counter()
    reference_cache = {}
    fields = ["case", "name", "variant", "input_selection", "loop_limit", "component",
              "precision", "status", "native_word", "reference_word", "ulp_distance",
              "absolute_error", "reference_status"]
    with destination.open("w", newline="") as report:
        writer = csv.writer(report)
        writer.writerow(fields)
        for case, variant, body, inputs, selection in entries:
            print(f"Checking {case.key} {variant}", file=sys.stderr, flush=True)
            for limit in (PROOF_LIMIT, NATIVE_LIMIT):
                quick = quick_reference and limit == NATIVE_LIMIT and case.key == "salsa/6"
                eval_float = Evaluator(limit) if not quick else None
                expected = outputs(eval_float.evaluate(body, inputs, case.precision)) if eval_float else [None]
                checkpoints = eval_float.checkpoints if eval_float else []
                expected_status = "capped" if "capped" in checkpoints else (
                    "unbounded" if "unbounded" in checkpoints else "returned")
                for component, low in enumerate(expected):
                    key = (case.key, variant, limit, component)
                    width, status, raw = rows.pop(key)
                    actual = native_value(raw, width)
                    actual_word = word(actual, width)
                    if eval_float and (status != expected_status or not same_word(actual, low, width)):
                        raise ValueError(f"{key}: native {status} {actual_word}, "
                                         f"emulator {expected_status} {word(low, width)}")
                    ref_word = ulp = error = ""
                    ref_status = "skipped"
                    if not quick:
                        lo, _ = cached_reference(reference_cache, case, inputs, limit, 256)
                        hi, ref_checkpoints = cached_reference(reference_cache, case, inputs, limit, 512)
                        ref_status = "capped" if "capped" in ref_checkpoints else (
                            "unbounded" if "unbounded" in ref_checkpoints else "returned")
                        reference = hi[component]
                        coarse_bits = word(rounded(lo[component], width), width)
                        ref_word = word(rounded(reference, width), width)
                        if coarse_bits != ref_word:
                            exact = exact_reference(case, inputs, limit, component)
                            if exact is None:
                                ref_status = "unsettled"
                                ref_word = ""
                            else:
                                reference, exact_checkpoints = exact
                                ref_word = word(rounded(reference, width), width)
                                ref_status = "exact-capped" if exact_checkpoints else "exact"
                                reference = rounded(reference, 512)
                        if ref_word != "" and not (mp.is_nan(actual) or mp.is_nan(reference)):
                            ulp = ulp_distance(actual_word, ref_word, width)
                        if ref_status != "unsettled" and mp.is_finite(actual) and mp.is_finite(reference):
                            with CONTEXTS[512]:
                                error = format(abs(actual - reference), ".17g")
                    writer.writerow([case.key, case.name, variant, selection, limit, component,
                                     width, status, actual_word, ref_word, ulp, error, ref_status])
                    counts[limit, status] += 1
    if rows:
        raise ValueError(f"Unexpected native results: {rows.keys()}")
    for (limit, status), n in sorted(counts.items()):
        print(f"{limit} iterations per loop, {status}: {n} result components")
    print(f"Wrote {sum(counts.values())} rows to {destination}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("generate")
    native = commands.add_parser("native")
    native.add_argument("--output", type=Path, required=True)
    native.add_argument("--quick-reference", action="store_true",
                        help="skip the two-million-iteration Rocket Trajectory emulation and reference")
    options = parser.parse_args()
    entries = cases()
    check_sources(entries, write=options.command == "generate")
    if options.command == "native":
        run_native(entries, options.output, options.quick_reference)


if __name__ == "__main__":
    main()
