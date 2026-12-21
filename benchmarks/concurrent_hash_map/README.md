# ConcurrentHashMap benchmark

See the [generic-map measurements](results/generic.md) for the current compiled
comparison, including peak RSS. The [original results](results/README.md) retain
the historical monomorphic four-mode comparison.

Run from the repository root with Python 3, Lake for the pinned Lean toolchain,
and Cangjie 1.0.5. Set `LAKE` and `CJC` to the executable paths if they are
outside your `PATH`; `CANGJIE_HOME` must match `CJC` if it is set. The runner
uses temporary compatible linker stubs for newer macOS SDKs; it does not modify
the installed SDK. To compare the two compiled maps alone, run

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
An adjacent `.json` file records toolchain versions, flags, runtime paths and
run arguments.
The default sizes are 4, 16 and 128. Use `--checked-max 0` to skip the monitor.

To add peak resident set size (RSS), including larger maps, run:

```sh
python3 benchmarks/concurrent_hash_map/run.py --compiled-only --sizes 4 16 128 1024 8192 \
  --memory --memory-sizes 1024 16384 131072 --output output/generic-map.csv
```

Use `--memory-only` to skip timing, `--cases grow` to select a workload, and
`--memory-output PATH` to override the default `OUTPUT-stem-memory.csv`.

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
queries, updates, entry callbacks and iteration. It emits generic
`Table<K, V>`, `Node<K, V>`, `Bucket<K, V>` and `Cursor<K, V>` types.
`makeTable<K, V>()` uses `K.hashCode()` and `K`'s equality, with the same
`Hashable & Equatable<K>` constraint as the standard library.
`makeTableWithKeyOps<K, V>(hash, equal)` accepts custom pure key functions.
Values need no constraints or default constructor. The extractor represents
Cjr−'s optional-value structs using native `Option<V>`, and iterator results
using `Option<(K, V)>`; bucket readiness remains a separate Boolean.

The Cjr− terms were already key/value agnostic via `newWithKeyOps`. The
extractor supplies generic types for object layouts and local recursive
functions, translates the array fill loop into an array initializer, lowers
the tail-recursive migration traversal to a `while` loop (avoiding native stack
overflow on large tables), and emits `synchronized` for scoped locks.
The map operations themselves still come from
the Cjr− expressions; no map operation is implemented by a host collection.
Only the benchmark client instantiates the generic map with `Int64` keys and
values. Unlike the original benchmark, it no longer uses identity hashing.

Every run builds the extractor and compiles fresh output. The runner reports
any difference from the saved source. To refresh that file, run

```sh
lake exe extract-map generated/cangjie/concurrent_hash_map.cj
```

Before timing, the runner compiles the extraction with [additional checks](check.cj)
for collisions, growth, replacement, removal, callbacks, iterator order,
competing inserts and concurrent growth. Generic regressions additionally use
`String` keys, class values with no default constructor, custom non-Hashable
keys/equality, constant negative hashes, and optional values (distinguishing a
stored `None` from absence).
The [race-freedom theorems](../../Cjr/Concurrent/Examples/README.md#what-lean-proves-for-the-map)
apply to the Cjr− semantics. The translation to native code is unverified.

## Workloads

Each invocation creates an empty map with requested capacity 16 and concurrency
level 16. The standard library clamps concurrency levels below 16, so the old
2/2 configuration did not give the maps equal stripe counts. The Lean benchmark
uses 16/16 too, but retains its integer identity hash. All keys and values in
the timed workloads fit in signed 64-bit integers.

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

## Peak resident memory

RSS measurement requires `/usr/bin/time` on macOS or GNU `/usr/bin/time` on
Linux. It reports each child process's own high-water mark, in **bytes** in
the CSV (macOS reports bytes directly; Linux KiB are converted). It does not
use Python's cumulative `RUSAGE_CHILDREN` maximum. On macOS the runner restores
`DYLD_*` after SIP-protected `time` using `env`, which then execs the benchmark
in the same PID.

Memory runs are separate from timing calibration and cover only the compiled
maps. Each sample starts a fresh process, runs one reference workload, a
warmup batch and one measured batch: exactly `1 + 2 * memory_batch` workloads
for **both** maps. The default batch is 1 and there are five processes per
configuration, with alternating implementation order. The CSV retains every
process maximum; the console shows their median. A `baseline` run starts each
binary/runtime without constructing a map. Timing configurations also
alternate implementation order.

RSS includes the executable, runtime, thread stacks, map data, transient
allocations and GC policy, including startup and warmup. It is neither total
allocated bytes nor live-map size, and separate-process maxima should not be
subtracted as if they were additive. Larger `grow` workloads help expose
per-bucket overhead above runtime startup costs. A higher RSS is consistent
with additional locks but does not establish that locks caused it; immutable
chain copies, retained predecessor tables, and collection timing also differ.

Runner tests (no compiler required):

```sh
python3 -m unittest discover -s benchmarks/concurrent_hash_map -p 'test_*.py' -v
```
