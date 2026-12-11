import Lean

namespace Scheduling

def utf8Continuation (b : UInt8) : Bool := b &&& 0xC0 == 0x80

def readUtf8Prefix (a b c d : Option UInt8) : Option (Nat × Nat) := do
  let a ← a
  if a &&& 0x80 == 0 then some (a.toNat,1)
  else if a &&& 0xE0 == 0xC0 then
    let b ← b
    guard (utf8Continuation b)
    let r := ((a &&& 0x1F).toUInt32 <<< 6) ||| (b &&& 0x3F).toUInt32
    if 128 ≤ r && r < 55296 then some (r.toNat,2) else none
  else if a &&& 0xF0 == 0xE0 then
    let b ← b
    let c ← c
    guard (utf8Continuation b && utf8Continuation c)
    let r := ((a &&& 0x0F).toUInt32 <<< 12) ||| ((b &&& 0x3F).toUInt32 <<< 6) ||| (c &&& 0x3F).toUInt32
    if 2048 ≤ r && (r < 55296 || (57343 < r && r < 1114112)) then some (r.toNat,3) else none
  else if a &&& 0xF8 == 0xF0 then
    let b ← b
    let c ← c
    let d ← d
    guard (utf8Continuation b && utf8Continuation c && utf8Continuation d)
    let r := ((a &&& 0x07).toUInt32 <<< 18) ||| ((b &&& 0x3F).toUInt32 <<< 12) |||
      ((c &&& 0x3F).toUInt32 <<< 6) ||| (d &&& 0x3F).toUInt32
    if 65536 ≤ r && r < 1114112 then some (r.toNat,4) else none
  else none

private theorem limb_bound (a m : UInt8) : (a &&& m).toNat ≤ m.toNat := by
  rw [UInt8.toNat_and]
  exact Nat.and_le_right

theorem utf8Join2 (a b : UInt8) (mask : UInt8) :
    (((a &&& mask).toUInt32 <<< 6) ||| (b &&& 0x3F).toUInt32).toNat =
      (a &&& mask).toNat * 64 + (b &&& 0x3F).toNat := by
  have bn : (b &&& (0x3F : UInt8)).toNat < 2^6 := Nat.lt_of_le_of_lt (limb_bound b 0x3F) (by decide)
  have an : (a &&& mask).toNat < 256 := (a &&& mask).toBitVec.isLt
  simp only [UInt32.toNat_or, UInt32.toNat_shiftLeft, UInt32.reduceToNat, Nat.reduceMod, UInt8.toNat_toUInt32]
  rw [Nat.mod_eq_of_lt (by rw [Nat.shiftLeft_eq]; change (a &&& mask).toNat * 64 < 2^32; omega)]
  rw [← Nat.shiftLeft_add_eq_or_of_lt bn, Nat.shiftLeft_eq]

theorem utf8Join3 (a b c : UInt8) (mask : UInt8) :
    (((a &&& mask).toUInt32 <<< 12) ||| ((b &&& 0x3F).toUInt32 <<< 6) ||| (c &&& 0x3F).toUInt32).toNat =
      ((a &&& mask).toNat * 64 + (b &&& 0x3F).toNat) * 64 + (c &&& 0x3F).toNat := by
  let u := (a &&& mask).toNat
  let v := (b &&& (0x3F : UInt8)).toNat
  let w := (c &&& (0x3F : UInt8)).toNat
  have hu : u < 256 := (a &&& mask).toBitVec.isLt
  have hv : v < 64 := Nat.lt_of_le_of_lt (limb_bound b 0x3F) (by decide)
  have hw : w < 64 := Nat.lt_of_le_of_lt (limb_bound c 0x3F) (by decide)
  simp only [UInt32.toNat_or, UInt32.toNat_shiftLeft, UInt32.reduceToNat, Nat.reduceMod, UInt8.toNat_toUInt32]
  change ((u <<< 12) % 2^32 ||| (v <<< 6) % 2^32 ||| w) = (u*64+v)*64+w
  rw [Nat.mod_eq_of_lt (show u <<< 12 < 2^32 by rw [Nat.shiftLeft_eq]; omega),
    Nat.mod_eq_of_lt (show v <<< 6 < 2^32 by rw [Nat.shiftLeft_eq]; omega), Nat.or_assoc,
    ← Nat.shiftLeft_add_eq_or_of_lt (i := 6) hw v]
  have limit : (v <<< 6) + w < 2^12 := by rw [Nat.shiftLeft_eq]; omega
  rw [← Nat.shiftLeft_add_eq_or_of_lt limit]
  simp only [Nat.shiftLeft_eq, Nat.reducePow, Nat.add_mul]
  omega

theorem utf8Join4 (a b c d : UInt8) :
    (((a &&& 0x07).toUInt32 <<< 18) ||| ((b &&& 0x3F).toUInt32 <<< 12) |||
      ((c &&& 0x3F).toUInt32 <<< 6) ||| (d &&& 0x3F).toUInt32).toNat =
      (((a &&& 0x07).toNat * 64 + (b &&& 0x3F).toNat) * 64 + (c &&& 0x3F).toNat) * 64 +
      (d &&& 0x3F).toNat := by
  let u := (a &&& (0x07 : UInt8)).toNat
  let v := (b &&& (0x3F : UInt8)).toNat
  let w := (c &&& (0x3F : UInt8)).toNat
  let z := (d &&& (0x3F : UInt8)).toNat
  have hu : u < 8 := Nat.lt_of_le_of_lt (limb_bound a 0x07) (by decide)
  have hv : v < 64 := Nat.lt_of_le_of_lt (limb_bound b 0x3F) (by decide)
  have hw : w < 64 := Nat.lt_of_le_of_lt (limb_bound c 0x3F) (by decide)
  have hz : z < 64 := Nat.lt_of_le_of_lt (limb_bound d 0x3F) (by decide)
  simp only [UInt32.toNat_or, UInt32.toNat_shiftLeft, UInt32.reduceToNat, Nat.reduceMod, UInt8.toNat_toUInt32]
  change ((u <<< 18) % 2^32 ||| (v <<< 12) % 2^32 ||| (w <<< 6) % 2^32 ||| z) = ((u*64+v)*64+w)*64+z
  rw [Nat.mod_eq_of_lt (show u <<< 18 < 2^32 by rw [Nat.shiftLeft_eq]; omega),
    Nat.mod_eq_of_lt (show v <<< 12 < 2^32 by rw [Nat.shiftLeft_eq]; omega),
    Nat.mod_eq_of_lt (show w <<< 6 < 2^32 by rw [Nat.shiftLeft_eq]; omega), Nat.or_assoc, Nat.or_assoc,
    ← Nat.shiftLeft_add_eq_or_of_lt (i := 6) hz w]
  have limit : (w <<< 6) + z < 2^12 := by rw [Nat.shiftLeft_eq]; omega
  rw [← Nat.shiftLeft_add_eq_or_of_lt (i := 12) limit v]
  have limit : (v <<< 12) + ((w <<< 6) + z) < 2^18 := by simp [Nat.shiftLeft_eq]; omega
  rw [← Nat.shiftLeft_add_eq_or_of_lt limit]
  simp only [Nat.shiftLeft_eq, Nat.reducePow, Nat.add_mul]
  omega

set_option maxRecDepth 2048 in
private theorem ascii_mask (a : UInt8) (h : (a &&& 0x80 == 0) = true) : a.toNat ≤ 127 := by
  have finite : ∀ n : Fin 256, ((UInt8.ofNat n.val &&& 0x80 == 0) = true) → n.val ≤ 127 := by decide
  exact finite ⟨a.toNat, a.toBitVec.isLt⟩ (by simpa only [UInt8.ofNat_toNat] using h)

private def two (a b : UInt8) : UInt32 := ((a &&& 0x1F).toUInt32 <<< 6) ||| (b &&& 0x3F).toUInt32
private def three (a b c : UInt8) : UInt32 :=
  ((a &&& 0x0F).toUInt32 <<< 12) ||| ((b &&& 0x3F).toUInt32 <<< 6) ||| (c &&& 0x3F).toUInt32
private def four (a b c d : UInt8) : UInt32 :=
  ((a &&& 7).toUInt32 <<< 18) ||| ((b &&& 63).toUInt32 <<< 12) ||| ((c &&& 63).toUInt32 <<< 6) ||| (d &&& 63).toUInt32

private theorem two_bound (a b : UInt8) : (two a b).toNat ≤ 2047 := by
  have ha : (a &&& (0x1F : UInt8)).toNat ≤ 31 := limb_bound a 0x1F
  have hb : (b &&& (0x3F : UInt8)).toNat ≤ 63 := limb_bound b 0x3F
  rw [two, utf8Join2]
  omega

private theorem three_bound (a b c : UInt8) : (three a b c).toNat ≤ 65535 := by
  have ha : (a &&& (0x0F : UInt8)).toNat ≤ 15 := limb_bound a 0x0F
  have hb : (b &&& (0x3F : UInt8)).toNat ≤ 63 := limb_bound b 0x3F
  have hc : (c &&& (0x3F : UInt8)).toNat ≤ 63 := limb_bound c 0x3F
  rw [three, utf8Join3]
  omega

private theorem valNat (c : Char) : c.val.toNat = c.toNat := rfl

private theorem charWidth1 (c : Char) (h : c.toNat ≤ 127) : c.utf8Size = 1 := by
  simp [Char.utf8Size, UInt32.le_iff_toNat_le, valNat, h]

private theorem charWidth2 (c : Char) (lo : 128 ≤ c.toNat) (hi : c.toNat ≤ 2047) : c.utf8Size = 2 := by
  have hl : ¬c.toNat ≤ 127 := by omega
  simp [Char.utf8Size, UInt32.le_iff_toNat_le, valNat, hl, hi]

private theorem charWidth3 (c : Char) (lo : 2048 ≤ c.toNat) (hi : c.toNat ≤ 65535) : c.utf8Size = 3 := by
  have h1 : ¬c.toNat ≤ 127 := by omega
  have h2 : ¬c.toNat ≤ 2047 := by omega
  simp [Char.utf8Size, UInt32.le_iff_toNat_le, valNat, h1, h2, hi]

private theorem charWidth4 (c : Char) (lo : 65536 ≤ c.toNat) : c.utf8Size = 4 := by
  have h1 : ¬c.toNat ≤ 127 := by omega
  have h2 : ¬c.toNat ≤ 2047 := by omega
  have h3 : ¬c.toNat ≤ 65535 := by omega
  simp [Char.utf8Size, UInt32.le_iff_toNat_le, valNat, h1, h2, h3]

theorem readUtf8Prefix_matches (data : ByteArray) (i : Nat) :
    (String.utf8DecodeChar? data i).map (fun c => (c.toNat,c.utf8Size)) =
      readUtf8Prefix data[i]? data[i+1]? data[i+2]? data[i+3]? := by
  unfold String.utf8DecodeChar? readUtf8Prefix
  cases ha : data[i]? with
  | none => rfl
  | some a =>
    simp only [Bind.bind, Option.bind_some]
    by_cases h1 : (a &&& 0x80 == 0) = true
    · simp only [h1, ↓reduceIte, Option.map_some]
      exact congrArg some (congrArg ((a.toNat, ·)) (charWidth1 _ (ascii_mask a h1)))
    · simp only [h1, Bool.false_eq_true, ↓reduceIte]
      by_cases h2 : (a &&& 0xE0 == 0xC0) = true
      · simp only [h2, ↓reduceIte]
        cases hb : data[i+1]? with
        | none => rfl
        | some b =>
          simp only [Option.bind_some]
          have hsize (h : two a b < 55296) (low : 128 ≤ two a b) :
              (⟨two a b, .inl ((UInt32.lt_ofNat_iff (by decide)).1 h)⟩ : Char).utf8Size = 2 := by
            have l : 128 ≤ (two a b).toNat := by simpa only [UInt32.le_iff_toNat_le] using low
            exact charWidth2 _ l (two_bound a b)
          by_cases good : utf8Continuation b = true <;> unfold utf8Continuation at good
          · by_cases low : 128 ≤ two a b
            · by_cases high : two a b < 55296
              · simp only [← two.eq_def, utf8Continuation, guard, good, low, high, decide_true, Bool.true_and, ↓reduceIte, ↓reduceDIte]
                first | rfl | exact congrArg some (congrArg (((two a b).toNat, ·)) (hsize high low))
              · simp only [← two.eq_def, utf8Continuation, guard, good, low, high, decide_true,
                  decide_false, Bool.true_and, Bool.false_eq_true, ↓reduceIte, ↓reduceDIte]
                rfl
            · simp only [← two.eq_def, utf8Continuation, guard, good, low, decide_false,
                Bool.false_and, Bool.false_eq_true, ↓reduceIte]
              rfl
          · simp [utf8Continuation, guard, good] <;> rfl
      · simp only [h2, Bool.false_eq_true, ↓reduceIte]
        by_cases h3 : (a &&& 0xF0 == 0xE0) = true
        · simp only [h3, ↓reduceIte]
          cases hb : data[i+1]? with
          | none => rfl
          | some b =>
            cases hc : data[i+2]? with
            | none => rfl
            | some c =>
              simp only [Option.bind_some]
              by_cases checked : (utf8Continuation b && utf8Continuation c) = true <;> unfold utf8Continuation at checked
              · by_cases low : 2048 ≤ three a b c
                · have l : 2048 ≤ (three a b c).toNat := by simpa only [UInt32.le_iff_toNat_le] using low
                  by_cases high : three a b c < 55296 ∨ 57343 < three a b c ∧ three a b c < 1114112
                  · have ok : (decide (three a b c < 55296) ||
                        (decide (57343 < three a b c) && decide (three a b c < 1114112))) = true := by simpa using high
                    simp only [← three.eq_def, utf8Continuation, checked, guard, low, high, ok, decide_true, Bool.true_and,
                      ↓reduceIte, ↓reduceDIte]
                    exact congrArg some (congrArg (((three a b c).toNat, ·)) (charWidth3 _ l (three_bound a b c)))
                  · have bad : ¬(decide (three a b c < 55296) ||
                        (decide (57343 < three a b c) && decide (three a b c < 1114112))) = true := by simpa using high
                    simp only [← three.eq_def, utf8Continuation, checked, guard, low, high, decide_true, Bool.true_and,
                      ↓reduceIte, ↓reduceDIte, if_neg bad]
                    rfl
                · simp only [← three.eq_def, utf8Continuation, guard, checked, low, decide_false,
                    Bool.false_and, Bool.false_eq_true, ↓reduceIte]
                  rfl
              · simp [utf8Continuation, checked, guard] <;> rfl
        · simp only [h3, Bool.false_eq_true, ↓reduceIte]
          by_cases h4 : (a &&& 0xF8 == 0xF0) = true
          · simp only [h4, ↓reduceIte]
            cases hb : data[i+1]? with
            | none => rfl
            | some b =>
              cases hc : data[i+2]? with
              | none => rfl
              | some c =>
                cases hd : data[i+3]? with
                | none => rfl
                | some d =>
                  simp only [Option.bind_some]
                  by_cases checked : (utf8Continuation b && utf8Continuation c && utf8Continuation d) = true <;>
                    unfold utf8Continuation at checked
                  · by_cases good : 65536 ≤ four a b c d ∧ four a b c d < 1114112
                    · have low : 65536 ≤ (four a b c d).toNat := by simpa only [UInt32.le_iff_toNat_le] using good.1
                      simp only [← four.eq_def, utf8Continuation, checked, guard, good, ↓reduceIte]
                      exact congrArg some (congrArg (((four a b c d).toNat, ·)) (charWidth4 _ low))
                    · have h : ¬(decide (65536 ≤ four a b c d) && decide (four a b c d < 1114112)) = true := by simpa using good
                      simp only [← four.eq_def, utf8Continuation, checked, guard, good, ↓reduceIte, ↓reduceDIte, if_neg h]
                      rfl
                  · simp [utf8Continuation, checked, guard] <;> rfl
          · simp [h4]

/-- Decode the suffix using the same character decoder as Lean's two UTF-8 passes. -/
def decodeUTF8At (data : ByteArray) (i : Nat) : Option (List Char) :=
  if _h : i < data.size then
    match String.utf8DecodeChar? data i with
    | none => none
    | some c => (decodeUTF8At data (i+c.utf8Size)).map (c :: ·)
  else some []
termination_by data.size - i
decreasing_by exact Nat.sub_lt_sub_left _h (Nat.lt_add_of_pos_right c.utf8Size_pos)

-- The loops behind Lean's public functions have private names in the pinned toolchain.
open Lean in
local macro "validateLoop" : term =>
  pure (mkIdent (.str (.str (.str (.num `_private.Init.Data.String.Extra 0) "String") "validateUTF8") "loop"))

open Lean in
local macro "validateEquation" : term =>
  pure (mkIdent (.str (.str (.str (.str (.num `_private.Init.Data.String.Extra 0) "String") "validateUTF8") "loop") "eq_def"))

open Lean in
local macro "decodeLoop" : term =>
  pure (mkIdent (.str (.str (.str (.num `_private.Init.Data.String.Extra 0) "String") "fromUTF8") "loop"))

open Lean in
local macro "decodeEquation" : term =>
  pure (mkIdent (.str (.str (.str (.str (.num `_private.Init.Data.String.Extra 0) "String") "fromUTF8") "loop") "eq_def"))

private theorem validate_suffix (data : ByteArray) (i : Nat) :
    (validateLoop data i).isSome = (decodeUTF8At data i).isSome := by
  rw [validateEquation, decodeUTF8At.eq_def]
  by_cases h : i < data.size
  · simp only [h, ↓reduceIte, ↓reduceDIte]
    cases dec : String.utf8DecodeChar? data i with
    | none => rfl
    | some c =>
      simpa using validate_suffix data (i+c.utf8Size)
  · simp [h]
termination_by data.size - i
decreasing_by exact Nat.sub_lt_sub_left h (Nat.lt_add_of_pos_right c.utf8Size_pos)

private theorem decode_suffix (data : ByteArray) (i : Nat) (acc : String) (chars : List Char)
    (decoded : decodeUTF8At data i = some chars) :
    (decodeLoop data i acc).data = acc.data ++ chars := by
  rw [decodeUTF8At.eq_def] at decoded
  rw [decodeEquation]
  by_cases h : i < data.size
  · simp only [h, ↓reduceIte, ↓reduceDIte] at decoded ⊢
    cases dec : String.utf8DecodeChar? data i with
    | none => simp [dec] at decoded
    | some c =>
      cases tail : decodeUTF8At data (i+c.utf8Size) with
      | none => simp [dec, tail] at decoded
      | some cs =>
        simp only [dec, tail, Option.map_some, Option.some.injEq] at decoded
        subst chars
        simp only [Option.getD_some]
        rw [decode_suffix data (i+c.utf8Size) (acc.push c) cs tail, String.data_push, List.append_assoc]
        rfl
  · simp only [h, ↓reduceIte, ↓reduceDIte, Option.some.injEq] at decoded ⊢
    subst chars
    simp
termination_by data.size - i
decreasing_by exact Nat.sub_lt_sub_left h (Nat.lt_add_of_pos_right c.utf8Size_pos)

theorem decodeUTF8At_matches (data : ByteArray) :
    (decodeUTF8At data 0).map String.mk = String.fromUTF8? data := by
  have validate : String.validateUTF8 data = (decodeUTF8At data 0).isSome := validate_suffix data 0
  cases dec : decodeUTF8At data 0 with
  | none => simp [String.fromUTF8?, validate, dec]
  | some chars =>
    have good : String.validateUTF8 data = true := by simp [validate, dec]
    simp only [String.fromUTF8?, good, ↓reduceDIte, Option.map_some, Option.some.injEq]
    apply String.ext
    have dataEq := decode_suffix data 0 "" chars dec
    exact dataEq.symm


end Scheduling
