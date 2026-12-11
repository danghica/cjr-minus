import Scheduling.RuntimeLexer

namespace Scheduling.ICS
open Cjr

def splitFirst (separator : Nat) : Bytes → Option (Bytes × Bytes)
  | [] => none
  | x :: xs =>
    if x == separator then some ([], xs) else (splitFirst separator xs).map fun (a, b) => (x :: a, b)

def splitValue : Option (Bytes × Bytes) → Val
  | none => .struct [num 0, emptyStream, emptyStream]
  | some (a, b) => .struct [num 1, byteStream a, byteStream b]

private def splitFirstBody (args : Expr) : Expr :=
  let sep := Expr.structLoad args 0
  let reversed := Expr.structLoad args 1
  let bytes := Expr.structLoad args 2
  let head := Expr.structLoad bytes 1
  let tail := Expr.structLoad bytes 2
  .ifE (streamEmpty bytes) (.val (splitValue none))
    (.ifE (.binOp .eq head sep)
      (.struct [] [.val (num 1), reverseStreamCall reversed, tail])
      (.app (.var "splitFirst") (.struct [] [sep, streamCons head reversed, tail])))

private def splitFirstFn : Val :=
  .recE (some "splitFirst") (some "splitInput") (splitFirstBody (.var "splitInput"))

private def splitFromCall (delimiter before bytes : Expr) : Expr :=
  .app (.val splitFirstFn) (.struct [] [delimiter, before, bytes])

private theorem splitFrom_evaluates (separator : Nat) (before xs : Bytes) (sep : Code (num separator))
    (prefixCode : Code (byteStream before)) (input : Code (byteStream xs)) (s : State) :
    Evaluates (splitFromCall sep.expr prefixCode.expr input.expr) s
      (splitValue ((splitFirst separator xs).map fun (a,b) => (before.reverse ++ a,b))) s := by
  induction xs generalizing before sep with
  | nil =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (sep.correct s) (.struct_cons (prefixCode.correct s)
        (.struct_cons (input.correct s) (.struct_nil _ _))))
    let args := literal (.struct [num separator, byteStream before, byteStream []])
    let bytes := projectCode args 2 (v := byteStream []) rfl
    exact .if_true (streamEmpty_evaluates (fun b : Nat => num b) [] bytes s) (.value _ _)
  | cons x xs ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (sep.correct s) (.struct_cons (prefixCode.correct s)
        (.struct_cons (input.correct s) (.struct_nil _ _))))
    let args := literal (.struct [num separator, byteStream before, byteStream (x :: xs)])
    let delimiter := projectCode args 0 (v := num separator) rfl
    let seen := projectCode args 1 (v := byteStream before) rfl
    let stream := projectCode args 2 (v := byteStream (x :: xs)) rfl
    let head := projectCode stream 1 (v := num x) rfl
    let tail := projectCode stream 2 (v := byteStream xs) rfl
    apply Evaluates.if_false (streamEmpty_evaluates (fun b : Nat => num b) (x :: xs) stream s)
    by_cases h : x = separator
    · have equal : binOpEval .eq (num x) (num separator) = some (flag true) := by simp [binOpEval, h]
      apply Evaluates.if_true (.binop (head.correct s) (delimiter.correct s) equal)
      rw [show (splitFirst separator (x :: xs)).map (fun (a,b) => (before.reverse ++ a,b)) =
        some (before.reverse, xs) by simp [splitFirst, h]]
      exact .struct_cons (.value _ _)
        (.struct_cons (reverseStream_evaluates (fun b : Nat => num b) before seen s)
          (.struct_cons (tail.correct s) (.struct_nil _ _)))
    · have different : (x : Int) ≠ separator := by omega
      have equal : binOpEval .eq (num x) (num separator) = some (flag false) := by
        simp [binOpEval, beq_false_of_ne different]
      apply Evaluates.if_false (.binop (head.correct s) (delimiter.correct s) equal)
      let pushed : Code (byteStream (x :: before)) :=
        ⟨streamCons head.expr seen.expr, streamCons_evaluates (fun b : Nat => num b) head seen⟩
      have eqn : (splitFirst separator (x :: xs)).map (fun (a,b) => (before.reverse ++ a,b)) =
          (splitFirst separator xs).map (fun (a,b) => ((x :: before).reverse ++ a,b)) := by
        cases hs : splitFirst separator xs <;> simp [splitFirst, h, List.reverse_cons, List.append_assoc, hs]
      rw [eqn]
      exact ih (x :: before) delimiter pushed tail

def splitFirstCall (separator input : Expr) : Expr :=
  splitFromCall separator (.val emptyStream) input

/-- Split once, preserving all subsequent delimiters in the value. -/
theorem splitFirst_evaluates (sep : Nat) (xs : Bytes) (delimiter : Code (num sep))
    (input : Code (byteStream xs)) (s : State) :
    Evaluates (splitFirstCall delimiter.expr input.expr) s (splitValue (splitFirst sep xs)) s := by
  have h := splitFrom_evaluates sep [] xs delimiter (literal emptyStream) input s
  cases hs : splitFirst sep xs <;> simpa [hs] using h

end Scheduling.ICS
