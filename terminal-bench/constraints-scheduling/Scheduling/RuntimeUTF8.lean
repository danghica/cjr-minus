import Scheduling.RuntimeText
import Scheduling.RuntimeSlice
import Scheduling.UTF8Reference

namespace Scheduling.ICS
open Cjr

private def byteCode (x : UInt8) : Val := num x.toNat

private def mask (x : Expr) (m : Nat) : Expr := .binOp .bitAnd x (.val (num m))

private def maskCode {x : UInt8} (input : Code (byteCode x)) (m : UInt8) : Code (byteCode (x &&& m)) :=
  op .bitAnd input (literal (byteCode m)) (by simp [byteCode, binOpEval, intAnd, UInt8.toNat_and])

private def isMasked (x : Expr) (m expected : Nat) : Expr := .binOp .eq (mask x m) (.val (num expected))

private def isMaskedCode {x : UInt8} (input : Code (byteCode x)) (m expected : UInt8) :
    Code (flag (x &&& m == expected)) :=
  op .eq (maskCode input m) (literal (byteCode expected)) (by
    by_cases h : x &&& m = expected
    · simp [binOpEval, byteCode, h]
    · have hn : ((x &&& m).toNat : Int) ≠ expected.toNat := by
        intro eq
        exact h (UInt8.toNat_inj.mp (by omega))
      simp only [binOpEval, byteCode, beq_false_of_ne hn, beq_false_of_ne h])

private def joinLimb (acc next : Expr) : Expr :=
  .binOp .plus (.binOp .mul acc (.val (num 64))) (mask next 63)

private def joinLimbCode {n : Nat} {b : UInt8} (acc : Code (num n)) (next : Code (byteCode b)) :
    Code (num (n * 64 + (b &&& 0x3F).toNat : Nat)) :=
  plus (times acc (literal (num 64))) (maskCode next 0x3F)

private def andCode {p q : Bool} (a : Code (flag p)) (b : Code (flag q)) : Code (flag (p && q)) :=
  op .and a b rfl

private def either (a b : Expr) : Expr := .ifE a (.val (flag true)) b

private def eitherCode {p q : Bool} (a : Code (flag p)) (b : Code (flag q)) : Code (flag (p || q)) :=
  ⟨either a.expr b.expr, fun s => by
    cases p
    · exact .if_false (a.correct s) (b.correct s)
    · exact .if_true (a.correct s) (.value _ _)⟩

private def below (x : Expr) (n : Nat) : Expr :=
  .binOp .le x (.val (num (n-1 : Nat)))

private def belowCode {x : Nat} (input : Code (num x)) (n : Nat) (h : 0 < n) :
    Code (flag (decide (x < n))) :=
  ⟨below input.expr n, fun s => by
    have eq : ((x : Int) ≤ (↑(n-1 : Nat) : Int)) = (x < n) := propext (by omega)
    simpa only [eq] using (leq input (literal (num (n-1 : Nat)))).correct s⟩

private def atLeast (n : Nat) (x : Expr) : Expr := .binOp .le (.val (num n)) x

private def atLeastCode {x : Nat} (input : Code (num x)) (n : Nat) : Code (flag (decide (n ≤ x))) :=
  ⟨atLeast n input.expr, fun s => by
    simpa only [Int.ofNat_le] using (leq (literal (num n)) input).correct s⟩

private def readValue : Option (Nat × Nat) → Val
  | none => .struct [num 0, num 0]
  | some (n,k) => .struct [num k, num n]

private def readSuccess (width : Nat) (x : Expr) : Expr :=
  .struct [] [.val (num width),x]

private theorem readSuccess_evaluates (k n : Nat) (input : Code (num n)) (s : State) :
    Evaluates (readSuccess k input.expr) s (readValue (some (n,k))) s :=
  .struct_cons (.value _ _) (.struct_cons (input.correct s) (.struct_nil _ _))

private def read2 (a b : Expr) : Expr :=
  let u := joinLimb (mask a 31) b
  .ifE (.binOp .and (isMasked b 192 128) (.binOp .and (atLeast 128 u) (below u 55296)))
    (readSuccess 2 u) (.val (readValue none))

private def read3 (a b c : Expr) : Expr :=
  let u := joinLimb (joinLimb (mask a 15) b) c
  let valid := either (below u 55296) (.binOp .and (atLeast 57344 u) (below u 1114112))
  .ifE (.binOp .and (.binOp .and (isMasked b 192 128) (isMasked c 192 128)) (.binOp .and (atLeast 2048 u) valid))
    (readSuccess 3 u) (.val (readValue none))

private def read4 (a b c d : Expr) : Expr :=
  let u := joinLimb (joinLimb (joinLimb (mask a 7) b) c) d
  let ok := .binOp .and (.binOp .and (isMasked b 192 128) (isMasked c 192 128)) (isMasked d 192 128)
  .ifE (.binOp .and ok (.binOp .and (atLeast 65536 u) (below u 1114112)))
    (readSuccess 4 u) (.val (readValue none))

private def read2Spec (a b : UInt8) : Option (Nat × Nat) :=
  let u := ((a &&& 31).toUInt32 <<< 6) ||| (b &&& 63).toUInt32
  if utf8Continuation b && (128 ≤ u && u < 55296) then some (u.toNat,2) else none

private def read3Spec (a b c : UInt8) : Option (Nat × Nat) :=
  let u := ((a &&& 15).toUInt32 <<< 12) ||| ((b &&& 63).toUInt32 <<< 6) ||| (c &&& 63).toUInt32
  if (utf8Continuation b && utf8Continuation c) &&
      (2048 ≤ u && (u < 55296 || (57343 < u && u < 1114112))) then some (u.toNat,3) else none

private def read4Spec (a b c d : UInt8) : Option (Nat × Nat) :=
  let u := ((a &&& 7).toUInt32 <<< 18) ||| ((b &&& 63).toUInt32 <<< 12) ||| ((c &&& 63).toUInt32 <<< 6) ||| (d &&& 63).toUInt32
  if (utf8Continuation b && utf8Continuation c && utf8Continuation d) &&
      (65536 ≤ u && u < 1114112) then some (u.toNat,4) else none

private def byGuard {b : Bool} {n k : Nat} (valid : Code (flag b)) (result : Code (num n)) (s : State) :
    Evaluates (.ifE valid.expr (readSuccess k result.expr) (.val (readValue none))) s
      (readValue (if b then some (n,k) else none)) s := by
  cases b
  · exact .if_false (valid.correct s) (.value _ _)
  · exact .if_true (valid.correct s) (readSuccess_evaluates k n result s)

private theorem read2_evaluates (a b : UInt8) (x : Code (byteCode a)) (y : Code (byteCode b)) (s : State) :
    Evaluates (read2 x.expr y.expr) s (readValue (read2Spec a b)) s := by
  let u := joinLimbCode (maskCode x 31) y
  let valid := andCode (isMaskedCode y 192 128) (andCode (atLeastCode u 128) (belowCode u 55296 (by decide)))
  simpa only [read2Spec, utf8Continuation, UInt32.le_iff_toNat_le, UInt32.lt_iff_toNat_lt,
    UInt32.reduceToNat, utf8Join2] using byGuard (k := 2) valid u s

private theorem read3_evaluates (a b c : UInt8) (x : Code (byteCode a)) (y : Code (byteCode b))
    (z : Code (byteCode c)) (s : State) :
    Evaluates (read3 x.expr y.expr z.expr) s (readValue (read3Spec a b c)) s := by
  let u := joinLimbCode (joinLimbCode (maskCode x 15) y) z
  let validChar := eitherCode (belowCode u 55296 (by decide))
    (andCode (atLeastCode u 57344) (belowCode u 1114112 (by decide)))
  let valid := andCode (andCode (isMaskedCode y 192 128) (isMaskedCode z 192 128))
    (andCode (atLeastCode u 2048) validChar)
  simpa only [read3Spec, utf8Continuation, UInt32.le_iff_toNat_le, UInt32.lt_iff_toNat_lt,
    UInt32.reduceToNat, utf8Join3, ← Nat.succ_le_iff] using byGuard (k := 3) valid u s

private theorem read4_evaluates (a b c d : UInt8) (x : Code (byteCode a)) (y : Code (byteCode b))
    (z : Code (byteCode c)) (w : Code (byteCode d)) (s : State) :
    Evaluates (read4 x.expr y.expr z.expr w.expr) s (readValue (read4Spec a b c d)) s := by
  let u := joinLimbCode (joinLimbCode (joinLimbCode (maskCode x 7) y) z) w
  let ok := andCode (andCode (isMaskedCode y 192 128) (isMaskedCode z 192 128)) (isMaskedCode w 192 128)
  let valid := andCode ok (andCode (atLeastCode u 65536) (belowCode u 1114112 (by decide)))
  simpa only [read4Spec, utf8Continuation, UInt32.le_iff_toNat_le, UInt32.lt_iff_toNat_lt,
    UInt32.reduceToNat, utf8Join4] using byGuard (k := 4) valid u s

private def readPrefix (a b c d : Expr) : Expr :=
  .ifE (isMasked a 128 0) (readSuccess 1 a)
    (.ifE (isMasked a 224 192) (read2 a b)
      (.ifE (isMasked a 240 224) (read3 a b c)
        (.ifE (isMasked a 248 240) (read4 a b c d) (.val (readValue none)))))

private theorem prefix_some (a b c d : UInt8) :
    readUtf8Prefix (some a) (some b) (some c) (some d) =
      if a &&& 128 == 0 then some (a.toNat, 1)
      else if a &&& 224 == 192 then read2Spec a b
      else if a &&& 240 == 224 then read3Spec a b c
      else if a &&& 248 == 240 then read4Spec a b c d
      else none := by
  simp only [readUtf8Prefix, read2Spec, read3Spec, read4Spec, Bind.bind, Option.bind_some, guard]
  split
  · rfl
  split
  · cases utf8Continuation b <;> rfl
  split
  · cases (utf8Continuation b && utf8Continuation c) <;> rfl
  split
  · cases (utf8Continuation b && utf8Continuation c && utf8Continuation d) <;> rfl
  · rfl

private theorem masked_evaluates {a : UInt8} (input : Code (byteCode a)) (m x : UInt8)
    (b : Bool) (h : (a &&& m == x) = b) (s : State) :
    Evaluates (isMasked input.expr m.toNat x.toNat) s (flag b) s := by
  simpa only [h] using (isMaskedCode input m x).correct s

private theorem readPrefix_evaluates (a b c d : UInt8) (w : Code (byteCode a)) (x : Code (byteCode b))
    (y : Code (byteCode c)) (z : Code (byteCode d)) (s : State) :
    Evaluates (readPrefix w.expr x.expr y.expr z.expr) s
      (readValue (readUtf8Prefix (some a) (some b) (some c) (some d))) s := by
  rw [prefix_some]
  cases h1 : (a &&& 128 == 0) with
  | true =>
    exact .if_true (masked_evaluates w 128 0 true h1 s) (readSuccess_evaluates 1 a.toNat w s)
  | false =>
    apply Evaluates.if_false (masked_evaluates w 128 0 false h1 s)
    cases h2 : (a &&& 224 == 192) with
    | true =>
      exact .if_true (masked_evaluates w 224 192 true h2 s) (read2_evaluates a b w x s)
    | false =>
      apply Evaluates.if_false (masked_evaluates w 224 192 false h2 s)
      cases h3 : (a &&& 240 == 224) with
      | true =>
        exact .if_true (masked_evaluates w 240 224 true h3 s) (read3_evaluates a b c w x y s)
      | false =>
        apply Evaluates.if_false (masked_evaluates w 240 224 false h3 s)
        cases h4 : (a &&& 248 == 240) with
        | true =>
          exact .if_true (masked_evaluates w 248 240 true h4 s) (read4_evaluates a b c d w x y z s)
        | false =>
          exact .if_false (masked_evaluates w 248 240 false h4 s) (.value _ _)

private theorem prefix_defaults (a : UInt8) (b c d : Option UInt8) :
    readUtf8Prefix (some a) (some (b.getD 0)) (some (c.getD 0)) (some (d.getD 0)) =
      readUtf8Prefix (some a) b c d := by
  simp only [readUtf8Prefix, Bind.bind, Option.bind_some]
  split
  · rfl
  split
  · cases b <;> rfl
  split
  · cases b <;> cases c <;> first | rfl | simp [guard, utf8Continuation]
  split
  · cases b <;> cases c <;> cases d <;> first | rfl | simp [guard, utf8Continuation]
  · rfl

private def toByte (n : Expr) : Expr := .binOp .rem n (.val (num 256))

private def byteAt (xs : Expr) (i : Nat) : Expr :=
  toByte (headOrCall (skipStreamCall (.val (num i)) xs) (.val (num 0)))

private theorem byteAt_evaluates (xs : Bytes) (input : Code (byteStream xs)) (i : Nat) (s : State) :
    Evaluates (byteAt input.expr i) s (byteCode ((xs[i]?.map UInt8.ofNat).getD 0)) s := by
  let suffix : Code (byteStream (xs.drop i)) :=
    ⟨skipStreamCall (.val (num i)) input.expr, skipStream_evaluates (fun n : Nat => num n) i xs (literal (num i)) input⟩
  let item : Code (num ((xs.drop i).headD 0)) :=
    ⟨headOrCall suffix.expr (.val (num 0)), headOr_evaluates (fun n : Nat => num n) _ 0 suffix (literal (num 0))⟩
  have h : ((xs[i]?.map UInt8.ofNat).getD 0) = UInt8.ofNat ((xs.drop i).headD 0) := by
    simp only [List.headD_eq_head?_getD, List.head?_eq_getElem?, List.getElem?_drop, Nat.add_zero]
    cases xs[i]? <;> rfl
  rw [h]
  exact (op .rem item (literal (num 256)) (by
    simp [binOpEval, byteCode, UInt8.toNat_ofNat', Int.tmod_eq_emod_of_nonneg])).correct s

private def readWindow (data : Expr) : Expr :=
  readPrefix (byteAt data 0) (byteAt data 1) (byteAt data 2) (byteAt data 3)

private def asUTF8 (xs : Bytes) : ByteArray := ⟨(xs.map UInt8.ofNat).toArray⟩

private theorem asUTF8_size (xs : Bytes) : (asUTF8 xs).size = xs.length := by
  change (xs.map UInt8.ofNat).toArray.size = xs.length
  simp

private theorem asUTF8_lookup (xs : Bytes) (i k : Nat) :
    (asUTF8 xs)[i+k]? = ((xs.drop i)[k]?).map UInt8.ofNat := by
  change (xs.map UInt8.ofNat).toArray[i+k]? = ((xs.drop i)[k]?).map UInt8.ofNat
  simp only [List.getElem?_toArray, List.getElem?_map, List.getElem?_drop]

private theorem readWindow_evaluates (xs : Bytes) (i : Nat) (h : i < xs.length)
    (input : Code (byteStream (xs.drop i))) (s : State) :
    Evaluates (readWindow input.expr) s
      (readValue ((String.utf8DecodeChar? (asUTF8 xs) i).map fun c => (c.toNat,c.utf8Size))) s := by
  let tail := xs.drop i
  have live : tail[0]?.isSome := by
    rw [List.getElem?_drop, Nat.add_zero, List.getElem?_eq_getElem h]
    rfl
  have ready : (tail[0]?.map UInt8.ofNat).isSome := by simpa only [Option.isSome_map] using live
  obtain ⟨a, ha⟩ := Option.isSome_iff_exists.mp ready
  have firstIndex : (asUTF8 xs)[i]? = (tail[0]?.map UInt8.ofNat) := by
    simpa only [Nat.add_zero] using asUTF8_lookup xs i 0
  rw [readUtf8Prefix_matches, firstIndex, asUTF8_lookup xs i 1, asUTF8_lookup xs i 2, asUTF8_lookup xs i 3, ha]
  let bb : Code (byteCode ((tail[1]?.map UInt8.ofNat).getD 0)) := ⟨byteAt input.expr 1, byteAt_evaluates tail input 1⟩
  let cc : Code (byteCode ((tail[2]?.map UInt8.ofNat).getD 0)) := ⟨byteAt input.expr 2, byteAt_evaluates tail input 2⟩
  let dd : Code (byteCode ((tail[3]?.map UInt8.ofNat).getD 0)) := ⟨byteAt input.expr 3, byteAt_evaluates tail input 3⟩
  let first : Code (byteCode a) := ⟨byteAt input.expr 0, fun s => by
    simpa only [ha, Option.getD_some] using byteAt_evaluates tail input 0 s⟩
  have tested := readPrefix_evaluates a _ _ _ first bb cc dd s
  rw [prefix_defaults] at tested
  exact tested

private def utf8Failure := "invalid UTF-8 on an unfolded calendar line"
private def invalidText : Val := calendarResult textValue (.error utf8Failure)

private def decodeNextFn : Val :=
  let args := Expr.var "decodeNext"
  let read := Expr.structLoad args 1
  let bytes := Expr.structLoad args 2
  let prior := Expr.structLoad args 3
  let width := Expr.structLoad read 0
  let scalar := Expr.structLoad read 1
  .recE none (some "decodeNext")
    (.ifE (.binOp .eq width (.val (num 0))) (.val invalidText)
      (.app (.structLoad args 0) (.struct []
        [skipStreamCall width bytes, streamCons scalar prior])))

private def decodeNextCall (recur decoded bytes prior : Expr) : Expr :=
  .app (.val decodeNextFn) (.struct [] [recur, decoded, bytes, prior])

private def decodeBody (args : Expr) : Expr :=
  let bytes := Expr.structLoad args 0
  let prior := Expr.structLoad args 1
  .ifE (streamEmpty bytes) (okResult (reverseStreamCall prior))
    (decodeNextCall (.var "decodeUTF8") (readWindow bytes) bytes prior)

private def decodeFn : Val :=
  .recE (some "decodeUTF8") (some "decodeArgs") (decodeBody (.var "decodeArgs"))

private def decodeCall (bytes reversed : Expr) : Expr :=
  .app (.val decodeFn) (.struct [] [bytes,reversed])

private def decodeOutput (reversed : List Char) (more : Option (List Char)) : Except String String :=
  match more with
  | none => .error utf8Failure
  | some cs => .ok (String.mk (reversed.reverse ++ cs))

private theorem decodeCall_evaluates (xs : Bytes) (i : Nat) (seen : List Char)
    (data : Code (byteStream (xs.drop i))) (reversed : Code (streamValue scalar seen)) (s : State) :
    Evaluates (decodeCall data.expr reversed.expr) s
      (calendarResult textValue (decodeOutput seen (decodeUTF8At (asUTF8 xs) i))) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (data.correct s) (.struct_cons (reversed.correct s) (.struct_nil _ _)))
  let args := literal (.struct [byteStream (xs.drop i), streamValue scalar seen])
  let bytes := projectCode args 0 (v := byteStream (xs.drop i)) rfl
  let prior := projectCode args 1 (v := streamValue scalar seen) rfl
  have empty := streamEmpty_evaluates (fun n : Nat => num n) (xs.drop i) bytes s
  rw [decodeUTF8At.eq_def]
  by_cases h : i < xs.length
  · have nonempty : (xs.drop i).isEmpty = false := by
      cases hl : xs.drop i with
      | nil => exact False.elim (Nat.not_le_of_gt h (List.drop_eq_nil_iff.mp hl))
      | cons => rfl
    apply Evaluates.if_false (by simpa only [nonempty] using empty)
    apply Evaluates.app (.value _ _) (.struct_cons (.value _ _)
      (.struct_cons (readWindow_evaluates xs i h bytes s)
        (.struct_cons (bytes.correct s) (.struct_cons (prior.correct s) (.struct_nil _ _)))))
    simp only [asUTF8_size, h, ↓reduceDIte]
    cases next : String.utf8DecodeChar? (asUTF8 xs) i with
    | none =>
      let values := literal (.struct [decodeFn, readValue none, byteStream (xs.drop i), streamValue scalar seen])
      let width := projectCode (projectCode values 1 (v := readValue none) rfl) 0 (v := num 0) rfl
      exact .if_true (.binop (width.correct s) (.value _ _) rfl) (.value _ _)
    | some c =>
      let values := literal (.struct [decodeFn, readValue (some (c.toNat,c.utf8Size)),
        byteStream (xs.drop i), streamValue scalar seen])
      let record := projectCode values 1 (v := readValue (some (c.toNat,c.utf8Size))) rfl
      let self := projectCode values 0 (v := decodeFn) rfl
      let input := projectCode values 2 (v := byteStream (xs.drop i)) rfl
      let before := projectCode values 3 (v := streamValue scalar seen) rfl
      let width := projectCode record 0 (v := num c.utf8Size) rfl
      let char := projectCode record 1 (v := scalar c) rfl
      have test : binOpEval .eq (num c.utf8Size) (num 0) = some (flag false) := by
        simp [binOpEval, Nat.ne_of_gt c.utf8Size_pos]
      apply Evaluates.if_false (.binop (width.correct s) (.value _ _) test)
      let tail : Code (byteStream (xs.drop (i+c.utf8Size))) :=
        ⟨skipStreamCall width.expr input.expr, fun t => by
          simpa only [List.drop_drop] using
            skipStream_evaluates (fun n : Nat => num n) c.utf8Size (xs.drop i) width input t⟩
      let more : Code (streamValue scalar (c :: seen)) :=
        ⟨streamCons char.expr before.expr, streamCons_evaluates scalar char before⟩
      apply steps_trans (steps_under (.appL _) (self.correct s))
      have rest := decodeCall_evaluates xs (i+c.utf8Size) (c :: seen) tail more s
      cases dec : decodeUTF8At (asUTF8 xs) (i+c.utf8Size) with
      | none => simpa only [dec] using rest
      | some cs =>
        simpa only [decodeOutput, Option.map_some, List.reverse_cons, List.append_assoc,
          List.singleton_append, dec] using rest
  · have nil : xs.drop i = [] := List.drop_eq_nil_iff.mpr (Nat.le_of_not_gt h)
    have isEmpty : (xs.drop i).isEmpty = true := by rw [nil]; rfl
    have check := isEmpty ▸ empty
    apply Evaluates.if_true check
    simp only [asUTF8_size, h, ↓reduceDIte, decodeOutput, List.append_nil]
    exact okResult_evaluates textValue (String.mk seen.reverse)
      ⟨reverseStreamCall prior.expr, reverseStream_evaluates scalar seen prior⟩ s
termination_by xs.length - i
decreasing_by exact Nat.sub_lt_sub_left h (Nat.lt_add_of_pos_right c.utf8Size_pos)

def decodeLineCall (input : Expr) : Expr := decodeCall input (.val emptyStream)

theorem decodeLine_evaluates (xs : Bytes) (input : Code (byteStream xs)) (s : State) :
    Evaluates (decodeLineCall input.expr) s (calendarResult textValue (stringOf xs)) s := by
  have eq : stringOf xs = decodeOutput [] (decodeUTF8At (asUTF8 xs) 0) := by
    change (match String.fromUTF8? (asUTF8 xs) with
      | some text => Except.ok text
      | none => Except.error utf8Failure) = _
    rw [← decodeUTF8At_matches]
    cases decodeUTF8At (asUTF8 xs) 0 <;> rfl
  rw [eq]
  exact decodeCall_evaluates xs 0 [] input (literal emptyStream) s


end Scheduling.ICS
