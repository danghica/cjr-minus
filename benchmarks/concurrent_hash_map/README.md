# ConcurrentHashMap benchmark

See the [worker-scaling and same-machine original/generic comparison](results/worker-scaling.md)
for the latest timing and peak RSS results. The [generic-map measurements](results/generic.md)
and [original results](results/README.md) retain the earlier runs.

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

### Compare both CJR versions and scale worker counts

```sh
python3 benchmarks/concurrent_hash_map/run.py --compiled-only --with-original --scaling \
  --sizes 4 16 128 1024 8192 --scaling-sizes 8192 65536 \
  --workers 1 2 4 8 16 32 --samples 9 \
  --memory --memory-sizes 1024 16384 131072 --scaling-memory-sizes 131072 \
  --memory-samples 5 --output output/worker-scaling.csv
```

`--scaling` adds `serial-scale`, `split-scale` and `hot-scale`. These keep
**n total updates fixed** across worker counts (strong scaling); `--scaling-sizes`
sets that n independently of the legacy sizes. `--scaling-memory-sizes` sets
the corresponding RSS sizes and defaults to `--memory-sizes`. Use, for example,
`--cases split-scale hot-scale` without `--scaling` to run only the parallel cases.
The scaling cases run only in the compiled modes, not the Lean interpreters.
The CSV's `workers` and `updates` columns make the work distribution explicit.

`--with-original` loads the monomorphic extractor and integer API checks from
commit `0bf29828598592b0270106f90a0bd9067fdf8f6c`, without reverting files or
creating a second copy of the repository. [original.py](original.py) applies
explicit comparison controls: 16/16 construction, the standard integer hash
callback, and the same migration tail-loop lowering as the generic backend.
It retains Int64-only layouts, tuple options and the original map operations.
Thus **original** means the controlled monomorphic version, not a byte-for-byte
rerun of the historical 2/2 binary. The runner verifies that the Cjr− map terms
are unchanged from the pinned commit; unexpected archive shapes fail closed.
Metadata records the commit, transformations and source fingerprints. Git
history containing that commit is required; no new external library is needed.

## What runs

- **Native** uses [Cangjie's standard library](native.cj).
- **Extracted** uses [Cangjie generated from the Cjr− map](../../generated/cangjie/concurrent_hash_map.cj).
  Both compiled variants use the same [client](driver.cj), compiler flags
  (`cjc -O2 -Woff unused`) and native runtime scheduler. The executables are
  `.lake/build/bin/bench-map-native` and `.lake/build/bin/bench-map-extracted`.
- **Original** (optional) uses the pinned monomorphic extractor with the
  controls above, and the same current client. Its executable is
  `.lake/build/bin/bench-map-original`. Each CJR version runs its own API
  regressions before measurement. Thin aliases adapt the generic and
  monomorphic table type names; the timed client is otherwise identical.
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

### Worker-scaling workloads

For the new cases, worker `w` writes `w + 1, w + 1 + workers, ...` up to n.
Together they write every value 1 through n exactly once, including when n
does not divide evenly or some workers have no updates. The checksum is
`n(n + 1)/2`, including returned old values and final lookups.

| Case | Execution | Final size |
| --- | --- | --- |
| serial-scale | The worker partitions execute sequentially on the parent; a serial control with the same keys and total work | min(n, workers) |
| split-scale | One task per worker, each updating its own key | min(n, workers) |
| hot-scale | One task per worker, all updating key 0 | 1 |

Parallel scaling uses `std.sync.Barrier(workers + 1)` to release all spawned
tasks and the parent together. This is a blocking gate, not a spin loop, so it
works with more tasks than runtime scheduler processors. Each worker returns
its own checksum; only the parent accumulates results after joining.

**Do not confuse n with the legacy two-writer cases:** `split`/`hot` perform
2n total updates, whereas `split-scale`/`hot-scale` perform n. The latter's
throughput is `n / elapsed_seconds`, including construction, the barrier,
task startup/join and result checks, rather than steady-state map throughput.
`workers` for `serial-scale` is the number of partitions/keys, not simultaneous
tasks. All maps retain concurrency level 16; above 16 workers, distinct keys
can share writer stripes. Worker-count scaling does not scale the lock budget.

## Timing

All modes use monotonic clocks inside their processes. A separate probe
calibrates the batch size for approximately 25 ms, with at least one
invocation per batch. Probe invocation counts are bounded by workload size,
avoiding 100 repetitions of expensive scaling cases. Each timed process first runs a reference invocation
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
configuration, with rotating implementation order. The CSV retains every
process maximum; the console shows their median. A `baseline` run starts each
binary/runtime without constructing a map. Timing configurations also
rotate implementation order, including when all three compiled variants run.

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
