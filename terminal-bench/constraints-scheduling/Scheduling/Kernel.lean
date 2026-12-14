import Cjr.Execution

/-! Closed CJR expressions with compositional, state-preserving evaluation proofs.
The indices are specifications. The interpreter runs the expression field. -/
namespace Scheduling
open Cjr

structure Code (v : Val) where
  expr : Expr
  correct (s : State) : Evaluates expr s v s

abbrev num (i : Int) := Val.lit (.int i)
abbrev flag (b : Bool) := Val.lit (.bool b)

def literal (v : Val) : Code v := ⟨.val v, Evaluates.value v⟩
def op {v w out : Val} (o : BinOp) (a : Code v) (b : Code w)
    (h : binOpEval o v w = some out) : Code out :=
  ⟨.binOp o a.expr b.expr, fun s => Evaluates.binop (a.correct s) (b.correct s) h⟩

def plus {a b : Nat} (x : Code (num a)) (y : Code (num b)) : Code (num (a+b : Nat)) :=
  op .plus x y (by simp [binOpEval, num])

def times {a b : Nat} (x : Code (num a)) (y : Code (num b)) : Code (num (a*b : Nat)) :=
  op .mul x y (by simp [binOpEval, num])

def leq {a b : Int} (x : Code (num a)) (y : Code (num b)) : Code (flag (decide (a ≤ b))) :=
  op .le x y rfl

def branch {p : Bool} {v w : Val} (c : Code (flag p)) (a : Code v) (b : Code w) :
    Code (if p then v else w) :=
  ⟨.ifE c.expr a.expr b.expr, fun s => by
    cases p
    · exact Evaluates.if_false (c.correct s) (b.correct s)
    · exact Evaluates.if_true (c.correct s) (a.correct s)⟩

/-- A missing candidate uses -1. Valid keys are nonnegative. -/
def tag : Option Nat → Val
  | none => num (-1)
  | some k => num k

def better : Option Nat → Option Nat → Option Nat
  | none, b => b
  | a, none => a
  | some a, some b => some (min a b)

private def bestBody (a b : Expr) : Expr :=
  let zero := Expr.val (num 0)
  .ifE (.binOp .le zero a)
    (.ifE (.binOp .le zero b) (.ifE (.binOp .le a b) a b) a) b

/-- Bind once so comparing two search results never duplicates either computation. -/
def bestFn : Val :=
  let pair := Expr.var "pair"
  .recE none (some "pair") (bestBody (.structLoad pair 0) (.structLoad pair 1))

private theorem bestBody_correct (a b : Option Nat) (s : State) :
    let p := Expr.val (.struct [tag a, tag b])
    Evaluates (bestBody (.structLoad p 0) (.structLoad p 1)) s (tag (better a b)) s := by
  dsimp only
  let x := Evaluates.struct_field [tag a, tag b] (i := 0) (by rfl) s
  let y := Evaluates.struct_field [tag a, tag b] (i := 1) (by rfl) s
  cases a with
  | none =>
    cases b <;> exact Evaluates.if_false (Evaluates.binop (Evaluates.value _ _) x rfl) y
  | some a =>
    apply Evaluates.if_true (Evaluates.binop (Evaluates.value _ _) x
      (show binOpEval .le (num 0) (tag (some a)) = some (flag true) by simp [binOpEval, tag, num, flag]))
    cases b with
    | none => exact Evaluates.if_false (Evaluates.binop (Evaluates.value _ _) y rfl) x
    | some b =>
      apply Evaluates.if_true (Evaluates.binop (Evaluates.value _ _) y
        (show binOpEval .le (num 0) (tag (some b)) = some (flag true) by simp [binOpEval, tag, num, flag]))
      by_cases h : a ≤ b
      · simp only [better, Nat.min_eq_left h]
        exact Evaluates.if_true (Evaluates.binop x y (by simp [binOpEval, tag, num, h])) x
      · simp only [better, Nat.min_eq_right (by omega : b ≤ a)]
        exact Evaluates.if_false (Evaluates.binop x y (by simp [binOpEval, tag, num, h])) y

theorem best_evaluates {a b : Option Nat} {x y : Expr} {s : State}
    (hx : Evaluates x s (tag a) s) (hy : Evaluates y s (tag b) s) :
    Evaluates (.app (.val bestFn) (.struct [] [x, y])) s (tag (better a b)) s := by
  apply Evaluates.app (Evaluates.value _ _)
    (Evaluates.struct_cons hx (Evaluates.struct_cons hy (Evaluates.struct_nil _ _)))
  exact bestBody_correct a b s

def best {a b : Option Nat} (x : Code (tag a)) (y : Code (tag b)) : Code (tag (better a b)) where
  expr := .app (.val bestFn) (.struct [] [x.expr, y.expr])
  correct s := best_evaluates (x.correct s) (y.correct s)

end Scheduling
