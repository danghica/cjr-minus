import Lean

namespace Scheduling

private def byteLength : List Char → Nat := String.utf8ByteSize.go

private theorem byteLength_append (a b : List Char) : byteLength (a ++ b) = byteLength a + byteLength b := by
  induction a with
  | nil => simp [byteLength, String.utf8ByteSize.go]
  | cons x xs ih =>
    change byteLength (xs ++ b) + x.utf8Size = byteLength xs + x.utf8Size + byteLength b
    rw [ih]
    ac_rfl

private theorem byteLength_cons (c : Char) (cs : List Char) :
    byteLength (c :: cs) = c.utf8Size + byteLength cs := by
  change byteLength cs + c.utf8Size = _
  exact Nat.add_comm _ _

private theorem getAux_append (a : List Char) (c : Char) (xs : List Char) (i : String.Pos) :
    String.utf8GetAux (a ++ c :: xs) i ⟨i.byteIdx + byteLength a⟩ = c := by
  induction a generalizing i with
  | nil =>
    rw [List.nil_append, String.utf8GetAux]
    exact if_pos (String.Pos.ext (by simp [byteLength, String.utf8ByteSize.go]))
  | cons x a ih =>
    have h : i ≠ (⟨i.byteIdx + byteLength (x :: a)⟩ : String.Pos) := by
      intro eq
      have hh := congrArg String.Pos.byteIdx eq
      have pos := x.utf8Size_pos
      change i.byteIdx = i.byteIdx + byteLength (x :: a) at hh
      rw [byteLength_cons] at hh
      omega
    rw [List.cons_append, String.utf8GetAux, if_neg h]
    rw [show (⟨i.byteIdx + byteLength (x :: a)⟩ : String.Pos) =
        ⟨(i+x).byteIdx + byteLength a⟩ from String.Pos.ext (by
      simp [byteLength_cons, Nat.add_assoc])]
    exact ih (i + x)

private theorem get_append (a : List Char) (c : Char) (xs : List Char) :
    (String.mk (a ++ c :: xs)).get ⟨byteLength a⟩ = c := by
  simpa [String.get] using getAux_append a c xs 0

private theorem extractAux_stop (a b : List Char) (i : String.Pos) :
    String.extract.go₂ (a ++ b) i ⟨i.byteIdx + byteLength a⟩ = a := by
  induction a generalizing i with
  | nil =>
    cases b with
    | nil => rfl
    | cons c b =>
      rw [List.nil_append, String.extract.go₂]
      exact if_pos (String.Pos.ext (by simp [byteLength, String.utf8ByteSize.go]))
  | cons c a ih =>
    have h : i ≠ (⟨i.byteIdx + byteLength (c :: a)⟩ : String.Pos) := by
      intro eq
      have hh := congrArg String.Pos.byteIdx eq
      have pos := c.utf8Size_pos
      change i.byteIdx = i.byteIdx + byteLength (c :: a) at hh
      rw [byteLength_cons] at hh
      omega
    rw [List.cons_append, String.extract.go₂, if_neg h]
    rw [show (⟨i.byteIdx + byteLength (c :: a)⟩ : String.Pos) =
        ⟨(i+c).byteIdx + byteLength a⟩ from String.Pos.ext (by
      simp [byteLength_cons, Nat.add_assoc])]
    rw [ih (i+c)]

private theorem extractAux_skip (a b cs : List Char) (i : String.Pos) :
    String.extract.go₁ (a ++ (b ++ cs)) i ⟨i.byteIdx + byteLength a⟩
      ⟨i.byteIdx + byteLength a + byteLength b⟩ = b := by
  induction a generalizing i with
  | nil =>
    have same : (⟨i.byteIdx + byteLength []⟩ : String.Pos) = i := by
      apply String.Pos.ext
      simp [byteLength, String.utf8ByteSize.go]
    have endEq : (⟨i.byteIdx + byteLength [] + byteLength b⟩ : String.Pos) =
        ⟨i.byteIdx + byteLength b⟩ := by
      apply String.Pos.ext
      simp [byteLength, String.utf8ByteSize.go]
    rw [List.nil_append, same, endEq]
    have goal := extractAux_stop b cs i
    cases hb : b ++ cs <;> simpa [hb, String.extract.go₁, String.extract.go₂] using goal
  | cons c a ih =>
    have h : i ≠ (⟨i.byteIdx + byteLength (c :: a)⟩ : String.Pos) := by
      intro eq
      have hh := congrArg String.Pos.byteIdx eq
      have pos := c.utf8Size_pos
      change i.byteIdx = i.byteIdx + byteLength (c :: a) at hh
      rw [byteLength_cons] at hh
      omega
    rw [List.cons_append, String.extract.go₁, if_neg h]
    simpa [byteLength_cons, Nat.add_assoc] using ih (i+c)

private theorem byteLength_eq_zero {cs : List Char} (h : byteLength cs = 0) : cs = [] := by
  cases cs with
  | nil => rfl
  | cons c cs =>
    have pos := c.utf8Size_pos
    rw [byteLength_cons] at h
    omega

private theorem extract_append (a b cs : List Char) :
    (String.mk (a ++ (b ++ cs))).extract ⟨byteLength a⟩ ⟨byteLength a + byteLength b⟩ =
      String.mk b := by
  change (if byteLength a + byteLength b ≤ byteLength a then "" else
    String.mk (String.extract.go₁ (a ++ (b ++ cs)) 0 ⟨byteLength a⟩ ⟨byteLength a + byteLength b⟩)) =
    String.mk b
  split
  · rename_i h
    rw [byteLength_eq_zero (cs := b) (by change byteLength a + byteLength b ≤ byteLength a at h; omega)]
  · simpa using congrArg String.mk (extractAux_skip a b cs 0)

-- Lean 4.24 uses these private loops to state the equations of its string
-- primitives. The macros only name constants from the imported environment.
open Lean in
local macro "replaceLoop" : term => pure (mkIdent (.str (.str (.str (.num `_private.Init.Data.String.Basic 0) "String") "replace") "loop"))

open Lean in
local macro "replaceStep" : term => pure (mkIdent (.str (.str (.str (.str (.num `_private.Init.Data.String.Basic 0) "String") "replace") "loop") "eq_def"))

open Lean in
local macro "substrStep" : term => pure (mkIdent (.str (.str (.str (.str (.num `_private.Init.Data.String.Basic 0) "String") "substrEq") "loop") "eq_def"))

private theorem substr_singleton (seen : List Char) (c d : Char) (rest : List Char) (small : d.utf8Size = 1) :
    (String.mk (seen ++ c :: rest)).substrEq ⟨byteLength seen⟩ (String.mk [d]) 0 1 = (c == d) := by
  have h : byteLength seen + 1 ≤ (String.mk (seen ++ c :: rest)).endPos.byteIdx := by
    change byteLength seen + 1 ≤ byteLength (seen ++ c :: rest)
    rw [byteLength_append, byteLength_cons]
    have := c.utf8Size_pos
    omega
  have hend : (String.mk [d]).endPos.byteIdx = 1 := by
    change byteLength [d] = 1
    simp [small, byteLength, String.utf8ByteSize.go]
  unfold String.substrEq
  simp only [h, hend, decide_true, Bool.true_and, String.Pos.byteIdx_zero, Nat.zero_add, Nat.le_refl]
  rw [substrStep]
  simp only [Nat.lt_succ_self, ↓reduceDIte, get_append]
  have hd : (String.mk [d]).get 0 = d := rfl
  rw [hd, substrStep]
  change (c == d && (if byteLength seen + c.utf8Size < byteLength seen + 1 then _ else true)) = _
  have hc : ¬byteLength seen + c.utf8Size < byteLength seen + 1 := by have := c.utf8Size_pos; omega
  simp [hc]

def replaceChars (d : Char) (replacement : List Char) (text : List Char) : List Char :=
  text.flatMap fun c => if c = d then replacement else [c]

private theorem replaceLoop_correct (d : Char) (small : d.utf8Size = 1) (replacement : List Char)
    (rest pending left : List Char) (acc : String) :
    replaceLoop (String.mk (left ++ (pending ++ rest))) (String.mk [d]) (String.mk replacement)
      (by change 0 < byteLength [d]; rw [byteLength_cons, small]; omega)
      acc ⟨byteLength left⟩ ⟨byteLength left + byteLength pending⟩ =
      acc ++ String.mk (pending ++ replaceChars d replacement rest) := by
  have patternLen : (String.mk [d]).endPos.byteIdx = 1 := by
    change byteLength [d] = 1
    rw [byteLength_cons, small]
    rfl
  induction rest generalizing pending left acc with
  | nil =>
    rw [replaceStep]
    have atEnd : ((String.mk (left ++ (pending ++ []))).endPos).byteIdx =
        byteLength left + byteLength pending := by
      change byteLength (left ++ (pending ++ [])) = _
      simp [byteLength_append]
    simp only [patternLen, atEnd, Nat.lt_succ_self, ↓reduceDIte]
    rw [show (String.mk (left ++ (pending ++ []))).endPos =
      ⟨byteLength left + byteLength pending⟩ from String.Pos.ext atEnd]
    rw [extract_append left pending []]
    simp [replaceChars]
  | cons c rest ih =>
    let pos : String.Pos := ⟨byteLength left + byteLength pending⟩
    let s := String.mk (left ++ (pending ++ c :: rest))
    have cursor : (⟨byteLength (left ++ pending)⟩ : String.Pos) = pos :=
      String.Pos.ext (byteLength_append left pending)
    have repr : s = String.mk ((left ++ pending) ++ c :: rest) := by simp [s, List.append_assoc]
    have len : s.endPos.byteIdx = pos.byteIdx + (c.utf8Size + byteLength rest) := by
      change byteLength (left ++ (pending ++ c :: rest)) = _
      simp [byteLength_append, byteLength_cons, pos, Nat.add_assoc]
    have more : ¬ pos.byteIdx + 1 > s.endPos.byteIdx := by
      rw [len]
      have := c.utf8Size_pos
      omega
    have test : s.substrEq pos (String.mk [d]) 0 1 = (c == d) := by
      rw [repr, ← cursor, substr_singleton (left ++ pending) c d rest small]
    have advance : s.next pos = ⟨byteLength left + byteLength (pending ++ [c])⟩ := by
      apply String.Pos.ext
      have atChar : s.get pos = c := by rw [repr, ← cursor, get_append]
      rw [String.next, String.pos_add_char, atChar, byteLength_append, byteLength_cons]
      simp [pos, byteLength, String.utf8ByteSize.go, Nat.add_assoc]
    rw [replaceStep]
    change (if _ : pos.byteIdx + (String.mk [d]).endPos.byteIdx > s.endPos.byteIdx then _
      else if s.substrEq pos (String.mk [d]) 0 (String.mk [d]).endPos.byteIdx then _ else _) = _
    rw [dif_neg (by simpa only [patternLen] using more)]
    have test' : s.substrEq pos (String.mk [d]) 0 (String.mk [d]).endPos.byteIdx = (c == d) := by
      simpa only [patternLen] using test
    rw [test']
    by_cases hc : c = d
    · subst c
      have next : pos + String.mk [d] = ⟨byteLength (left ++ (pending ++ [d]))⟩ := by
        apply String.Pos.ext
        rw [String.Pos.addString_eq]
        change pos.byteIdx + (String.mk [d]).endPos.byteIdx = _
        rw [patternLen, byteLength_append, byteLength_append, byteLength_cons, small]
        simp [pos, byteLength, String.utf8ByteSize.go, Nat.add_assoc]
      simp only [beq_self_eq_true, ↓reduceIte]
      have nextNew := ih [] (left ++ (pending ++ [d])) (acc ++ String.mk pending ++ String.mk replacement)
      have prefixEq : s = String.mk ((left ++ (pending ++ [d])) ++ ([] ++ rest)) := by
        simp [s, List.append_assoc]
      rw [next, show s.extract ⟨byteLength left⟩ pos = String.mk pending from extract_append left pending (d :: rest)]
      simp only [replaceChars, List.flatMap_cons, ↓reduceIte]
      rw [← prefixEq] at nextNew
      simpa [s, List.append_assoc, String.append_assoc, replaceChars, byteLength, String.utf8ByteSize.go] using nextNew
    · simp only [beq_false_of_ne hc, Bool.false_eq_true, ↓reduceIte]
      rw [advance]
      have nextNew := ih (pending ++ [c]) left acc
      simpa [s, List.append_assoc, replaceChars, hc] using nextNew

theorem replace_ascii (text : String) (d : Char) (replacement : List Char) (small : d.utf8Size = 1) :
    text.replace (String.mk [d]) (String.mk replacement) = String.mk (replaceChars d replacement text.toList) := by
  cases text with
  | mk chars =>
    unfold String.replace
    have hn : (String.mk [d]).endPos.byteIdx ≠ 0 := by
      change byteLength [d] ≠ 0
      rw [byteLength_cons, small]
      omega
    rw [dif_neg hn]
    simpa [byteLength, String.utf8ByteSize.go, String.toList] using
      replaceLoop_correct d small replacement chars [] [] ""

def splitCharStep (d c : Char) (parts : List Char × List (List Char)) : List Char × List (List Char) :=
  if c = d then ([], parts.1 :: parts.2) else (c :: parts.1, parts.2)

def splitChars (d : Char) (cs : List Char) : List (List Char) :=
  let parts := cs.foldr (splitCharStep d) ([],[])
  parts.1 :: parts.2

private theorem splitChars_nonempty (d : Char) (cs : List Char) : splitChars d cs ≠ [] := by
  simp [splitChars]

private theorem splitChars_match (d : Char) (cs : List Char) : splitChars d (d :: cs) = [] :: splitChars d cs := by
  simp [splitChars, splitCharStep]

private theorem splitChars_other (d c : Char) (cs : List Char) (h : c ≠ d) :
    splitChars d (c :: cs) = (c :: (splitChars d cs).headD []) :: (splitChars d cs).tail := by
  simp [splitChars, splitCharStep, h]

private def withPrefix (pending : List Char) (parts : List (List Char)) : List String :=
  String.mk (pending ++ parts.headD []) :: parts.tail.map String.mk

private theorem splitAux_ascii (d : Char) (small : d.utf8Size = 1)
    (rest pending left : List Char) (out : List String) :
    String.splitOnAux (String.mk (left ++ (pending ++ rest))) (String.mk [d])
      ⟨byteLength left⟩ ⟨byteLength left + byteLength pending⟩ 0 out =
      out.reverse ++ withPrefix pending (splitChars d rest) := by
  have sepLen : (String.mk [d]).endPos.byteIdx = 1 := by
    change byteLength [d] = 1
    rw [byteLength_cons, small]
    rfl
  induction rest generalizing pending left out with
  | nil =>
    rw [String.splitOnAux]
    have atEnd : (String.mk (left ++ (pending ++ []))).atEnd ⟨byteLength left + byteLength pending⟩ = true := by
      change decide (byteLength (left ++ (pending ++ [])) ≤ byteLength left + byteLength pending) = true
      simp [byteLength_append]
    simp only [atEnd, ↓reduceIte, List.reverse_cons]
    rw [extract_append left pending []]
    simp [withPrefix, splitChars]
  | cons c rest ih =>
    let s := String.mk (left ++ (pending ++ c :: rest))
    let i : String.Pos := ⟨byteLength left + byteLength pending⟩
    have repr : s = String.mk ((left ++ pending) ++ c :: rest) := by simp [s, List.append_assoc]
    have cursor : (⟨byteLength (left ++ pending)⟩ : String.Pos) = i :=
      String.Pos.ext (byteLength_append left pending)
    have atChar : s.get i = c := by rw [repr, ← cursor, get_append]
    have hn : s.atEnd i = false := by
      have pos := c.utf8Size_pos
      change decide (byteLength (left ++ (pending ++ c :: rest)) ≤ byteLength left + byteLength pending) = false
      rw [byteLength_append, byteLength_append, byteLength_cons]
      apply decide_eq_false
      omega
    have hd : (String.mk [d]).get 0 = d := rfl
    have adv : s.next i = ⟨byteLength left + byteLength (pending ++ [c])⟩ := by
      apply String.Pos.ext
      rw [String.next, String.pos_add_char, atChar, byteLength_append, byteLength_cons]
      simp [i, byteLength, String.utf8ByteSize.go, Nat.add_assoc]
    have one : (String.mk [d]).next 0 = ⟨1⟩ := by
      apply String.Pos.ext
      simp [String.next, hd, small]
    have done : (String.mk [d]).atEnd ⟨1⟩ = true := by
      change decide ((String.mk [d]).endPos.byteIdx ≤ 1) = true
      simp [sepLen]
    rw [String.splitOnAux]
    change (if s.atEnd i then _ else if s.get i == (String.mk [d]).get 0 then _ else _) = _
    simp only [hn, Bool.false_eq_true, ↓reduceIte, atChar, hd]
    by_cases h : c = d
    · have test : (c == d) = true := by simp [h]
      simp only [test, ↓reduceIte, one, done]
      change String.splitOnAux s (String.mk [d]) (s.next i) (s.next i) 0
        (s.extract ⟨byteLength left⟩ (s.next i - ⟨1⟩) :: out) = _
      have prev : s.next i - ⟨1⟩ = i := by
        apply String.Pos.ext
        rw [String.next, show s.get i = d from atChar.trans h]
        change i.byteIdx + d.utf8Size - 1 = i.byteIdx
        omega
      have next : s.next i = ⟨byteLength (left ++ (pending ++ [d]))⟩ := by
        rw [adv, h]
        simp only [byteLength_append]
      have he : s.extract ⟨byteLength left⟩ i = String.mk pending := extract_append left pending (c :: rest)
      have hq := ih [] (left ++ (pending ++ [d])) (String.mk pending :: out)
      rw [prev, he, next, show splitChars d (c :: rest) = [] :: splitChars d rest by rw [h, splitChars_match]]
      simpa [s,h,List.append_assoc, withPrefix, byteLength, String.utf8ByteSize.go] using hq
    · simp only [beq_false_of_ne h, Bool.false_eq_true, ↓reduceIte]
      have idle : i - 0 = i := by apply String.Pos.ext; change i.byteIdx - 0 = i.byteIdx; simp
      change String.splitOnAux s (String.mk [d]) ⟨byteLength left⟩ (s.next (i - 0)) 0 out = _
      rw [idle, adv, splitChars_other d c rest h]
      simpa [s, List.append_assoc, withPrefix] using ih (pending ++ [c]) left out

theorem splitOn_ascii (text : String) (d : Char) (small : d.utf8Size = 1) :
    text.splitOn (String.mk [d]) = (splitChars d text.toList).map String.mk := by
  cases text with
  | mk rest =>
    unfold String.splitOn
    have h : String.mk [d] ≠ "" := by
      intro h
      have contra := congrArg String.data h
      cases contra
    simp only [beq_false_of_ne h, Bool.false_eq_true, ↓reduceIte]
    have eq : withPrefix [] (splitChars d rest) = (splitChars d rest).map String.mk := by
      cases h : splitChars d rest with
      | nil => exact False.elim (splitChars_nonempty d rest h)
      | cons p ps => rfl
    simpa [byteLength, String.utf8ByteSize.go, String.toList, eq] using splitAux_ascii d small rest [] [] []

private theorem setAux_append (a : List Char) (c value : Char) (xs : List Char) (i : String.Pos) :
    String.utf8SetAux value (a ++ c :: xs) i ⟨i.byteIdx + byteLength a⟩ = a ++ value :: xs := by
  induction a generalizing i with
  | nil =>
    rw [List.nil_append, List.nil_append, String.utf8SetAux]
    have h : i = (⟨i.byteIdx + byteLength []⟩ : String.Pos) := String.Pos.ext (by simp [byteLength, String.utf8ByteSize.go])
    rw [if_pos h]
  | cons x xs ih =>
    have h : i ≠ (⟨i.byteIdx + byteLength (x :: xs)⟩ : String.Pos) := by
      intro eq
      have hh := congrArg String.Pos.byteIdx eq
      have pos := x.utf8Size_pos
      change i.byteIdx = i.byteIdx + byteLength (x :: xs) at hh
      rw [byteLength_cons] at hh
      omega
    rw [List.cons_append, String.utf8SetAux, if_neg h]
    simpa [byteLength_cons, Nat.add_assoc] using congrArg (x :: ·) (ih (i+x))

private theorem mapAux_at (f : Char → Char) (rest prefixChars : List Char) :
    String.mapAux f ⟨byteLength prefixChars⟩ (String.mk (prefixChars ++ rest)) =
      String.mk (prefixChars ++ rest.map f) := by
  induction rest generalizing prefixChars with
  | nil =>
    rw [String.mapAux]
    have h : (String.mk (prefixChars ++ [])).atEnd ⟨byteLength prefixChars⟩ = true := by
      change decide (byteLength (prefixChars ++ []) ≤ byteLength prefixChars) = true
      simp
    rw [dif_pos h]
    rfl
  | cons c cs ih =>
    rw [String.mapAux]
    have h : (String.mk (prefixChars ++ c :: cs)).atEnd ⟨byteLength prefixChars⟩ = false := by
      have pos := c.utf8Size_pos
      change decide (byteLength (prefixChars ++ c :: cs) ≤ byteLength prefixChars) = false
      rw [byteLength_append, byteLength_cons]
      apply decide_eq_false
      omega
    simp only [h, Bool.false_eq_true, ↓reduceDIte, get_append]
    have same : (String.mk (prefixChars ++ c :: cs)).set ⟨byteLength prefixChars⟩ (f c) =
        String.mk (prefixChars ++ f c :: cs) := by
      simpa [String.set] using congrArg String.mk (setAux_append prefixChars c (f c) cs 0)
    rw [same]
    have next : (String.mk (prefixChars ++ f c :: cs)).next ⟨byteLength prefixChars⟩ =
        ⟨byteLength (prefixChars ++ [f c])⟩ := by
      apply String.Pos.ext
      rw [String.next, String.pos_add_char, get_append, byteLength_append, byteLength_cons]
      simp [byteLength, String.utf8ByteSize.go]
    rw [next]
    simpa [List.append_assoc] using ih (prefixChars ++ [f c])

theorem stringMap_chars (f : Char → Char) (text : String) :
    text.map f = String.mk (text.toList.map f) := by
  cases text with
  | mk cs => simpa [String.map, String.toList, byteLength, String.utf8ByteSize.go] using mapAux_at f cs []

@[local simp] private theorem zero_add_position (pos : String.Pos) : 0 + pos = pos := by
  cases pos
  apply String.Pos.ext
  simp [String.Pos.add_eq]

theorem string_starts_char (text : String) (d : Char) (small : d.utf8Size = 1) :
    text.startsWith (String.mk [d]) = (text.toList.head? == some d) := by
  cases text with
  | mk cs =>
    cases cs with
    | nil =>
      have p : (String.mk [d]).length = 1 := rfl
      have w : (String.mk [d]).utf8ByteSize = 1 := by
        change byteLength [d] = 1
        rw [byteLength_cons, small]
        rfl
      change (Substring.beq ((String.mk []).toSubstring.take (String.mk [d]).length) (String.mk [d]).toSubstring) = false
      simp [p, String.toSubstring, Substring.take, Substring.nextn, Substring.next, w, Substring.beq,
        Substring.bsize, String.endPos, show "".utf8ByteSize = 0 from rfl]
    | cons c cs =>
      have p : (String.mk [d]).length = 1 := rfl
      have w : (String.mk [d]).utf8ByteSize = 1 := by
        change byteLength [d] = 1
        rw [byteLength_cons, small]
        rfl
      have hn : (0 : String.Pos) ≠ (String.mk (c :: cs)).endPos := by
        intro eq
        have h := congrArg String.Pos.byteIdx eq
        change 0 = byteLength (c :: cs) at h
        rw [byteLength_cons] at h
        have := c.utf8Size_pos
        omega
      have advance : (String.mk (c :: cs)).next 0 = ⟨c.utf8Size⟩ := by
        have h : (String.mk (c :: cs)).get 0 = c := rfl
        rw [String.next, h]
        apply String.Pos.ext
        simp
      unfold String.startsWith
      rw [p]
      change (Substring.beq _ _) = (c == d)
      have take : (String.mk (c :: cs)).toSubstring.take 1 = ⟨String.mk (c :: cs),0,⟨c.utf8Size⟩⟩ := by
        simp [String.toSubstring, Substring.take, Substring.nextn, Substring.next, hn, advance]
      rw [take]
      by_cases hsize : c.utf8Size = 1
      · have h : (String.mk (c :: cs)).substrEq 0 (String.mk [d]) 0 1 = (c == d) :=
          substr_singleton [] c d cs small
        simpa [Substring.beq, Substring.bsize, String.toSubstring, String.endPos, w, hsize] using h
      · have diff : c ≠ d := fun eq => hsize (eq ▸ small)
        simp [Substring.beq, Substring.bsize, String.toSubstring, String.endPos, w,
          beq_false_of_ne hsize, beq_false_of_ne diff]

private theorem prevAux_last (prefixChars : List Char) (c : Char) (start : String.Pos) :
    String.utf8PrevAux (prefixChars ++ [c]) start ⟨start.byteIdx + byteLength (prefixChars ++ [c])⟩ =
      ⟨start.byteIdx + byteLength prefixChars⟩ := by
  induction prefixChars generalizing start with
  | nil =>
    rw [List.nil_append, String.utf8PrevAux]
    have eq : (⟨start.byteIdx + byteLength [c]⟩ : String.Pos) = start + c := by
      apply String.Pos.ext
      simp [byteLength, String.utf8ByteSize.go]
    rw [eq, if_pos (by exact Nat.le_refl _)]
    simp [byteLength, String.utf8ByteSize.go]
  | cons x xs ih =>
    rw [List.cons_append, String.utf8PrevAux]
    have h : ¬(⟨start.byteIdx + byteLength (x :: (xs ++ [c]))⟩ : String.Pos) ≤ start + x := by
      change ¬start.byteIdx + byteLength (x :: (xs ++ [c])) ≤ start.byteIdx + x.utf8Size
      rw [byteLength_cons]
      rw [byteLength_append, byteLength_cons]
      have := c.utf8Size_pos
      omega
    rw [if_neg h]
    simpa [byteLength_cons, Nat.add_assoc] using ih (start+x)

theorem string_ends_char (text : String) (d : Char) (small : d.utf8Size = 1) :
    text.endsWith (String.mk [d]) = (text.toList.getLast? == some d) := by
  have p : (String.mk [d]).length = 1 := rfl
  have w : (String.mk [d]).utf8ByteSize = 1 := by
    change byteLength [d] = 1
    rw [byteLength_cons, small]
    rfl
  cases text with
  | mk cs =>
    cases hs : cs.reverse with
    | nil =>
      have : cs = [] := by simpa using congrArg List.reverse hs
      subst cs
      change (Substring.beq ((String.mk []).toSubstring.takeRight (String.mk [d]).length) (String.mk [d]).toSubstring) = false
      simp [p, String.toSubstring, Substring.takeRight, w, Substring.beq,
        Substring.bsize, String.endPos, show "".utf8ByteSize = 0 from rfl]
    | cons c pre =>
      have hcs : cs = pre.reverse ++ [c] := by simpa [List.reverse_cons] using congrArg List.reverse hs
      rw [hcs]
      let s := String.mk (pre.reverse ++ [c])
      have hz : s.endPos ≠ 0 := by
        intro eq
        have h := congrArg String.Pos.byteIdx eq
        change byteLength (pre.reverse ++ [c]) = 0 at h
        rw [byteLength_append, byteLength_cons] at h
        have := c.utf8Size_pos
        omega
      have endpoint : s.endPos = ⟨byteLength pre.reverse + c.utf8Size⟩ := by
        apply String.Pos.ext
        change byteLength (pre.reverse ++ [c]) = _
        rw [byteLength_append, byteLength_cons]
        rfl
      have before : s.prev s.endPos = ⟨byteLength pre.reverse⟩ := by
        simpa [s, String.prev, String.endPos, String.utf8ByteSize] using prevAux_last pre.reverse c 0
      have take : s.toSubstring.takeRight 1 = ⟨s,⟨byteLength pre.reverse⟩,s.endPos⟩ := by
        simp [String.toSubstring, Substring.takeRight, Substring.prevn, Substring.prev, Substring.bsize, hz, before]
      unfold String.endsWith
      rw [p]
      change Substring.beq (s.toSubstring.takeRight 1) (String.mk [d]).toSubstring = _
      rw [take]
      have size : s.utf8ByteSize - byteLength pre.reverse = c.utf8Size := by
        have h := congrArg String.Pos.byteIdx endpoint
        change s.utf8ByteSize = byteLength pre.reverse + c.utf8Size at h
        omega
      by_cases same : c.utf8Size = 1
      · have test : s.substrEq ⟨byteLength pre.reverse⟩ (String.mk [d]) 0 1 = (c == d) :=
          substr_singleton pre.reverse c d [] small
        simp [Substring.beq, Substring.bsize, String.toSubstring, String.endPos, w, size, same, test, String.toList]
      · have diff : c ≠ d := fun eq => same (eq ▸ small)
        simp [Substring.beq, Substring.bsize, String.toSubstring, String.endPos, w, size, beq_false_of_ne same,
          beq_false_of_ne diff, String.toList]

open Lean in
local macro "intercalateGo" : term =>
  pure (mkIdent (.str (.str (.str (.num `_private.Init.Data.String.Basic 0) "String") "intercalate") "go"))

theorem intercalate_fold (sep head : String) (tail : List String) :
    sep.intercalate (head :: tail) = tail.foldl (fun acc next => acc ++ sep ++ next) head := by
  change intercalateGo head sep tail = _
  induction tail generalizing head with
  | nil => rfl
  | cons x xs ih => exact ih (head ++ sep ++ x)

end Scheduling
