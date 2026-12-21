# Generic ConcurrentHashMap benchmark

**The generic CJR map is faster on growth and updates, slower on repeated
lookups, and often—but not always—uses more peak resident memory.** Both full
runs gave similar ratios. Measurements were collected on December 21, 2026.

At 8,192 iterations, CJR was **2.05× faster** for growth, **4.99×** for serial
updates, **4.09×** for split-key writers and **3.60×** for same-key writers.
Alternating hits/misses were **4.10× slower**. At 131,072 entries, growth's
median process peak RSS was **278.52 MiB versus 216.02 MiB** (1.29×; repeat
1.26×). This supports a memory penalty for that workload, not a universal
penalty or a conclusion about its cause.

## Timing

Median µs per complete workload; brackets are the inclusive 25th–75th
percentiles of nine normalized batch samples. Ratios are CJR/standard;
**below 1 favors CJR**. The repeat column comes from a separate rebuild/run.
`lookup` retains only one key regardless of n; `grow` retains n. The three
update workloads perform n writes from each of two sequences, serially,
on separate keys in two workers, or on one shared key in two workers.

| Case | n | Standard (µs) | CJR (µs) | CJR/std | Repeat ratio |
| --- | ---: | ---: | ---: | ---: | ---: |
| lookup | 4 | 1.47 [1.43–1.76] | 1.27 [1.23–1.54] | 0.87× | 0.93× |
| lookup | 16 | 1.56 [1.53–2.34] | 1.63 [1.61–2.50] | 1.04× | 1.05× |
| lookup | 128 | 2.34 [2.34–3.55] | 4.72 [4.69–6.74] | 2.01× | 2.05× |
| lookup | 1,024 | 8.36 [8.28–11.08] | 29.91 [29.50–39.33] | 3.58× | 3.57× |
| lookup | 8,192 | 57.91 [57.60–58.04] | 237.30 [234.66–301.35] | 4.10× | 4.05× |
| grow | 4 | 2.06 [2.05–3.07] | 1.61 [1.49–2.34] | 0.78× | 0.72× |
| grow | 16 | 4.54 [4.54–4.55] | 2.75 [2.71–3.94] | 0.61× | 0.63× |
| grow | 128 | 56.44 [55.93–56.53] | 27.34 [27.28–39.84] | 0.48× | 0.48× |
| grow | 1,024 | 459.94 [447.69–460.59] | 225.88 [222.73–313.82] | 0.49× | 0.48× |
| grow | 8,192 | 3771.29 [3687.71–3803.29] | 1844.18 [1832.73–2772.82] | 0.49× | 0.50× |
| serial | 4 | 4.26 [4.25–4.27] | 1.70 [1.67–2.82] | 0.40× | 0.40× |
| serial | 16 | 11.94 [11.47–11.95] | 3.21 [3.20–4.47] | 0.27× | 0.27× |
| serial | 128 | 81.69 [80.02–82.23] | 17.56 [17.44–22.74] | 0.21× | 0.21× |
| serial | 1,024 | 640.54 [626.77–641.38] | 132.14 [130.56–168.29] | 0.21× | 0.20× |
| serial | 8,192 | 5111.60 [5019.20–5134.00] | 1025.14 [1022.48–1384.14] | 0.20× | 0.20× |
| split | 4 | 7.43 [7.07–7.46] | 3.56 [3.53–3.57] | 0.48× | 0.47× |
| split | 16 | 15.11 [14.45–15.21] | 6.33 [6.32–6.36] | 0.42× | 0.42× |
| split | 128 | 70.12 [68.89–70.52] | 23.64 [23.60–30.46] | 0.34× | 0.34× |
| split | 1,024 | 482.12 [469.52–482.90] | 136.53 [134.48–178.18] | 0.28× | 0.28× |
| split | 8,192 | 4337.86 [4276.71–4517.57] | 1060.18 [980.95–1329.77] | 0.24× | 0.25× |
| hot | 4 | 8.04 [7.86–8.06] | 3.56 [3.55–3.60] | 0.44× | 0.44× |
| hot | 16 | 20.45 [19.87–20.57] | 6.82 [6.80–6.89] | 0.33× | 0.34× |
| hot | 128 | 116.59 [114.79–120.21] | 37.02 [36.90–37.56] | 0.32× | 0.32× |
| hot | 1,024 | 660.37 [637.58–664.58] | 288.76 [280.28–299.12] | 0.44× | 0.44× |
| hot | 8,192 | 5053.80 [4949.20–5066.20] | 1402.00 [1280.44–1711.50] | 0.28× | 0.27× |

## Peak process resident memory

Each cell is the **median of five independent process maxima**, with their
minimum–maximum range in brackets. These are fixed-work runs, not the timing
processes or calibrated batches. Ratios below 1 mean lower CJR RSS.

| Case | n | Standard peak RSS (MiB) | CJR peak RSS (MiB) | CJR/std | Repeat ratio |
| --- | ---: | ---: | ---: | ---: | ---: |
| baseline | 1 | 4.48 [4.47–4.66] | 4.62 [4.45–4.64] | 1.03× | 1.00× |
| lookup | 1,024 | 4.64 [4.64–4.81] | 4.83 [4.83–5.00] | 1.04× | 1.08× |
| grow | 1,024 | 6.33 [6.33–6.33] | 7.39 [7.39–7.58] | 1.17× | 1.17× |
| serial | 1,024 | 6.73 [6.73–6.91] | 6.56 [6.39–6.61] | 0.97× | 0.95× |
| split | 1,024 | 7.09 [7.05–7.30] | 6.73 [6.72–6.78] | 0.95× | 0.96× |
| hot | 1,024 | 7.11 [7.09–7.19] | 6.73 [6.70–6.95] | 0.95× | 0.96× |
| lookup | 16,384 | 5.53 [5.53–5.53] | 9.59 [9.59–9.78] | 1.73× | 1.73× |
| grow | 16,384 | 41.59 [41.53–41.61] | 44.66 [44.53–45.31] | 1.07× | 1.07× |
| serial | 16,384 | 41.33 [41.28–41.38] | 42.89 [42.83–42.94] | 1.04× | 1.04× |
| split | 16,384 | 42.12 [41.97–42.23] | 44.69 [44.61–44.92] | 1.06× | 1.06× |
| hot | 16,384 | 41.53 [41.52–41.77] | 42.84 [42.33–43.36] | 1.03× | 1.04× |
| lookup | 131,072 | 12.17 [12.12–12.31] | 42.58 [42.39–42.78] | 3.50× | 3.50× |
| grow | 131,072 | 216.02 [207.83–221.44] | 278.52 [278.42–279.55] | 1.29× | 1.26× |
| serial | 131,072 | 188.06 [187.72–190.61] | 226.03 [225.95–226.11] | 1.20× | 1.19× |
| split | 131,072 | 249.52 [239.36–252.42] | 226.44 [221.55–226.45] | 0.91× | 0.91× |
| hot | 131,072 | 187.22 [185.27–188.59] | 226.47 [226.44–226.47] | 1.21× | 1.21× |

At the largest n, CJR used about **20–29% more RSS** for growth, serial updates
and same-key writers, but about **9% less** for separate-key writers. Repeated
lookup used **3.50×** as much RSS despite storing just one key and having a
fixed number of locks. Thus allocating more bucket mutexes cannot explain
the whole result. Allocations during lock operations, generic temporaries,
snapshot tuples/closures, persistent chain copying, retained predecessor
tables, and GC scheduling are not isolated by this experiment. In particular,
RSS is not evidence of a leak, nor a measurement of bytes allocated by locks.

## Setup and reproduction

Both implementations are native Cangjie, compiled with **Cangjie 1.0.5** and
`cjc -O2 -Woff unused`, on an **Apple M4**, 10 logical CPUs, 16 GiB RAM,
arm64 macOS 26.6.2 (Darwin 25.6.0). The shared client instantiates the generic
map with `Int64` keys and values. Both maps use `Int64.hashCode()` and equality,
and requested initial capacity/concurrency **16/16**. The standard library
enforces a minimum of 16; the original 2/2 benchmark was not matched in this
respect. The standard map still has different internal representations and
locking, including two stripe-lock groups; matching constructor parameters
does not make the implementations structurally identical.

The extraction now emits `Table<K, V>`, buckets, chain nodes and cursors with
type parameters, and native `Option<V>` results without default-value or
equality constraints on values. Key operations are customizable. The Cjr−
source terms were already key/value agnostic; no source map algorithm or
race-freedom theorem was changed. A large-map smoke test exposed a native
`StackOverflowError` in the original recursive `finishMigration` translation.
The extractor now lowers that tail traversal to an equivalent `while` loop,
preserving operation order and locking. All published measurements use this
lowering with the default runtime stack configuration. These measurements do **not** isolate the
cost of generics from changes in option representation, hashing and initial
size, so they should not be directly compared with the historical tables as
an estimate of generic overhead.

Lean/Lake was initially absent. The pinned **Lean 4.36.0** macOS arm64 release
was downloaded into a temporary directory, not installed globally. Cangjie
1.0.5 was already installed in `$HOME/Developer/cangjie-1.0.5`, although the
shell selected 1.3.0-alpha. The runner's existing temporary SDK-stub adaptation
handles the newer macOS SDK; its detection was extended to recognize
`arm64e`-only stubs as well as `arm64e.x1`. No installed SDK or compiler was
modified. There are no remaining toolchain blockers for these measurements.

To reproduce, put the pinned Lake on `PATH` (or set `LAKE`) and run:

```sh
export CJC="$HOME/Developer/cangjie-1.0.5/bin/cjc"
export CANGJIE_HOME="$HOME/Developer/cangjie-1.0.5"
python3 benchmarks/concurrent_hash_map/run.py --compiled-only \
  --sizes 4 16 128 1024 8192 --samples 9 \
  --memory --memory-sizes 1024 16384 131072 --memory-samples 5 \
  --output benchmarks/concurrent_hash_map/results/generic.csv
```

Timing uses nine warmed, calibrated batches per configuration, targeting
25 ms each; reported values are median microseconds per entire workload.
Creation, all operations, worker startup/join, final size and checksum checking
are timed; compilation, process startup, reference runs and warmup are not.
Implementation order alternates between timing configurations.

RSS uses **five fresh processes per implementation/configuration** and records
each process's own lifetime maximum from macOS `/usr/bin/time -l`. Each process
performs exactly **three** complete workloads: reference, warmup, measured.
These fixed-work runs are independent of timing calibration. Launch order
alternates between implementations. A no-map baseline loads each binary and
the runtime. RSS includes startup, runtime, stacks, map storage, garbage and
collection behavior; it is not an allocation count or a live-map measurement.
The CSV stores bytes; tables use MiB (2²⁰ bytes).

Raw measurements and toolchain/argument metadata:

- [Timing samples](generic.csv) and [metadata](generic.json).
- [Per-process peak RSS samples](generic-memory.csv).
- Independent repeat: [timing](generic-repeat.csv),
  [RSS](generic-repeat-memory.csv) and [metadata](generic-repeat.json).

The repeat uses the same command with output `generic-repeat.csv`.

## Validation

- All **900 timing batches** and **320 dedicated RSS process samples** across
  both runs passed independent checksum and final-size formulas.
- Native regression checks passed before each build/run: integer operations,
  competing inserts/concurrent growth, strings, class values without default
  constructors, custom non-Hashable keys and equality, negative colliding
  hashes, iteration through partially migrated tables, entry callbacks, and
  nested options distinguishing stored `None` from absence.
- `lake build extract-map test-races` succeeded, including the existing map
  race-freedom proof modules. `test-races` passed at runtime.
- All eight Python runner tests passed. A separate n=4 smoke run of all four
  modes (standard, extracted, ordinary, checked) also passed after updating
  the interpreter benchmark to the same 16/16 initial settings.
- The checked-in Cangjie snapshot matches fresh extraction. Extraction and
  native compilation remain unverified; the existing Lean theorems concern
  the Cjr− source semantics and retain their documented assumptions.

See [the runner documentation](../README.md) for workload definitions and
checksum formulas. All map operations are generated from the Cjr− expressions;
only the standard-library variant delegates to `std.collection.concurrent`.
