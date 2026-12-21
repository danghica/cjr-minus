# ConcurrentHashMap performance

These are the historical monomorphic results. See [generic.md](generic.md) for
the generic implementation's timing and peak process RSS, with matched 16/16
initial settings and standard key hashing. The old CSVs are unchanged.

The [two-page report](../../../report/cjrminus-concurrent-hash-map.pdf)
and its [LaTeX source](../../../report/cjrminus-concurrent-hash-map.tex)
cover the Lean theorems, benchmark results and speedup analysis.

For 1,024 iterations, the extracted Cjr− map took less time on growth and all three update workloads. The standard library was faster on alternating hits and misses. The lookup workload has a single stored key. Increasing n repeats the lookups on that same map.

Both maps ran as native Cangjie on arm64 macOS 27.2.1 with Cangjie 1.0.5 and `cjc -O2 -Woff unused`. The [standard map](../native.cj) and [generated map](../../../generated/cangjie/concurrent_hash_map.cj) use the same [timing code](../driver.cj). Each workload creates a fresh map with requested capacity 2 and concurrency level 2. The extracted code specializes the map to Int64 keys and values with identity hashing. These results include differences in representation, hashing, allocation and locking.

## Compiled comparison

Values are median microseconds per complete workload with the 25th and 75th percentiles in brackets. Each sample is the elapsed time for a warmed batch divided by its invocation count. Each median uses nine samples. Times include map creation, operations, worker startup and joins when applicable, and result checks. Compilation, process launch and warmup are excluded.

Ratios divide the extracted time by standard library time. A value below 1 favors the extraction. The last column repeats the comparison in a separate compiled-only run.

| Case | n | Standard (µs) | Extracted (µs) | Ratio | Repeat ratio |
| --- | ---: | ---: | ---: | ---: | ---: |
| lookup | 4 | 1.96 [1.89–2.27] | 0.47 [0.47–0.54] | 0.24× | 0.23× |
| lookup | 16 | 2.03 [2.02–3.35] | 0.79 [0.78–0.81] | 0.39× | 0.39× |
| lookup | 128 | 3.02 [3.00–3.05] | 4.04 [4.03–4.06] | 1.33× | 1.35× |
| lookup | 1,024 | 11.22 [11.20–11.29] | 29.83 [27.81–30.13] | 2.66× | 2.65× |
| grow | 4 | 2.75 [2.73–2.78] | 1.05 [1.05–1.05] | 0.38× | 0.38× |
| grow | 16 | 6.20 [5.75–6.23] | 4.43 [4.40–4.48] | 0.71× | 0.73× |
| grow | 128 | 78.13 [75.75–78.47] | 34.70 [34.57–35.01] | 0.44× | 0.45× |
| grow | 1,024 | 614.88 [593.45–621.95] | 279.98 [277.67–285.68] | 0.46× | 0.44× |
| serial | 4 | 5.60 [5.58–5.63] | 0.89 [0.89–1.31] | 0.16× | 0.16× |
| serial | 16 | 16.00 [15.29–16.11] | 2.57 [2.56–3.55] | 0.16× | 0.16× |
| serial | 128 | 115.11 [109.51–117.13] | 18.25 [17.93–23.78] | 0.16× | 0.16× |
| serial | 1,024 | 890.46 [861.86–891.57] | 141.81 [141.35–183.41] | 0.16× | 0.16× |
| split | 4 | 10.28 [9.34–10.39] | 3.07 [2.98–3.09] | 0.30× | 0.30× |
| split | 16 | 20.80 [20.25–20.99] | 5.96 [5.40–5.98] | 0.29× | 0.29× |
| split | 128 | 94.38 [94.16–95.36] | 27.67 [26.88–28.10] | 0.29× | 0.30× |
| split | 1,024 | 641.36 [632.72–642.58] | 175.55 [174.87–177.79] | 0.27× | 0.27× |
| hot | 4 | 11.05 [10.52–11.13] | 3.05 [2.89–3.07] | 0.28× | 0.28× |
| hot | 16 | 28.18 [27.49–29.02] | 6.29 [5.44–6.34] | 0.22× | 0.21× |
| hot | 128 | 180.27 [178.59–181.07] | 36.85 [31.09–36.91] | 0.20× | 0.19× |
| hot | 1,024 | 1,093.39 [1,062.70–1,095.13] | 270.54 [269.18–276.68] | 0.25× | 0.22× |

## All four modes

The ordinary and checked modes run the Cjr− program through the Lean 4.36.0 interpreter with simulated round-robin interleaving. The checked mode adds event logging and race detection. A dash marks a case over the configured limit of 128 sequential iterations or 16 updates per worker for two workers. The two compiled modes run on the Cangjie runtime without the monitor.

### Insert one key and alternate n hits and misses (`lookup`)

| n | Standard | Extracted | Ordinary | Checked |
| ---: | ---: | ---: | ---: | ---: |
| 4 | 1.96 µs | 0.47 µs | 678.44 µs | 812.57 µs |
| 16 | 2.03 µs | 0.79 µs | 1.59 ms | 2.24 ms |
| 128 | 3.02 µs | 4.04 µs | 9.92 ms | 36.62 ms |
| 1,024 | 11.22 µs | 29.83 µs | 76.48 ms | — |

### Insert n distinct keys and read each one back (`grow`)

| n | Standard | Extracted | Ordinary | Checked |
| ---: | ---: | ---: | ---: | ---: |
| 4 | 2.75 µs | 1.05 µs | 1.86 ms | 2.61 ms |
| 16 | 6.20 µs | 4.43 µs | 8.25 ms | 22.06 ms |
| 128 | 78.13 µs | 34.70 µs | 105.72 ms | 2.467 s |
| 1,024 | 614.88 µs | 279.98 µs | 4.227 s | — |

### Perform n updates on each of two keys in one thread (`serial`)

| n | Standard | Extracted | Ordinary | Checked |
| ---: | ---: | ---: | ---: | ---: |
| 4 | 5.60 µs | 0.89 µs | 2.10 ms | 2.72 ms |
| 16 | 16.00 µs | 2.57 µs | 7.02 ms | 12.67 ms |
| 128 | 115.11 µs | 18.25 µs | 52.71 ms | 821.32 ms |
| 1,024 | 890.46 µs | 141.81 µs | 423.41 ms | — |

### Run two writers with n updates each on different keys (`split`)

| n | Standard | Extracted | Ordinary | Checked |
| ---: | ---: | ---: | ---: | ---: |
| 4 | 10.28 µs | 3.07 µs | 3.48 ms | 35.13 ms |
| 16 | 20.80 µs | 5.96 µs | 11.90 ms | 856.37 ms |
| 128 | 94.38 µs | 27.67 µs | 90.27 ms | — |
| 1,024 | 641.36 µs | 175.55 µs | 724.24 ms | — |

### Run two writers with n updates each on the same key (`hot`)

| n | Standard | Extracted | Ordinary | Checked |
| ---: | ---: | ---: | ---: | ---: |
| 4 | 11.05 µs | 3.05 µs | 3.14 ms | 23.54 ms |
| 16 | 28.18 µs | 6.29 µs | 11.08 ms | 662.00 ms |
| 128 | 180.27 µs | 36.85 µs | 84.75 ms | — |
| 1,024 | 1.09 ms | 270.54 µs | 685.03 ms | — |

## Initial size control

The [control measurements](concurrent-hash-map-control.csv) repeat the compiled
comparison with capacity and concurrency level both set to 16. The first run
timed the standard library first. The second reversed the order. At 16 lookups
the extracted map's speedup fell from 2.58× to 1.07× in both runs. At 1,024
iterations the sequential update speedup remained above 6×.

## Validation and reproduction

All 657 batches across 73 configurations passed checksum and size checks. All 360 batches in the compiled-only repeat passed as well. Both runs checked the extraction separately for collisions, migration, callbacks, iteration, competing inserts and concurrent growth. The [Lean proof results](../../../Cjr/Concurrent/Examples/README.md#what-lean-proves-for-the-map) concern the source semantics. Correctness of extraction and compilation remains unproved.

See the [benchmark setup and workloads](../README.md) and [extractor](../ExtractMap.lean). The CSV files contain [the full run](concurrent-hash-map.csv) and [the compiled repeat](concurrent-hash-map-repeat.csv).

```sh
python3 benchmarks/concurrent_hash_map/run.py --sizes 4 16 128 1024 --output output/concurrent-hash-map.csv
python3 benchmarks/concurrent_hash_map/run.py --compiled-only --sizes 4 16 128 1024 --output output/concurrent-hash-map-repeat.csv
```
