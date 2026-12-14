import Cjr.Cangjie.ByteArtifact

namespace AsyncTasks
open Cjr Cjr.Cangjie.ByteArtifact

def workers (jobs limit : Nat) := min jobs limit
def workerExpr (jobs limit : Nat) : Expr :=
  .ifE (.binOp .le (int jobs) (int limit)) (int jobs) (int limit)

theorem worker_count (jobs limit : Nat) (s : State) :
    Evaluates (workerExpr jobs limit) s (.lit (.int (workers jobs limit : Nat))) s := by
  by_cases h : jobs ≤ limit
  · rw [workers, Nat.min_eq_left h]
    exact .if_true (.binop (.value _ _) (.value _ _) (by simp [binOpEval]; omega)) (.value _ _)
  · rw [workers, Nat.min_eq_right (by omega)]
    exact .if_false (.binop (.value _ _) (.value _ _) (by simp [binOpEval]; omega)) (.value _ _)

/-- One awaited job per worker. A worker may take another job only while the
group is open. Cancelling the group preserves the jobs that must clean up. -/
structure Group where
  queued : Nat
  active : Nat
  cleaned : Nat
  cancelled : Bool

inductive Transition (width : Nat) : Group → Group → Prop where
  | start (g : Group) (open_ : g.cancelled = false) (queued : 0 < g.queued)
      (slot : g.active < width) : Transition width g {g with queued := g.queued - 1, active := g.active + 1}
  | finish (g : Group) (active : 0 < g.active) :
      Transition width g {g with active := g.active - 1, cleaned := g.cleaned + 1}
  | cancel (g : Group) : Transition width g {g with cancelled := true}

theorem concurrency_bound (jobs limit : Nat) {a b : Group} (h : a.active ≤ workers jobs limit)
    (step : Transition (workers jobs limit) a b) : b.active ≤ limit := by
  have hw : workers jobs limit ≤ limit := Nat.min_le_right _ _
  cases step <;> simp at * <;> omega

theorem cancellation_leaves_jobs_queued {width : Nat} {a b : Group} (h : a.cancelled = true)
    (step : Transition width a b) : b.cancelled = true ∧ b.queued = a.queued := by
  cases step <;> simp_all

theorem cleanup_accounts_for_each_started_job {width : Nat} {a b : Group} (h : a.cancelled = true)
    (step : Transition width a b) : b.active + b.cleaned = a.active + a.cleaned := by
  cases step <;> simp_all <;> omega

/-- TaskGroup provides the external cancellation and join operation; the Python
runner delivers keyboard interruption as cancellation of the main coroutine. -/
def source := include_str "run.py.inc"
def bytes := source.toUTF8.data.toList

theorem emitted_run_tasks (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end AsyncTasks
