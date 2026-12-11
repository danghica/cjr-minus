# Run all Terminal-Bench tests

From the repository root, set up Harbor and Docker once:

```sh
terminal-bench/setup-harbor.sh
```

On macOS, this uses a dedicated Colima Linux VM when Docker is unavailable.
The VM uses four CPUs, 8 GB RAM and an expandable 60 GB disk. Harbor 0.28.0
is installed inside the ignored `.runtime/harbor` directory. No model API key
is required to run reference solutions.

Run both the complete upstream Terminal-Bench 2.0 reference suite and every
local submission, including scheduling:

```sh
terminal-bench/run-all.sh
```

The upstream stage uses Harbor's `oracle` agent and the published
`terminal-bench@2.0` dataset. It checks the benchmark's reference solutions.
The local stage uses this repository's implementations. Both stages run even
if the first reports a failure. The command returns a failure if either stage
has failed, missing or incomplete results. Tests run sequentially by default.
Upstream logs go to `results/harbor/`. Local logs go to `results/linux/`.
The [benchmark results table](benchmark-results.html) links to the recorded
proofs and selected verifier logs.

Run just one stage or selected tasks:

```sh
terminal-bench/run-all.sh --upstream
terminal-bench/run-all.sh --local
terminal-bench/run-all.sh --all constraints-scheduling circuit-fibsqrt
```

The local runner discovers both existing submissions and proof-first tasks.
Proof-first tasks require Lake and Cangjie 1.0.5 on the host. If the compiler is
outside the default search path, set `CJC` to its executable. For the dataset
token-count task, also create a Python environment with `pyarrow` and `tokenizers`
and set `TOKEN_COUNT_PYTHON` to its `python`, or install those packages in
`.runtime/token-count` under this directory.

Scheduling checks the runtime equivalence proof before extraction, compiles
the Cangjie program on the host, and sends the generated calendar to the
original verifier in Docker. See the [proof-first status](PROOF-STATUS.md) for
the local results.

The `sanitize-git-repo` runner fetches its pinned upstream test fixture when it
is absent locally and verifies the file checksum before running it.

The MIPS installer checks the DOOM WAD against the SHA-256 already pinned by
`make-mips-interpreter/prepare-host.sh`. If the original image's download is
missing or invalid, it retrieves that same shareware asset from Debian's source
archive and verifies it before use. The archived Dockerfile and verifier remain
unchanged.

## Adding tests

The local runner discovers `terminal-bench/*/task.toml` on every invocation.
A new task can provide an executable `run.sh` or use the default container
workflow with `environment/Dockerfile`, `tests/test.sh`, and
`submission/install.sh`. The installer runs inside `/app`; the verifier must
write `1` or `0` to `/logs/verifier/reward.txt`. No task list needs updating.
Scheduling's upstream inputs and test files remain in `upstream/`.

For a proof-first task, keep the pinned manifest under `upstream/task.toml` and
provide an executable `run.sh`. Use `prepare_cangjie.py` to compile and audit
`Proofs.lean` before any extraction. Pass the output from the compiled generated
program to the original verifier, and return a failure status if the proof
check or verifier fails.

The upstream suite follows the selected published dataset version. Newly
published versions are selected explicitly, for example by setting
`BENCH_DATASET` before the command; a pinned 2.0 run does not silently become
a different benchmark. `BENCH_CONCURRENCY` controls Harbor parallelism, and
`BENCH_PLATFORM` defaults to `linux/amd64` for container compatibility.
The first run downloads images, toolchains and verifier dependencies.

Reference: https://github.com/harbor-framework/harbor
