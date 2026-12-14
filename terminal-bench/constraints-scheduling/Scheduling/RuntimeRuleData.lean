import Scheduling.RuntimeAttach

namespace Scheduling
open Cjr

private def dispatchValue (kind : Expr) : List (Nat × Expr) → Expr
  | [] => .val (.lit .unit)
  | (key, code) :: rest => .ifE (.binOp .eq kind (.val (num key))) code (dispatchValue kind rest)

private def pick (i : Nat) : List (Nat × Expr) → Expr
  | [] => .val (.lit .unit)
  | (key, code) :: rest => if i = key then code else pick i rest

private theorem dispatchValue_evaluates (i : Nat) (tag : Code (num i)) (table : List (Nat × Expr))
    (v : Val) (s : State) (code : Evaluates (pick i table) s v s) :
    Evaluates (dispatchValue tag.expr table) s v s := by
  induction table with
  | nil => exact code
  | cons x xs ih =>
    obtain ⟨key,body⟩ := x
    by_cases h : i = key
    · have test : binOpEval .eq (num i) (num key) = some (flag true) := by simp [binOpEval, h]
      exact .if_true (.binop (tag.correct s) (.value _ _) test) (by simpa [pick, h] using code)
    · have hne : (i : Int) ≠ key := by omega
      have test : binOpEval .eq (num i) (num key) = some (flag false) := by
        simp [binOpEval, beq_false_of_ne hne]
      exact .if_false (.binop (tag.correct s) (.value _ _) test) (ih (by simpa [pick, h] using code))

private theorem dispatchValue_subst (x : String) (v : Val) (kind : Expr) (table : List (Nat × Expr)) :
    subst x v (dispatchValue kind table) =
      dispatchValue (subst x v kind) (table.map fun (i,e) => (i,subst x v e)) := by
  induction table with
  | nil => rfl
  | cons p ps ih =>
    obtain ⟨i,e⟩ := p
    simpa [dispatchValue, subst, substitute, substituteVal] using ih

private def clockTable (ast minute duration recur : Expr) : List (Nat × Expr) :=
  let first := Expr.structLoad ast 1
  let second := Expr.structLoad ast 2
  let call := fun t => Expr.app recur (.struct [] [t, minute, duration])
  let inSeconds := fun t => Expr.binOp .mul t (.val (num 60))
  [(0, inSeconds minute), (1, inSeconds (.binOp .plus minute duration)),
   (2, inSeconds duration), (3, first),
   (4, .binOp .plus (call first) (call second)),
   (5, .binOp .div (call first) second), (6, .binOp .rem (call first) second)]

private def clockBody (args self : Expr) : Expr :=
  let ast := Expr.structLoad args 0
  dispatchValue (.structLoad ast 0)
    (clockTable ast (.structLoad args 1) (.structLoad args 2) self)

private def clockFn : Val :=
  .recE (some "readClock") (some "clockArgs") (clockBody (.var "clockArgs") (.var "readClock"))

def readClockCall (clock minute duration : Expr) : Expr :=
  .app (.val clockFn) (.struct [] [clock, minute, duration])

private theorem clockBody_subst (x : String) (v : Val) (args self : Expr) :
    subst x v (clockBody args self) = clockBody (subst x v args) (subst x v self) := by
  unfold clockBody
  rw [dispatchValue_subst]
  rfl

private def clockArgs (c : Clock) (slot : Slot) : List Val :=
  [clockValue c, num slot.minute, num slot.lengthMinutes]

private theorem clockApply (c : Clock) (slot : Slot) (clock : Code (clockValue c))
    (minute : Code (num slot.minute)) (duration : Code (num slot.lengthMinutes)) (s : State)
    (body : Evaluates (clockBody (.val (.struct (clockArgs c slot))) (.val clockFn)) s (num (c.read slot)) s) :
    Evaluates (readClockCall clock.expr minute.expr duration.expr) s (num (c.read slot)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (clock.correct s) (.struct_cons (minute.correct s)
      (.struct_cons (duration.correct s) (.struct_nil _ _))))
  simp only [substBinder, clockBody_subst]
  exact body

private theorem clockCase (c : Clock) (slot : Slot) (i : Nat) (vs : List Val)
    (eq : clockValue c = .struct vs) (key : vs[0]? = some (num i)) (s : State)
    (sub : Evaluates (pick i (clockTable (.structLoad (.val (.struct (clockArgs c slot))) 0)
      (.structLoad (.val (.struct (clockArgs c slot))) 1)
      (.structLoad (.val (.struct (clockArgs c slot))) 2) (.val clockFn))) s (num (c.read slot)) s) :
    Evaluates (clockBody (.val (.struct (clockArgs c slot))) (.val clockFn)) s (num (c.read slot)) s := by
  let args := literal (.struct (clockArgs c slot))
  let ast := projectCode args 0 (v := Val.struct vs) (by simpa [clockArgs] using eq)
  exact dispatchValue_evaluates i (projectCode ast 0 key) _ _ s sub

private theorem clockBody_evaluates (c : Clock) (slot : Slot) (s : State) :
    Evaluates (clockBody (.val (.struct (clockArgs c slot))) (.val clockFn)) s (num (c.read slot)) s := by
  induction c with
  | start =>
    apply clockCase .start slot 0 _ rfl rfl
    let args := literal (.struct (clockArgs .start slot))
    exact (times (projectCode args 1 (v := num slot.minute) rfl) (literal (num 60))).correct s
  | finish =>
    apply clockCase .finish slot 1 _ rfl rfl
    let args := literal (.struct (clockArgs .finish slot))
    let start := projectCode args 1 (v := num slot.minute) rfl
    let duration := projectCode args 2 (v := num slot.lengthMinutes) rfl
    exact (times (plus start duration) (literal (num 60))).correct s
  | duration =>
    apply clockCase .duration slot 2 _ rfl rfl
    let args := literal (.struct (clockArgs .duration slot))
    exact (times (projectCode args 2 (v := num slot.lengthMinutes) rfl) (literal (num 60))).correct s
  | const n =>
    apply clockCase (.const n) slot 3 _ rfl rfl
    let args := literal (.struct (clockArgs (.const n) slot))
    let ast := projectCode args 0 (v := clockValue (.const n)) rfl
    exact (projectCode ast 1 (v := num n) rfl).correct s
  | add a b ha hb =>
    apply clockCase (.add a b) slot 4 _ rfl rfl
    let args := literal (.struct (clockArgs (.add a b) slot))
    let ast := projectCode args 0 (v := clockValue (.add a b)) rfl
    let m := projectCode args 1 (v := num slot.minute) rfl
    let d := projectCode args 2 (v := num slot.lengthMinutes) rfl
    have left := clockApply a slot (projectCode ast 1 rfl) m d s ha
    have right := clockApply b slot (projectCode ast 2 rfl) m d s hb
    exact .binop left right (by simp [binOpEval, Clock.read])
  | divBy a n positive ha =>
    apply clockCase (.divBy a n positive) slot 5 _ rfl rfl
    let args := literal (.struct (clockArgs (.divBy a n positive) slot))
    let ast := projectCode args 0 (v := clockValue (.divBy a n positive)) rfl
    let m := projectCode args 1 (v := num slot.minute) rfl
    let d := projectCode args 2 (v := num slot.lengthMinutes) rfl
    let divisor := projectCode ast 2 (v := num n) rfl
    have left := clockApply a slot (projectCode ast 1 rfl) m d s ha
    exact .binop left (divisor.correct s) (by simp [binOpEval, Clock.read, Nat.ne_of_gt positive])
  | modBy a n positive ha =>
    apply clockCase (.modBy a n positive) slot 6 _ rfl rfl
    let args := literal (.struct (clockArgs (.modBy a n positive) slot))
    let ast := projectCode args 0 (v := clockValue (.modBy a n positive)) rfl
    let m := projectCode args 1 (v := num slot.minute) rfl
    let d := projectCode args 2 (v := num slot.lengthMinutes) rfl
    let divisor := projectCode ast 2 (v := num n) rfl
    have left := clockApply a slot (projectCode ast 1 rfl) m d s ha
    exact .binop left (divisor.correct s) (by
      simp [binOpEval, Clock.read, Nat.ne_of_gt positive, Int.tmod_eq_emod_of_nonneg (Int.natCast_nonneg _)])

theorem readClock_evaluates (c : Clock) (slot : Slot) (clock : Code (clockValue c))
    (minute : Code (num slot.minute)) (duration : Code (num slot.lengthMinutes)) (s : State) :
    Evaluates (readClockCall clock.expr minute.expr duration.expr) s (num (c.read slot)) s :=
  clockApply c slot clock minute duration s (clockBody_evaluates c slot s)

private def ruleTable (ast minute duration recur : Expr) : List (Nat × Expr) :=
  let a := Expr.structLoad ast 1
  let b := Expr.structLoad ast 2
  let read := fun c => readClockCall c minute duration
  let test := fun r => Expr.app recur (.struct [] [r, minute, duration])
  let yes := Expr.val (flag true)
  let no := Expr.val (flag false)
  [(0, .binOp .le (read a) (read b)), (1, yes), (2, no),
   (3, .ifE (test a) (test b) no), (4, .ifE (test a) yes (test b)), (5, .ifE (test a) no yes)]

private def ruleBody (args self : Expr) : Expr :=
  let ast := Expr.structLoad args 0
  dispatchValue (.structLoad ast 0)
    (ruleTable ast (.structLoad args 1) (.structLoad args 2) self)

private def ruleFn : Val :=
  .recE (some "holdsRule") (some "ruleArgs") (ruleBody (.var "ruleArgs") (.var "holdsRule"))

def holdsRuleCall (rule minute duration : Expr) : Expr :=
  .app (.val ruleFn) (.struct [] [rule, minute, duration])

private theorem ruleBody_replaceSelf (args : Expr) :
    subst "holdsRule" ruleFn (ruleBody args (.var "holdsRule")) =
      ruleBody (subst "holdsRule" ruleFn args) (.val ruleFn) := by
  unfold ruleBody
  rw [dispatchValue_subst]
  rfl

private theorem ruleBody_replaceArgs (v : Val) :
    subst "ruleArgs" v (ruleBody (.var "ruleArgs") (.val ruleFn)) =
      ruleBody (.val v) (.val ruleFn) := by
  unfold ruleBody
  rw [dispatchValue_subst]
  rfl

private def ruleArgs (r : Rule) (slot : Slot) : List Val :=
  [ruleValue r, num slot.minute, num slot.lengthMinutes]

private theorem ruleApply (r : Rule) (slot : Slot) (rule : Code (ruleValue r))
    (minute : Code (num slot.minute)) (duration : Code (num slot.lengthMinutes)) (s : State)
    (body : Evaluates (ruleBody (.val (.struct (ruleArgs r slot))) (.val ruleFn)) s (flag (r.holds slot)) s) :
    Evaluates (holdsRuleCall rule.expr minute.expr duration.expr) s (flag (r.holds slot)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (rule.correct s) (.struct_cons (minute.correct s)
      (.struct_cons (duration.correct s) (.struct_nil _ _))))
  change Evaluates (subst "ruleArgs" (.struct (ruleArgs r slot))
    (subst "holdsRule" ruleFn (ruleBody (.var "ruleArgs") (.var "holdsRule")))) s _ s
  rw [ruleBody_replaceSelf]
  change Evaluates (subst "ruleArgs" (.struct (ruleArgs r slot))
    (ruleBody (.var "ruleArgs") (.val ruleFn))) s _ s
  rw [ruleBody_replaceArgs]
  exact body

private theorem ruleCase (r : Rule) (slot : Slot) (i : Nat) (vs : List Val)
    (eq : ruleValue r = .struct vs) (key : vs[0]? = some (num i)) (s : State)
    (sub : Evaluates (pick i (ruleTable (.structLoad (.val (.struct (ruleArgs r slot))) 0)
      (.structLoad (.val (.struct (ruleArgs r slot))) 1)
      (.structLoad (.val (.struct (ruleArgs r slot))) 2) (.val ruleFn))) s (flag (r.holds slot)) s) :
    Evaluates (ruleBody (.val (.struct (ruleArgs r slot))) (.val ruleFn)) s (flag (r.holds slot)) s := by
  let args := literal (.struct (ruleArgs r slot))
  let ast := projectCode args 0 (v := Val.struct vs) (by simpa [ruleArgs] using eq)
  exact dispatchValue_evaluates i (projectCode ast 0 key) _ _ s sub

private theorem ruleBody_evaluates (r : Rule) (slot : Slot) (s : State) :
    Evaluates (ruleBody (.val (.struct (ruleArgs r slot))) (.val ruleFn)) s (flag (r.holds slot)) s := by
  induction r with
  | le a b =>
    apply ruleCase (.le a b) slot 0 _ rfl rfl
    let args := literal (.struct (ruleArgs (.le a b) slot))
    let ast := projectCode args 0 (v := ruleValue (.le a b)) rfl
    let m := projectCode args 1 (v := num slot.minute) rfl
    let d := projectCode args 2 (v := num slot.lengthMinutes) rfl
    have left := readClock_evaluates a slot (projectCode ast 1 rfl) m d s
    have right := readClock_evaluates b slot (projectCode ast 2 rfl) m d s
    exact .binop left right (by simp [binOpEval, Rule.holds])
  | yes => exact ruleCase .yes slot 1 _ rfl rfl s (.value _ _)
  | no => exact ruleCase .no slot 2 _ rfl rfl s (.value _ _)
  | and a b ha hb =>
    apply ruleCase (.and a b) slot 3 _ rfl rfl
    let args := literal (.struct (ruleArgs (.and a b) slot))
    let ast := projectCode args 0 (v := ruleValue (.and a b)) rfl
    let m := projectCode args 1 (v := num slot.minute) rfl
    let d := projectCode args 2 (v := num slot.lengthMinutes) rfl
    have left := ruleApply a slot (projectCode ast 1 rfl) m d s ha
    have right := ruleApply b slot (projectCode ast 2 rfl) m d s hb
    cases h : a.holds slot
    · simp only [Rule.holds, h, Bool.false_and]
      exact .if_false (h ▸ left) (.value _ _)
    · simp only [Rule.holds, h, Bool.true_and]
      exact .if_true (h ▸ left) right
  | or a b ha hb =>
    apply ruleCase (.or a b) slot 4 _ rfl rfl
    let args := literal (.struct (ruleArgs (.or a b) slot))
    let ast := projectCode args 0 (v := ruleValue (.or a b)) rfl
    let m := projectCode args 1 (v := num slot.minute) rfl
    let d := projectCode args 2 (v := num slot.lengthMinutes) rfl
    have left := ruleApply a slot (projectCode ast 1 rfl) m d s ha
    have right := ruleApply b slot (projectCode ast 2 rfl) m d s hb
    cases h : a.holds slot
    · simp only [Rule.holds, h, Bool.false_or]
      exact .if_false (h ▸ left) right
    · simp only [Rule.holds, h, Bool.true_or]
      exact .if_true (h ▸ left) (.value _ _)
  | neg a ha =>
    apply ruleCase (.neg a) slot 5 _ rfl rfl
    let args := literal (.struct (ruleArgs (.neg a) slot))
    let ast := projectCode args 0 (v := ruleValue (.neg a)) rfl
    let m := projectCode args 1 (v := num slot.minute) rfl
    let d := projectCode args 2 (v := num slot.lengthMinutes) rfl
    have test := ruleApply a slot (projectCode ast 1 rfl) m d s ha
    cases h : a.holds slot
    · simp only [Rule.holds, h, Bool.not_false]
      exact .if_false (h ▸ test) (.value _ _)
    · simp only [Rule.holds, h, Bool.not_true]
      exact .if_true (h ▸ test) (.value _ _)

/-- The shape and constants of the rule are runtime data. This evaluator
uses one fixed CJR program for every rule and time slot. -/
theorem holdsRule_evaluates (r : Rule) (slot : Slot) (rule : Code (ruleValue r))
    (minute : Code (num slot.minute)) (duration : Code (num slot.lengthMinutes)) (s : State) :
    Evaluates (holdsRuleCall rule.expr minute.expr duration.expr) s (flag (r.holds slot)) s :=
  ruleApply r slot rule minute duration s (ruleBody_evaluates r slot s)

end Scheduling
