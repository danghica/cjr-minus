import Scheduling.RuntimeLexer
import Scheduling.RuntimeUTC
import Scheduling.RuntimeSlice
import Scheduling.Writer

namespace Scheduling.ICS
open Cjr

private def digitBody (args : Expr) : Expr :=
  let width := Expr.structLoad args 0
  let value := Expr.structLoad args 1
  let tail := Expr.structLoad args 2
  .ifE (.binOp .le (.val (num 1)) width)
    (.app (.var "writeDigits") (.struct []
      [.binOp .minus width (.val (num 1)), .binOp .div value (.val (num 10)),
       streamCons (.binOp .plus (.val (num 48)) (.binOp .rem value (.val (num 10)))) tail]))
    tail

private def digitFn : Val := .recE (some "writeDigits") (some "writeDigitArgs") (digitBody (.var "writeDigitArgs"))

def writeDigitsCall (width value tail : Expr) : Expr :=
  .app (.val digitFn) (.struct [] [width, value, tail])

theorem writeDigits_evaluates (w n : Nat) (xs : Bytes) (width : Code (num w)) (value : Code (num n))
    (tail : Code (byteStream xs)) (s : State) :
    Evaluates (writeDigitsCall width.expr value.expr tail.expr) s (byteStream (UTC.digits w n ++ xs)) s := by
  induction w generalizing n xs with
  | zero =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (width.correct s) (.struct_cons (value.correct s) (.struct_cons (tail.correct s) (.struct_nil _ _))))
    let args := literal (.struct [num 0, num n, byteStream xs])
    let len := projectCode args 0 (v := num 0) rfl
    let suffix := projectCode args 2 (v := byteStream xs) rfl
    exact .if_false (.binop (.value _ _) (len.correct s) rfl) (suffix.correct s)
  | succ w ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (width.correct s) (.struct_cons (value.correct s) (.struct_cons (tail.correct s) (.struct_nil _ _))))
    let args := literal (.struct [num (w+1 : Nat), num n, byteStream xs])
    let len := projectCode args 0 (v := num (w+1 : Nat)) rfl
    let val := projectCode args 1 (v := num n) rfl
    let suffix := projectCode args 2 (v := byteStream xs) rfl
    have test : binOpEval .le (num 1) (num (w+1 : Nat)) = some (flag true) := by simp [binOpEval]; omega
    apply Evaluates.if_true (.binop (.value _ _) (len.correct s) test)
    let remaining : Code (num w) := op .minus len (literal (num 1)) (by simp [binOpEval])
    let quotient : Code (num (n / 10 : Nat)) := op .div val (literal (num 10)) rfl
    let digit : Code (num (n % 10 : Nat)) := op .rem val (literal (num 10)) rfl
    let byte := plus (literal (num 48)) digit
    let next : Code (byteStream ((48+n%10) :: xs)) :=
      ⟨streamCons byte.expr suffix.expr, streamCons_evaluates (fun b : Nat => num b) byte suffix⟩
    rw [show UTC.digits (w+1) n ++ xs = UTC.digits w (n/10) ++ (48+n%10) :: xs by
      simp [UTC.digits, List.append_assoc]]
    exact ih (n/10) ((48+n%10) :: xs) remaining quotient next

private def writeUtcBody (args : Expr) : Expr :=
  let f := Expr.structLoad args 0
  let write := fun (size i : Nat) rest => writeDigitsCall (.val (num size)) (.structLoad f i) rest
  let s := write 2 6 (streamCons (.val (num 90)) (.structLoad args 1))
  let n := write 2 5 s
  let h := write 2 4 n
  let d := write 2 3 (streamCons (.val (num 84)) h)
  let m := write 2 2 d
  write 4 1 m

private def writeUtcFn : Val := .recE none (some "writeUtc") (writeUtcBody (.var "writeUtc"))

def writeUtcCall (fields tail : Expr) : Expr := .app (.val writeUtcFn) (.struct [] [fields, tail])

/-- Format runtime Gregorian date fields as the exact UTC content bytes
used by the calendar writer, leaving the supplied suffix in place. -/
theorem writeUtc_evaluates (f : UTC.Fields) (xs : Bytes) (date : Code (UTC.fieldsValue (some f)))
    (tail : Code (byteStream xs)) (s : State) :
    Evaluates (writeUtcCall date.expr tail.expr) s (byteStream (f.bytes ++ xs)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (date.correct s) (.struct_cons (tail.correct s) (.struct_nil _ _)))
  let args := literal (.struct [UTC.fieldsValue (some f), byteStream xs])
  let fields := projectCode args 0 (v := UTC.fieldsValue (some f)) rfl
  let suffix := projectCode args 1 (v := byteStream xs) rfl
  let withMark (b : Nat) {ys : Bytes} (source : Code (byteStream ys)) : Code (byteStream (b :: ys)) :=
    ⟨streamCons (.val (num b)) source.expr, streamCons_evaluates (fun n : Nat => num n) (literal (num b)) source⟩
  let write (w n : Nat) {ys : Bytes} (value : Code (num n)) (rest : Code (byteStream ys)) :
      Code (byteStream (UTC.digits w n ++ ys)) :=
    ⟨writeDigitsCall (.val (num w)) value.expr rest.expr,
      writeDigits_evaluates w n ys (literal (num w)) value rest⟩
  let ss := write 2 f.second (projectCode fields 6 rfl) (withMark 90 suffix)
  let mm := write 2 f.minute (projectCode fields 5 rfl) ss
  let hh := write 2 f.hour (projectCode fields 4 rfl) mm
  let dd := write 2 f.day (projectCode fields 3 rfl) (withMark 84 hh)
  let mo := write 2 f.month (projectCode fields 2 rfl) dd
  let yy := write 4 f.year (projectCode fields 1 rfl) mo
  rw [show f.bytes ++ xs = UTC.digits 4 f.year ++ UTC.digits 2 f.month ++
      UTC.digits 2 f.day ++ [84] ++ UTC.digits 2 f.hour ++ UTC.digits 2 f.minute ++
      UTC.digits 2 f.second ++ [90] ++ xs by rfl]
  simp only [List.append_assoc, List.singleton_append]
  exact yy.correct s

private abbrev byteValue (n : Nat) : Val := num n

private def followingByte (i : Nat) (line : Expr) : Expr :=
  headOrCall (skipStreamCall (.val (num i)) line) (.val (num 0))

private def needsBacktrack (i : Nat) (line : Expr) : Expr :=
  let byte := followingByte i line
  .ifE (.binOp .le (.val (num 128)) byte)
    (.ifE (.binOp .le (.val (num 192)) byte) (.val (flag false)) (.val (flag true)))
    (.val (flag false))

private theorem needsBacktrack_evaluates (xs : Bytes) (i : Nat) (line : Code (byteStream xs)) (s : State) :
    Evaluates (needsBacktrack i line.expr) s (flag (continuation xs[i]?)) s := by
  let suffix : Code (byteStream (xs.drop i)) :=
    ⟨skipStreamCall (.val (num i)) line.expr, skipStream_evaluates byteValue i xs (literal (num i)) line⟩
  let byte := xs[i]?.getD 0
  let atByte : Code (num byte) :=
    ⟨followingByte i line.expr, fun s => by
      have h (xs : Bytes) : xs.headD 0 = xs.head?.getD 0 := by cases xs <;> rfl
      simpa only [h, List.head?_drop, byte] using
        headOr_evaluates byteValue (xs.drop i) 0 suffix (literal (num 0)) s⟩
  have low := (leq (literal (num 128)) atByte).correct s
  have high := (leq (literal (num 192)) atByte).correct s
  have eqn : continuation xs[i]? = (decide (128 ≤ byte) && decide (byte < 192)) := by
    dsimp only [byte]
    cases xs[i]? <;> rfl
  rw [eqn]
  by_cases hl : 128 ≤ byte
  · have h : (128 : Int) ≤ byte := by omega
    simp only [hl, decide_true, Bool.true_and]
    apply Evaluates.if_true (by simpa only [h, decide_true] using low)
    by_cases hh : byte < 192
    · have h : ¬(192 : Int) ≤ byte := by omega
      simp only [hh, decide_true]
      exact .if_false (by simpa only [decide_eq_false h] using high) (.value _ _)
    · have h : (192 : Int) ≤ byte := by omega
      simp only [decide_eq_false hh]
      exact .if_true (by simpa only [h, decide_true] using high) (.value _ _)
  · have h : ¬(128 : Int) ≤ byte := by omega
    simp only [decide_eq_false hl, Bool.false_and]
    exact .if_false (by simpa only [decide_eq_false h] using low) (.value _ _)

private def cutAtCall (line : Expr) : Expr :=
  .ifE (needsBacktrack 74 line)
    (.ifE (needsBacktrack 73 line)
      (.ifE (needsBacktrack 72 line) (.val (num 71)) (.val (num 72))) (.val (num 73)))
    (.val (num 74))

private theorem cutAt_evaluates (xs : Bytes) (line : Code (byteStream xs)) (s : State) :
    Evaluates (cutAtCall line.expr) s (num (cutAt xs)) s := by
  have at74 := needsBacktrack_evaluates xs 74 line s
  have at73 := needsBacktrack_evaluates xs 73 line s
  have at72 := needsBacktrack_evaluates xs 72 line s
  unfold cutAt
  cases h74 : continuation xs[74]? with
  | false => exact .if_false (h74 ▸ at74) (.value _ _)
  | true =>
    apply Evaluates.if_true (h74 ▸ at74)
    cases h73 : continuation xs[73]? with
    | false => exact .if_false (h73 ▸ at73) (.value _ _)
    | true =>
      apply Evaluates.if_true (h73 ▸ at73)
      cases h72 : continuation xs[72]? with
      | false => exact .if_false (h72 ▸ at72) (.value _ _)
      | true => exact .if_true (h72 ▸ at72) (.value _ _)

private def chunkStepFn : Val :=
  let args := Expr.var "chunkStep"
  let parts := Expr.structLoad args 0
  .recE none (some "chunkStep")
    (streamCons (.structLoad parts 0) (.app (.structLoad args 1) (.structLoad parts 1)))

private def chunksFn : Val :=
  let line := Expr.var "chunkBytes"
  .recE (some "chunkLine") (some "chunkBytes")
    (.ifE (streamEmpty (skipStreamCall (.val (num 74)) line))
      (streamCons line (.val emptyStream))
      (.app (.val chunkStepFn) (.struct [] [sliceCall (cutAtCall line) line, .var "chunkLine"])))

def chunksCall (line : Expr) : Expr := .app (.val chunksFn) line

theorem chunks_evaluates (xs : Bytes) (input : Code (byteStream xs)) (s : State) :
    Evaluates (chunksCall input.expr) s (lineStream (chunks xs)) s := by
  apply Evaluates.app (.value _ _) (input.correct s)
  let bytes := literal (byteStream xs)
  let extra : Code (byteStream (xs.drop 74)) :=
    ⟨skipStreamCall (.val (num 74)) bytes.expr, skipStream_evaluates byteValue 74 xs (literal (num 74)) bytes⟩
  have test := streamEmpty_evaluates byteValue (xs.drop 74) extra s
  by_cases short : xs.length ≤ 74
  · have empty : (xs.drop 74).isEmpty = true := List.isEmpty_iff.mpr (List.drop_eq_nil_of_le short)
    rw [chunks, if_pos short]
    exact .if_true (empty ▸ test) (streamCons_evaluates byteStream (xs := []) bytes (literal emptyStream) s)
  · have nonempty : (xs.drop 74).isEmpty = false := by
      cases h : (xs.drop 74).isEmpty
      · rfl
      · exact False.elim (short (List.drop_eq_nil_iff.mp (List.isEmpty_iff.mp h)))
    apply Evaluates.if_false (nonempty ▸ test)
    let n := cutAt xs
    let bound : Code (num n) := ⟨cutAtCall bytes.expr, cutAt_evaluates xs bytes⟩
    let sliced := sliceCode byteValue n xs bound bytes
    apply Evaluates.app (.value _ _)
      (.struct_cons (sliced.correct s) (.struct_cons (.value _ _) (.struct_nil _ _)))
    let args := literal (.struct [.struct [byteStream (xs.take n), byteStream (xs.drop n)], chunksFn])
    let both := projectCode args 0 (v := .struct [byteStream (xs.take n), byteStream (xs.drop n)]) rfl
    let front := projectCode both 0 (v := byteStream (xs.take n)) rfl
    let after := projectCode both 1 (v := byteStream (xs.drop n)) rfl
    let more := projectCode args 1 (v := chunksFn) rfl
    let tail : Code (lineStream (chunks (xs.drop n))) :=
      ⟨.app more.expr after.expr, fun s =>
        steps_trans (steps_under (.appL _) (more.correct s)) (chunks_evaluates (xs.drop n) after s)⟩
    rw [chunks, if_neg short]
    exact streamCons_evaluates byteStream front tail s
termination_by xs.length
decreasing_by have := cut_bounds xs; simp; omega

private def continuationLineFn : Val :=
  let args := Expr.var "continuationLine"
  let rest := Expr.structLoad args 0
  let part := Expr.structLoad args 1
  .recE none (some "continuationLine")
    (streamCons (.val (num 32)) (appendStreamCall part (appendStreamCall (.val (byteStream crlf)) rest)))

private theorem continuationLine_evaluates (xs part : Bytes) (tail : Code (byteStream xs))
    (front : Code (byteStream part)) (s : State) :
    Evaluates (.app (.val continuationLineFn) (.struct [] [tail.expr, front.expr])) s
      (byteStream ([32] ++ part ++ crlf ++ xs)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (tail.correct s) (.struct_cons (front.correct s) (.struct_nil _ _)))
  let args := literal (.struct [byteStream xs, byteStream part])
  let rest := projectCode args 0 (v := byteStream xs) rfl
  let row := projectCode args 1 (v := byteStream part) rfl
  let ending : Code (byteStream (crlf ++ xs)) :=
    ⟨appendStreamCall (.val (byteStream crlf)) rest.expr,
      appendStream_evaluates byteValue crlf xs (literal (byteStream crlf)) rest⟩
  let wire : Code (byteStream (part ++ (crlf ++ xs))) :=
    ⟨appendStreamCall row.expr ending.expr, appendStream_evaluates byteValue part (crlf ++ xs) row ending⟩
  simp only [List.append_assoc, List.singleton_append]
  exact streamCons_evaluates byteValue (literal (num 32)) wire s

private def continuationLinesCall (parts : Expr) : Expr :=
  foldStreamCall (.val continuationLineFn) (.val emptyStream) (reverseStreamCall parts)

private theorem continuationLines_evaluates (parts : List Bytes) (input : Code (lineStream parts)) (s : State) :
    Evaluates (continuationLinesCall input.expr) s (byteStream (parts.flatMap fun part => [32] ++ part ++ crlf)) s := by
  let rev : Code (lineStream parts.reverse) :=
    ⟨reverseStreamCall input.expr, reverseStream_evaluates byteStream parts input⟩
  have h (ps : List Bytes) (tail : Bytes) :
      ps.foldr (fun part acc => [32] ++ part ++ crlf ++ acc) tail =
        ps.flatMap (fun part => [32] ++ part ++ crlf) ++ tail := by
    induction ps with
    | nil => rfl
    | cons p ps ih => rw [List.foldr_cons, ih]; simp [List.append_assoc]
  simpa only [List.foldl_reverse, h, List.append_nil] using
    foldStream_evaluates byteStream byteStream (fun rest part => [32] ++ part ++ crlf ++ rest)
      continuationLineFn continuationLine_evaluates [] parts.reverse
      (literal continuationLineFn) (literal emptyStream) rev s

private def physicalLineFn : Val :=
  let parts := Expr.var "writePhysical"
  .recE none (some "writePhysical")
    (.ifE (streamEmpty parts) (.val emptyStream)
      (appendStreamCall (.structLoad parts 1)
        (appendStreamCall (.val (byteStream crlf)) (continuationLinesCall (.structLoad parts 2)))))

private theorem physicalLine_evaluates (parts : List Bytes) (input : Code (lineStream parts)) (s : State) :
    Evaluates (.app (.val physicalLineFn) input.expr) s (byteStream (physicalLine parts)) s := by
  apply Evaluates.app (.value _ _) (input.correct s)
  let bytes := literal (lineStream parts)
  have empty := streamEmpty_evaluates byteStream parts bytes s
  cases parts with
  | nil => exact .if_true empty (.value _ _)
  | cons p ps =>
    apply Evaluates.if_false empty
    let head := projectCode bytes 1 (v := byteStream p) rfl
    let rest := projectCode bytes 2 (v := lineStream ps) rfl
    let continued := ps.flatMap fun part => [32] ++ part ++ crlf
    let wire : Code (byteStream continued) := ⟨continuationLinesCall rest.expr, continuationLines_evaluates ps rest⟩
    let ending : Code (byteStream (crlf ++ continued)) :=
      ⟨appendStreamCall (.val (byteStream crlf)) wire.expr,
        appendStream_evaluates byteValue crlf continued (literal (byteStream crlf)) wire⟩
    simp only [physicalLine, List.append_assoc]
    exact appendStream_evaluates byteValue p (crlf ++ continued) head ending s

def foldLineCall (input : Expr) : Expr := .app (.val physicalLineFn) (chunksCall input)

theorem foldLine_evaluates (xs : Bytes) (input : Code (byteStream xs)) (s : State) :
    Evaluates (foldLineCall input.expr) s (byteStream (physicalLine (chunks xs))) s :=
  physicalLine_evaluates (chunks xs) ⟨chunksCall input.expr, chunks_evaluates xs input⟩ s

end Scheduling.ICS
