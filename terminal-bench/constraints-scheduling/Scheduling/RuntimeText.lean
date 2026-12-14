import Scheduling.RuntimeCalendar
import Scheduling.StringReference

namespace Scheduling.ICS
open Cjr

def scalar (c : Char) : Val := num c.toNat
def scalars (cs : List Char) : Val := streamValue scalar cs
def textList (ss : List String) : Val := streamValue textValue ss

theorem scalar_eq {a b : Char} : binOpEval .eq (scalar a) (scalar b) = some (flag (a == b)) := by
  by_cases h : a = b
  · subst b; simp [scalar, binOpEval]
  · have hn : a.toNat ≠ b.toNat := by
      intro eq
      exact h (by simpa only [Char.ofNat_toNat] using congrArg Char.ofNat eq)
    have hi : (a.toNat : Int) ≠ b.toNat := by omega
    simp only [scalar, binOpEval, beq_false_of_ne hi, beq_false_of_ne h]

private def splitTextState (d : Char) (rows : List Char × List (List Char)) : Val :=
  .struct [scalar d, scalars rows.1, streamValue scalars rows.2]

private def splitTextStepFn : Val :=
  let args := Expr.var "splitTextStep"
  let row := Expr.structLoad args 0
  let x := Expr.structLoad args 1
  let delimiter := Expr.structLoad row 0
  let current := Expr.structLoad row 1
  let rest := Expr.structLoad row 2
  .recE none (some "splitTextStep")
    (.ifE (.binOp .eq x delimiter)
      (.struct [] [delimiter,.val emptyStream,streamCons current rest])
      (.struct [] [delimiter,streamCons x current,rest]))

private theorem splitTextStep_evaluates (d : Char) (rows : List Char × List (List Char)) (c : Char)
    (acc : Code (splitTextState d rows)) (item : Code (scalar c)) (s : State) :
    Evaluates (.app (.val splitTextStepFn) (.struct [] [acc.expr,item.expr])) s
      (splitTextState d (splitCharStep d c rows)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [splitTextState d rows, scalar c])
  let state := projectCode args 0 (v := splitTextState d rows) rfl
  let x := projectCode args 1 (v := scalar c) rfl
  let mark := projectCode state 0 (v := scalar d) rfl
  let line := projectCode state 1 (v := scalars rows.1) rfl
  let rest := projectCode state 2 (v := streamValue scalars rows.2) rfl
  by_cases h : c = d
  · rw [show splitCharStep d c rows = ([],rows.1 :: rows.2) by simp [splitCharStep, h]]
    exact .if_true (.binop (x.correct s) (mark.correct s) (by simpa [h] using scalar_eq (a := c) (b := d)))
      (.struct_cons (mark.correct s) (.struct_cons (.value _ _)
        (.struct_cons (streamCons_evaluates scalars line rest s) (.struct_nil _ _))))
  · rw [show splitCharStep d c rows = (c :: rows.1,rows.2) by simp [splitCharStep, h]]
    exact .if_false (.binop (x.correct s) (mark.correct s) (by
      simpa only [beq_false_of_ne h] using scalar_eq (a := c) (b := d)))
      (.struct_cons (mark.correct s) (.struct_cons (streamCons_evaluates scalar x line s)
        (.struct_cons (rest.correct s) (.struct_nil _ _))))

private def finishTextSplitFn : Val :=
  let row := Expr.var "textRows"
  .recE none (some "textRows") (streamCons (.structLoad row 1) (.structLoad row 2))

def splitTextCall (delimiter text : Expr) : Expr :=
  .app (.val finishTextSplitFn)
    (foldStreamCall (.val splitTextStepFn) (.struct [] [delimiter,.val emptyStream,.val emptyStream])
      (reverseStreamCall text))

theorem splitText_evaluates (d : Char) (small : d.utf8Size = 1) (str : String) (delimiter : Code (scalar d))
    (text : Code (textValue str)) (s : State) :
    Evaluates (splitTextCall delimiter.expr text.expr) s (textList (str.splitOn (String.mk [d]))) s := by
  let initial : Code (splitTextState d ([],[])) :=
    ⟨.struct [] [delimiter.expr,.val emptyStream,.val emptyStream], fun s =>
      .struct_cons (delimiter.correct s) (.struct_cons (.value _ _) (.struct_cons (.value _ _) (.struct_nil _ _)))⟩
  let input : Code (scalars str.toList.reverse) :=
    ⟨reverseStreamCall text.expr, reverseStream_evaluates scalar str.toList text⟩
  let rows := str.toList.foldr (splitCharStep d) ([],[])
  have h : Evaluates (foldStreamCall (.val splitTextStepFn) initial.expr input.expr) s (splitTextState d rows) s := by
    simpa only [List.foldl_reverse, rows] using
      foldStream_evaluates (splitTextState d) scalar (fun a b => splitCharStep d b a)
        splitTextStepFn (splitTextStep_evaluates d) ([],[]) str.toList.reverse (literal splitTextStepFn) initial input s
  apply Evaluates.app (.value _ _) h
  have map_eq (cs : List (List Char)) : textList (cs.map String.mk) = streamValue scalars cs := by
    induction cs with
    | nil => rfl
    | cons c cs ih => simp [textList, streamValue, textValue] at ih ⊢; exact ⟨rfl, ih⟩
  rw [splitOn_ascii str d small, map_eq]
  let a := literal (splitTextState d rows)
  exact streamCons_evaluates scalars (projectCode a 1 rfl) (projectCode a 2 rfl) s

private def allState (test context : Val) (good : Bool) : Val := .struct [test,context,flag good]

private def allStepFn : Val :=
  let args := Expr.var "allStep"
  let state := Expr.structLoad args 0
  let test := Expr.structLoad state 0
  let context := Expr.structLoad state 1
  .recE none (some "allStep")
    (.ifE (.structLoad state 2)
      (.struct [] [test,context,.app test (.struct [] [context,.structLoad args 1])])
      state)

private theorem allStep_evaluates {α : Type} (encode : α → Val) (predicate : α → Bool) (test context : Val)
    (correct : ∀ a (data : Code context) (value : Code (encode a)) s,
      Evaluates (.app (.val test) (.struct [] [data.expr,value.expr])) s (flag (predicate a)) s)
    (good : Bool) (a : α) (acc : Code (allState test context good)) (item : Code (encode a)) (s : State) :
    Evaluates (.app (.val allStepFn) (.struct [] [acc.expr,item.expr])) s
      (allState test context (good && predicate a)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [allState test context good, encode a])
  let old := projectCode args 0 (v := allState test context good) rfl
  let input := projectCode args 1 (v := encode a) rfl
  let cb := projectCode old 0 (v := test) rfl
  let data := projectCode old 1 (v := context) rfl
  let ok := projectCode old 2 (v := flag good) rfl
  cases good
  · exact .if_false (ok.correct s) (old.correct s)
  · exact .if_true (ok.correct s) (.struct_cons (cb.correct s) (.struct_cons (data.correct s)
      (.struct_cons (steps_trans (steps_under (.appL _) (cb.correct s)) (correct a data input s)) (.struct_nil _ _))))

def allStreamCall (test context input : Expr) : Expr :=
  .structLoad (foldStreamCall (.val allStepFn) (.struct [] [test,context,.val (flag true)]) input) 2

theorem allStream_evaluates {α : Type} (encode : α → Val) (predicate : α → Bool) (test context : Val)
    (correct : ∀ a (data : Code context) (value : Code (encode a)) s,
      Evaluates (.app (.val test) (.struct [] [data.expr,value.expr])) s (flag (predicate a)) s)
    (xs : List α) (callback : Code test) (data : Code context) (input : Code (streamValue encode xs)) (s : State) :
    Evaluates (allStreamCall callback.expr data.expr input.expr) s (flag (xs.all predicate)) s := by
  have h (xs : List α) (good : Bool) : xs.foldl (fun ok a => ok && predicate a) good = (good && xs.all predicate) := by
    induction xs generalizing good with
    | nil => simp
    | cons a xs ih => simp [ih, Bool.and_assoc]
  let initial : Code (allState test context true) :=
    ⟨.struct [] [callback.expr,data.expr,.val (flag true)], fun s =>
      .struct_cons (callback.correct s) (.struct_cons (data.correct s) (.struct_cons (.value _ _) (.struct_nil _ _)))⟩
  let result : Code (allState test context (xs.all predicate)) :=
    ⟨foldStreamCall (.val allStepFn) initial.expr input.expr, fun s => by
      simpa only [h, Bool.true_and] using foldStream_evaluates (allState test context) encode
        (fun ok a => ok && predicate a) allStepFn (allStep_evaluates encode predicate test context correct)
        true xs (literal allStepFn) initial input s⟩
  exact (projectCode result 2 (v := flag (xs.all predicate)) rfl).correct s

def inRange (lo hi : Nat) (x : Expr) : Expr :=
  .binOp .and (.binOp .le (.val (num lo)) x) (.binOp .le x (.val (num hi)))

theorem inRange_evaluates (lo hi x : Nat) (input : Code (num x)) (s : State) :
    Evaluates (inRange lo hi input.expr) s (flag (decide (lo ≤ x) && decide (x ≤ hi))) s := by
  have low := (leq (literal (num lo)) input).correct s
  have high := (leq input (literal (num hi))).correct s
  exact .binop low high (by simp [binOpEval])

def scalarRange (lo hi : Nat) (c : Char) : Bool := lo ≤ c.toNat && c.toNat ≤ hi

private def lowerScalarBody (x : Expr) : Expr :=
  .ifE (inRange 65 90 x) (.binOp .plus x (.val (num 32))) x

private def upperScalarBody (x : Expr) : Expr :=
  .ifE (inRange 97 122 x) (.binOp .minus x (.val (num 32))) x

private theorem ascii_ofNat (n : Nat) (h : n < 128) : (Char.ofNat n).toNat = n := by
  rw [Char.ofNat, dif_pos (show Char.isValidCharNat n from Or.inl (by omega))]
  rfl

private theorem lowerScalar_evaluates (c : Char) (input : Code (scalar c)) (s : State) :
    Evaluates (lowerScalarBody input.expr) s (scalar c.toLower) s := by
  have test := inRange_evaluates 65 90 c.toNat input s
  by_cases h : 65 ≤ c.toNat ∧ c.toNat ≤ 90
  · have he : scalar c.toLower = num (c.toNat+32 : Nat) := by
      unfold Char.toLower scalar
      rw [if_pos h, ascii_ofNat _ (by omega)]
    rw [he]
    exact .if_true (by simp [h.1, h.2] at test; exact test) ((plus input (literal (num 32))).correct s)
  · have he : c.toLower = c := by simp [Char.toLower, h]
    have flagFalse : (decide (65 ≤ c.toNat) && decide (c.toNat ≤ 90)) = false := by simp; omega
    rw [he]
    exact .if_false (flagFalse ▸ test) (input.correct s)

private theorem upperScalar_evaluates (c : Char) (input : Code (scalar c)) (s : State) :
    Evaluates (upperScalarBody input.expr) s (scalar c.toUpper) s := by
  have test := inRange_evaluates 97 122 c.toNat input s
  by_cases h : 97 ≤ c.toNat ∧ c.toNat ≤ 122
  · have he : scalar c.toUpper = num (c.toNat-32 : Nat) := by
      unfold Char.toUpper scalar
      rw [if_pos h, ascii_ofNat _ (by omega)]
    rw [he]
    let upper := op .minus input (literal (num 32)) (v := scalar c) (out := num (c.toNat-32 : Nat))
      (by simp [scalar, binOpEval, Int.ofNat_sub (show 32 ≤ c.toNat by omega)])
    exact .if_true (by simp [h.1, h.2] at test; exact test) (upper.correct s)
  · have he : c.toUpper = c := by simp [Char.toUpper, h]
    have flagFalse : (decide (97 ≤ c.toNat) && decide (c.toNat ≤ 122)) = false := by simp; omega
    rw [he]
    exact .if_false (flagFalse ▸ test) (input.correct s)

private def convertCase (upper : Bool) (c : Char) := if upper then c.toUpper else c.toLower

private def caseStepFn (upper : Bool) : Val :=
  let args := Expr.var "caseStep"
  let data := Expr.structLoad args 1
  .recE none (some "caseStep")
    (streamCons (if upper then upperScalarBody data else lowerScalarBody data) (.structLoad args 0))

private theorem caseStep_evaluates (upper : Bool) (cs : List Char) (c : Char)
    (acc : Code (scalars cs)) (input : Code (scalar c)) (s : State) :
    Evaluates (.app (.val (caseStepFn upper)) (.struct [] [acc.expr,input.expr])) s
      (scalars (convertCase upper c :: cs)) s := by
  cases upper <;>
    apply Evaluates.app (.value _ _) (.struct_cons (acc.correct s)
      (.struct_cons (input.correct s) (.struct_nil _ _)))
  all_goals
    let args := literal (.struct [scalars cs, scalar c])
    let x := projectCode args 1 (v := scalar c) rfl
    let tail := projectCode args 0 (v := scalars cs) rfl
    first
    | exact streamCons_evaluates scalar ⟨lowerScalarBody x.expr, lowerScalar_evaluates c x⟩ tail s
    | exact streamCons_evaluates scalar ⟨upperScalarBody x.expr, upperScalar_evaluates c x⟩ tail s

def textCaseCall (upper : Bool) (text : Expr) : Expr :=
  foldStreamCall (.val (caseStepFn upper)) (.val emptyStream) (reverseStreamCall text)

theorem textCase_evaluates (upper : Bool) (str : String) (text : Code (textValue str)) (s : State) :
    Evaluates (textCaseCall upper text.expr) s (textValue (if upper then str.toUpper else str.toLower)) s := by
  let input : Code (scalars str.toList.reverse) :=
    ⟨reverseStreamCall text.expr, reverseStream_evaluates scalar str.toList text⟩
  have h (cs : List Char) :
      cs.foldr (fun c acc => convertCase upper c :: acc) [] = cs.map (convertCase upper) := by
    induction cs with
    | nil => rfl
    | cons c cs ih => simp [ih]
  have eval := foldStream_evaluates scalars scalar (fun acc c => convertCase upper c :: acc)
    (caseStepFn upper) (caseStep_evaluates upper) [] str.toList.reverse (literal (caseStepFn upper)) (literal emptyStream) input s
  cases upper <;> simpa [List.foldl_reverse, h, String.toUpper, String.toLower, stringMap_chars, convertCase] using eval

theorem strings_equal_evaluates (a b : String) (left : Code (textValue a)) (right : Code (textValue b))
    (s : State) : Evaluates (equalNumbersCall left.expr right.expr) s (flag (a == b)) s := by
  have eqn (xs : List Char) : streamValue (fun n : Nat => num n) (xs.map Char.toNat) =
      streamValue (fun c : Char => num c.toNat) xs := by
    induction xs with
    | nil => rfl
    | cons x xs ih => simp [streamValue, ih]
  have h := equalNumbers_evaluates (a.toList.map Char.toNat) (b.toList.map Char.toNat)
    (show Code (streamValue (fun n : Nat => num n) (a.toList.map Char.toNat)) from
      ⟨left.expr, fun s => eqn a.toList ▸ left.correct s⟩)
    (show Code (streamValue (fun n : Nat => num n) (b.toList.map Char.toNat)) from
      ⟨right.expr, fun s => eqn b.toList ▸ right.correct s⟩) s
  have same : (a.toList.map Char.toNat == b.toList.map Char.toNat) = (a == b) := by
    by_cases eq : a = b
    · simp [eq]
    · have different : a.toList.map Char.toNat ≠ b.toList.map Char.toNat := by
        intro he
        apply eq
        have k := congrArg (fun xs : List Nat => xs.map Char.ofNat) he
        simp only [List.map_map, Function.comp_def, Char.ofNat_toNat] at k
        cases a
        cases b
        exact congrArg String.mk (by simpa [String.toList] using k)
      simp only [beq_false_of_ne different, beq_false_of_ne eq]
  exact same ▸ h

def appendTextCall (a b : Expr) : Expr := appendStreamCall a b

theorem appendText_evaluates (a b : String) (left : Code (textValue a)) (right : Code (textValue b)) (s : State) :
    Evaluates (appendTextCall left.expr right.expr) s (textValue (a ++ b)) s := by
  simpa only [textValue, String.toList, String.data_append] using appendStream_evaluates scalar a.toList b.toList left right s

private def joinState (separator value : String) : Val := .struct [textValue separator, textValue value]

private def joinStepFn : Val :=
  let args := Expr.var "joinText"
  let state := Expr.structLoad args 0
  let sep := Expr.structLoad state 0
  let acc := Expr.structLoad state 1
  .recE none (some "joinText")
    (.struct [] [sep, appendTextCall (appendTextCall acc sep) (.structLoad args 1)])

private theorem joinStep_evaluates (sep acc part : String) (state : Code (joinState sep acc))
    (item : Code (textValue part)) (s : State) :
    Evaluates (.app (.val joinStepFn) (.struct [] [state.expr,item.expr])) s (joinState sep (acc ++ sep ++ part)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (state.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [joinState sep acc,textValue part])
  let state := projectCode args 0 (v := joinState sep acc) rfl
  let delimiter := projectCode state 0 (v := textValue sep) rfl
  let prior := projectCode state 1 (v := textValue acc) rfl
  let text := projectCode args 1 (v := textValue part) rfl
  let withSeparator : Code (textValue (acc ++ sep)) :=
    ⟨appendTextCall prior.expr delimiter.expr, appendText_evaluates acc sep prior delimiter⟩
  exact .struct_cons (delimiter.correct s) (.struct_cons
    (appendText_evaluates (acc ++ sep) part withSeparator text s) (.struct_nil _ _))

private def joinFn : Val :=
  let args := Expr.var "joinParts"
  let source := Expr.structLoad args 1
  .recE none (some "joinParts")
    (.ifE (streamEmpty source) (.val emptyStream)
      (.structLoad (foldStreamCall (.val joinStepFn)
        (.struct [] [.structLoad args 0, .structLoad source 1]) (.structLoad source 2)) 1))

def intercalateCall (sep parts : Expr) : Expr := .app (.val joinFn) (.struct [] [sep,parts])

theorem intercalate_evaluates (sep : String) (ps : List String) (separator : Code (textValue sep))
    (parts : Code (textList ps)) (s : State) :
    Evaluates (intercalateCall separator.expr parts.expr) s (textValue (sep.intercalate ps)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (separator.correct s) (.struct_cons (parts.correct s) (.struct_nil _ _)))
  let args := literal (.struct [textValue sep,textList ps])
  let sepCode := projectCode args 0 (v := textValue sep) rfl
  let input := projectCode args 1 (v := textList ps) rfl
  cases ps with
  | nil => exact .if_true (streamEmpty_evaluates textValue [] input s) (.value _ _)
  | cons p ps =>
    apply Evaluates.if_false (streamEmpty_evaluates textValue (p :: ps) input s)
    let first := projectCode input 1 (v := textValue p) rfl
    let tail := projectCode input 2 (v := textList ps) rfl
    let initial : Code (joinState sep p) :=
      ⟨.struct [] [sepCode.expr,first.expr], fun s =>
        .struct_cons (sepCode.correct s) (.struct_cons (first.correct s) (.struct_nil _ _))⟩
    let output : Code (joinState sep (sep.intercalate (p :: ps))) :=
      ⟨foldStreamCall (.val joinStepFn) initial.expr tail.expr, fun s => by
        simpa only [intercalate_fold] using foldStream_evaluates (joinState sep) textValue
          (fun acc part => acc ++ sep ++ part) joinStepFn (joinStep_evaluates sep)
          p ps (literal joinStepFn) initial tail s⟩
    exact (projectCode output 1 (v := textValue (sep.intercalate (p :: ps))) rfl).correct s

end Scheduling.ICS
