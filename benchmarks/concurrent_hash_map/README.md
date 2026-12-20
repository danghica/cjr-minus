# ConcurrentHashMap benchmark

See the [measured results and raw samples](results/README.md) for the
four-mode comparison and an independent run of the compiled variants.

Run from the repository root with Python 3, Lake for the pinned Lean toolchain,
and Cangjie 1.0.5. Set `LAKE` and `CJC` to the executable paths if they are
outside your `PATH`. To compare the two compiled maps alone, run

```sh
python3 benchmarks/concurrent_hash_map/run.py --compiled-only --sizes 4 16 128 1024
```

To include the ordinary and checked Cjr− interpreters and save the samples, run

```sh
python3 benchmarks/concurrent_hash_map/run.py --sizes 4 16 128 1024 --output output/concurrent-hash-map.csv
```

The command prints median microseconds per complete workload. An
`extracted/native` ratio below 1 means the extracted code took less time.
The CSV defaults to `.lake/bench-map.csv` and retains every measured batch.
Divide `batch_ns` by `batch` to get nanoseconds per workload for that sample.
The default sizes are 4, 16 and 128. Use `--checked-max 0` to skip the monitor.

## What runs

- **Native** uses [Cangjie's standard library](native.cj).
- **Extracted** uses [Cangjie generated from the Cjr− map](../../generated/cangjie/concurrent_hash_map.cj).
  Both compiled variants use the same [client](driver.cj), compiler flags
  (`cjc -O2 -Woff unused`) and native runtime scheduler. The executables are
  `.lake/build/bin/bench-map-native` and `.lake/build/bin/bench-map-extracted`.
- **Ordinary** runs the [Cjr− implementation](../../Cjr/Concurrent/Examples/ConcurrentHashMap.lean)
  through the [compiled Lean interpreter](BenchMap.lean). It uses the
  operational semantics' `enabled`, `roundRobin` and `step` functions.
- **Checked** runs the same term using `Cjr.Concurrent.run`, including
  event logging and happens-before checks. The monitor searches prior events
  for conflicts, which is especially expensive across threads. The defaults
  cap checked runs at 128 iterations for one thread and 16 per worker for two.
  Change these with `--checked-max` and `--checked-workers-max`.

The compiled comparison includes differences in data representation,
hashing, locking and allocation. The two Lean modes also include interpreter
costs and simulate interleaving on one host thread.

## Extraction

[ExtractMap.lean](ExtractMap.lean) reads the Cjr− expressions for construction,
queries, updates, entry callbacks and iteration. It specializes `newMap 2 2`
to `Int64` keys and values. The extractor supplies Cangjie types for the
object layouts and local recursive functions, translates the array fill
loop into an array initializer and emits `synchronized` for scoped locks.
The map operations themselves come from the Cjr− expressions.

Every run builds the extractor and compiles fresh output. The runner reports
any difference from the saved source. To refresh that file, run

```sh
lake exe extract-map generated/cangjie/concurrent_hash_map.cj
```

Before timing, the runner compiles the extraction with [additional checks](check.cj)
for collisions, growth, replacement, removal, callbacks, iterator order,
competing inserts and concurrent growth. These tests cover the integer
specialization. The [race-freedom theorems](../../Cjr/Concurrent/Examples/README.md#what-lean-proves-for-the-map)
apply to the Cjr− semantics. The translation to native code is unverified.

## Workloads

Each invocation creates an empty map with requested capacity 2 and concurrency
level 2. All keys and values in this benchmark fit in signed 64-bit integers.

| Case | Work per invocation | Expected checksum | Final size |
| --- | --- | --- | --- |
| lookup | Insert (0, 7), then perform n lookups alternating keys 0 and 1 | 7 × ceil(n / 2) | 1 |
| grow | Insert keys 0 through n − 1 with value key + 1, then look up all keys with weight key + 1 | Sum of squares from 1 to n | n |
| serial | Run two sequences of n updates, first on key 0, then on key 1 | n(2n + 1) | 2 |
| split | Run the same two sequences in separate workers, then join both | n(2n + 1) | 2 |
| hot | Run the two workers on key 0, then join both | n(2n + 1) | 1 |

One writer supplies odd values and the other supplies even values. Each
written value from 1 through 2n contributes exactly once, either as a value
returned by a later update or as a final lookup. Absence counts as zero.
This makes the check independent of which worker wins the last write.

## Timing

All modes use monotonic clocks inside their processes. A separate probe
calibrates the batch size for approximately 25 ms, with at least one
invocation per batch. Each timed process first runs a reference invocation
and a warmup batch. The default summary takes the median of nine batches.
Each invocation includes construction, all operations, any worker startup
and joins, final size and checksum checks. Compilation, process startup,
Cjr− expression construction and printing are outside the timers.

The driver verifies the checksum and final size against the formulas above.
An incomplete run, monitor diagnostic, inconsistent result or failed check
stops the benchmark.
