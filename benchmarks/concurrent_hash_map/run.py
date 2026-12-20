#!/usr/bin/env python3
"""Compare Cangjie’s standard map, extracted Cjr−, and the ordinary and checked interpreters."""
import argparse
import csv
import os
from pathlib import Path
import platform
from statistics import median
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "tests"))
from native_printer import toolchain

CASES = ("lookup", "grow", "serial", "split", "hot")


def expected(case, n):
    """Independent oracle for the checksum and final size of a fresh map."""
    if case == "lookup":
        return 7 * ((n + 1) // 2), 1
    if case == "grow":
        return n * (n + 1) * (2 * n + 1) // 6, n
    # Every written value occurs once as an old value or in the final map.
    return n * (2 * n + 1), 1 if case == "hot" else 2


def build(work, compiled_only):
    lake = os.environ.get("LAKE", "lake")
    targets = ["extract-map"] if compiled_only else ["extract-map", "bench-map"]
    subprocess.run([lake, "build", *targets], cwd=ROOT, check=True)
    print(platform.platform(), flush=True)
    subprocess.run([lake, "--version"], cwd=ROOT, check=True)
    # macOS can inject a new SDKROOT even when the shell leaves it unset.
    # Use the repository's temporary linker stubs for incompatible SDKs.
    if sys.platform == "darwin" and os.environ.get("SDKROOT"):
        stub = Path(os.environ["SDKROOT"]) / "usr/lib/libSystem.tbd"
        if stub.is_file() and "arm64e.x1" in stub.read_text():
            os.environ.pop("SDKROOT")
    compiler, env = toolchain(work)
    binary_dir = ROOT / ".lake/build/bin"
    generated = work / "map.cj"
    subprocess.run([str(binary_dir / "extract-map"), str(generated)], check=True)
    extracted = generated.read_text()
    snapshot = ROOT / "generated/cangjie/concurrent_hash_map.cj"
    if not snapshot.exists() or snapshot.read_text() != extracted:
        print("Generated code differs from the snapshot. Using the fresh extraction.", flush=True)

    def compile_cj(name, source):
        path = work / f"{name}.cj"
        path.write_text(source)
        exe = work / name if name == "check" else binary_dir / f"bench-map-{name}"
        subprocess.run([str(compiler), "-O2", "-Woff", "unused", str(path), "-o", str(exe)],
                       cwd=work, env=env, check=True)
        return str(exe)

    # Check more of the API than the timed workloads, in a separate process.
    check = compile_cj("check", extracted + (HERE / "check.cj").read_text())
    result = subprocess.check_output([check], cwd=work, env=env, text=True, timeout=30)
    if result.strip() != "ok":
        raise ValueError(f"extracted map check failed: {result}")
    print("Extracted map checks passed.", flush=True)

    driver = (HERE / "driver.cj").read_text()
    commands = {}
    for name, implementation in [("native", (HERE / "native.cj").read_text()),
                                 ("extracted", extracted)]:
        exe = compile_cj(name, driver.replace("// MAP_IMPLEMENTATION", implementation))
        commands[name] = ([exe], env)
    if not compiled_only:
        for mode in ("ordinary", "checked"):
            commands[mode] = ([str(binary_dir / "bench-map"), mode], None)
    return commands


def measure(command, case, n, batch, samples):
    argv, env = command
    lines = subprocess.check_output([*argv, case, str(n), str(batch), str(samples)],
                                    text=True, env=env, timeout=300).splitlines()
    if len(lines) != samples:
        raise ValueError(f"unexpected output from {argv}: {lines}")
    times = []
    for line in lines:
        elapsed, total, size = map(int, line.split(","))
        if (total, size) != expected(case, n) or elapsed <= 0:
            raise ValueError(f"invalid result from {argv} for {case}({n}): {line}")
        times.append(elapsed)
    return times


def run(args, commands):
    print("Median microseconds per complete workload", flush=True)
    print("case        n       native    extracted   extracted/native     ordinary      checked")
    with args.output.open("w", newline="") as stream:
        out = csv.writer(stream)
        out.writerow(["case", "n", "mode", "sample", "batch", "batch_ns", "checksum", "size"])
        for n in args.sizes:
            for case in CASES:
                times = {}
                for mode, command in commands.items():
                    if mode == "checked" and (n > args.checked_max or
                                              (case in ("split", "hot") and n > args.checked_workers_max)):
                        continue
                    # Calibrate on a separate process. Each binary runs a fresh
                    # warmup batch before starting its measurement series.
                    trials = 100 if mode in ("native", "extracted") else 1
                    probe, = measure(command, case, n, trials, 1)
                    batch = max(1, round(25_000_000 * trials / probe))
                    raw = measure(command, case, n, batch, args.samples)
                    for sample, elapsed in enumerate(raw, 1):
                        out.writerow([case, n, mode, sample, batch, elapsed, *expected(case, n)])
                    times[mode] = median(raw) / (batch * 1000)
                stream.flush()
                interpreted = [f"{times[m]:.2f}" if m in times else "-" for m in ("ordinary", "checked")]
                print(f"{case:8} {n:4} {times['native']:12.2f} {times['extracted']:12.2f}"
                      f" {times['extracted']/times['native']:17.2f}x"
                      f" {interpreted[0]:>12} {interpreted[1]:>12}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiled-only", action="store_true",
                        help="time only the standard and extracted native Cangjie implementations")
    parser.add_argument("--sizes", nargs="+", type=int, default=[4, 16, 128])
    parser.add_argument("--samples", type=int, default=9)
    parser.add_argument("--checked-workers-max", type=int, default=16,
                        help="additional limit on two-worker race checking")
    parser.add_argument("--checked-max", type=int, default=128,
                        help="largest n with race checking (0 disables it)")
    parser.add_argument("--output", type=Path, default=ROOT / ".lake/bench-map.csv")
    args = parser.parse_args()
    if args.samples < 1 or min(args.sizes) < 1:
        parser.error("samples and sizes must be positive")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="cjr-map-") as directory:
        run(args, build(Path(directory), args.compiled_only))
    print(f"Samples saved to {args.output}")


if __name__ == "__main__":
    main()
