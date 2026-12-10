import Scheduling.Search

namespace Scheduling
open Cjr

private abbrev Config := Expr × State
private def Next (next current : Config) := Step current.1 current.2 next.1 next.2

private theorem accessible {e s f t} (h : Steps e s f t) (terminal : step f t = none) :
    Acc Next (e,s) := by
  induction h with
  | refl =>
    apply Acc.intro
    intro ⟨e',s'⟩ hs
    change step _ _ = some _ at hs
    rw [terminal] at hs
    contradiction
  | cons hs _ ih =>
    apply Acc.intro
    intro ⟨e',s'⟩ hn
    obtain ⟨rfl,rfl⟩ := step_deterministic hs hn
    exact ih terminal

private abbrev Terminating := { c : Config // Acc Next c }

private theorem lifted {c} (a : Acc Next c) :
    Acc (fun y x : Terminating => Next y.val x.val) ⟨c,a⟩ := by
  induction a with
  | intro c h ih =>
    exact Acc.intro _ fun ⟨d,_⟩ hd => ih d hd

private instance : WellFoundedRelation Terminating where
  rel y x := Next y.val x.val
  wf := ⟨fun c => lifted c.property⟩

/-- The termination witness is erased. Execution follows actual CJR steps. -/
private def execute (c : Terminating) : Option Val :=
  match toVal c.val.1 with
  | some v => some v
  | none => match hs : step c.val.1 c.val.2 with
    | none => none
    | some next =>
      have hn : Next next c.val := by cases next; exact hs
      execute ⟨next, c.property.inv hn⟩
termination_by c
decreasing_by exact hn

private theorem execute_correct {e s f t v} (h : Steps e s f t) (hf : f = .val v)
    (acc : Acc Next (e,s)) : execute ⟨(e,s), acc⟩ = some v := by
  induction h with
  | refl =>
    subst_vars
    rw [execute]
    rfl
  | cons hs rest ih =>
    rw [execute]
    simp only [step_nonvalue hs]
    split <;> rename_i he
    · unfold Step at hs
      rw [he] at hs
      contradiction
    · unfold Step at hs
      rw [hs] at he
      cases he
      apply ih hf

/-- Evaluate a segment with the small-step interpreter, obtaining a value that
can be substituted into the next segment by compositional evaluation. -/
def interpret {v : Val} (c : Code v) : Val :=
  (execute ⟨(c.expr, stateInit), accessible (c.correct stateInit) (value_stuck _ _)⟩).getD (.lit .unit)

theorem interpret_correct {v : Val} (c : Code v) : interpret c = v := by
  simp [interpret, execute_correct (c.correct stateInit) rfl]

/-- Replace a completed subexpression by the value the interpreter returned. -/
def evaluated {v : Val} (c : Code v) : Code v where
  expr := .val (interpret c)
  correct s := by rw [interpret_correct]; exact Evaluates.value _ s

private def accumulate (q : Request) (done : List Nat)
    (prior : Code (tag (minimum (done.filterMap q.candidate)))) :
    (todo : List Nat) → Code (tag (minimum ((todo.reverse ++ done).filterMap q.candidate)))
  | [] => prior
  | m :: todo => by
    have c := evaluated (best (candidateCode q m) prior)
    have eqn : better (q.candidate m) (minimum (done.filterMap q.candidate)) =
        minimum ((m :: done).filterMap q.candidate) := by
      cases h : q.candidate m with
      | none => cases hh : minimum (done.filterMap q.candidate) <;> simp [h, hh, better]
      | some v => simp [h, minimum]
    simpa only [List.reverse_cons,List.append_assoc,List.singleton_append] using
      accumulate q (m :: done) (eqn ▸ c) todo

def searchBlocks (q : Request) (ms : List Nat) : Code (tag (minimum (ms.filterMap q.candidate))) := by
  simpa only [List.reverse_reverse,List.append_nil] using accumulate q [] (literal (tag none)) ms.reverse

def runSearch (q : Request) : Option Nat :=
  match interpret (searchBlocks q q.grid) with
  | .lit (.int (.ofNat k)) => some (k % (q.endMinute + 1))
  | _ => none

theorem runSearch_eq (q : Request) :
    runSearch q = (solution q).map (· % (q.endMinute + 1)) := by
  unfold runSearch
  rw [interpret_correct]
  change (match tag (solution q) with | .lit (.int (.ofNat k)) => _ | _ => _) = _
  cases solution q <;> rfl

end Scheduling
