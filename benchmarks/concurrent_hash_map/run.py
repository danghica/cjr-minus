#!/usr/bin/env python3
"""Compare Cangjie’s standard map, extracted Cjr−, and the ordinary and checked interpreters."""
import argparse
import csv
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import platform
import re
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
    if case == "baseline":
        return 0, 0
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
    lean_version = subprocess.check_output([lake, "--version"], cwd=ROOT, text=True).strip()
    print(lean_version, flush=True)
    # macOS can inject a new SDKROOT even when the shell leaves it unset.
    # Use the repository's temporary linker stubs for incompatible SDKs.
    if sys.platform == "darwin" and os.environ.get("SDKROOT"):
        stub = Path(os.environ["SDKROOT"]) / "usr/lib/libSystem.tbd"
        if stub.is_file() and "arm64e" in stub.read_text():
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
    metadata = {
        "platform": platform.platform(),
        "machine": platform.machine(),
        "logical_cpus": os.cpu_count(),
        "lake": lean_version,
        "compiler": str(compiler),
        "compiler_version": subprocess.check_output([str(compiler), "--version"], env=env, text=True).strip(),
        "compiler_flags": ["-O2", "-Woff", "unused"],
        "initial_capacity": 16,
        "concurrency_level": 16,
        "key_value_types": ["Int64", "Int64"],
        "compiled_hash": "K.hashCode()",
        "runtime_environment": {key: value for key, value in env.items()
                                if key in ("CANGJIE_HOME", "DYLD_LIBRARY_PATH", "CJ_SCHEDULER_PROCESSORS")},
    }
    return commands, metadata


def checked_times(stdout, argv, case, n, samples):
    lines = stdout.splitlines()
    if len(lines) != samples:
        raise ValueError(f"unexpected output from {argv}: {lines}")
    times = []
    for line in lines:
        elapsed, total, size = map(int, line.split(","))
        if (total, size) != expected(case, n) or elapsed < 0 or (elapsed == 0 and case != "baseline"):
            raise ValueError(f"invalid result from {argv} for {case}({n}): {line}")
        times.append(elapsed)
    return times


def measure(command, case, n, batch, samples):
    argv, env = command
    stdout = subprocess.check_output([*argv, case, str(n), str(batch), str(samples)],
                                     text=True, env=env, timeout=300)
    return checked_times(stdout, argv, case, n, samples)


def peak_rss(stderr, system):
    """Normalize the *individual child's* high-water mark to bytes."""
    if system == "Darwin":
        pattern, scale = r"^\s*(\d+)\s+maximum resident set size\s*$", 1
    elif system == "Linux":
        pattern, scale = r"^\s*Maximum resident set size \(kbytes\):\s*(\d+)\s*$", 1024
    else:
        raise RuntimeError("peak RSS measurement requires macOS or Linux /usr/bin/time")
    match = re.search(pattern, stderr, re.MULTILINE)
    if match is None or int(match[1]) <= 0:
        raise ValueError(f"missing peak RSS from /usr/bin/time: {stderr}")
    return int(match[1]) * scale


def measure_memory(command, case, n, batch):
    argv, env = command
    system = platform.system()
    if system not in ("Darwin", "Linux") or not Path("/usr/bin/time").is_file():
        raise RuntimeError("peak RSS measurement requires macOS or Linux /usr/bin/time")
    # Never use RUSAGE_CHILDREN: its cumulative maximum can belong to an earlier
    # compiler or benchmark. time waits for, and reports on, just this process.
    child = [*argv, case, str(n), str(batch), "1"]
    if system == "Darwin":
        # SIP strips DYLD_* when starting Apple's time/env. Restore the runtime
        # search path through env's arguments, immediately before exec of the
        # benchmark in the same PID (no shell/extra child in the RSS accounting).
        dyld = [f"{key}={value}" for key, value in (env or os.environ).items()
                if key.startswith("DYLD_")]
        if dyld:
            child = ["/usr/bin/env", *dyld, *child]
    result = subprocess.run(["/usr/bin/time", "-l" if system == "Darwin" else "-v", *child],
                            env=dict(env or os.environ, LC_ALL="C"), text=True,
                            capture_output=True, check=True, timeout=300)
    checked_times(result.stdout, argv, case, n, 1)
    return peak_rss(result.stderr, system)


def run(args, commands):
    print("Median microseconds per complete workload", flush=True)
    print("case        n       native    extracted   extracted/native     ordinary      checked")
    with args.output.open("w", newline="") as stream:
        out = csv.writer(stream)
        out.writerow(["case", "n", "mode", "sample", "batch", "batch_ns", "checksum", "size"])
        for n in args.sizes:
            for case in args.cases:
                times = {}
                order = list(commands.items())
                if (args.sizes.index(n) * len(args.cases) + args.cases.index(case)) % 2:
                    order.reverse()
                for mode, command in order:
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


def run_memory(args, commands):
    print("Peak process RSS, median MiB (fixed work, fresh process per sample)", flush=True)
    print("case             n       native    extracted   extracted/native")
    args.memory_output.parent.mkdir(parents=True, exist_ok=True)
    compiled = [(mode, command) for mode, command in commands.items()
                if mode in ("native", "extracted")]
    # Baseline loads each binary/runtime but constructs no map. Do not subtract
    # it: separate-process maxima are not additive allocation measurements.
    configurations = [("baseline", 1)] + [(case, n) for n in args.memory_sizes for case in args.cases]
    with args.memory_output.open("w", newline="") as stream:
        out = csv.writer(stream)
        out.writerow(["case", "n", "mode", "sample", "batch", "workloads", "peak_rss_bytes",
                      "checksum", "size"])
        for case, n in configurations:
            peaks = {mode: [] for mode, _ in compiled}
            for sample in range(1, args.memory_samples + 1):
                # Alternate launch order; both modes perform exactly 1 + 2*batch
                # workloads (reference, warmup, measured), independent of speed.
                for mode, command in compiled if sample % 2 else reversed(compiled):
                    rss = measure_memory(command, case, n, args.memory_batch)
                    peaks[mode].append(rss)
                    out.writerow([case, n, mode, sample, args.memory_batch,
                                  1 + 2 * args.memory_batch, rss, *expected(case, n)])
                stream.flush()
            native, extracted = (median(peaks[mode]) for mode in ("native", "extracted"))
            print(f"{case:8} {n:9} {native / 2**20:12.2f} {extracted / 2**20:12.2f}"
                  f" {extracted/native:17.2f}x", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiled-only", action="store_true",
                        help="time only the standard and extracted native Cangjie implementations")
    parser.add_argument("--sizes", nargs="+", type=int, default=[4, 16, 128])
    parser.add_argument("--samples", type=int, default=9)
    parser.add_argument("--cases", nargs="+", choices=CASES, default=list(CASES))
    parser.add_argument("--checked-workers-max", type=int, default=16,
                        help="additional limit on two-worker race checking")
    parser.add_argument("--checked-max", type=int, default=128,
                        help="largest n with race checking (0 disables it)")
    parser.add_argument("--output", type=Path, default=ROOT / ".lake/bench-map.csv")
    parser.add_argument("--memory", action="store_true", help="also measure compiled peak process RSS")
    parser.add_argument("--memory-only", action="store_true", help="skip timing; measure compiled RSS only")
    parser.add_argument("--memory-sizes", nargs="+", type=int, help="RSS sizes (defaults to --sizes)")
    parser.add_argument("--memory-samples", type=int, default=5, help="fresh processes per RSS configuration")
    parser.add_argument("--memory-batch", type=int, default=1, help="fixed warmup/measured batch size for RSS")
    parser.add_argument("--memory-output", type=Path, help="RSS CSV (defaults to OUTPUT-stem-memory.csv)")
    args = parser.parse_args()
    args.memory_sizes = args.memory_sizes or args.sizes
    args.memory_output = args.memory_output or args.output.with_name(args.output.stem + "-memory.csv")
    if min(args.samples, args.memory_samples, args.memory_batch, *args.sizes, *args.memory_sizes) < 1:
        parser.error("samples, batches and sizes must be positive")
    if args.memory_output.resolve() == args.output.resolve():
        parser.error("timing and memory output paths must differ")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="cjr-map-") as directory:
        commands, metadata = build(Path(directory), args.compiled_only or args.memory_only)
        metadata.update({"started_utc": datetime.now(timezone.utc).isoformat(),
                         "arguments": {key: str(value) if isinstance(value, Path) else value
                                       for key, value in vars(args).items()}})
        metadata_path = args.output.with_suffix(".json")
        metadata_path.write_text(json.dumps(metadata, indent=2) + "\n")
        print(f"Run metadata saved to {metadata_path}", flush=True)
        if not args.memory_only:
            run(args, commands)
            print(f"Timing samples saved to {args.output}", flush=True)
        if args.memory or args.memory_only:
            run_memory(args, commands)
            print(f"RSS samples saved to {args.memory_output}", flush=True)


if __name__ == "__main__":
    main()
