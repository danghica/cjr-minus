import Scheduling.Kernel

namespace Scheduling
open Cjr

/-- A tagged, immutable stream. Inspecting the tag precedes either field
access. The representation can carry bytes or structured items. -/
def streamValue (encode : α → Val) : List α → Val
  | [] => .struct [num 0, .lit .unit, .lit .unit]
  | a :: rest => .struct [num 1, encode a, streamValue encode rest]

private def streamValueTR (encode : α → Val) (xs : List α) : Val :=
  xs.foldr (fun a rest => .struct [num 1, encode a, rest])
    (.struct [num 0, .lit .unit, .lit .unit])

@[csimp] private theorem streamValue_compiled : @streamValue = @streamValueTR := by
  funext α encode xs
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    simp only [streamValueTR, List.foldr_cons, streamValue, ih]

theorem substitute_streamValue (x : String) (v : Val) (encode : α → Val)
    (h : ∀ a, substituteVal x (.immutable v) (encode a) = encode a) (xs : List α) :
    substituteVal x (.immutable v) (streamValue encode xs) = streamValue encode xs := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [streamValue, substituteVal, substituteVals, h, ih]

def projectCode {vs : List Val} {v : Val} (source : Code (.struct vs)) (i : Nat)
    (h : vs[i]? = some v) : Code v :=
  ⟨.structLoad source.expr i, fun s =>
    steps_trans (steps_under (.structLoadCtx i) (source.correct s))
      (Evaluates.struct_field vs h s)⟩

private def foldBody (args : Expr) : Expr :=
  let next := Expr.structLoad args 0
  let acc := Expr.structLoad args 1
  let xs := Expr.structLoad args 2
  .ifE (.binOp .eq (.structLoad xs 0) (.val (num 0))) acc
    (.app (.var "foldStream") (.struct []
      [next, .app next (.struct [] [acc, .structLoad xs 1]), .structLoad xs 2]))

def foldStreamFn : Val :=
  .recE (some "foldStream") (some "foldArgs") (foldBody (.var "foldArgs"))

def foldStreamCall (fn initial stream : Expr) : Expr :=
  .app (.val foldStreamFn) (.struct [] [fn, initial, stream])

/-- The CJR program reads each runtime item, calls the supplied transition,
and carries the resulting accumulator forward. Neither the caller nor the
extractor needs to run a transition in advance. -/
theorem foldStream_evaluates {A B : Type} (encodeAcc : A → Val) (encodeItem : B → Val)
    (update : A → B → A) (fn : Val)
    (step : ∀ a b (state : Code (encodeAcc a)) (item : Code (encodeItem b)) s,
      Evaluates (.app (.val fn) (.struct [] [state.expr, item.expr])) s (encodeAcc (update a b)) s)
    (initial : A) (items : List B) (next : Code fn) (acc : Code (encodeAcc initial))
    (source : Code (streamValue encodeItem items)) (s : State) :
    Evaluates (foldStreamCall next.expr acc.expr source.expr) s
      (encodeAcc (items.foldl update initial)) s := by
  induction items generalizing initial next acc with
  | nil =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (next.correct s) (.struct_cons (acc.correct s)
        (.struct_cons (source.correct s) (.struct_nil _ _))))
    let args := literal (.struct [fn, encodeAcc initial, streamValue encodeItem []])
    let base := projectCode args 1 (v := encodeAcc initial) rfl
    let stream := projectCode args 2 (v := streamValue encodeItem []) rfl
    let ended := projectCode stream 0 (v := num 0) rfl
    exact .if_true (.binop (ended.correct s) (.value _ _) rfl) (base.correct s)
  | cons item items ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (next.correct s) (.struct_cons (acc.correct s)
        (.struct_cons (source.correct s) (.struct_nil _ _))))
    let args := literal (.struct [fn, encodeAcc initial, streamValue encodeItem (item :: items)])
    let callback := projectCode args 0 (v := fn) rfl
    let state := projectCode args 1 (v := encodeAcc initial) rfl
    let stream := projectCode args 2 (v := streamValue encodeItem (item :: items)) rfl
    let more := projectCode stream 0 (v := num 1) rfl
    let head := projectCode stream 1 (v := encodeItem item) rfl
    let rest := projectCode stream 2 (v := streamValue encodeItem items) rfl
    let advanced : Code (encodeAcc (update initial item)) :=
      ⟨.app callback.expr (.struct [] [state.expr, head.expr]), fun s =>
        steps_trans (steps_under (.appL _) (callback.correct s)) (step initial item state head s)⟩
    apply Evaluates.if_false (.binop (more.correct s) (.value _ _) rfl)
    exact ih (update initial item) callback advanced rest

def emptyStream : Val := .struct [num 0, .lit .unit, .lit .unit]

def streamCons (head tail : Expr) : Expr := .struct [] [.val (num 1), head, tail]

theorem streamCons_evaluates {α : Type} (encode : α → Val) {a : α} {xs : List α}
    (head : Code (encode a)) (tail : Code (streamValue encode xs)) (s : State) :
    Evaluates (streamCons head.expr tail.expr) s (streamValue encode (a :: xs)) s :=
  .struct_cons (.value _ _) (.struct_cons (head.correct s) (.struct_cons (tail.correct s) (.struct_nil _ _)))

private def prependStep : Val :=
  let args := Expr.var "prependArgs"
  .recE none (some "prependArgs") (streamCons (.structLoad args 1) (.structLoad args 0))

private theorem prependStep_evaluates {α : Type} (encode : α → Val) (xs : List α) (a : α)
    (acc : Code (streamValue encode xs)) (item : Code (encode a)) (s : State) :
    Evaluates (.app (.val prependStep) (.struct [] [acc.expr, item.expr]))
      s (streamValue encode (a :: xs)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [streamValue encode xs, encode a])
  exact streamCons_evaluates encode (projectCode args 1 rfl) (projectCode args 0 rfl) s

def reverseOntoCall (xs tail : Expr) : Expr :=
  foldStreamCall (.val prependStep) tail xs

private theorem reverse_fold {α : Type} (xs tail : List α) :
    xs.foldl (fun acc a => a :: acc) tail = xs.reverse ++ tail := by
  induction xs generalizing tail with
  | nil => rfl
  | cons a xs ih => simp [ih, List.append_assoc]

theorem reverseOnto_evaluates {α : Type} (encode : α → Val) (xs tail : List α)
    (source : Code (streamValue encode xs)) (acc : Code (streamValue encode tail)) (s : State) :
    Evaluates (reverseOntoCall source.expr acc.expr) s (streamValue encode (xs.reverse ++ tail)) s := by
  have h := foldStream_evaluates (streamValue encode) encode (fun acc a => a :: acc)
    prependStep (prependStep_evaluates encode) tail xs (literal prependStep) acc source s
  exact reverse_fold xs tail ▸ h

def reverseStreamCall (xs : Expr) : Expr := reverseOntoCall xs (.val emptyStream)

theorem reverseStream_evaluates {α : Type} (encode : α → Val) (xs : List α)
    (source : Code (streamValue encode xs)) (s : State) :
    Evaluates (reverseStreamCall source.expr) s (streamValue encode xs.reverse) s := by
  simpa only [List.append_nil] using reverseOnto_evaluates encode xs [] source (literal emptyStream) s

def appendStreamCall (xs ys : Expr) : Expr :=
  reverseOntoCall (reverseStreamCall xs) ys

theorem appendStream_evaluates {α : Type} (encode : α → Val) (xs ys : List α)
    (left : Code (streamValue encode xs)) (right : Code (streamValue encode ys)) (s : State) :
    Evaluates (appendStreamCall left.expr right.expr) s (streamValue encode (xs ++ ys)) s := by
  let reversed : Code (streamValue encode xs.reverse) :=
    ⟨reverseStreamCall left.expr, reverseStream_evaluates encode xs left⟩
  simpa only [List.reverse_reverse] using reverseOnto_evaluates encode xs.reverse ys reversed right s

def decodeStream (decode : Val → Option α) : Val → Option (List α)
  | .struct [.lit (.int 0), _, _] => some []
  | .struct [.lit (.int 1), head, tail] => return (← decode head) :: (← decodeStream decode tail)
  | _ => none

theorem decode_stream {α : Type} (encode : α → Val) (decode : Val → Option α)
    (h : ∀ a, decode (encode a) = some a) (xs : List α) :
    decodeStream decode (streamValue encode xs) = some xs := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [streamValue, decodeStream, h, ih]

def streamEmpty (xs : Expr) : Expr := .binOp .eq (.structLoad xs 0) (.val (num 0))

theorem streamEmpty_evaluates {α : Type} (encode : α → Val) (xs : List α)
    (source : Code (streamValue encode xs)) (s : State) :
    Evaluates (streamEmpty source.expr) s (flag xs.isEmpty) s := by
  cases xs with
  | nil => exact .binop ((projectCode source 0 (v := num 0) rfl).correct s) (.value _ _) rfl
  | cons => exact .binop ((projectCode source 0 (v := num 1) rfl).correct s) (.value _ _) rfl

private def headOrFn : Val :=
  let args := Expr.var "streamHeadArgs"
  let xs := Expr.structLoad args 0
  .recE none (some "streamHeadArgs")
    (.ifE (streamEmpty xs) (.structLoad args 1) (.structLoad xs 1))

def headOrCall (xs fallback : Expr) : Expr := .app (.val headOrFn) (.struct [] [xs, fallback])

theorem headOr_evaluates {α : Type} (encode : α → Val) (xs : List α) (fallback : α)
    (source : Code (streamValue encode xs)) (defaultItem : Code (encode fallback)) (s : State) :
    Evaluates (headOrCall source.expr defaultItem.expr) s (encode (xs.headD fallback)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (source.correct s) (.struct_cons (defaultItem.correct s) (.struct_nil _ _)))
  let args := literal (.struct [streamValue encode xs, encode fallback])
  let stream := projectCode args 0 (v := streamValue encode xs) rfl
  cases xs with
  | nil => exact .if_true (streamEmpty_evaluates encode [] stream s) ((projectCode args 1 rfl).correct s)
  | cons a xs =>
    exact .if_false (streamEmpty_evaluates encode (a :: xs) stream s) ((projectCode stream 1 rfl).correct s)

/-- Equality of two number streams. It is also the string comparison for
streams of UTF-8 octets. -/
private def equalNumbersBody (args : Expr) : Expr :=
  let a := Expr.structLoad args 0
  let b := Expr.structLoad args 1
  .ifE (streamEmpty a) (streamEmpty b)
    (.ifE (streamEmpty b) (.val (flag false))
      (.ifE (.binOp .eq (.structLoad a 1) (.structLoad b 1))
        (.app (.var "equalNumbers") (.struct [] [.structLoad a 2, .structLoad b 2]))
        (.val (flag false))))

private def equalNumbersFn : Val :=
  .recE (some "equalNumbers") (some "equalNumbersArgs") (equalNumbersBody (.var "equalNumbersArgs"))

def equalNumbersCall (a b : Expr) : Expr :=
  .app (.val equalNumbersFn) (.struct [] [a,b])

theorem equalNumbers_evaluates (as bs : List Nat) (left : Code (streamValue (fun n : Nat => num n) as))
    (right : Code (streamValue (fun n : Nat => num n) bs)) (s : State) :
    Evaluates (equalNumbersCall left.expr right.expr) s (flag (as == bs)) s := by
  let enc := fun n : Nat => num n
  induction as generalizing bs with
  | nil =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (left.correct s) (.struct_cons (right.correct s) (.struct_nil _ _)))
    let args := literal (.struct [streamValue enc [], streamValue enc bs])
    let a := projectCode args 0 (v := streamValue enc []) rfl
    let b := projectCode args 1 (v := streamValue enc bs) rfl
    apply Evaluates.if_true (streamEmpty_evaluates enc [] a s)
    cases bs <;> exact streamEmpty_evaluates enc _ b s
  | cons x xs ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (left.correct s) (.struct_cons (right.correct s) (.struct_nil _ _)))
    let args := literal (.struct [streamValue enc (x :: xs), streamValue enc bs])
    let a := projectCode args 0 (v := streamValue enc (x :: xs)) rfl
    let b := projectCode args 1 (v := streamValue enc bs) rfl
    apply Evaluates.if_false (streamEmpty_evaluates enc (x :: xs) a s)
    cases bs with
    | nil => exact .if_true (streamEmpty_evaluates enc [] b s) (.value _ _)
    | cons y ys =>
      apply Evaluates.if_false (streamEmpty_evaluates enc (y :: ys) b s)
      let ax := projectCode a 1 (v := num x) rfl
      let headB := projectCode b 1 (v := num y) rfl
      let restA := projectCode a 2 (v := streamValue enc xs) rfl
      let restB := projectCode b 2 (v := streamValue enc ys) rfl
      by_cases h : x = y
      · have test : binOpEval .eq (num x) (num y) = some (flag true) := by simp [binOpEval, h]
        rw [show (x :: xs == y :: ys) = (xs == ys) by simp [h]]
        exact .if_true (.binop (ax.correct s) (headB.correct s) test) (ih ys restA restB)
      · have hne : (x : Int) ≠ y := by omega
        have test : binOpEval .eq (num x) (num y) = some (flag false) := by
          simp [binOpEval, beq_false_of_ne hne]
        rw [show (x :: xs == y :: ys) = false by simp [h]]
        exact .if_false (.binop (ax.correct s) (headB.correct s) test) (.value _ _)

end Scheduling
