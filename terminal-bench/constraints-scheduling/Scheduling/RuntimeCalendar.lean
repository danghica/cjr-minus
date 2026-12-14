import Scheduling.RuntimeLexer
import Scheduling.RuntimeReader

namespace Scheduling.ICS
open Cjr

def textValue (text : String) : Val := streamValue (fun c : Char => num c.toNat) text.toList

def calendarResult (encode : α → Val) : Except String α → Val
  | .ok a => .struct [num 0, encode a]
  | .error e => .struct [num 1, textValue e]

def okResult (a : Expr) : Expr := .struct [] [.val (num 0), a]

theorem okResult_evaluates {α : Type} (encode : α → Val) (a : α) (source : Code (encode a))
    (s : State) : Evaluates (okResult source.expr) s (calendarResult encode (.ok a)) s :=
  .struct_cons (.value _ _) (.struct_cons (source.correct s) (.struct_nil _ _))

def resultOk (expr : Expr) : Expr := .binOp .eq (.structLoad expr 0) (.val (num 0))

theorem resultOk_evaluates {α : Type} (encode : α → Val) (r : Except String α)
    (source : Code (calendarResult encode r)) (s : State) :
    Evaluates (resultOk source.expr) s (flag (match r with | .ok _ => true | .error _ => false)) s := by
  cases r with
  | ok =>
    exact .binop ((projectCode source 0 (v := num 0) rfl).correct s) (.value _ _) rfl
  | error =>
    exact .binop ((projectCode source 0 (v := num 1) rfl).correct s) (.value _ _) rfl

def Classifies (classifier : Val) : Prop :=
  ∀ (bytes : Bytes) (input : Code (byteStream bytes)) (s : State),
    Evaluates (.app (.val classifier) input.expr) s (calendarResult tokenValue (classify bytes)) s

private def applyTokenFn : Val :=
  let args := Expr.var "applyToken"
  let r := Expr.structLoad args 0
  .recE none (some "applyToken")
    (.ifE (resultOk r)
      (okResult (readerStepCall (.structLoad args 1) (.structLoad r 1)))
      r)

private theorem applyToken_evaluates (r : Except String Token) (reader : Reader)
    (token : Code (calendarResult tokenValue r)) (state : Code (runtimeRegisters reader)) (s : State) :
    Evaluates (.app (.val applyTokenFn) (.struct [] [token.expr, state.expr])) s
      (calendarResult runtimeRegisters (r.map (advance reader))) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (token.correct s) (.struct_cons (state.correct s) (.struct_nil _ _)))
  let args := literal (.struct [calendarResult tokenValue r, runtimeRegisters reader])
  let result := projectCode args 0 (v := calendarResult tokenValue r) rfl
  let regs := projectCode args 1 (v := runtimeRegisters reader) rfl
  have cond := resultOk_evaluates tokenValue r result s
  cases r with
  | error => exact .if_false cond (result.correct s)
  | ok t =>
    apply Evaluates.if_true cond
    let next := projectCode result 1 (v := tokenValue t) rfl
    let out : Code (runtimeRegisters (advance reader t)) :=
      ⟨readerStepCall regs.expr next.expr, readerStep_evaluates reader t regs next⟩
    exact okResult_evaluates runtimeRegisters _ out s

private def foldLineState (f : Val) (r : Except String Reader) : Val :=
  .struct [f, calendarResult runtimeRegisters r]

private def foldLineUpdate (r : Except String Reader) (bytes : Bytes) :=
  r.bind fun state => (classify bytes).map (advance state)

private def foldLineFn : Val :=
  let args := Expr.var "readCalendarLine"
  let acc := Expr.structLoad args 0
  let f := Expr.structLoad acc 0
  let state := Expr.structLoad acc 1
  .recE none (some "readCalendarLine")
    (.ifE (resultOk state)
      (.struct [] [f, .app (.val applyTokenFn) (.struct []
        [.app f (.structLoad args 1), .structLoad state 1])])
      acc)

private theorem foldLine_evaluates (f : Val) (classifies : Classifies f) (r : Except String Reader)
    (bytes : Bytes) (acc : Code (foldLineState f r)) (line : Code (byteStream bytes)) (s : State) :
    Evaluates (.app (.val foldLineFn) (.struct [] [acc.expr, line.expr])) s
      (foldLineState f (foldLineUpdate r bytes)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (line.correct s) (.struct_nil _ _)))
  let args := literal (.struct [foldLineState f r, byteStream bytes])
  let old := projectCode args 0 (v := foldLineState f r) rfl
  let callback := projectCode old 0 (v := f) rfl
  let state := projectCode old 1 (v := calendarResult runtimeRegisters r) rfl
  let input := projectCode args 1 (v := byteStream bytes) rfl
  have cond := resultOk_evaluates runtimeRegisters r state s
  cases r with
  | error => exact .if_false cond (old.correct s)
  | ok r =>
    apply Evaluates.if_true cond
    let result : Code (calendarResult tokenValue (classify bytes)) :=
      ⟨.app callback.expr input.expr, fun s =>
        steps_trans (steps_under (.appL _) (callback.correct s)) (classifies bytes input s)⟩
    let regs := projectCode state 1 (v := runtimeRegisters r) rfl
    exact .struct_cons (callback.correct s)
      (.struct_cons (applyToken_evaluates (classify bytes) r result regs s) (.struct_nil _ _))

private def foldLinesCall (f lines : Expr) : Expr :=
  foldStreamCall (.val foldLineFn) (.struct [] [f, .val (calendarResult runtimeRegisters (.ok {}))]) lines

private theorem foldLines_evaluates (f : Val) (classifies : Classifies f) (lines : List Bytes)
    (classifier : Code f) (input : Code (lineStream lines)) (s : State) :
    Evaluates (foldLinesCall classifier.expr input.expr) s
      (foldLineState f (lines.foldl foldLineUpdate (.ok {}))) s := by
  let initial : Code (foldLineState f (.ok {})) :=
    ⟨.struct [] [classifier.expr, .val (calendarResult runtimeRegisters (.ok {}))],
      fun s => .struct_cons (classifier.correct s) (.struct_cons (.value _ _) (.struct_nil _ _))⟩
  exact foldStream_evaluates (foldLineState f) byteStream foldLineUpdate foldLineFn
    (foldLine_evaluates f classifies) (.ok {}) lines (literal foldLineFn) initial input s

private def badStructure := "invalid VCALENDAR/VEVENT structure or interval"

private def finishCalendar (r : Reader) : Except String (List Busy) :=
  if r.phase = .finished then .ok r.recorded.reverse else .error badStructure

private def calendarOutputFn : Val :=
  let acc := Expr.var "calendarOutput"
  let state := Expr.structLoad acc 1
  let r := Expr.structLoad state 1
  .recE none (some "calendarOutput")
    (.ifE (resultOk state)
      (.ifE (.binOp .eq (.structLoad r 0) (.val (num (phaseId .finished))))
        (okResult (reverseStreamCall (.structLoad r 3)))
        (.val (calendarResult busyStream (.error badStructure))))
      state)

private theorem calendarOutput_evaluates (f : Val) (r : Except String Reader) (state : Code (foldLineState f r))
    (s : State) :
    Evaluates (.app (.val calendarOutputFn) state.expr) s (calendarResult busyStream (r.bind finishCalendar)) s := by
  apply Evaluates.app (.value _ _) (state.correct s)
  let args := literal (foldLineState f r)
  let acc := projectCode args 1 (v := calendarResult runtimeRegisters r) rfl
  have cond := resultOk_evaluates runtimeRegisters r acc s
  cases r with
  | error => exact .if_false cond (acc.correct s)
  | ok r =>
    apply Evaluates.if_true cond
    let reader := projectCode acc 1 (v := runtimeRegisters r) rfl
    let mark := projectCode reader 0 (v := num (phaseId r.phase)) rfl
    have test : binOpEval .eq (num (phaseId r.phase)) (num (phaseId .finished)) =
        some (flag (decide (r.phase = .finished))) := by cases r.phase <;> rfl
    have step := Evaluates.binop (mark.correct s) (Evaluates.value (num (phaseId .finished)) s) test
    by_cases h : r.phase = .finished
    · have eqn : (Except.ok r).bind finishCalendar = .ok r.recorded.reverse := by
        exact if_pos h
      rw [eqn]
      apply Evaluates.if_true (by simpa only [h, decide_true] using step)
      let events := projectCode reader 3 (v := busyStream r.recorded) rfl
      exact okResult_evaluates busyStream _ ⟨reverseStreamCall events.expr,
        reverseStream_evaluates eventVal r.recorded events⟩ s
    · have eqn : (Except.ok r).bind finishCalendar = .error badStructure := by
        exact if_neg h
      rw [eqn]
      exact .if_false (by simpa only [decide_eq_false h] using step) (.value _ _)

private theorem foldLineUpdate_spec (events : List Bytes) (initial : Reader) :
    events.foldl foldLineUpdate (.ok initial) = (events.mapM classify).map (fun ts => ts.foldl advance initial) := by
  have absorbing (xs : List Bytes) (e : String) : xs.foldl foldLineUpdate (.error e) = .error e := by
    induction xs with
    | nil => rfl
    | cons _ _ ih => exact ih
  induction events generalizing initial with
  | nil => rfl
  | cons b bs ih =>
    rw [List.mapM_cons, List.foldl_cons]
    cases hc : classify b with
    | error err => simp [foldLineUpdate, hc, absorbing, Bind.bind, Except.bind, Except.map]
    | ok t =>
      simp only [foldLineUpdate, hc, Except.bind, Except.map]
      rw [ih (advance initial t)]
      cases bs.mapM classify <;> rfl

/-- Run classification and event-state transitions without returning to the
caller between lines. Classifier correctness is an explicit premise. -/
def readCalendarLinesCall (classifier lines : Expr) : Expr :=
  .app (.val calendarOutputFn) (foldLinesCall classifier lines)

theorem readCalendarLines_evaluates (f : Val) (classifies : Classifies f) (lines : List Bytes)
    (classifier : Code f) (input : Code (lineStream lines)) (s : State) :
    Evaluates (readCalendarLinesCall classifier.expr input.expr) s
      (calendarResult busyStream ((lines.mapM classify).bind fun ts =>
        match readTokens ts with | none => .error badStructure | some xs => .ok xs)) s := by
  let parsed : Code (foldLineState f (lines.foldl foldLineUpdate (.ok {}))) :=
    ⟨foldLinesCall classifier.expr input.expr, foldLines_evaluates f classifies lines classifier input⟩
  have h := calendarOutput_evaluates f _ parsed s
  have eqn : (lines.foldl foldLineUpdate (.ok {})).bind finishCalendar =
      (lines.mapM classify).bind (fun ts => match readTokens ts with
        | none => .error badStructure
        | some xs => .ok xs) := by
    rw [foldLineUpdate_spec]
    cases lines.mapM classify with
    | error => rfl
    | ok ts =>
      simp only [Except.map, Except.bind]
      rw [show readTokens ts = if (ts.foldl advance {}).phase = .finished then
        some (ts.foldl advance {}).recorded.reverse else none from readTokens_correct ts]
      unfold finishCalendar
      split <;> rfl
  exact eqn ▸ h

private def readCalendarFn : Val :=
  let args := Expr.var "readCalendar"
  let contents := Expr.structLoad args 0
  let status := Expr.structLoad contents 0
  let is := fun (code : Nat) => Expr.binOp .eq status (.val (num code))
  let failure := fun e => Expr.val (calendarResult busyStream (.error e))
  .recE none (some "readCalendar")
    (.ifE (is 0) (readCalendarLinesCall (.structLoad args 1) (.structLoad contents 1))
      (.ifE (is 1) (failure badEnd) (.ifE (is 2) (failure badControl) (failure orphan))))

def readCalendarCall (classifier raw : Expr) : Expr :=
  .app (.val readCalendarFn) (.struct [] [logicalLinesCall raw, classifier])

set_option maxRecDepth 2048 in
/-- Connect raw runtime bytes to the calendar grammar. The remaining
classifier obligation concerns only an individual unfolded content line. -/
theorem readCalendar_evaluates (f : Val) (classifies : Classifies f) (xs : Bytes)
    (classifier : Code f) (input : Code (byteStream xs)) (s : State) :
    Evaluates (readCalendarCall classifier.expr input.expr) s (calendarResult busyStream (calendar xs)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (logicalLines_evaluates xs input s) (.struct_cons (classifier.correct s) (.struct_nil _ _)))
  unfold calendar
  cases h : logicalLines xs with
  | error e =>
    rcases unfoldLines_error h with he | he | he <;> subst e
    · let args := literal (.struct [unfoldResult (.error badEnd), f])
      let contents := projectCode args 0 (v := unfoldResult (.error badEnd)) rfl
      let mark := projectCode contents 0 (v := num 1) rfl
      exact .if_false (.binop (mark.correct s) (.value _ _) rfl)
        (.if_true (.binop (mark.correct s) (.value _ _) rfl) (.value _ _))
    · let args := literal (.struct [unfoldResult (.error badControl), f])
      let contents := projectCode args 0 (v := unfoldResult (.error badControl)) rfl
      let mark := projectCode contents 0 (v := num 2) rfl
      exact .if_false (.binop (mark.correct s) (.value _ _) rfl)
        (.if_false (.binop (mark.correct s) (.value _ _) rfl)
          (.if_true (.binop (mark.correct s) (.value _ _) rfl) (.value _ _)))
    · let args := literal (.struct [unfoldResult (.error orphan), f])
      let contents := projectCode args 0 (v := unfoldResult (.error orphan)) rfl
      let mark := projectCode contents 0 (v := num 3) rfl
      exact .if_false (.binop (mark.correct s) (.value _ _) rfl)
        (.if_false (.binop (mark.correct s) (.value _ _) rfl)
          (.if_false (.binop (mark.correct s) (.value _ _) rfl) (.value _ _)))
  | ok lines =>
    let args := literal (.struct [unfoldResult (.ok lines), f])
    let contents := projectCode args 0 (v := unfoldResult (.ok lines)) rfl
    let mark := projectCode contents 0 (v := num 0) rfl
    let unfolded := projectCode contents 1 (v := lineStream lines) rfl
    let fn := projectCode args 1 (v := f) rfl
    apply Evaluates.if_true (.binop (mark.correct s) (.value _ _) rfl)
    have h := readCalendarLines_evaluates f classifies lines fn unfolded s
    cases hm : lines.mapM classify with
    | error e => simpa only [hm, Bind.bind, Except.bind] using h
    | ok ts =>
      cases ht : readTokens ts <;>
        simpa only [hm, ht, Bind.bind, Except.bind] using h

end Scheduling.ICS
