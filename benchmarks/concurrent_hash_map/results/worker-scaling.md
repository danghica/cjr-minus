# Worker scaling: generic and original CJR maps

**Both CJR versions remain faster than the standard library for these update
workloads, but neither benefits consistently from more than 1–2 writers.**
The standard library's distinct-key workload improves up to four workers,
then slows down too. The generic backend generally costs more time and RSS
than the controlled original, with some contention-heavy timings overlapping.

Two complete runs were collected on December 21, 2026, on the same Apple M4
(10 logical CPUs, 16 GiB), macOS 26.6.2, using Cangjie 1.0.5 and
`cjc -O2 -Woff unused`. No other assistant checks or builds ran alongside the
measurement processes. All **3,294 timed batches and 1,020 dedicated RSS
process samples** passed checksum and final-size checks.

## What is compared

- **Standard:** `std.collection.concurrent.ConcurrentHashMap<Int64, Int64>`.
- **Generic:** the current generated `Table<Int64, Int64>`.
- **Original:** the monomorphic extractor recovered from commit
  `0bf29828598592b0270106f90a0bd9067fdf8f6c`, preserving its Int64-only layouts,
  tuple-based options, copy-on-write chains and map operations.

For a controlled comparison, all three request initial capacity 16 and
concurrency level 16, and use `Int64.hashCode()` and equality. The original
receives the same migration tail-recursion-to-`while` lowering as the generic
backend, avoiding the large-table native stack overflow without enlarging
runtime stacks. Its iterator regression expectation is adjusted for capacity
16. These controls are explicit in [original.py](../original.py); this is
**not a byte-for-byte rerun of the historical 2/2 binary**. The runner verifies
that the Cjr− map terms match the original commit, rather than silently using
a changed map algorithm. Metadata records the archived and comparison source
fingerprints.

Both versions run exactly the same current client, apart from thin aliases for
their type/factory names. Their API regressions run before measurement. This
comparison removes the earlier cross-machine/run confounders, but it compares
the two complete backend representations: native options versus tuple options
are still different. It does not isolate an abstract cost of generics alone.

## New workloads: fixed total work

Worker counts are **1, 2, 4, 8, 16 and 32**. For each scaling workload, **n is
the total number of updates**, held fixed as the worker count changes:

- `split-scale`: each worker updates its own key.
- `hot-scale`: all workers update key 0.
- `serial-scale`: the same distinct-key partitions execute sequentially on
  the parent, as a serial control. Its worker column denotes partitions, not
  simultaneous execution.

The parallel cases use a blocking `Barrier(workers + 1)` so all tasks are
created before the start gate opens. Work is distributed by residue modulo
the worker count, covering values 1 through n exactly once. The independent
checksum is `n(n + 1)/2`, counting old values and final lookups. Distinct-key
final size is `min(n, workers)`; same-key final size is one. Smoke tests also
cover uneven division and more workers than updates.

**The legacy `serial`, `split` and `hot` cases still do 2n updates.** Do not
compare them with a scaling case at the same numeric n as if the work were
equal. The new CSV `updates` column records this distinction. All variants
keep 16 writer stripes: 32 distinct-key writers can share stripes. These are
Cangjie runtime tasks, not a promise of one OS thread or CPU per worker.

## Parallel timing: 65,536 total updates

Median milliseconds per complete workload; **parenthesized values are the
independent repeat's medians**. Each median uses nine warmed, calibrated
batches. Construction, task creation, start barrier, joins and result checking
are included, not just steady-state map operations. Compilation and process
startup are outside the internal timers.

### Distinct keys (`split-scale`)

| Workers | Standard ms (repeat) | Generic ms (repeat) | Original ms (repeat) |
| ---: | ---: | ---: | ---: |
| 1 | 20.927 (20.231) | 4.271 (4.216) | 4.223 (3.568) |
| 2 | 14.973 (14.623) | 3.979 (4.573) | 3.763 (3.705) |
| 4 | 11.332 (12.158) | 6.425 (6.279) | 5.350 (5.389) |
| 8 | 28.630 (29.353) | 7.774 (8.454) | 7.302 (8.089) |
| 16 | 34.929 (35.299) | 8.348 (8.281) | 8.997 (8.875) |
| 32 | 36.057 (34.359) | 9.050 (9.019) | 7.375 (7.498) |

The standard library's four-worker speedup over its one-worker baseline is
1.85× in the first run and 1.66× in the repeat. Neither CJR version shows
reliable improvement beyond one or two workers. At 32 workers, first-run
throughputs are **1.82 million updates/s standard, 7.24 million generic and
8.89 million original**. Throughput divides the fixed total by the complete
workload time, including the overheads above.

### One shared key (`hot-scale`)

| Workers | Standard ms (repeat) | Generic ms (repeat) | Original ms (repeat) |
| ---: | ---: | ---: | ---: |
| 1 | 20.199 (21.138) | 4.272 (4.243) | 3.461 (3.547) |
| 2 | 20.203 (20.170) | 4.446 (4.544) | 4.185 (4.051) |
| 4 | 20.960 (20.321) | 5.493 (5.497) | 4.794 (5.769) |
| 8 | 20.197 (20.330) | 8.380 (8.452) | 7.318 (7.023) |
| 16 | 20.397 (20.458) | 11.712 (12.966) | 11.471 (11.580) |
| 32 | 21.157 (21.064) | 14.557 (14.845) | 13.922 (13.246) |

More shared-key writers do not create parallel map work. At 32 workers the
generic map takes about 3.4–3.5× its one-worker time; the original takes
3.7–4.0×. The standard library is approximately flat, although its absolute
time remains higher. First-run 32-worker throughputs are **3.10 million
updates/s standard, 4.50 million generic and 4.71 million original**.

### Serial control: 65,536 total updates

| Partitions (one executing task) | Standard ms (repeat) | Generic ms (repeat) | Original ms (repeat) |
| ---: | ---: | ---: | ---: |
| 1 | 20.227 (20.387) | 4.247 (4.251) | 3.471 (3.466) |
| 2 | 20.916 (20.832) | 4.196 (4.274) | 3.500 (4.376) |
| 4 | 20.997 (20.480) | 4.173 (4.204) | 3.516 (3.514) |
| 8 | 20.279 (20.498) | 4.234 (4.189) | 3.463 (3.533) |
| 16 | 20.470 (20.601) | 4.202 (4.275) | 3.454 (3.478) |
| 32 | 20.242 (20.117) | 4.282 (4.261) | 3.598 (4.315) |

The serial control has no comparable rising cost with partition count. The
CJR algorithms share a metadata mutex even when writers use distinct stripes;
this is a plausible scalability bottleneck. The measurements do not isolate
it from bucket locks, cache effects, runtime scheduling or GC. CJR timing
samples can vary appreciably: for example, first-run generic
four-worker `split-scale` has a 25th–75th percentile range of 5.08–6.62 ms.
Individual ratios and small apparent wins should not be treated as exact
generic overheads.

## Smaller scaling workload: 8,192 total updates

| Case | Workers | Standard ms (repeat) | Generic ms (repeat) | Original ms (repeat) |
| --- | ---: | ---: | ---: | ---: |
| split-scale | 1 | 2.535 (2.574) | 0.661 (0.532) | 0.434 (0.437) |
| split-scale | 2 | 1.891 (1.891) | 0.624 (0.604) | 0.478 (0.494) |
| split-scale | 4 | 1.442 (1.533) | 0.698 (0.678) | 0.661 (0.649) |
| split-scale | 8 | 3.564 (3.592) | 0.968 (0.987) | 0.931 (0.931) |
| split-scale | 16 | 4.580 (4.579) | 1.138 (1.157) | 1.078 (1.052) |
| split-scale | 32 | 4.401 (4.414) | 1.174 (1.226) | 1.111 (1.169) |
| hot-scale | 1 | 2.536 (2.538) | 0.529 (0.533) | 0.442 (0.445) |
| hot-scale | 2 | 2.489 (2.555) | 0.775 (0.790) | 0.785 (0.800) |
| hot-scale | 4 | 2.530 (2.547) | 1.333 (1.279) | 1.213 (1.213) |
| hot-scale | 8 | 2.720 (2.766) | 1.588 (1.573) | 1.458 (1.439) |
| hot-scale | 16 | 3.123 (3.140) | 1.815 (1.857) | 1.695 (1.684) |
| hot-scale | 32 | 3.660 (3.701) | 1.980 (1.880) | 1.849 (1.844) |

The same qualitative scaling pattern appears at the smaller size. The raw
files also retain every smaller serial-control configuration.

## Existing workloads rerun side by side

All five existing cases were rerun at n = 4, 16, 128, 1,024 and 8,192 for all
three implementations. Here are the largest medians in **microseconds**;
the raw files contain all sizes. Generic/original ratios above one mean the
generic backend took longer.

| Legacy case, n=8,192 | Standard µs | Generic µs | Original µs | Generic/original | Repeat ratio |
| --- | ---: | ---: | ---: | ---: | ---: |
| lookup | 57.04 | 232.93 | 191.82 | 1.21× | 1.20× |
| grow | 3617.86 | 1825.60 | 1682.31 | 1.09× | 1.07× |
| serial | 5041.20 | 1043.48 | 867.03 | 1.20× | 1.22× |
| split | 3934.00 | 979.00 | 954.89 | 1.03× | 1.04× |
| hot | 4893.00 | 1406.22 | 1338.52 | 1.05× | 0.97× |

Thus the controlled generic version is about 20–22% slower on repeated lookup
and serial updates at this size, 7–9% slower on growth, and close on the
two-writer cases. Shared-key ordering/GC variability can reverse a small
difference. Both versions still beat the standard library on growth and
updates while taking longer on repeated lookup.

## Peak process RSS

RSS is measured in **five fresh processes per configuration and implementation**,
independently from timing calibration. Every process runs exactly three
complete workloads: reference, warmup, measured. Tables show the median of
the individual process high-water marks, in MiB. Parenthesized values are the
independent repeat. These are not live-map or total-allocation measurements.

### Scaling cases: 131,072 total updates

| Case | Workers/partitions | Standard MiB (repeat) | Generic MiB (repeat) | Original MiB (repeat) |
| --- | ---: | ---: | ---: | ---: |
| serial-scale | 1 | 120.70 (120.66) | 105.39 (105.36) | 72.38 (72.41) |
| serial-scale | 2 | 120.67 (120.69) | 105.39 (105.33) | 72.41 (72.38) |
| serial-scale | 4 | 120.73 (120.73) | 105.55 (105.45) | 72.52 (72.50) |
| serial-scale | 8 | 120.80 (120.81) | 105.48 (105.45) | 72.53 (72.50) |
| serial-scale | 16 | 120.86 (120.84) | 105.56 (105.53) | 72.52 (72.48) |
| serial-scale | 32 | 120.88 (120.81) | 105.53 (105.50) | 72.59 (72.52) |
| split-scale | 1 | 121.05 (121.00) | 105.72 (105.72) | 72.72 (72.70) |
| split-scale | 2 | 121.39 (121.52) | 106.02 (105.97) | 72.97 (72.98) |
| split-scale | 4 | 122.03 (121.98) | 106.61 (106.56) | 73.67 (73.59) |
| split-scale | 8 | 123.67 (123.80) | 108.00 (107.75) | 74.66 (75.03) |
| split-scale | 16 | 135.12 (133.19) | 108.72 (108.73) | 75.91 (75.89) |
| split-scale | 32 | 124.59 (134.83) | 109.03 (109.09) | 75.94 (76.02) |
| hot-scale | 1 | 121.06 (121.06) | 105.69 (105.69) | 72.73 (72.70) |
| hot-scale | 2 | 121.28 (121.28) | 106.05 (106.05) | 72.92 (72.84) |
| hot-scale | 4 | 121.48 (121.48) | 106.47 (106.53) | 73.56 (73.53) |
| hot-scale | 8 | 121.97 (121.89) | 107.53 (107.44) | 74.61 (74.47) |
| hot-scale | 16 | 122.61 (122.69) | 108.12 (107.95) | 75.16 (75.16) |
| hot-scale | 32 | 123.44 (123.52) | 109.09 (108.98) | 76.03 (75.97) |

At 32 writers the generic backend uses about **43–44% more RSS than the
original**, but both remain below the standard library for these fixed-total
update workloads. Increasing workers from 1 to 32 adds only a few MiB to the
CJR process maxima; total work is not increasing with worker count here.

### Legacy cases: n=131,072

| Legacy case | Standard MiB | Generic MiB | Original MiB | Generic/original |
| --- | ---: | ---: | ---: | ---: |
| lookup | 12.14 | 42.61 | 22.86 | 1.86× |
| grow | 219.77 | 279.03 | 279.58 | 1.00× |
| serial | 190.31 | 226.06 | 159.98 | 1.41× |
| split | 246.34 | 226.52 | 160.41 | 1.41× |
| hot | 187.14 | 226.53 | 160.38 | 1.41× |

The two CJR variants have essentially the same growth RSS but substantially
different update and lookup RSS, despite sharing the same lock topology.
Both growth variants use about 27% more RSS than the standard library. This
does **not** establish how much memory locks allocate: generic value/option
representation, temporaries, chain allocation and GC policy are not separated.
Baseline process RSS was about 4.5 MiB for each binary; it is not subtracted
from other process maxima. All lower-size RSS measurements remain in the CSVs.

## Reproduction, raw data and validation

Put Lean/Lake 4.36.0 on PATH or set `LAKE`, then run:

```sh
export CJC="$HOME/Developer/cangjie-1.0.5/bin/cjc"
export CANGJIE_HOME="$HOME/Developer/cangjie-1.0.5"
python3 benchmarks/concurrent_hash_map/run.py --compiled-only --with-original --scaling \
  --sizes 4 16 128 1024 8192 --scaling-sizes 8192 65536 \
  --workers 1 2 4 8 16 32 --samples 9 \
  --memory --memory-sizes 1024 16384 131072 --scaling-memory-sizes 131072 \
  --memory-samples 5 --output benchmarks/concurrent_hash_map/results/worker-scaling.csv
```

The repeat uses the same command with output `worker-scaling-repeat.csv`.
No additional dependencies or global toolchain/SDK changes were required.
The previously downloaded pinned Lean toolchain and existing Cangjie 1.0.5
were used. Temporary linker stubs and the macOS SIP-aware RSS launcher are
unchanged. There is no CPU affinity or GC instrumentation; these are native
workstation measurements, not a claim about ideal/core-linear scaling.

| Run | Timing + calibration | Dedicated RSS | Total after compilation |
| --- | ---: | ---: | ---: |
| First | 59.49 s | 35.07 s | 94.56 s |
| Repeat | 59.77 s | 34.28 s | 94.05 s |

- First: [timing](worker-scaling.csv), [RSS](worker-scaling-memory.csv),
  [metadata](worker-scaling.json).
- Repeat: [timing](worker-scaling-repeat.csv),
  [RSS](worker-scaling-repeat-memory.csv), [metadata](worker-scaling-repeat.json).
- Each run contains 61 timing configurations × 3 implementations × 9 samples
  = 1,647 batches, and 34 RSS configurations × 3 implementations × 5 processes
  = 510 samples, including no-map baselines.
- Both the generic API regressions and the original integer API regressions
  passed before each full run. Thirteen Python runner tests passed, including
  independent scaling checksum/partition checks, archive-control guards,
  worker-aware result validation and per-process RSS parsing/accounting.
- Scaling smoke tests passed at n=17 with 1, 2, 3, 8 and 32 workers, exercising
  remainders and idle workers for all three implementations.

See [the runner documentation](../README.md) for full workload and measurement
details. Extraction remains unverified; no new claim is made about the scope
of the existing Lean race-freedom theorems.
