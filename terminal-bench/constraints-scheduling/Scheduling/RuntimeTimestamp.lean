import Scheduling.RuntimeUTC
import Scheduling.RuntimeLexer

namespace Scheduling.ICS
open Cjr

private def parsed (encode : α → Val) : Option (α × Bytes) → Val
  | none => .struct [num 0, .lit .unit, emptyStream]
  | some (value, rest) => .struct [num 1, encode value, byteStream rest]

private def parseSuccess (value rest : Expr) : Expr := .struct [] [.val (num 1), value, rest]

private theorem parseSuccess_evaluates {α : Type} (encode : α → Val) (a : α) (xs : Bytes)
    (value : Code (encode a)) (rest : Code (byteStream xs)) (s : State) :
    Evaluates (parseSuccess value.expr rest.expr) s (parsed encode (some (a, xs))) s :=
  .struct_cons (.value _ _) (.struct_cons (value.correct s) (.struct_cons (rest.correct s) (.struct_nil _ _)))

private def readDigit (acc : Nat) (xs : Bytes) : Option (Nat × Bytes) :=
  match xs with
  | [] => none
  | x :: xs => if 48 ≤ x && x ≤ 57 then some (acc*10+(x-48), xs) else none

private def readDigitFn : Val :=
  let args := Expr.var "digitArgs"
  let xs := Expr.structLoad args 1
  let x := Expr.structLoad xs 1
  let failure := Expr.val (parsed (fun n : Nat => num n) none)
  .recE none (some "digitArgs")
    (.ifE (streamEmpty xs) failure
      (.ifE (.binOp .and (.binOp .le (.val (num 48)) x) (.binOp .le x (.val (num 57))))
        (parseSuccess
          (.binOp .plus (.binOp .mul (.structLoad args 0) (.val (num 10))) (.binOp .minus x (.val (num 48))))
          (.structLoad xs 2))
        failure))

private abbrev natValue (n : Nat) : Val := num n

private theorem readDigit_evaluates (a : Nat) (xs : Bytes) (acc : Code (num a))
    (input : Code (byteStream xs)) (s : State) :
    Evaluates (.app (.val readDigitFn) (.struct [] [acc.expr, input.expr])) s
      (parsed natValue (readDigit a xs)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (input.correct s) (.struct_nil _ _)))
  let args := literal (.struct [num a, byteStream xs])
  let old := projectCode args 0 (v := num a) rfl
  let stream := projectCode args 1 (v := byteStream xs) rfl
  cases xs with
  | nil => exact .if_true (streamEmpty_evaluates natValue [] stream s) (.value _ _)
  | cons x xs =>
    apply Evaluates.if_false (streamEmpty_evaluates natValue (x :: xs) stream s)
    let digit := projectCode stream 1 (v := num x) rfl
    let tail := projectCode stream 2 (v := byteStream xs) rfl
    have test : Evaluates
        (.binOp .and (.binOp .le (.val (num 48)) digit.expr) (.binOp .le digit.expr (.val (num 57))))
        s (flag (decide (48 ≤ x) && decide (x ≤ 57))) s := by
      have left := (leq (literal (num 48)) digit).correct s
      have right := (leq digit (literal (num 57))).correct s
      have lo : (48 : Int) ≤ (x : Int) ↔ 48 ≤ x := by omega
      have hi : (x : Int) ≤ 57 ↔ x ≤ 57 := by omega
      exact .binop left right (by simp [binOpEval, lo, hi])
    cases h : decide (48 ≤ x) && decide (x ≤ 57) with
    | false =>
      rw [show readDigit a (x :: xs) = none by simp only [readDigit, h, Bool.false_eq_true, ↓reduceIte]]
      exact .if_false (h ▸ test) (.value _ _)
    | true =>
      rw [show readDigit a (x :: xs) = some (a*10+(x-48), xs) by simp only [readDigit, h, ↓reduceIte]]
      have low : 48 ≤ x := by simp at h; omega
      let d : Code (num (x-48 : Nat)) :=
        op .minus digit (literal (num 48)) (by simp [binOpEval, Int.ofNat_sub low])
      let total := plus (times old (literal (num 10))) d
      exact .if_true (h ▸ test) (parseSuccess_evaluates natValue _ xs total tail s)

private def readDigits : Nat → Nat → Bytes → Option (Nat × Bytes)
  | 0, a, xs => some (a,xs)
  | k+1, a, xs => (readDigit a xs).bind fun (n,rest) => readDigits k n rest

private def parseTag (input : Expr) : Expr :=
  .binOp .eq (.structLoad input 0) (.val (num 0))

private theorem parseTag_evaluates {α : Type} (encode : α → Val) (a : Option (α × Bytes))
    (source : Code (parsed encode a)) (s : State) :
    Evaluates (parseTag source.expr) s (flag a.isNone) s := by
  cases a with
  | none =>
    exact .binop ((projectCode source 0 (v := num 0) rfl).correct s) (.value _ _) rfl
  | some p =>
    obtain ⟨x, xs⟩ := p
    exact .binop ((projectCode source 0 (v := num 1) rfl).correct s) (.value _ _) rfl

private def digitLoopBody (args : Expr) : Expr :=
  let count := Expr.structLoad args 0
  let result := Expr.structLoad args 1
  .ifE (parseTag result) result
    (.ifE (.binOp .le (.val (num 1)) count)
      (.app (.var "digitLoop") (.struct []
        [.binOp .minus count (.val (num 1)),
         .app (.val readDigitFn) (.struct [] [.structLoad result 1, .structLoad result 2])]))
      result)

private def digitLoopFn : Val :=
  .recE (some "digitLoop") (some "digitLoopArgs") (digitLoopBody (.var "digitLoopArgs"))

private def digitLoopCall (count result : Expr) : Expr :=
  .app (.val digitLoopFn) (.struct [] [count, result])

private theorem digitLoop_evaluates (k : Nat) (a : Option (Nat × Bytes)) (count : Code (num k))
    (result : Code (parsed natValue a)) (s : State) :
    Evaluates (digitLoopCall count.expr result.expr) s
      (parsed natValue (a.bind fun (n,xs) => readDigits k n xs)) s := by
  induction k generalizing a with
  | zero =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (count.correct s) (.struct_cons (result.correct s) (.struct_nil _ _)))
    let args := literal (.struct [num 0, parsed natValue a])
    let len := projectCode args 0 (v := num 0) rfl
    let res := projectCode args 1 (v := parsed natValue a) rfl
    have test := parseTag_evaluates natValue a res s
    cases a with
    | none => exact .if_true test (res.correct s)
    | some p =>
      obtain ⟨n,xs⟩ := p
      exact .if_false test (.if_false (.binop (.value _ _) (len.correct s) rfl) (res.correct s))
  | succ k ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (count.correct s) (.struct_cons (result.correct s) (.struct_nil _ _)))
    let args := literal (.struct [num (k+1 : Nat), parsed natValue a])
    let len := projectCode args 0 (v := num (k+1 : Nat)) rfl
    let res := projectCode args 1 (v := parsed natValue a) rfl
    have test := parseTag_evaluates natValue a res s
    cases a with
    | none => exact .if_true test (res.correct s)
    | some p =>
      obtain ⟨n,xs⟩ := p
      apply Evaluates.if_false test
      have nonzero : binOpEval .le (num 1) (num (k+1 : Nat)) = some (flag true) := by
        simp [binOpEval]; omega
      apply Evaluates.if_true (.binop (.value _ _) (len.correct s) nonzero)
      let remaining : Code (num k) :=
        op .minus len (literal (num 1)) (by simp [binOpEval])
      let old := projectCode res 1 (v := num n) rfl
      let stream := projectCode res 2 (v := byteStream xs) rfl
      let next : Code (parsed natValue (readDigit n xs)) :=
        ⟨.app (.val readDigitFn) (.struct [] [old.expr, stream.expr]), readDigit_evaluates n xs old stream⟩
      exact ih _ remaining next

private def digitsCall (k : Expr) (input : Expr) : Expr :=
  digitLoopCall k (parseSuccess (.val (num 0)) input)

private theorem digits_evaluates (k : Nat) (xs : Bytes) (input : Code (byteStream xs)) (s : State) :
    Evaluates (digitsCall (.val (num k)) input.expr) s (parsed natValue (readDigits k 0 xs)) s := by
  let initial : Code (parsed natValue (some (0,xs))) :=
    ⟨parseSuccess (.val (num 0)) input.expr, parseSuccess_evaluates natValue 0 xs (literal (num 0)) input⟩
  exact digitLoop_evaluates k (some (0,xs)) (literal (num k)) initial s

private theorem readDigits_spec (xs : Bytes) (k acc : Nat) :
    readDigits k acc xs =
      if k ≤ xs.length && (xs.take k).all (fun x => 48 ≤ x && x ≤ 57) then
        some ((xs.take k).foldl (fun a b => a*10+(b-48)) acc, xs.drop k)
      else none := by
  induction k generalizing acc xs with
  | zero => simp [readDigits]
  | succ k ih =>
    cases xs with
    | nil => simp [readDigits, readDigit]
    | cons x xs =>
      simp only [readDigits, readDigit, List.length_cons, Nat.succ_le_succ_iff, List.take_succ_cons,
        List.all_cons, List.drop_succ_cons, List.foldl_cons]
      cases h : decide (48 ≤ x) && decide (x ≤ 57) with
      | false => simp
      | true => simpa [h, Option.bind, Bool.and_assoc] using ih xs (acc*10+(x-48))

/-- Parse a fixed number of decimal bytes of a runtime stream, returning the
value and the unconsumed suffix. The loop checks length and every digit. -/
theorem timestampDigits_evaluates (k : Nat) (xs : Bytes) (input : Code (byteStream xs)) (s : State) :
    Evaluates (digitsCall (.val (num k)) input.expr) s
      (parsed natValue (if k ≤ xs.length && (xs.take k).all (fun b => 48 ≤ b && b ≤ 57) then
        some (UTC.decimal (xs.take k), xs.drop k) else none)) s := by
  have h := digits_evaluates k xs input s
  rw [readDigits_spec] at h
  exact h

private inductive DatePart
  | digits (count : Nat)
  | marker (expected : Nat)

private def datePattern : List DatePart :=
  [.digits 4, .digits 2, .digits 2, .marker 84, .digits 2, .digits 2, .digits 2, .marker 90]

private def datePartValue : DatePart → Val
  | .digits n => .struct [flag true, num n]
  | .marker b => .struct [flag false, num b]

private def dateAcc : List Nat → Val := streamValue natValue

private def readMarker (expected : Nat) : Bytes → Option Bytes
  | b :: xs => if b == expected then some xs else none
  | [] => none

private def dateUpdate (acc : Option (List Nat × Bytes)) (p : DatePart) : Option (List Nat × Bytes) :=
  acc.bind fun (vs, xs) =>
    match p with
    | .digits k => (readDigits k 0 xs).map fun (x,rest) => (x :: vs, rest)
    | .marker b => (readMarker b xs).map (vs, ·)

private def addDigitsFn : Val :=
  let args := Expr.var "addDigits"
  let result := Expr.structLoad args 0
  .recE none (some "addDigits")
    (.ifE (parseTag result) (.val (parsed dateAcc none))
      (parseSuccess (streamCons (.structLoad result 1) (.structLoad args 1)) (.structLoad result 2)))

private theorem addDigits_evaluates (r : Option (Nat × Bytes)) (vs : List Nat)
    (result : Code (parsed natValue r)) (values : Code (dateAcc vs)) (s : State) :
    Evaluates (.app (.val addDigitsFn) (.struct [] [result.expr, values.expr])) s
      (parsed dateAcc (r.map fun (x,xs) => (x :: vs,xs))) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (result.correct s) (.struct_cons (values.correct s) (.struct_nil _ _)))
  let args := literal (.struct [parsed natValue r, dateAcc vs])
  let result := projectCode args 0 (v := parsed natValue r) rfl
  let old := projectCode args 1 (v := dateAcc vs) rfl
  have cond := parseTag_evaluates natValue r result s
  cases r with
  | none => exact .if_true cond (.value _ _)
  | some p =>
    obtain ⟨x,xs⟩ := p
    apply Evaluates.if_false cond
    let head := projectCode result 1 (v := num x) rfl
    let tail := projectCode result 2 (v := byteStream xs) rfl
    exact parseSuccess_evaluates dateAcc (x :: vs) xs
      ⟨streamCons head.expr old.expr, streamCons_evaluates natValue head old⟩ tail s

private def readDatePartFn : Val :=
  let args := Expr.var "datePartArgs"
  let old := Expr.structLoad args 0
  let p := Expr.structLoad args 1
  let mode := Expr.structLoad p 0
  let k := Expr.structLoad p 1
  let vs := Expr.structLoad old 1
  let xs := Expr.structLoad old 2
  let failure := Expr.val (parsed dateAcc none)
  .recE none (some "datePartArgs")
    (.ifE (parseTag old) failure
      (.ifE mode
        (.app (.val addDigitsFn) (.struct [] [digitsCall k xs, vs]))
        (.ifE (streamEmpty xs) failure
          (.ifE (.binOp .eq (.structLoad xs 1) k) (parseSuccess vs (.structLoad xs 2)) failure))))

private theorem readDatePart_evaluates (r : Option (List Nat × Bytes)) (p : DatePart)
    (acc : Code (parsed dateAcc r)) (part : Code (datePartValue p)) (s : State) :
    Evaluates (.app (.val readDatePartFn) (.struct [] [acc.expr, part.expr])) s
      (parsed dateAcc (dateUpdate r p)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (part.correct s) (.struct_nil _ _)))
  let args := literal (.struct [parsed dateAcc r, datePartValue p])
  let old := projectCode args 0 (v := parsed dateAcc r) rfl
  let mode := projectCode args 1 (v := datePartValue p) rfl
  have cond := parseTag_evaluates dateAcc r old s
  cases r with
  | none => exact .if_true cond (.value _ _)
  | some vals =>
    obtain ⟨vs,xs⟩ := vals
    apply Evaluates.if_false cond
    let values := projectCode old 1 (v := dateAcc vs) rfl
    let bytes := projectCode old 2 (v := byteStream xs) rfl
    cases p with
    | digits k =>
      let n := projectCode mode 1 (v := num k) rfl
      apply Evaluates.if_true ((projectCode mode 0 (v := flag true) rfl).correct s)
      let initial : Code (parsed natValue (some (0,xs))) :=
        ⟨parseSuccess (.val (num 0)) bytes.expr,
          parseSuccess_evaluates natValue 0 xs (literal (num 0)) bytes⟩
      let scanned : Code (parsed natValue (readDigits k 0 xs)) :=
        ⟨digitsCall n.expr bytes.expr, digitLoop_evaluates k (some (0,xs)) n initial⟩
      exact addDigits_evaluates (readDigits k 0 xs) vs scanned values s
    | marker b =>
      apply Evaluates.if_false ((projectCode mode 0 (v := flag false) rfl).correct s)
      cases xs with
      | nil =>
        exact .if_true (streamEmpty_evaluates natValue [] bytes s) (.value _ _)
      | cons x xs =>
        apply Evaluates.if_false (streamEmpty_evaluates natValue (x :: xs) bytes s)
        let head := projectCode bytes 1 (v := num x) rfl
        let expected := projectCode mode 1 (v := num b) rfl
        let tail := projectCode bytes 2 (v := byteStream xs) rfl
        by_cases h : x = b
        · have hm : dateUpdate (some (vs, x :: xs)) (.marker b) = some (vs, xs) := by
            simp [dateUpdate, readMarker, h]
          have test : binOpEval .eq (num x) (num b) = some (flag true) := by simp [binOpEval, h]
          rw [hm]
          exact .if_true (.binop (head.correct s) (expected.correct s) test)
            (parseSuccess_evaluates dateAcc vs xs values tail s)
        · have hm : dateUpdate (some (vs, x :: xs)) (.marker b) = none := by
            simp [dateUpdate, readMarker, h]
          have hne : (x : Int) ≠ b := by omega
          have test : binOpEval .eq (num x) (num b) = some (flag false) := by
            simp [binOpEval, beq_false_of_ne hne]
          rw [hm]
          exact .if_false (.binop (head.correct s) (expected.correct s) test) (.value _ _)

private def scanDate (bytes : Bytes) := datePattern.foldl dateUpdate (some ([],bytes))

private def scanDateCall (input : Expr) : Expr :=
  foldStreamCall (.val readDatePartFn) (parseSuccess (.val emptyStream) input)
    (.val (streamValue datePartValue datePattern))

private theorem scanDate_evaluates (xs : Bytes) (input : Code (byteStream xs)) (s : State) :
    Evaluates (scanDateCall input.expr) s (parsed dateAcc (scanDate xs)) s := by
  let initial : Code (parsed dateAcc (some ([],xs))) :=
    ⟨parseSuccess (.val emptyStream) input.expr,
      parseSuccess_evaluates dateAcc [] xs (literal emptyStream) input⟩
  exact foldStream_evaluates (parsed dateAcc) datePartValue dateUpdate readDatePartFn readDatePart_evaluates
    (some ([],xs)) datePattern (literal readDatePartFn) initial (literal (streamValue datePartValue datePattern)) s

private def datePrefix : Bytes → Option (List Nat × Bytes)
  | a::b::c::d::e::f::g::h::utcT::i::j::k::l::m::n::utcZ::rest =>
    let parts := [[a,b,c,d],[e,f],[g,h],[i,j],[k,l],[m,n]]
    if utcT == 84 && utcZ == 90 && parts.all (fun p => p.all (fun x => 48 ≤ x && x ≤ 57)) then
      some (parts.reverse.map UTC.decimal, rest)
    else none
  | _ => none

set_option maxHeartbeats 1500000 in
private theorem scanDate_correct (xs : Bytes) : scanDate xs = datePrefix xs := by
  rcases xs with _ | ⟨a, _ | ⟨b, _ | ⟨c, _ | ⟨d, _ | ⟨e, _ | ⟨f, _ | ⟨g, _ | ⟨h, _ | ⟨t,
    _ | ⟨i, _ | ⟨j, _ | ⟨k, _ | ⟨l, _ | ⟨m, _ | ⟨n, _ | ⟨z, rest⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩
  all_goals simp only [scanDate, datePattern, datePrefix, List.foldl_cons, List.foldl_nil]
  all_goals
    simp (config := {decide := true}) [dateUpdate, readDigits_spec, readMarker]
    repeat' first | rfl | (split <;> simp_all [UTC.decimal])
  all_goals grind

private def parsedFields : Option (List Nat × Bytes) → Option UTC.Fields
  | some ([s,n,h,d,m,y], []) => some ⟨y,m,d,h,n,s⟩
  | _ => none

private theorem parsedFields_correct (xs : Bytes) : parsedFields (scanDate xs) = UTC.readFields xs := by
  rw [scanDate_correct]
  rcases xs with _ | ⟨a, _ | ⟨b, _ | ⟨c, _ | ⟨d, _ | ⟨e, _ | ⟨f, _ | ⟨g, _ | ⟨h, _ | ⟨t,
    _ | ⟨i, _ | ⟨j, _ | ⟨k, _ | ⟨l, _ | ⟨m, _ | ⟨n, _ | ⟨z, rest⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩
  all_goals try solve | rfl | simp [datePrefix, parsedFields, UTC.readFields]
  by_cases ht : t = 84
  · subst t
    by_cases hz : z = 90
    · subst z
      cases rest with
      | nil =>
        simp only [datePrefix, beq_self_eq_true, Bool.true_and]
        split
        · simp [UTC.readFields, guard, parsedFields, *]
        · simp [UTC.readFields, guard, parsedFields, *]
          rfl
      | cons b rest =>
        simp only [datePrefix, beq_self_eq_true, Bool.true_and]
        split <;> rfl
    · cases rest <;> simp [datePrefix, hz, parsedFields, UTC.readFields]
  · cases rest <;> simp [datePrefix, ht, parsedFields, UTC.readFields]

private theorem scanDate_shape (xs : Bytes) :
    scanDate xs = none ∨ ∃ s n h d m y rest, scanDate xs = some ([s,n,h,d,m,y],rest) := by
  rw [scanDate_correct]
  rcases xs with _ | ⟨a, _ | ⟨b, _ | ⟨c, _ | ⟨d, _ | ⟨e, _ | ⟨f, _ | ⟨g, _ | ⟨h, _ | ⟨t,
    _ | ⟨i, _ | ⟨j, _ | ⟨k, _ | ⟨l, _ | ⟨m, _ | ⟨n, _ | ⟨z, rest⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩
  all_goals try exact Or.inl rfl
  simp only [datePrefix]
  split
  · exact Or.inr ⟨_,_,_,_,_,_,_,rfl⟩
  · exact Or.inl rfl

private def fieldRecord (values : Expr) : Expr :=
  let nth := fun i : Nat => .structLoad (i.rec values (fun _ tail => Expr.structLoad tail 2)) 1
  .struct [] [.val (num 1), nth 5, nth 4, nth 3, nth 2, nth 1, nth 0]

private theorem fieldRecord_evaluates (sec min hour day month year : Nat)
    (input : Code (dateAcc [sec,min,hour,day,month,year])) (s : State) :
    Evaluates (fieldRecord input.expr) s (UTC.fieldsValue (some ⟨year,month,day,hour,min,sec⟩)) s := by
  let r1 := projectCode input 2 (v := dateAcc [min,hour,day,month,year]) rfl
  let r2 := projectCode r1 2 (v := dateAcc [hour,day,month,year]) rfl
  let r3 := projectCode r2 2 (v := dateAcc [day,month,year]) rfl
  let r4 := projectCode r3 2 (v := dateAcc [month,year]) rfl
  let r5 := projectCode r4 2 (v := dateAcc [year]) rfl
  let y := projectCode r5 1 (v := num year) rfl
  let m := projectCode r4 1 (v := num month) rfl
  let d := projectCode r3 1 (v := num day) rfl
  let h := projectCode r2 1 (v := num hour) rfl
  let n := projectCode r1 1 (v := num min) rfl
  let x := projectCode input 1 (v := num sec) rfl
  exact .struct_cons (.value _ _) (.struct_cons (y.correct s) (.struct_cons (m.correct s)
    (.struct_cons (d.correct s) (.struct_cons (h.correct s) (.struct_cons (n.correct s)
      (.struct_cons (x.correct s) (.struct_nil _ _)))))))

private def finishDateFn : Val :=
  let args := Expr.var "finishDate"
  let r := Expr.structLoad args 0
  let fail := Expr.val (tag none)
  .recE none (some "finishDate")
    (.ifE (parseTag r) fail
      (.ifE (streamEmpty (.structLoad r 2))
        (UTC.secondsWithYearsCall (fieldRecord (.structLoad r 1)) (.structLoad args 1)) fail))

def timestampCall (input widths : Expr) : Expr :=
  .app (.val finishDateFn) (.struct [] [scanDateCall input, widths])

/-- The executable UTC reader validates the complete runtime timestamp and
rejects any suffix after the final Z. -/
theorem timestamp_evaluates (xs : Bytes) (input : Code (byteStream xs))
    (widths : Code (UTC.natList UTC.years)) (s : State) :
    Evaluates (timestampCall input.expr widths.expr) s (tag (UTC.read xs)) s := by
  rw [UTC.read, ← parsedFields_correct]
  apply Evaluates.app (.value _ _)
    (.struct_cons (scanDate_evaluates xs input s) (.struct_cons (widths.correct s) (.struct_nil _ _)))
  rcases scanDate_shape xs with he | ⟨sec,min,h,d,m,y,rest,he⟩
  · rw [he]
    let args := literal (.struct [parsed dateAcc none, UTC.natList UTC.years])
    let old := projectCode args 0 (v := parsed dateAcc none) rfl
    exact .if_true (parseTag_evaluates dateAcc none old s) (.value _ _)
  · rw [he]
    let r : Option (List Nat × Bytes) := some ([sec,min,h,d,m,y],rest)
    let args := literal (.struct [parsed dateAcc r, UTC.natList UTC.years])
    let old := projectCode args 0 (v := parsed dateAcc r) rfl
    let clock := projectCode args 1 (v := UTC.natList UTC.years) rfl
    apply Evaluates.if_false (parseTag_evaluates dateAcc r old s)
    let suffix := projectCode old 2 (v := byteStream rest) rfl
    have ended := streamEmpty_evaluates natValue rest suffix s
    cases rest with
    | nil =>
      apply Evaluates.if_true ended
      let vs := projectCode old 1 (v := dateAcc [sec,min,h,d,m,y]) rfl
      let f : UTC.Fields := ⟨y,m,d,h,min,sec⟩
      let record : Code (UTC.fieldsValue (some f)) :=
        ⟨fieldRecord vs.expr, fieldRecord_evaluates sec min h d m y vs⟩
      exact UTC.secondsWithYears_evaluates f record clock s
    | cons x xs =>
      exact .if_false ended (.value _ _)

end Scheduling.ICS
