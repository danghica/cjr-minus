import Scheduling.Lexer
import Scheduling.RuntimeFold

namespace Scheduling.ICS
open Cjr

def byteStream : Bytes → Val := streamValue fun b : Nat => num b
def lineStream : List Bytes → Val := streamValue byteStream

private def rowState (rows : Bytes × List Bytes) : Val :=
  .struct [byteStream rows.1, lineStream rows.2]

private def splitStepBody (args : Expr) : Expr :=
  let byte := Expr.structLoad args 1
  let column := Expr.structLoad (.structLoad args 0) 0
  let rest := Expr.structLoad (.structLoad args 0) 1
  .ifE (.binOp .eq byte (.val (num 10)))
    (.struct [] [.val emptyStream, streamCons column rest])
    (.struct [] [streamCons byte column, rest])

private def splitStep : Val := .recE none (some "splitArgs") (splitStepBody (.var "splitArgs"))

private theorem splitStep_evaluates (r : Bytes × List Bytes) (b : Nat)
    (acc : Code (rowState r)) (item : Code (num b)) (s : State) :
    Evaluates (.app (.val splitStep) (.struct [] [acc.expr, item.expr]))
      s (rowState (pushByte b r)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [rowState r, num b])
  let byte := projectCode args 1 (v := num b) rfl
  let state := projectCode args 0 (v := rowState r) rfl
  let column := projectCode state 0 (v := byteStream r.1) rfl
  let rest := projectCode state 1 (v := lineStream r.2) rfl
  by_cases hb : b = 10
  · have test : binOpEval .eq (num b) (num 10) = some (flag true) := by subst b; rfl
    rw [show pushByte b r = ([], r.1 :: r.2) by simp [pushByte, hb]]
    exact .if_true (.binop (byte.correct s) (.value _ _) test)
      (.struct_cons (.value _ _)
        (.struct_cons (streamCons_evaluates byteStream column rest s) (.struct_nil _ _)))
  · have hne : (b : Int) ≠ 10 := by omega
    have test : binOpEval .eq (num b) (num 10) = some (flag false) := by
      simp [binOpEval, hne]
    rw [show pushByte b r = (b :: r.1, r.2) by simp [pushByte, hb]]
    exact .if_false (.binop (byte.correct s) (.value _ _) test)
      (.struct_cons (streamCons_evaluates (fun n : Nat => num n) byte column s)
        (.struct_cons (rest.correct s) (.struct_nil _ _)))

private def splitRowsFn : Val :=
  let rows := Expr.var "splitRows"
  .recE none (some "splitRows") (streamCons (.structLoad rows 0) (.structLoad rows 1))

/-- Split a raw byte stream at LF, preserving empty rows, CR bytes, and the
final unterminated row for the unfolding pass. -/
def physicalCall (input : Expr) : Expr :=
  .app (.val splitRowsFn)
    (foldStreamCall (.val splitStep) (.val (rowState ([], []))) (reverseStreamCall input))

theorem physical_evaluates (bs : Bytes) (input : Code (byteStream bs)) (s : State) :
    Evaluates (physicalCall input.expr) s (lineStream (physical bs)) s := by
  let reversed : Code (byteStream bs.reverse) :=
    ⟨reverseStreamCall input.expr, reverseStream_evaluates (fun b : Nat => num b) bs input⟩
  let rows := bs.foldr pushByte ([], [])
  have hRows : Evaluates
      (foldStreamCall (.val splitStep) (.val (rowState ([], []))) reversed.expr)
      s (rowState rows) s := by
    simpa [rows] using foldStream_evaluates rowState (fun b : Nat => num b)
      (fun r b => pushByte b r) splitStep splitStep_evaluates
      ([], []) bs.reverse (literal splitStep) (literal (rowState ([], []))) reversed s
  rw [physical_correct]
  apply Evaluates.app (.value _ _) hRows
  let args := literal (rowState rows)
  exact streamCons_evaluates byteStream (projectCode args 0 rfl) (projectCode args 1 rfl) s

theorem physical_matches (bs : Bytes) (input : Code (byteStream bs)) (s : State) :
    ∃ v, Evaluates (physicalCall input.expr) s v s ∧
      decodeStream (decodeStream readNum) v = some (physical bs) :=
  ⟨_, physical_evaluates bs input s,
    decode_stream byteStream (decodeStream readNum)
      (decode_stream (fun n : Nat => num n) readNum (fun _ => rfl)) _⟩

private abbrev byteValue (b : Nat) : Val := num b

private def byteEq (x : Expr) (b : Nat) : Expr := .binOp .eq x (.val (byteValue b))

private def byteEqCode {x : Nat} (source : Code (byteValue x)) (b : Nat) :
    Code (flag (x == b)) :=
  op .eq source (literal (byteValue b)) (by
    by_cases h : x = b
    · subst b; simp [binOpEval]
    · have hi : (x : Int) ≠ b := by omega
      simp [binOpEval, beq_false_of_ne h, beq_false_of_ne hi])

private def stripReversedFn : Val :=
  let bytes := Expr.var "stripReversed"
  .recE none (some "stripReversed")
    (.ifE (byteEq (headOrCall bytes (.val (num 0))) 13) (.structLoad bytes 2) bytes)

def stripCRCall (raw : Expr) : Expr :=
  reverseStreamCall (.app (.val stripReversedFn) (reverseStreamCall raw))

private theorem stripReversed_evaluates (xs : Bytes) (source : Code (byteStream xs)) (s : State) :
    Evaluates (.app (.val stripReversedFn) source.expr) s
      (byteStream (if xs.headD 0 == 13 then xs.tail else xs)) s := by
  apply Evaluates.app (.value _ _) (source.correct s)
  let bytes := literal (byteStream xs)
  let head : Code (byteValue (xs.headD 0)) :=
    ⟨headOrCall bytes.expr (.val (num 0)), headOr_evaluates byteValue xs 0 bytes (literal (num 0))⟩
  cases xs with
  | nil =>
    exact .if_false ((byteEqCode head 13).correct s) (bytes.correct s)
  | cons b xs =>
    cases hb : b == 13 with
    | false =>
      rw [if_neg (by simpa using hb)]
      exact .if_false (hb ▸ (byteEqCode head 13).correct s) (bytes.correct s)
    | true =>
      rw [if_pos (by simpa using hb)]
      exact .if_true (hb ▸ (byteEqCode head 13).correct s) ((projectCode bytes 2 rfl).correct s)

theorem stripCR_evaluates (raw : Bytes) (source : Code (byteStream raw)) (s : State) :
    Evaluates (stripCRCall source.expr) s (byteStream (stripCR raw)) s := by
  let reversed : Code (byteStream raw.reverse) :=
    ⟨reverseStreamCall source.expr, reverseStream_evaluates byteValue raw source⟩
  let trimmed := if raw.reverse.headD 0 == 13 then raw.reverse.tail else raw.reverse
  let intermediate : Code (byteStream trimmed) :=
    ⟨.app (.val stripReversedFn) reversed.expr, stripReversed_evaluates raw.reverse reversed⟩
  have equation : trimmed.reverse = stripCR raw := by
    dsimp only [trimmed]
    cases h : raw.reverse with
    | nil =>
      have : raw = [] := by simpa using congrArg List.reverse h
      simp [this, stripCR]
    | cons b xs =>
      have hr : raw = xs.reverse ++ [b] := by simpa [List.reverse_cons] using congrArg List.reverse h
      by_cases hb : b = 13 <;> simp [stripCR, hr, hb]
  exact equation ▸ reverseStream_evaluates byteValue trimmed intermediate s

private def control (b : Nat) : Bool := b == 13 || b == 0

private def either (a b : Expr) : Expr := .ifE a (.val (flag true)) b

private def eitherCode {a b : Bool} (left : Code (flag a)) (right : Code (flag b)) :
    Code (flag (a || b)) :=
  ⟨either left.expr right.expr, fun s => by
    cases a
    · exact .if_false (left.correct s) (right.correct s)
    · exact .if_true (left.correct s) (.value _ _)⟩

private def controlStep : Val :=
  let args := Expr.var "controlArgs"
  let b := Expr.structLoad args 1
  .recE none (some "controlArgs") (either (.structLoad args 0) (either (byteEq b 13) (byteEq b 0)))

private theorem controlStep_evaluates (found : Bool) (b : Nat) (acc : Code (flag found))
    (item : Code (byteValue b)) (s : State) :
    Evaluates (.app (.val controlStep) (.struct [] [acc.expr, item.expr]))
      s (flag (found || control b)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [flag found, byteValue b])
  let old := projectCode args 0 (v := flag found) rfl
  let x := projectCode args 1 (v := byteValue b) rfl
  exact (eitherCode old (eitherCode (byteEqCode x 13) (byteEqCode x 0))).correct s

private def controlCall (line : Expr) : Expr :=
  foldStreamCall (.val controlStep) (.val (flag false)) line

private theorem controlCall_evaluates (line : Bytes) (bytes : Code (byteStream line)) (s : State) :
    Evaluates (controlCall bytes.expr) s (flag (line.contains 13 || line.contains 0)) s := by
  have eqn (init : Bool) (xs : Bytes) :
      xs.foldl (fun a b => a || control b) init = (init || xs.contains 13 || xs.contains 0) := by
    induction xs generalizing init with
    | nil => simp
    | cons b xs ih =>
      rw [List.foldl_cons, ih]
      simp only [List.contains_cons, control, BEq.comm (a := 13) (b := b), BEq.comm (a := 0) (b := b)]
      ac_rfl
  simpa only [eqn, Bool.false_or] using foldStream_evaluates flag byteValue (fun a b => a || control b)
    controlStep controlStep_evaluates false line (literal controlStep) (literal (flag false)) bytes s

def badEnd := "bare CR at end of calendar"
def badControl := "invalid control byte in calendar"
def orphan := "orphan folded line"

private def unfoldErrorTag (e : String) : Nat :=
  if e = badEnd then 1 else if e = badControl then 2 else 3

private theorem unfoldErrorTag_nonzero (e : String) : (unfoldErrorTag e == 0) = false := by
  unfold unfoldErrorTag
  split <;> first | rfl | split <;> rfl

def unfoldResult : Except String (List Bytes) → Val
  | .ok xs => .struct [num 0, lineStream xs]
  | .error e => .struct [num (unfoldErrorTag e), emptyStream]

private def goodLines (xs : Expr) : Expr := .struct [] [.val (num 0), xs]

private theorem goodLines_evaluates (xs : List Bytes) (source : Code (lineStream xs)) (s : State) :
    Evaluates (goodLines source.expr) s (unfoldResult (.ok xs)) s :=
  .struct_cons (.value _ _) (.struct_cons (source.correct s) (.struct_nil _ _))

private def leadingWhitespace (line : Expr) : Expr :=
  let first := headOrCall line (.val (num 0))
  either (byteEq first 32) (byteEq first 9)

private theorem leadingWhitespace_evaluates (xs : Bytes) (line : Code (byteStream xs)) (s : State) :
    Evaluates (leadingWhitespace line.expr) s (flag ((xs.head? == some 32) || (xs.head? == some 9))) s := by
  let first : Code (num (xs.headD 0)) :=
    ⟨headOrCall line.expr (.val (num 0)), headOr_evaluates byteValue xs 0 line (literal (num 0))⟩
  have h := (eitherCode (byteEqCode first 32) (byteEqCode first 9)).correct s
  cases xs <;> simpa using h

private def unfoldContentFn : Val :=
  let args := Expr.var "unfoldContent"
  let lines := Expr.structLoad args 0
  let line := Expr.structLoad args 1
  let previous := Expr.structLoad lines 1
  let noPrevious := Expr.val (unfoldResult (.error orphan))
  .recE none (some "unfoldContent")
    (.ifE (controlCall line) (.val (unfoldResult (.error badControl)))
      (.ifE (leadingWhitespace line)
        (.ifE (streamEmpty lines) noPrevious
          (.ifE (streamEmpty previous) noPrevious
            (goodLines (streamCons (appendStreamCall previous (.structLoad line 2)) (.structLoad lines 2)))))
        (goodLines (streamCons line lines))))

private theorem unfoldContent_evaluates (ls : List Bytes) (xs : Bytes) (prev : Code (lineStream ls))
    (line : Code (byteStream xs)) (s : State) :
    Evaluates (.app (.val unfoldContentFn) (.struct [] [prev.expr, line.expr]))
      s (unfoldResult (unfoldStep ls xs)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (prev.correct s) (.struct_cons (line.correct s) (.struct_nil _ _)))
  let args := literal (.struct [lineStream ls, byteStream xs])
  let lines := projectCode args 0 (v := lineStream ls) rfl
  let bytes := projectCode args 1 (v := byteStream xs) rfl
  have controlTest := controlCall_evaluates xs bytes s
  have leading := leadingWhitespace_evaluates xs bytes s
  cases h : xs.contains 13 || xs.contains 0 with
  | true =>
    rw [show unfoldStep ls xs = .error badControl by simp only [unfoldStep, h, ↓reduceIte, badControl]]
    exact .if_true (h ▸ controlTest) (.value _ _)
  | false =>
    apply Evaluates.if_false (h ▸ controlTest)
    cases ht : (xs.head? == some 32) || (xs.head? == some 9) with
    | false =>
      rw [show unfoldStep ls xs = .ok (xs :: ls) by simp only [unfoldStep, h, ht, Bool.false_eq_true, ↓reduceIte]]
      apply Evaluates.if_false (ht ▸ leading)
      exact goodLines_evaluates (xs :: ls)
        ⟨streamCons bytes.expr lines.expr, streamCons_evaluates byteStream bytes lines⟩ s
    | true =>
      apply Evaluates.if_true (ht ▸ leading)
      cases ls with
      | nil =>
        rw [show unfoldStep [] xs = .error orphan by
          simp only [unfoldStep, h, ht, Bool.false_eq_true, ↓reduceIte, orphan]]
        exact .if_true (streamEmpty_evaluates byteStream [] lines s) (.value _ _)
      | cons p ls =>
        apply Evaluates.if_false (streamEmpty_evaluates byteStream (p :: ls) lines s)
        let item := projectCode lines 1 (v := byteStream p) rfl
        cases p with
        | nil =>
          rw [show unfoldStep ([] :: ls) xs = .error orphan by
            simp only [unfoldStep, h, ht, Bool.false_eq_true, ↓reduceIte, orphan, List.isEmpty_nil]]
          exact .if_true (streamEmpty_evaluates byteValue [] item s) (.value _ _)
        | cons a ps =>
          apply Evaluates.if_false (streamEmpty_evaluates byteValue (a :: ps) item s)
          cases xs with
          | nil => simp at ht
          | cons b xs =>
            rw [show unfoldStep ((a :: ps) :: ls) (b :: xs) = .ok (((a :: ps) ++ xs) :: ls) by
              simp only [unfoldStep, h, ht, Bool.false_eq_true, ↓reduceIte, List.isEmpty_cons]; rfl]
            let tail := projectCode bytes 2 (v := byteStream xs) rfl
            let folded : Code (byteStream ((a :: ps) ++ xs)) :=
              ⟨appendStreamCall item.expr tail.expr, appendStream_evaluates byteValue (a :: ps) xs item tail⟩
            let rest := projectCode lines 2 (v := lineStream ls) rfl
            exact goodLines_evaluates _ ⟨streamCons folded.expr rest.expr,
              streamCons_evaluates byteStream folded rest⟩ s

private def unfoldUpdate (acc : Except String (List Bytes)) (raw : Bytes) :=
  acc.bind fun lines => unfoldStep lines (stripCR raw)

private def unfoldRowFn : Val :=
  let args := Expr.var "unfoldRow"
  let acc := Expr.structLoad args 0
  .recE none (some "unfoldRow")
    (.ifE (byteEq (.structLoad acc 0) 0)
      (.app (.val unfoldContentFn) (.struct [] [.structLoad acc 1, stripCRCall (.structLoad args 1)]))
      acc)

private theorem unfoldRow_evaluates (result : Except String (List Bytes)) (raw : Bytes)
    (acc : Code (unfoldResult result)) (item : Code (byteStream raw)) (s : State) :
    Evaluates (.app (.val unfoldRowFn) (.struct [] [acc.expr, item.expr]))
      s (unfoldResult (unfoldUpdate result raw)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [unfoldResult result, byteStream raw])
  let state := projectCode args 0 (v := unfoldResult result) rfl
  let bytes := projectCode args 1 (v := byteStream raw) rfl
  cases result with
  | error e =>
    let code := projectCode state 0 (v := num (unfoldErrorTag e)) rfl
    exact .if_false (unfoldErrorTag_nonzero e ▸ (byteEqCode code 0).correct s) (state.correct s)
  | ok ls =>
    let code := projectCode state 0 (v := num 0) rfl
    apply Evaluates.if_true ((byteEqCode code 0).correct s)
    let lines := projectCode state 1 (v := lineStream ls) rfl
    let contents : Code (byteStream (stripCR raw)) := ⟨stripCRCall bytes.expr, stripCR_evaluates raw bytes⟩
    exact unfoldContent_evaluates ls (stripCR raw) lines contents s

private def collectNonempty (ls : List Bytes) (line : Bytes) :=
  if line.isEmpty then ls else line :: ls

private def collectNonemptyFn : Val :=
  let args := Expr.var "collectLine"
  let old := Expr.structLoad args 0
  let line := Expr.structLoad args 1
  .recE none (some "collectLine") (.ifE (streamEmpty line) old (streamCons line old))

private theorem collectNonempty_evaluates (ls : List Bytes) (xs : Bytes) (acc : Code (lineStream ls))
    (item : Code (byteStream xs)) (s : State) :
    Evaluates (.app (.val collectNonemptyFn) (.struct [] [acc.expr, item.expr]))
      s (lineStream (collectNonempty ls xs)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [lineStream ls, byteStream xs])
  let old := projectCode args 0 (v := lineStream ls) rfl
  let line := projectCode args 1 (v := byteStream xs) rfl
  cases xs with
  | nil => exact .if_true (streamEmpty_evaluates byteValue [] line s) (old.correct s)
  | cons x xs =>
    exact .if_false (streamEmpty_evaluates byteValue (x :: xs) line s)
      (streamCons_evaluates byteStream line old s)

private def collectCall (lines : Expr) : Expr :=
  foldStreamCall (.val collectNonemptyFn) (.val emptyStream) lines

private theorem collect_evaluates (xs : List Bytes) (source : Code (lineStream xs)) (s : State) :
    Evaluates (collectCall source.expr) s (lineStream (xs.reverse.filter (!·.isEmpty))) s := by
  have h (xs acc : List Bytes) :
      xs.foldl collectNonempty acc = xs.reverse.filter (!·.isEmpty) ++ acc := by
    induction xs generalizing acc with
    | nil => rfl
    | cons x xs ih =>
      rw [List.foldl_cons, ih]
      cases x <;> simp [collectNonempty, List.reverse_cons, List.filter_append, List.append_assoc]
  simpa only [h, List.append_nil] using foldStream_evaluates lineStream byteStream collectNonempty
    collectNonemptyFn collectNonempty_evaluates [] xs (literal collectNonemptyFn) (literal emptyStream) source s

private def finishUnfoldFn : Val :=
  let acc := Expr.var "finishUnfold"
  .recE none (some "finishUnfold")
    (.ifE (byteEq (.structLoad acc 0) 0) (goodLines (collectCall (.structLoad acc 1))) acc)

private theorem finishUnfold_evaluates (r : Except String (List Bytes)) (acc : Code (unfoldResult r))
    (s : State) :
    Evaluates (.app (.val finishUnfoldFn) acc.expr) s
      (unfoldResult (r.map fun xs => xs.reverse.filter (!·.isEmpty))) s := by
  apply Evaluates.app (.value _ _) (acc.correct s)
  let state := literal (unfoldResult r)
  cases r with
  | error e =>
    let code := projectCode state 0 (v := num (unfoldErrorTag e)) rfl
    exact .if_false (unfoldErrorTag_nonzero e ▸ (byteEqCode code 0).correct s) (state.correct s)
  | ok xs =>
    let code := projectCode state 0 (v := num 0) rfl
    let lines := projectCode state 1 (v := lineStream xs) rfl
    exact .if_true ((byteEqCode code 0).correct s)
      (goodLines_evaluates _ ⟨collectCall lines.expr, collect_evaluates xs lines⟩ s)

private theorem unfoldLines_core (rows : List Bytes) (terminated : Bool) :
    unfoldLines rows terminated =
      if !terminated && (rows.getLast?.bind List.getLast?) == some 13 then .error badEnd
      else (rows.foldl unfoldUpdate (.ok [])).map fun xs => xs.reverse.filter (!·.isEmpty) := by
  have run (rows : List Bytes) (acc : List Bytes) :
      (forIn rows acc fun row ls => ForInStep.yield <$> unfoldStep ls (stripCR row)) =
        rows.foldl unfoldUpdate (.ok acc) := by
    induction rows generalizing acc with
    | nil => rfl
    | cons row rows ih =>
      rw [List.forIn_cons, List.foldl_cons]
      change _ = rows.foldl unfoldUpdate (unfoldStep acc (stripCR row))
      cases hr : unfoldStep acc (stripCR row) with
      | error e =>
        have same (rows : List Bytes) : rows.foldl unfoldUpdate (.error e) = .error e := by
          induction rows with
          | nil => rfl
          | cons row rows ih => exact ih
        exact same rows |>.symm
      | ok ls =>
        exact ih ls
  unfold unfoldLines
  split
  · rfl
  · rw [run]

private def lastOrCall (xs fallback : Expr) : Expr := headOrCall (reverseStreamCall xs) fallback

private theorem lastOr_evaluates {α : Type} (encode : α → Val) (xs : List α) (fallback : α)
    (source : Code (streamValue encode xs)) (artifact : Code (encode fallback)) (s : State) :
    Evaluates (lastOrCall source.expr artifact.expr) s (encode (xs.getLast?.getD fallback)) s := by
  let reversed : Code (streamValue encode xs.reverse) :=
    ⟨reverseStreamCall source.expr, reverseStream_evaluates encode xs source⟩
  have h (ys : List α) : ys.headD fallback = ys.head?.getD fallback := by cases ys <;> rfl
  simpa only [h, List.head?_reverse] using
    headOr_evaluates encode xs.reverse fallback reversed artifact s

private def finalByteCall (rows : Expr) : Expr :=
  lastOrCall (lastOrCall rows (.val emptyStream)) (.val (num 0))

private theorem finalByte_evaluates (rows : List Bytes) (source : Code (lineStream rows)) (s : State) :
    Evaluates (finalByteCall source.expr) s (num ((rows.getLast?.bind List.getLast?).getD 0)) s := by
  let last : Code (byteStream (rows.getLast?.getD [])) :=
    ⟨lastOrCall source.expr (.val emptyStream),
      lastOr_evaluates byteStream rows [] source (literal emptyStream)⟩
  have h := lastOr_evaluates byteValue (rows.getLast?.getD []) 0 last (literal (num 0)) s
  have eqn : ((rows.getLast?.getD []).getLast?).getD 0 = (rows.getLast?.bind List.getLast?).getD 0 := by
    cases rows.getLast? <;> rfl
  exact eqn ▸ h

private def unfoldAllFn : Val :=
  let args := Expr.var "unfoldAll"
  let rows := Expr.structLoad args 0
  .recE none (some "unfoldAll")
    (.ifE (.ifE (.structLoad args 1) (.val (flag false)) (byteEq (finalByteCall rows) 13))
      (.val (unfoldResult (.error badEnd)))
      (.app (.val finishUnfoldFn)
        (foldStreamCall (.val unfoldRowFn) (.val (unfoldResult (.ok []))) rows)))

def unfoldLinesCall (rows terminated : Expr) : Expr :=
  .app (.val unfoldAllFn) (.struct [] [rows, terminated])

theorem unfoldLines_evaluates (rows : List Bytes) (terminated : Bool) (input : Code (lineStream rows))
    (ending : Code (flag terminated)) (s : State) :
    Evaluates (unfoldLinesCall input.expr ending.expr) s (unfoldResult (unfoldLines rows terminated)) s := by
  rw [unfoldLines_core]
  apply Evaluates.app (.value _ _)
    (.struct_cons (input.correct s) (.struct_cons (ending.correct s) (.struct_nil _ _)))
  let args := literal (.struct [lineStream rows, flag terminated])
  let source := projectCode args 0 (v := lineStream rows) rfl
  let term := projectCode args 1 (v := flag terminated) rfl
  let check := (rows.getLast?.bind List.getLast?) == some 13
  let byte : Code (num ((rows.getLast?.bind List.getLast?).getD 0)) :=
    ⟨finalByteCall source.expr, finalByte_evaluates rows source⟩
  have same : ((rows.getLast?.bind List.getLast?).getD 0 == 13) = check := by
    dsimp only [check]
    cases rows.getLast?.bind List.getLast? <;> simp
  have guard : Evaluates (.ifE term.expr (.val (flag false)) (byteEq byte.expr 13)) s
      (flag (!terminated && check)) s := by
    cases terminated
    · exact .if_false (term.correct s) (same ▸ (byteEqCode byte 13).correct s)
    · exact .if_true (term.correct s) (.value _ _)
  cases h : !terminated && check with
  | true =>
    simp only [↓reduceIte]
    exact .if_true (h ▸ guard) (.value _ _)
  | false =>
    simp only [Bool.false_eq_true, ↓reduceIte]
    apply Evaluates.if_false (h ▸ guard)
    let folded : Code (unfoldResult (rows.foldl unfoldUpdate (.ok []))) :=
      ⟨foldStreamCall (.val unfoldRowFn) (.val (unfoldResult (.ok []))) source.expr,
        foldStream_evaluates unfoldResult byteStream unfoldUpdate unfoldRowFn unfoldRow_evaluates
          (.ok []) rows (literal unfoldRowFn) (literal (unfoldResult (.ok []))) source⟩
    exact finishUnfold_evaluates _ folded s

def logicalLinesCall (input : Expr) : Expr :=
  unfoldLinesCall (physicalCall input) (byteEq (lastOrCall input (.val (num 0))) 10)

/-- The CJR lexer matches the source lexer on arbitrary runtime bytes,
including exact handling of terminal CR, control bytes, and folding. -/
theorem logicalLines_evaluates (bs : Bytes) (input : Code (byteStream bs)) (s : State) :
    Evaluates (logicalLinesCall input.expr) s (unfoldResult (logicalLines bs)) s := by
  let rows : Code (lineStream (physical bs)) := ⟨physicalCall input.expr, physical_evaluates bs input⟩
  let last : Code (num (bs.getLast?.getD 0)) :=
    ⟨lastOrCall input.expr (.val (num 0)), lastOr_evaluates byteValue bs 0 input (literal (num 0))⟩
  have same : (bs.getLast?.getD 0 == 10) = (bs.getLast? == some 10) := by cases bs.getLast? <;> simp
  let ended : Code (flag (bs.getLast? == some 10)) :=
    ⟨byteEq last.expr 10, fun s => same ▸ (byteEqCode last 10).correct s⟩
  exact unfoldLines_evaluates (physical bs) (bs.getLast? == some 10) rows ended s

def decodeLines : Val → Option (Except String (List Bytes))
  | .struct [.lit (.int 0), xs] => (decodeStream (decodeStream readNum) xs).map Except.ok
  | .struct [.lit (.int 1), _] => some (.error badEnd)
  | .struct [.lit (.int 2), _] => some (.error badControl)
  | .struct [.lit (.int 3), _] => some (.error orphan)
  | _ => none

private theorem unfoldStep_error {ls line : List _} {e : String} (h : unfoldStep ls line = .error e) :
    e = badControl ∨ e = orphan := by
  by_cases hc : (line.contains 13 || line.contains 0) = true
  · rw [unfoldStep.eq_def, if_pos hc] at h
    exact Or.inl (Except.error.inj h).symm
  rw [unfoldStep.eq_def, if_neg hc] at h
  split at h
  · cases ls with
    | nil => exact Or.inr (Except.error.inj h).symm
    | cons p ps =>
      change (if p.isEmpty then .error "orphan folded line" else Except.ok ((p ++ line.drop 1) :: ps)) = .error e at h
      split at h
      · exact Or.inr (Except.error.inj h).symm
      · cases h
  · cases h

theorem unfoldLines_error {rows : List Bytes} {terminated : Bool} {e : String} :
    unfoldLines rows terminated = .error e → e = badEnd ∨ e = badControl ∨ e = orphan := by
  have errs (rows : List Bytes) (r : Except String (List Bytes))
      (inv : ∀ er, r = .error er → er = badControl ∨ er = orphan) (er : String)
      (eq : rows.foldl unfoldUpdate r = .error er) : er = badControl ∨ er = orphan := by
    induction rows generalizing r with
    | nil => exact inv er eq
    | cons row rest ih =>
      apply ih (unfoldUpdate r row) _ eq
      intro k h
      cases r with
      | error e => exact inv k h
      | ok xs => exact unfoldStep_error h
  rw [unfoldLines_core]
  split
  · intro eq
    exact Or.inl (Except.error.inj eq).symm
  · intro h
    apply Or.inr (errs rows (.ok []) (fun _ eq => by cases eq) e ?_)
    cases hr : rows.foldl unfoldUpdate (.ok []) with
    | error er => simpa [hr, Except.map] using h
    | ok xs => simp [hr, Except.map] at h

theorem logicalLines_matches (bs : Bytes) (input : Code (byteStream bs)) (s : State) :
    ∃ result, Evaluates (logicalLinesCall input.expr) s result s ∧
      decodeLines result = some (logicalLines bs) := by
  refine ⟨_, logicalLines_evaluates bs input s, ?_⟩
  cases h : logicalLines bs with
  | ok xs =>
    rw [unfoldResult, decodeLines]
    change (decodeStream (decodeStream readNum) (streamValue byteStream xs)).map Except.ok = _
    rw [decode_stream byteStream (decodeStream readNum) (decode_stream byteValue readNum (fun _ => rfl))]
    rfl
  | error e =>
    rcases unfoldLines_error h with he | he | he <;> subst e <;> rfl

end Scheduling.ICS
