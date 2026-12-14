import Scheduling.RuntimeFold

namespace Scheduling
open Cjr

private def splitStreamValue (encode : α → Val) (before after : List α) : Val :=
  .struct [streamValue encode before, streamValue encode after]

private def splitStreamBody (args : Expr) : Expr :=
  let bound := Expr.structLoad args 0
  let before := Expr.structLoad args 1
  let rest := Expr.structLoad args 2
  let result := Expr.struct [] [reverseStreamCall before, rest]
  .ifE (.binOp .eq bound (.val (num 0))) result
    (.ifE (streamEmpty rest) result
      (.app (.var "sliceStream") (.struct []
        [.binOp .minus bound (.val (num 1)), streamCons (.structLoad rest 1) before, .structLoad rest 2])))

private def sliceStreamFn : Val :=
  .recE (some "sliceStream") (some "sliceArgs") (splitStreamBody (.var "sliceArgs"))

private def sliceFromCall (bound before after : Expr) : Expr :=
  .app (.val sliceStreamFn) (.struct [] [bound,before,after])

private theorem sliceFrom_evaluates {α : Type} (encode : α → Val) (n : Nat) (before xs : List α)
    (bound : Code (num n)) (left : Code (streamValue encode before)) (right : Code (streamValue encode xs))
    (s : State) :
    Evaluates (sliceFromCall bound.expr left.expr right.expr) s
      (splitStreamValue encode (before.reverse ++ xs.take n) (xs.drop n)) s := by
  induction n generalizing before xs with
  | zero =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (bound.correct s) (.struct_cons (left.correct s) (.struct_cons (right.correct s) (.struct_nil _ _))))
    let args := literal (.struct [num 0, streamValue encode before, streamValue encode xs])
    let count := projectCode args 0 (v := num 0) rfl
    let prior := projectCode args 1 (v := streamValue encode before) rfl
    let rest := projectCode args 2 (v := streamValue encode xs) rfl
    simp only [List.take_zero, List.append_nil, List.drop_zero]
    exact .if_true (.binop (count.correct s) (.value _ _) rfl)
      (.struct_cons (reverseStream_evaluates encode before prior s) (.struct_cons (rest.correct s) (.struct_nil _ _)))
  | succ n ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (bound.correct s) (.struct_cons (left.correct s) (.struct_cons (right.correct s) (.struct_nil _ _))))
    let args := literal (.struct [num (n+1 : Nat), streamValue encode before, streamValue encode xs])
    let count := projectCode args 0 (v := num (n+1 : Nat)) rfl
    let prior := projectCode args 1 (v := streamValue encode before) rfl
    let rest := projectCode args 2 (v := streamValue encode xs) rfl
    have h : binOpEval .eq (num (n+1 : Nat)) (num 0) = some (flag false) := by
      have ne : (n : Int) + 1 ≠ 0 := by omega
      simp [binOpEval, ne]
    apply Evaluates.if_false (.binop (count.correct s) (.value _ _) h)
    cases xs with
    | nil =>
      simp only [List.take_nil, List.append_nil, List.drop_nil]
      exact .if_true (streamEmpty_evaluates encode [] rest s)
        (.struct_cons (reverseStream_evaluates encode before prior s) (.struct_cons (rest.correct s) (.struct_nil _ _)))
    | cons x xs =>
      apply Evaluates.if_false (streamEmpty_evaluates encode (x :: xs) rest s)
      let item := projectCode rest 1 (v := encode x) rfl
      let tail := projectCode rest 2 (v := streamValue encode xs) rfl
      let new : Code (streamValue encode (x :: before)) :=
        ⟨streamCons item.expr prior.expr, streamCons_evaluates encode item prior⟩
      let remaining : Code (num n) := op .minus count (literal (num 1)) (by simp [binOpEval])
      rw [show before.reverse ++ (x :: xs).take (n+1) = (x :: before).reverse ++ xs.take n by
        simp [List.reverse_cons, List.append_assoc], List.drop_succ_cons]
      exact ih (x :: before) xs remaining new tail

def sliceCall (n input : Expr) : Expr := sliceFromCall n (.val emptyStream) input

theorem slice_evaluates {α : Type} (encode : α → Val) (n : Nat) (xs : List α) (bound : Code (num n))
    (input : Code (streamValue encode xs)) (s : State) :
    Evaluates (sliceCall bound.expr input.expr) s (splitStreamValue encode (xs.take n) (xs.drop n)) s := by
  simpa using sliceFrom_evaluates encode n [] xs bound (literal emptyStream) input s

def sliceCode {α : Type} (encode : α → Val) (n : Nat) (xs : List α) (bound : Code (num n))
    (input : Code (streamValue encode xs)) :
    Code (.struct [streamValue encode (xs.take n), streamValue encode (xs.drop n)]) :=
  ⟨sliceCall bound.expr input.expr, slice_evaluates encode n xs bound input⟩

def skipStreamCall (n input : Expr) : Expr := .structLoad (sliceCall n input) 1

theorem skipStream_evaluates {α : Type} (encode : α → Val) (n : Nat) (xs : List α) (bound : Code (num n))
    (input : Code (streamValue encode xs)) (s : State) :
    Evaluates (skipStreamCall bound.expr input.expr) s (streamValue encode (xs.drop n)) s :=
  (projectCode (sliceCode encode n xs bound input) 1 rfl).correct s

end Scheduling
