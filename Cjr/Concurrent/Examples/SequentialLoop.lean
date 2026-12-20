import Cjr.Concurrent.Examples.RaceFreedom

namespace Cjr.Concurrent.Examples

/-- `while (true) {}` with unit as the body of the empty block. -/
def sequentialLoop : Expr := .whileE (.val (.lit (.bool true))) unitExpr

private inductive LoopPhase where
  | loop | branch | sequence

private def LoopPhase.next : LoopPhase → LoopPhase
  | .loop => .branch
  | .branch => .sequence
  | .sequence => .loop

private def loopWorld (phase : LoopPhase) : World :=
  start (match phase with
    | .loop => sequentialLoop
    | .branch => .ifE (.val (.lit (.bool true))) (.seq unitExpr sequentialLoop) unitExpr
    | .sequence => .seq unitExpr sequentialLoop) Exceptions.Examples.initial

-- WhileS, IfTrueS, and SeqS respectively. No step adds a trace event.
private theorem checked_cycle (phase : LoopPhase) (history : List Race.Event) (tid : ThreadId) :
    checkedStep history tid (loopWorld phase) =
      if tid = ⟨0⟩ then some (.ok (loopWorld phase.next, history)) else none := by
  by_cases main : tid = ⟨0⟩
  · subst tid
    cases phase <;> rfl
  · have absent : (loopWorld phase).threads.lookup tid = none := by
      simp [loopWorld, start, FMap.lookup, main]
    have active : mainResult (loopWorld phase) = none := by cases phase <;> rfl
    simp [checkedStep, invalidAccess, step, active, absent, main]

private theorem prefix_in_cycle (steps : PrefixSteps first initial w h)
    (source : first = loopWorld phase) : ∃ current, w = loopWorld current ∧ h = initial := by
  induction steps generalizing phase with
  | refl => exact ⟨phase, source, rfl⟩
  | cons picked _ ih =>
    subst_vars
    rw [checked_cycle] at picked
    split at picked
    · obtain ⟨rfl, rfl⟩ := Prod.mk.inj (Except.ok.inj (Option.some.inj picked))
      exact ih rfl
    · contradiction

/-- Every finite execution prefix still has an accepted next step and no main result. -/
theorem sequentialLoop_progress
    (steps : PrefixSteps (start sequentialLoop Exceptions.Examples.initial) [] w h) :
    mainResult w = none ∧ ∃ next, checkedStep h ⟨0⟩ w = some (.ok (next, h)) := by
  obtain ⟨phase, rfl, _⟩ := prefix_in_cycle steps (phase := .loop) rfl
  exact ⟨by cases phase <;> rfl, loopWorld phase.next, (checked_cycle phase h ⟨0⟩).trans rfl⟩

theorem sequentialLoop_raceFree : RaceFree sequentialLoop := by
  intro w h tid err steps
  obtain ⟨phase, rfl, _⟩ := prefix_in_cycle steps (phase := .loop) rfl
  rw [checked_cycle]
  split <;> simp

end Cjr.Concurrent.Examples
