import Cjr.Execution

namespace Cjr

private theorem step_stackAssign {l : Loc} {s : State} {old : Val} (v : Val)
    (live : s.stack.lookup ⟨l⟩ = some old) :
    Step (.stackAssign (.val (.lit (.stack l))) (.val v)) s unitExpr
      {s with stack := s.stack.insert ⟨l⟩ v} := by
  let updated := {s with stack := s.stack.insert ⟨l⟩ v}
  have head : baseStep (.stackAssign (.val (.lit (.stack l))) (.val v)) s =
      some (unitExpr, updated) := by
    change (s.stack.lookup ⟨l⟩).bind (fun _ => some (unitExpr, updated)) = _
    rw [live]
    rfl
  simp only [Step, step, decompose, head]
  rfl

private theorem constantPropagation_join (x : String) (l : Loc) (k : Int)
    {s : State} {old : Val} (live : s.stack.lookup ⟨l⟩ = some old) :
    let final := {s with stack := s.stack.insert ⟨l⟩ (.lit (.int (k + 1)))}
    Steps (substVar x l (.seq (.assign x (.val (.lit (.int k))))
      (.assign x (.binOp .plus (.var x) (.val (.lit (.int 1))))))) s unitExpr final ∧
    Steps (substVar x l (.assign x (.val (.lit (.int (k + 1)))))) s unitExpr final := by
  let addr : Expr := .val (.lit (.stack l))
  let value : Expr := .val (.lit (.int k))
  let one : Expr := .val (.lit (.int 1))
  let sum : Expr := .val (.lit (.int (k + 1)))
  let rhs : Expr := .binOp .plus (.stackLoad addr) one
  let increment := Expr.stackAssign addr rhs
  let afterFirst := {s with stack := s.stack.insert ⟨l⟩ (.lit (.int k))}
  let final := {s with stack := s.stack.insert ⟨l⟩ (.lit (.int (k + 1)))}
  have writeFirst : Step (.stackAssign addr value) s unitExpr afterFirst :=
    step_stackAssign (.lit (.int k)) live
  have next : Step (.seq unitExpr increment) afterFirst increment afterFirst := rfl
  have lookup : afterFirst.stack.lookup ⟨l⟩ = some (.lit (.int k)) :=
    FMap.lookup_insert s.stack ⟨l⟩ (.lit (.int k))
  have readHead : baseStep (.stackLoad addr) afterFirst = some (value, afterFirst) := by
    change (afterFirst.stack.lookup ⟨l⟩).bind (fun v => some (Expr.val v, afterFirst)) = _
    rw [lookup]
    rfl
  have read : Step (.stackLoad addr) afterFirst value afterFirst := by
    change (baseStep (.stackLoad addr) afterFirst).bind
      (fun p => some (fill [] p.1, p.2)) = _
    rw [readHead]
    rfl
  have add : Step (.binOp .plus value one) afterFirst sum afterFirst := rfl
  have writeLast : Step (.stackAssign addr sum) afterFirst unitExpr final := by
    simpa only [afterFirst, final, FMap.insert_shadow] using
      (step_stackAssign (.lit (.int (k + 1))) lookup)
  have writeFolded : Step (.stackAssign addr sum) s unitExpr final :=
    step_stackAssign (.lit (.int (k + 1))) live
  have readRhs := step_under (.stackAssignR (.lit (.stack l)))
    (step_under (.binOpL .plus one) read)
  have addRhs := step_under (.stackAssignR (.lit (.stack l))) add
  simp only [substVar, substitute, substituteVal, beq_self_eq_true, ↓reduceIte, replacementExpr]
  exact ⟨.cons (step_under (.seqCtx increment) writeFirst)
    (.cons next (.cons readRhs (.cons addRhs (steps_one writeLast)))), steps_one writeFolded⟩

/-- For an already-bound mutable local, `x = k; x = x + 1` and `x = k + 1`
have the same observations in every sequential evaluation context. -/
theorem constantPropagation (x : String) (l : Loc) (k : Int)
    {s : State} {old : Val} (live : s.stack.lookup ⟨l⟩ = some old) :
    ObservationallyEquivalent
      (substVar x l (.seq (.assign x (.val (.lit (.int k))))
        (.assign x (.binOp .plus (.var x) (.val (.lit (.int 1)))))))
      (substVar x l (.assign x (.val (.lit (.int (k + 1)))))) s := by
  obtain ⟨left, right⟩ := constantPropagation_join x l k live
  exact observationallyEquivalent_of_join left right

/-- The same rewrite under the source-level local binder, with any code that
follows the fragment inside the scope of `x`. -/
theorem constantPropagation_boundLocal (x : String) (init : Val) (k : Int)
    (continuation : Expr) (s : State) :
    ObservationallyEquivalent
      (.varBind x (.val init) (.seq (.seq (.assign x (.val (.lit (.int k))))
        (.assign x (.binOp .plus (.var x) (.val (.lit (.int 1)))))) continuation))
      (.varBind x (.val init) (.seq (.assign x (.val (.lit (.int (k + 1))))) continuation)) s := by
  let l := s.next
  let allocated := {s with stack := s.stack.insert ⟨l⟩ init, next := l + 1}
  let rest := substVar x l continuation
  have live : allocated.stack.lookup ⟨l⟩ = some init := by simp [allocated]
  obtain ⟨left, right⟩ := constantPropagation_join x l k live
  exact observationallyEquivalent_of_join
    (.cons (by rfl) (steps_under (.popCtx ⟨l⟩) (steps_under (.seqCtx rest) left)))
    (.cons (by rfl) (steps_under (.popCtx ⟨l⟩) (steps_under (.seqCtx rest) right)))

end Cjr
