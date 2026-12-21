# Concurrency examples

Run `lake exe test-threads` for the algorithms, witness schedules, and thread
examples. Run `lake exe test-races` for the memory and ordering examples.
In Lean, `import Cjr.Concurrent.Examples` loads the collection.

## Three litmus algorithms

- [Ticket dispenser](Tickets.lean). Two workers obtain tickets from a counter
  starting at zero. `Tickets.atomic` returns both tickets in worker order
  followed by the final counter, either `(0, 1, 2)` or `(1, 0, 2)`.
  In `Tickets.splitLock`, each worker can finish its locked read before either
  starts its locked write. Both get ticket zero and the counter ends at one.
  The monitor accepts this execution because every access holds the same mutex.
- [Two-slot parallel sum](ParallelSum.lean). Workers write 3 and 7 to separate
  fields. `ParallelSum.joined` gets both futures before summing the fields and
  returns 10. In `ParallelSum.earlyRead`, main reads the right field before
  getting its future. Even when that worker has finished, the monitor reports
  its write and main's read as a race.
- [Two-account transfer](Transfer.lean). Concurrent workers transfer 3 from A
  to B and 1 from B to A, starting at 10 each. `Transfer.ordered` acquires A's
  lock first in both workers and returns balances `(8, 12)`.
  `Transfer.sourceFirst` can deadlock when each worker acquires its source
  lock. The witness ends with main waiting on a future and both workers
  waiting for each other's locks.

[Witnesses.lean](Witnesses.lean) gives a reproducible schedule for each
variant. Each schedule runs designated threads to named events and passes
the resulting world and event history to the normal checked runner.
`test-threads` checks the safe programs under both main-first and round-robin
scheduling, then checks the specific results of the three witness schedules.

## Focused examples

- [Threads.lean](Threads.lean) includes nested spawn, repeated get, multiple
  waiters, early main exit, private stacks, and direct and transitive capture
  rejection. `mutexNested` tests reentrancy and `nonownerUnlock` tests
  unlocking another thread's mutex.
- [Shared recovery in Threads.lean](Threads.lean) combines a failing child,
  cleanup, scoped unlock, and observation of the original exception through
  its future. The parent reacquires the mutex and reads 42.
- [Memory.lean](Memory.lean) contains `freeRead`, where a sibling reads an
  interior cell of a concurrently freed block, and `failedGetRead`, where
  the parent reads after catching a failed get without a separate lock edge.
  Their expected verdicts are `raceError` and `unresolvedOrdering`.
- [Emission.lean](Emission.lean) contains the checked Cangjie emission examples,
  including nested futures, synchronized writers, and cleanup.

## Concurrent hash map

[ConcurrentHashMap.lean](ConcurrentHashMap.lean) ports the striped writers,
copy-on-write buckets, and predecessor-table lookup in Cangjie's standard
`ConcurrentHashMap`. The Cjr− program evaluates hashing, lookup, mutation,
growth, and iteration through the concurrent small-step machine. `newMap`
supplies integer hashing and equality. `newWithKeyOps` accepts pure Cjr−
functions for both operations. Options are `(present, value)` structs, and
`entryView` takes a callback from `(key, oldOption)` to the desired option.
[Cangjie standard-library source](https://github.com/Cangjie-Pub/cangjie_runtime/blob/0cae7b3b9071c8b88b181df4b9b2fb8e5b79b556/std/libs/std/collection/concurrent/concurrent_hash_map.cj)

The mutable table head and count share a metadata mutex. Each bucket has a
publication mutex, and its published chain is immutable. `get` briefly locks
the head and bucket to take their snapshots, then traverses the chain without
holding either lock. Writers hold the stripe selected by the key's hash while
they read, copy, and publish the updated chain. Every insertion or removal
also updates the exact count under the metadata mutex.

Growth takes all writer stripes in index order, completes the current
migration, and publishes a table of twice the capacity. New buckets are
migrated on demand. Writers filter the frozen predecessor by the new mask,
and readers can look there directly until the new bucket is ready. Readers
and caller-owned iterators may keep a reference to a previous generation.
Iterators capture one bucket at a time, so their results can reflect updates
to buckets they have yet to visit.

Callers keep each iterator cursor private, supply pure key functions, and
keep entry callbacks from reentering the map.
`lake exe test-races` exercises collisions, custom keys, growth, iteration,
and reader/writer interleavings on the checked machine.
The [map benchmark](../../../benchmarks/concurrent_hash_map/README.md)
compiles the standard Cangjie map and the [extracted Cjr− map](../../../generated/cangjie/concurrent_hash_map.cj)
with the same client. The extraction is generic in keys and values, uses
native optional values, and includes non-integer regression checks. The
benchmark also measures compiled peak process RSS, and can time the Cjr−
interpreter with and without race checking.

### What Lean proves for the map

[MapRaceFreedom.lean](Proofs/MapRaceFreedom.lean) uses the actual Cjr− terms
and the small-step semantics. The theorems live in
`Cjr.Concurrent.Examples.ConcurrentHashMap`.

- **Unbounded concurrent readers.** `queries_raceFree value keys` proves
  `RaceFree` unconditionally. It constructs a one-bucket map, inserts
  `(0, value)`, spawns one lookup per key and reads the size before joining.
  Any integer value and any list of integer keys work, including duplicates.
  `withEntry_raceFree` covers every continuation accepted by `readOnly`,
  including loops, recursion and nested spawns. The 489 steps in its proof
  cover construction and insertion only. `prepared_raceFree` supplies the
  general rule for other sequential builds.
- **Mixed readers and writers.** `workload_fields` proves that both threads
  hold locks at every conflicting pair of object field accesses after
  initialization. An unordered pair would require different locks, with at
  least one different from the mutex in field zero of the object accessed.
  This result requires no heap invariant. `immutable_preserved` proves that
  field zero and all fields above index two retain their initial values.
- **Whole mixed programs.** `workload_raceFree` and
  `custom_workload_raceFree` are conditional on `Layout`. They allow arbitrary
  capacities, stripe counts and lists of workers using the map operations.
  The proof leaves two obligations on ordinary executions. First, each
  thread must have permission for the storage it accesses. For existing
  object fields it suffices to establish visibility of initialization.
  Raw array cells also require tracking the stores that populate them.
  Second, a mutable field access must use the mutex in field zero of its
  receiver. These obligations remain open for arbitrary mixed workloads,
  including publication across resizes.
- **Shared cursor counterexample.** `sharedCursor_not_raceFree` proves that
  two threads calling `next` on one cursor can race even on an empty map.
  The mixed workload includes cursor creation and excludes `next`.

[MapScopes.lean](Proofs/MapScopes.lean) proves preservation of the scope
check across ordinary machine steps, including substitution and reentrant
locking. [ConcurrentHashMap.lean](Proofs/ConcurrentHashMap.lean) proves
the permission rules and the happens-before argument for mutex handoffs.
The ordering proofs use only definite edges, so they do not depend on the
semantics of a failed future observation.

## Machine-checked race freedom

`RaceFree e` quantifies over every finite execution prefix starting from the
example's initial state and every possible next thread choice. It excludes
both a definite data race and a conflict whose verdict depends on failed-get
ordering. The definition covers prefixes of nonterminating and deadlocked
executions. `RaceFree.no_run_race` gives the corresponding statement for the
executable runner, for every scheduler and every fuel value.
`RaceFree.orders_conflicts` proves the graph property directly on ordinary
machine executions recorded without consulting the monitor. Every conflicting
cross-thread access pair has a happens-before path using only definite edges.
See [the definition](RaceFreedom.lean) and [the ordering theorem](Proofs/Ordering.lean).

- [Tickets](Proofs/Tickets.lean). Both variants are race-free for every
  integer initial counter and increment. Split locking still permits two
  workers to return the same ticket.
- [Parallel sum](Proofs/ParallelSum.lean). Joining both workers rules out
  races for all initial slot contents and all four summands.
  `earlyRead_not_raceFree_forall` proves that for **each** assignment of
  these six integers, a schedule produces a definite race on the right slot.
  This includes assignments where the write leaves the slot's value unchanged.
- [Transfer](Proofs/Transfer.lean). Both lock orders are race-free for
  arbitrary initial balances and transfer amounts. The source-first variant
  admits a deadlocked execution.
- [Recovery](Proofs/Recovery.lean). The shared mutex orders the cleanup and
  the parent's read for every initial value, written value and cleanup
  increment. This proof works with failed-get ordering left unresolved.
- [Thread examples](Proofs/Threads.lean) and [emission examples](Proofs/Emission.lean).
  The registered suites have a race-freedom theorem for every entry. Their
  original terms are closed. The thread proofs also cover early main failure
  and the capture-rejection cases. Source validation rejects the latter before
  the runner schedules a thread.
- [Counterexamples](Proofs/Counterexamples.lean). `racingWrites` and
  `Memory.freeRead` each admit a definite race. `Memory.failedGetRead`
  reaches an unresolved verdict because the parent's only synchronization
  with the writer is a failed get.

The [preservation theorem](../Verification/Region.lean) checks an invariant
over the interpreter's shared state, event history, and possible local
controls for each thread. Each admitted control must either have no enabled
step or pass the original monitor and preserve the invariant for every other
thread. For the integer-parametric programs, Lean checks these obligations
with the input variables still universally quantified. The proof concerns the
Cjr− semantics; the native Cangjie observations are recorded separately below.

Run `lake build Cjr.Concurrent.Examples` to check the collection and
`lake env lean Audit.lean` to check proof assumptions.

## Schedule determinism

The [classification theorems](Determinism.lean) quantify over all integer
inputs and every sequence of enabled thread choices. A scheduler may make a
different choice each time it sees the same enabled list. The
[scheduling semantics](../Verification/Schedules.lean) uses the checked machine
step and proves that a fixed policy yields precisely the original `runWith`
result, including the final world. Two runs agree on the observation when
they return the same Lean value, raise the same exception identity, or reach
the same diagnostic or termination category. Deadlock counts as an outcome.
The final machine state, event trace and details of a race report are finer
observations. For all seven litmus programs there is a finite step bound for
each input that works for every legal schedule.

- **Tickets.** For initial counter `i` and increment `d`, both lock policies
  admit `(i, i+d, i+2d)` and `(i+d, i, i+2d)`. The tuple lists the first
  worker's ticket, the second worker's ticket and the final counter. Split
  locking also admits `(i, i, i+d)` when both workers read before either
  writes. These exhaust the possibilities. Both programs are deterministic
  exactly when `d = 0`. Observing only the final counter makes atomic tickets
  deterministic for every increment. Split locking still changes that counter
  whenever the increment is nonzero (`Tickets.final_counter_deterministic_iff`).
- **Parallel sum.** Joining both workers always returns `(a+b)+(c+d)`,
  independently of the two slots' initial values. Reading the right slot
  before joining its writer always produces a definite race. Its report
  depends on the schedule. Main-first records the parent's read first and
  the writer's access second. Round-robin records them in reverse order.
- **Transfer.** For starting balances `(a,b)`, forward transfer `f` and
  reverse transfer `g`, ordered locking always returns `(a-f+g, b+f-g)`.
  Source-first locking either returns precisely those balances or deadlocks.
  Both outcomes are reachable for every input, including zero amounts.
- **Shared recovery.** Every schedule returns `written + increment` after the
  child fails and cleanup runs. The proof uses the project's existing
  unresolved-ordering policy for failed gets.

The [witnesses](Determinism/Witnesses.lean) run explicit legal schedulers on
the same inputs. The [common proof rules](../Verification/Outcomes.lean)
check every enabled choice, propagate a decreasing step bound and derive
determinism from a single allowed outcome. When an existing race-freedom
proof applies, the [certificate checker](../Verification/CheckOutcomes.lean)
reuses it to share proofs of identical remaining computations reached with
different event histories. The [local-step lemmas](../Verification/LocalSteps.lean)
let Lean check what a worker does once and reuse that proof across different
local states of the other threads. The two transfer proofs also share the
[commutation law for balances](Determinism/TransferLaw.lean).

The focused examples have [thread](Determinism/ThreadResults.lean),
[waiter](Determinism/MultipleWaiters.lean), [emission](Determinism/EmittedResults.lean)
and [memory](Determinism/MemoryResults.lean) outcome proofs.
[`registered_thread_results`](Determinism/Focused.lean) connects every row of
the executable thread and mutex suites to its documented integer. The locked
last-writer example can return exactly 1 or 2. The free/read and racing-write
examples always report a race. The failed-get read always reports unresolved
ordering. The three illegal captures are rejected before scheduling.
For the two examples with an infinite child, every observable run of
`mainExit` returns 7 and every observable run of `mainRaised` raises
exception 0. Each has both a terminating schedule and a single legal
schedule that starves main for every fuel budget. These
[starvation witnesses](Determinism/MainExit.lean) use a shared
[finite invariant](../Verification/Cyclic.lean).

## Extracted Cangjie

The [native test report](../../../docs/conformance/concurrency-litmus.md) links the
[seven generated programs](../../../generated/cangjie/concurrency), observed
results, and commands to reproduce the tests. To extract one program, run
`lake exe cjr --emit litmus_tickets_atomic tickets_atomic.cj` from the repository root.
