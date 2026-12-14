# Terminal-Bench 2.0 — implementations, Lean proofs and verifier results

The [benchmark results table](benchmark-results.html) covers all 89 tasks.
For the combined upstream and local runner, see [Running all tests](RUNNING.md).

**All 10 upstream pytest suites passed on the macOS host. All 37 tests passed, 0 failed and 0 skipped. Lean 4.24.0 checked 37 theorems across the ten submissions.** The results below describe the first complete macOS runs. The [results table](benchmark-results.html) links to the subsequent passing Linux verifier logs for all ten tasks.

[Lean-readable theorem reference with LLM explanations](report/lemmas.html) · [Machine-readable results](results/summary.json) · [Per-theorem axiom audit](results/lean/summary.json) · [Linux setup log](results/linux/bootstrap.log)

## Results by task

The order ranks the difficulty of the full correctness argument. It gives weight to the semantic gap between the submitted program and its specification, the number of interacting rules, and the strength of an achievable proof. It is a judgement about formalization difficulty. The suite counts refer to the task’s own pytest cases, counting each parameter value as a separate invocation.

| Rank | Task | Upstream tests on host | Strongest result and remaining proof obligation |
|---:|---|---|---|
| 1 | [circuit-fibsqrt](circuit-fibsqrt/Proofs.lean) | **3/3 passed** | The restoring recurrence returns the floor square root for every valid base-four digit list. Lean evaluates the actual 16,226-line circuit at both ends of all 65,536 square-root intervals. Universal correctness of the emitted wires at every interior input remains open. |
| 2 | [schemelike-metacircular-eval](schemelike-metacircular-eval/Proofs.lean) | **1/1 passed** | All 63 program checks passed, including double interpretation. Lean proves soundness and completeness for literals, variables, addition and let, plus first-match lexical lookup across shadowed frames. Full Scheme mutation, I/O and self-interpretation remain outside the formal semantics. |
| 3 | [regex-chess](regex-chess/Proofs.lean) | **4/4 passed** | Lean verifies the actual 6,188-rule JSON file and characterizes an abstract king-safety filter. The three upstream game tests passed against the pinned Python chess oracle, as did the file-size and rule-count test. Equivalence of all regex substitutions to the chess rules for arbitrary positions remains open. |
| 4 | [fix-ocaml-gc](fix-ocaml-gc/Proofs.lean) | **1/1 passed** | The repaired increment advances by the pool slot width. The model proves that a compressed sweep reaches the same address as visiting each slot and preserves the live-object sequence. The patched compiler bootstrapped on arm64 macOS and passed all 40 OCaml basic tests. |
| 5 | [make-mips-interpreter](make-mips-interpreter/Proofs.lean) | **3/3 passed** | Lean proves 32-bit sign extension, ADDIU and the taken-branch target for arbitrary words. The submitted JavaScript also executed a small ELF and passed exhaustive immediate checks. The submitted VM booted the patched DOOM executable and generated a 640 × 400 frame with 95.71% similarity to the verifier reference. Full instruction and syscall semantics remain outside the proof. |
| 6 | [llm-inference-batching-scheduler](llm-inference-batching-scheduler/Proofs.lean) | **6/6 passed** | A single Lean certificate reads both submitted plans and both original request files. It checks coverage, alignment, shape consistency, the joint shape budget and all eight numerical thresholds. Global optimality of the planner is a separate question. |
| 7 | [write-compressor](write-compressor/Proofs.lean) | **3/3 passed** | Lean decodes the actual 2,249-byte artifact to the original 4,868 bytes followed by NUL. The benchmark independently runs the supplied C decoder. The certificate is specific to these bytes. |
| 8 | [torch-pipeline-parallelism](torch-pipeline-parallelism/Proofs.lean) | **4/4 passed** | Lean proves layer coverage and forward/pullback composition order. The upstream activation, gradient, stage-size and execution-order assertions passed for both one and two worker processes using Gloo. |
| 9 | [adaptive-rejection-sampler](adaptive-rejection-sampler/Proofs.lean) | **9/9 passed** | Lean proves the secant-envelope inequalities and the exact target proportions after any finite number of independent rejection attempts in a fixed-envelope ticket model. The R implementation passed the distribution, error-handling and output-file tests. The continuous sampling law and floating-point error remain outside the proof. |
| 10 | [cobol-modernization](cobol-modernization/Proofs.lean) | **3/3 passed** | The store model proves that rejected sales preserve state and accepted sales append a log entry and transfer ownership. For distinct funded accounts within the ten-digit balance limit, settlement conserves their combined balance. The upstream test checks all three output files byte for byte after three transactions. |

## Where the proofs reach the submission

**Compression and batching have the most direct artifact guarantees.** The compressor proof embeds the exact binary and original text. It models the supplied C decoder’s base-255 range arithmetic, adaptive contexts, signed literals and overlapping back-references. The round-trip statement includes the terminal zero that the C program uses to print the preceding bytes. The batching proof parses JSON Lines, rejects missing or repeated requests, and recomputes the bounds using integer arithmetic in units of 0.0001 ms. The native run regenerated both plans and matched them to the certified files by bytes. [Compression theorem](report/lemmas.html#Compression.artifact_roundtrip) · [Batching theorem](report/lemmas.html#Batching.both_plans_certified) · [Plan digests](results/native/llm-inference-batching-scheduler/result.json)

| Original metric | Bucket 1 result | Bucket 1 limit | Bucket 2 result | Bucket 2 limit |
|---|---:|---:|---:|---:|
| Requests / batches | 800 / 225 | All 800 requests | 800 / 96 | All 800 requests |
| Cost | 287,439,253,359 | 300,000,000,000 | 44,586,956,720 | 48,000,000,000 |
| Padding ratio | 0.054378 | 0.055 | 0.145542 | 0.150 |
| p95 latency (ms) | 2,035,891.7416 | 2,100,000 | 195,344.2552 | 210,000 |
| Sequential time (ms) | 254,152,516.148 | 270,000,000 | 27,302,596.966 | 32,000,000 |

The plans share eight sequence widths, exactly the combined allowance. The table uses the archive's Python cost model. [Unrounded measurements and widths](results/summary.json)

**The circuit has two complementary guarantees.** The inductive proof maintains the decomposition of the radicand into a square and a bounded remainder. A separate evaluator parses every emitted wire and checks the output against a Fibonacci recurrence at k² and (k+1)²−1 for every integer k from 0 through 65,535. It also checks a separate list of 45 probes. An off-by-one change at any interval boundary can break the certificate. [Root theorem](report/lemmas.html#CircuitFib.root_correct) · [Serialized circuit theorem](report/lemmas.html#CircuitFib.square_edges_certified)

**The other model proofs have an explicit boundary.** For example, the MIPS bit-vector theorem quantifies over every instruction word but covers only its immediate and branch arithmetic. The pipeline theorem quantifies over lists of functions and supplied pullbacks. PyTorch’s numerical gradients and inter-rank messages require execution checks. Each theorem’s assumptions and original Lean signature are available alongside its explanation. [MIPS instruction lemma](report/lemmas.html#MipsWord.addiu_correct) · [Pipeline pullback lemma](report/lemmas.html#Pipeline.backward_stages)

## Test evidence

- **Ten complete suites.** The native runner stages the submissions, compiles or invokes the original task programs and runs the archive’s pytest assertions with Python 3.13.9, pytest 8.4.1 and pytest-json-ctrf 0.3.5. It relocates absolute container paths in temporary verifier copies. Each passed suite has its own test names, result and log. [Circuit](results/native/circuit-fibsqrt/ctrf.json) · [Scheme](results/native/schemelike-metacircular-eval/output.log) · [Regex chess](results/native/regex-chess/ctrf.json) · [OCaml GC](results/native/fix-ocaml-gc/ctrf.json) · [PyTorch](results/native/torch-pipeline-parallelism/output.log) · [R sampler](results/native/adaptive-rejection-sampler/output.log) · [MIPS](results/native/make-mips-interpreter/ctrf.json) · [Batching](results/native/llm-inference-batching-scheduler/ctrf.json) · [Compressor](results/native/write-compressor/ctrf.json) · [COBOL](results/native/cobol-modernization/ctrf.json)
- **Adaptive rejection sampling.** All nine upstream tests passed with R 4.6.2, NumPy 2.3.3 and SciPy 1.16.2. The sampler’s seeded checks generated 4,000 values per distribution. The standard normal sample had mean 0.0249 and standard deviation 0.9880. The unit-rate exponential sample had mean 1.0221 and standard deviation 1.0225. [Per-test outcomes](results/native/adaptive-rejection-sampler/junit.xml) · [Normal samples](results/native/adaptive-rejection-sampler/normal_samples.txt) · [Exponential samples](results/native/adaptive-rejection-sampler/exponential_samples.txt)
- **Chess behavior.** The upstream verifier ran all four tests with `chess==1.11.2` and passed in 53.03 seconds. It checked 108 positions across the three games, including each starting position twice. [Upstream run log](results/native/regex-chess/output.log)
- **Independent chess replay.** Sjeng 11.2 replayed the three upstream PGNs over 208 plies. At 105 white-to-move positions, the check compared 2,947 successor FENs, including placement, side, castling rights and en-passant target. It checked the legal-move counts independently with perft, adjusting for queen-only promotion. Nine separate positions exercise both castles, attacked transit, promotion, en passant exposing a rook, mate and stalemate. On mate or stalemate the output string is empty. The literal upstream split on newline represents that as one empty field, so its interface cannot express a zero-element list on those two cases. [PGN results](results/supplemental/chess-games.log) · [Special-position results](results/supplemental/chess.log)
- **PyTorch behavior.** The complete verifier ran from the Mac’s Terminal with Torch 2.7.0, Transformers 4.55.0 and Gloo over the loopback interface. Pytest reported **4 passed in 20.45 seconds**. At one and two worker processes it compared captured activations and gradients with serial LLaMA, checked layer counts and enforced all-forward/all-backward order. The pinned CTRF plugin groups both worker counts under one name and reports three rows. The four-case count comes from pytest’s console output. [Pytest output](results/native/torch-pipeline-parallelism/output.log) · [Raw CTRF](results/native/torch-pipeline-parallelism/ctrf.json) · [Earlier thread-transport check](results/supplemental/torch.log)
- **MIPS behavior.** Native Node exercised all 65,536 immediate fields, with five boundary register values for ADDIU and the branch displacement. The actual ELF loader and execution loop ran a small program returning 7. The original WAD URL returned HTTP 404. The native run used Debian’s shareware 1.9 archive, checked the extracted WAD’s SHA-256, and applied the benchmark patch to doomgeneric commit `b94eba35b7cf4b2002857c7c625aeb24e99f979e`. Homebrew LLVM 21.1.8 and LLD produced the little-endian MIPS32r2 ELF. The original three pytest cases passed using Pillow 11.2.1. The saved BMP is 640 × 400 pixels with similarity 0.95712850 against a threshold of 0.95. [Captured frame](results/native/make-mips-interpreter/frame.bmp) · [Verifier results](results/native/make-mips-interpreter/ctrf.json) · [Debian download listing](https://deb.debian.org/debian/pool/non-free/d/doom-wad-shareware/)
- **OCaml compiler bootstrap.** The source ZIP identifies commit `356d558bf89552ed9229253ec4135c691234f060` of the benchmark fork. I compared every extracted file and symlink with the archive. The repair changes the final sweep increment on line 650 of `runtime/shared_heap.c` from `p += Whsize_hd(hd);` to `p += wh;`. The existing free-run branch already advances over the additional slots. The repaired compiler built with `./configure` and `make -j4`. Running `make -C testsuite one DIR=tests/basic` gave **40 passed, 0 failed, 0 skipped**, and the upstream pytest check passed. Those 40 are OCaml’s internal tests and count as one benchmark pytest case. [Build and test log](results/native/fix-ocaml-gc/output.log) · [Verifier result](results/native/fix-ocaml-gc/ctrf.json)
- **Initial Linux setup.** The first macOS bootstrap stopped at DNS resolution for Homebrew. Later Linux verifier runs passed all ten suites. [Bootstrap log](results/linux/bootstrap.log) · [Container preflight](results/linux/preflight.log)

## Provenance and proof trust

The source is the user-supplied archive for commit `2fd12b88aafdd04a52c298e3940bcb189f9766d6`. All 237 selected upstream files, including the license, matched the ZIP byte for byte. Each task has a separate `submission/` directory and `Proofs.lean`. The Scheme evaluator builds on the archive’s evaluator with a new lexical-cell lookup shared by reads and mutation. The MIPS VM uses the archive’s instruction and syscall implementation with a new direct ELF segment loader. The OCaml repair applies the same one-line correction as the archive’s reference. The other seven submissions were written for this project. This was an open-reference implementation and verification exercise.

Lean re-elaborated all 37 theorems, and the audit ran `#print axioms` on each. No theorem depends on `sorryAx`. Some proofs use Lean’s usual logical axioms. Native artifact certificates and the bit-vector decision procedure also list `Lean.ofReduceBool` and `Lean.trustCompiler`. Rechecking these certificates therefore trusts the Lean native compiler. The report renderer uses the project’s lean-readable exporter, the actual elaborated declarations and individually authored LLM explanations. [Archive digest and comparison](results/summary.json) · [Axiom logs](results/lean) · [Report generator](build-report.py)

## Reproduction

Run from the cjrminus repository root. This checkout has a local Lean 4.24.0 toolchain and a Python 3.13.9 verifier environment. The `with-env` wrapper selects them. The commands audit the proofs, validate the archived source and recorded outcomes, then regenerate the theorem reference with those results.

```sh
terminal-bench/with-env python terminal-bench/check-proofs.py
terminal-bench/with-env python terminal-bench/collect-results.py terminal-bench-2-main.zip
terminal-bench/with-env python terminal-bench/build-report.py
```

The Linux runner builds the original Dockerfiles, installs only the task submission into each fresh container, calls the original `tests/test.sh`, and records both its log and emitted reward. The default platform is Linux/amd64. Docker on Linux or Docker Desktop can run the second command directly. On macOS without an engine, the first command provisions a dedicated Colima profile.

```sh
terminal-bench/create-linux-env.sh
terminal-bench/run-linux.sh
```

The host runner accepts individual task names. All ten complete suites can be reproduced together from a Terminal session that permits loopback TCP connections. For OCaml, keep `ocaml-tag_purposefully_broken_sweeping_changes.zip` at the cjrminus root, or set `TB_OCAML_SRC` to an extracted copy of that tagged source. For DOOM, keep `doomgeneric-b94eba35.zip` and `doom-shareware-1.9.tar.gz` at the root. The host build uses Homebrew LLVM and LLD. The Mac also needs R on the path. The verifier environment includes `chess==1.11.2`, `Pillow==11.2.1`, `torch==2.7.0`, `transformers==4.55.0`, `numpy==2.3.3` and `scipy==1.16.2`.

```sh
terminal-bench/make-mips-interpreter/prepare-host.sh
GLOO_SOCKET_IFNAME=lo0 terminal-bench/with-env python terminal-bench/run-native.py circuit-fibsqrt schemelike-metacircular-eval \
  llm-inference-batching-scheduler write-compressor cobol-modernization regex-chess fix-ocaml-gc make-mips-interpreter torch-pipeline-parallelism adaptive-rejection-sampler
```
