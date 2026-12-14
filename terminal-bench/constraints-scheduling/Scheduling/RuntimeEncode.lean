import Scheduling.RuntimeCalendar

namespace Scheduling.ICS
open Cjr

private def charBytes (c : Char) : Bytes := (String.utf8EncodeChar c).map UInt8.toNat

private def digit (x : Expr) (divisor modulus offset : Nat) : Expr :=
  .binOp .plus (.binOp .rem (.binOp .div x (.val (num divisor))) (.val (num modulus))) (.val (num offset))

private def digitCode {n : Nat} (x : Code (num n)) (d m p : Nat) (dh : 0 < d) (mh : 0 < m) :
    Code (num (n / d % m + p : Nat)) :=
  let q : Code (num (n/d : Nat)) :=
    op .div x (literal (num d)) (by simp [binOpEval, Nat.ne_of_gt dh])
  let r : Code (num (n/d%m : Nat)) :=
    op .rem q (literal (num m)) (by
      have h : 0 ≤ (n : Int) / (d : Int) := Int.ediv_nonneg (Int.natCast_nonneg _) (Int.natCast_nonneg _)
      simp [binOpEval, Nat.ne_of_gt mh, Int.tmod_eq_emod_of_nonneg h])
  plus r (literal (num p))

private def encodeCharBody (args : Expr) : Expr :=
  let x := Expr.structLoad args 1
  let suffix := Expr.structLoad args 0
  let last := streamCons (digit x 1 64 128) suffix
  let two := streamCons (digit x 64 32 192) last
  let second := streamCons (digit x 64 64 128) last
  let three := streamCons (digit x 4096 16 224) second
  let four := streamCons (digit x 262144 8 240) (streamCons (digit x 4096 64 128) second)
  .ifE (.binOp .le x (.val (num 127))) (streamCons x suffix)
    (.ifE (.binOp .le x (.val (num 2047))) two
      (.ifE (.binOp .le x (.val (num 65535))) three four))

private def encodeCharFn : Val :=
  .recE none (some "encodeUtf8Char") (encodeCharBody (.var "encodeUtf8Char"))

private theorem charFormat (c : Char) :
    charBytes c =
      let n := c.toNat
      if n ≤ 127 then [n]
      else if n ≤ 2047 then [n/64%32+192, n/1%64+128]
      else if n ≤ 65535 then [n/4096%16+224,n/64%64+128,n/1%64+128]
      else [n/262144%8+240,n/4096%64+128,n/64%64+128,n/1%64+128] := by
  unfold charBytes String.utf8EncodeChar Char.toNat
  dsimp only
  by_cases h : c.val.toNat ≤ 127
  · simp [h]; omega
  · by_cases h2 : c.val.toNat ≤ 2047
    · simp [h,h2,UInt8.toNat_ofNat']; omega
    · by_cases h3 : c.val.toNat ≤ 65535 <;> simp [h,h2,h3,UInt8.toNat_ofNat'] <;> omega

private theorem encodeChar_evaluates (xs : Bytes) (c : Char) (tail : Code (byteStream xs))
    (input : Code (num c.toNat)) (s : State) :
    Evaluates (.app (.val encodeCharFn) (.struct [] [tail.expr, input.expr])) s
      (byteStream (charBytes c ++ xs)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (tail.correct s) (.struct_cons (input.correct s) (.struct_nil _ _)))
  let n := c.toNat
  let args := literal (.struct [byteStream xs, num n])
  let suffix := projectCode args 0 (v := byteStream xs) rfl
  let value := projectCode args 1 (v := num n) rfl
  let prepend {k : Nat} {ys : Bytes} (a : Code (num k)) (b : Code (byteStream ys)) :
      Code (byteStream (k :: ys)) :=
    ⟨streamCons a.expr b.expr, streamCons_evaluates (fun n : Nat => num n) a b⟩
  let b1 := prepend (digitCode value 1 64 128 (by decide) (by decide)) suffix
  let b2 := prepend (digitCode value 64 64 128 (by decide) (by decide)) b1
  have test (bound : Nat) :
      Evaluates (.binOp .le value.expr (.val (num bound))) s (flag (decide (n ≤ bound))) s := by
    simpa using (leq value (literal (num bound))).correct s
  rw [charFormat]
  by_cases ascii : n ≤ 127
  · rw [if_pos ascii]
    exact .if_true (by simpa only [ascii, decide_true] using test 127) ((prepend value suffix).correct s)
  · rw [if_neg ascii]
    apply Evaluates.if_false (by simpa only [decide_eq_false ascii] using test 127)
    by_cases h2 : n ≤ 2047
    · rw [if_pos h2]
      exact .if_true (by simpa only [h2, decide_true] using test 2047)
        ((prepend (digitCode value 64 32 192 (by decide) (by decide)) b1).correct s)
    · rw [if_neg h2]
      apply Evaluates.if_false (by simpa only [decide_eq_false h2] using test 2047)
      by_cases h3 : n ≤ 65535
      · rw [if_pos h3]
        exact .if_true (by simpa only [h3, decide_true] using test 65535)
          ((prepend (digitCode value 4096 16 224 (by decide) (by decide)) b2).correct s)
      · rw [if_neg h3]
        let b3 := prepend (digitCode value 4096 64 128 (by decide) (by decide)) b2
        exact .if_false (by simpa only [decide_eq_false h3] using test 65535)
          ((prepend (digitCode value 262144 8 240 (by decide) (by decide)) b3).correct s)

def utf8Call (text tail : Expr) : Expr :=
  foldStreamCall (.val encodeCharFn) tail (reverseStreamCall text)

theorem utf8_evaluates (str : String) (xs : Bytes) (text : Code (textValue str))
    (tail : Code (byteStream xs)) (s : State) :
    Evaluates (utf8Call text.expr tail.expr) s (byteStream (utf8 str ++ xs)) s := by
  let encode := fun c : Char => num c.toNat
  let reversed : Code (streamValue encode str.toList.reverse) :=
    ⟨reverseStreamCall text.expr, reverseStream_evaluates encode str.toList text⟩
  have fold (cs : List Char) (bs : Bytes) :
      cs.foldr (fun c acc => charBytes c ++ acc) bs = cs.flatMap charBytes ++ bs := by
    induction cs with
    | nil => rfl
    | cons c cs ih => simp [ih, List.append_assoc]
  have encoded : str.toList.flatMap charBytes = utf8 str := by
    simp [String.toList, utf8, String.toUTF8, List.map_flatMap]
    rfl
  simpa only [List.foldl_reverse, fold, encoded] using
    foldStream_evaluates byteStream encode (fun bs c => charBytes c ++ bs) encodeCharFn
      encodeChar_evaluates xs str.toList.reverse (literal encodeCharFn) tail reversed s

end Scheduling.ICS
