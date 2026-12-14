import Scheduling.Reader
import Scheduling.RuntimeFold

namespace Scheduling.ICS
open Cjr

def busyStream : List Busy → Val := streamValue eventVal

def runtimeRegisters (r : Reader) : Val :=
  .struct [num (phaseId r.phase), num r.start, num r.stop, busyStream r.recorded]

private def registersExpr (phase start stop events : Expr) : Expr :=
  .struct [] [phase, start, stop, events]

private def makeRegisters {p : Phase} {a b : Nat} {events : List Busy}
    (phase : Code (num (phaseId p))) (start : Code (num a)) (stop : Code (num b))
    (recorded : Code (busyStream events)) : Code (runtimeRegisters ⟨p, a, b, events⟩) :=
  ⟨registersExpr phase.expr start.expr stop.expr recorded.expr, fun s =>
    .struct_cons (phase.correct s) (.struct_cons (start.correct s)
      (.struct_cons (stop.correct s) (.struct_cons (recorded.correct s) (.struct_nil _ s))))⟩

/-- The start and end instructions take their timestamp from a runtime
argument. The transition table never embeds a specific event time. -/
private def setPayload (time : Nat) : Action → Action
  | .saveStart p _ => .saveStart p time
  | .saveStop p _ => .saveStop p time
  | .whenPhase p yes no => .whenPhase p (setPayload time yes) (setPayload time no)
  | .whenOrdered yes no => .whenOrdered (setPayload time yes) (setPayload time no)
  | action => action

private def lowerAction (reader time : Expr) : Action → Expr
  | .go phase => registersExpr (.val (num (phaseId phase))) (.structLoad reader 1)
      (.structLoad reader 2) (.structLoad reader 3)
  | .saveStart phase _ => registersExpr (.val (num (phaseId phase))) time
      (.structLoad reader 2) (.structLoad reader 3)
  | .saveStop phase _ => registersExpr (.val (num (phaseId phase))) (.structLoad reader 1)
      time (.structLoad reader 3)
  | .record =>
    let start := Expr.structLoad reader 1
    let stop := Expr.structLoad reader 2
    registersExpr (.val (num (phaseId .calendar))) start stop
      (streamCons (.struct [] [start, stop]) (.structLoad reader 3))
  | .keep => reader
  | .whenPhase phase yes no => .ifE
      (.binOp .eq (.structLoad reader 0) (.val (num (phaseId phase))))
      (lowerAction reader time yes) (lowerAction reader time no)
  | .whenOrdered yes no => .ifE
      (.binOp .le (.binOp .plus (.structLoad reader 1) (.val (num 1))) (.structLoad reader 2))
      (lowerAction reader time yes) (lowerAction reader time no)

private theorem phase_test (p q : Phase) :
    binOpEval .eq (num (phaseId p)) (num (phaseId q)) = some (flag (decide (p = q))) := by
  cases p <;> cases q <;> rfl

private theorem lowerAction_evaluates (r : Reader) (t : Nat) (reader : Code (runtimeRegisters r))
    (time : Code (num t)) (action : Action) (s : State) :
    Evaluates (lowerAction reader.expr time.expr action) s (runtimeRegisters ((setPayload t action).apply r)) s := by
  let p := projectCode reader 0 (v := num (phaseId r.phase)) rfl
  let a := projectCode reader 1 (v := num r.start) rfl
  let b := projectCode reader 2 (v := num r.stop) rfl
  let es := projectCode reader 3 (v := busyStream r.recorded) rfl
  induction action with
  | go target => exact (makeRegisters (p := target) (literal (num (phaseId target))) a b es).correct s
  | saveStart target => exact (makeRegisters (p := target) (literal (num (phaseId target))) time b es).correct s
  | saveStop target => exact (makeRegisters (p := target) (literal (num (phaseId target))) a time es).correct s
  | keep => exact reader.correct s
  | record =>
    let cell : Code (eventVal ⟨r.start,r.stop⟩) :=
      ⟨.struct [] [a.expr,b.expr], fun s => .struct_cons (a.correct s)
        (.struct_cons (b.correct s) (.struct_nil _ s))⟩
    exact (makeRegisters (p := .calendar) (events := ⟨r.start,r.stop⟩ :: r.recorded) (literal (num (phaseId .calendar))) a b
      ⟨streamCons cell.expr es.expr, streamCons_evaluates eventVal cell es⟩).correct s
  | whenPhase phase yes no hy hn =>
    have cond := (op .eq p (literal (num (phaseId phase))) (phase_test r.phase phase)).correct s
    simp only [setPayload, Action.apply, lowerAction]
    by_cases h : r.phase = phase
    · simp only [if_pos h]
      exact .if_true (by simpa only [h, decide_true] using cond) hy
    · simp only [if_neg h]
      exact .if_false (by simpa only [decide_eq_false h] using cond) hn
  | whenOrdered yes no hy hn =>
    have cond := (leq (plus a (literal (num 1))) b).correct s
    have compare : ((↑(r.start + 1 : Nat) : Int) ≤ ↑r.stop) = (r.start < r.stop) :=
      propext (by omega)
    simp only [compare] at cond
    simp only [setPayload, Action.apply, lowerAction]
    by_cases h : r.start < r.stop
    · simp only [if_pos h]
      exact .if_true (by simpa only [h, decide_true] using cond) hy
    · simp only [if_neg h]
      exact .if_false (by simpa only [decide_eq_false h] using cond) hn

def tokenId : Token → Nat
  | .beginCalendar => 0
  | .endCalendar => 1
  | .beginEvent => 2
  | .endEvent => 3
  | .start _ => 4
  | .stop _ => 5
  | .metadata => 6

def tokenTime : Token → Nat
  | .start t | .stop t => t
  | _ => 0

def tokenValue (t : Token) := Val.struct [num (tokenId t), num (tokenTime t)]

private def tokenTable : List (Nat × Action) :=
  [.beginCalendar, .endCalendar, .beginEvent, .endEvent, .start 0, .stop 0, .metadata].map
    fun t => (tokenId t, instruction t)

private def dispatch (reader tag time : Expr) : List (Nat × Action) → Expr
  | [] => lowerAction reader time invalid
  | (id, action) :: rest =>
    .ifE (.binOp .eq tag (.val (num id))) (lowerAction reader time action) (dispatch reader tag time rest)

private def selectAction (tag : Nat) : List (Nat × Action) → Action
  | [] => invalid
  | (id, action) :: rest => if tag = id then action else selectAction tag rest

private theorem select_token (t : Token) :
    setPayload (tokenTime t) (selectAction (tokenId t) tokenTable) = instruction t := by
  cases t <;> rfl

private theorem dispatch_evaluates (r : Reader) (tag t : Nat) (reader : Code (runtimeRegisters r))
    (id : Code (num tag)) (time : Code (num t)) (table : List (Nat × Action)) (s : State) :
    Evaluates (dispatch reader.expr id.expr time.expr table) s
      (runtimeRegisters ((setPayload t (selectAction tag table)).apply r)) s := by
  induction table with
  | nil =>
    exact lowerAction_evaluates r t reader time invalid s
  | cons item rest ih =>
    obtain ⟨key,action⟩ := item
    by_cases he : tag = key
    · subst key
      simp only [dispatch, selectAction, ↓reduceIte]
      apply Evaluates.if_true (Evaluates.binop (id.correct s) (.value _ _)
        (by simp [binOpEval]))
      exact lowerAction_evaluates r t reader time action s
    · have different : (tag : Int) ≠ (key : Int) := by omega
      simp only [dispatch, selectAction, if_neg he]
      exact .if_false (.binop (id.correct s) (.value _ _) (by simp [binOpEval, different])) ih

private def readerBody (args : Expr) : Expr :=
  let reader := Expr.structLoad args 0
  let token := Expr.structLoad args 1
  dispatch reader (.structLoad token 0) (.structLoad token 1) tokenTable

def readerStepFn : Val := .recE none (some "readerArgs") (readerBody (.var "readerArgs"))

def readerStepCall (reader token : Expr) : Expr :=
  .app (.val readerStepFn) (.struct [] [reader, token])

private theorem lowerAction_substitute (x : String) (v : Val) (reader time : Expr) (a : Action) :
    substitute x (.immutable v) (lowerAction reader time a) =
      lowerAction (substitute x (.immutable v) reader) (substitute x (.immutable v) time) a := by
  induction a <;> simp [lowerAction, registersExpr, streamCons, substitute, substituteVal, substituteVals,
    substituteExprs, *]

private theorem dispatch_substitute (x : String) (v : Val) (reader id time : Expr)
    (table : List (Nat × Action)) :
    substitute x (.immutable v) (dispatch reader id time table) =
      dispatch (substitute x (.immutable v) reader) (substitute x (.immutable v) id) (substitute x (.immutable v) time) table := by
  induction table with
  | nil => exact lowerAction_substitute x v reader time invalid
  | cons a rest ih =>
    cases a
    simp [dispatch, substitute, substituteVal, lowerAction_substitute, ih]

/-- One fixed CJR step consumes a runtime token and updates the parser
registers, with exactly the same rejection and event ordering as advance. -/
theorem readerStep_evaluates (r : Reader) (t : Token) (reader : Code (runtimeRegisters r))
    (token : Code (tokenValue t)) (s : State) :
    Evaluates (readerStepCall reader.expr token.expr) s (runtimeRegisters (advance r t)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (reader.correct s) (.struct_cons (token.correct s) (.struct_nil _ _)))
  let v := Val.struct [runtimeRegisters r, tokenValue t]
  let args := literal v
  let regs := projectCode args 0 (v := runtimeRegisters r) rfl
  let tv := projectCode args 1 (v := tokenValue t) rfl
  let id := projectCode tv 0 (v := num (tokenId t)) rfl
  let time := projectCode tv 1 (v := num (tokenTime t)) rfl
  have h : subst "readerArgs" v (readerBody (.var "readerArgs")) =
      dispatch regs.expr id.expr time.expr tokenTable := by
    change substitute "readerArgs" (.immutable v) (readerBody (.var "readerArgs")) = _
    unfold readerBody
    rw [dispatch_substitute]
    rfl
  change Evaluates (subst "readerArgs" v (readerBody (.var "readerArgs"))) s _ s
  rw [h]
  simpa only [select_token, advance] using dispatch_evaluates r (tokenId t) (tokenTime t) regs id time tokenTable s


/-- Entry point for the calendar grammar. The input stream is consumed by
a single CJR execution with no host-language evaluation between tokens. -/
def readerStreamCall (tokens : Expr) : Expr :=
  foldStreamCall (.val readerStepFn) (.val (runtimeRegisters {})) tokens

theorem readerStream_evaluates (tokens : List Token) (input : Code (streamValue tokenValue tokens))
    (s : State) :
    Evaluates (readerStreamCall input.expr) s (runtimeRegisters (tokens.foldl advance {})) s :=
  foldStream_evaluates runtimeRegisters tokenValue advance readerStepFn readerStep_evaluates
    {} tokens (literal readerStepFn) (literal (runtimeRegisters {})) input s

def calendarEvents : Option (List Busy) → Val
  | none => .struct [num 0, emptyStream]
  | some xs => .struct [num 1, busyStream xs]

private def finishReaderFn : Val :=
  let r := Expr.var "finishReader"
  .recE none (some "finishReader")
    (.ifE (.binOp .eq (.structLoad r 0) (.val (num (phaseId .finished))))
      (.struct [] [.val (num 1), reverseStreamCall (.structLoad r 3)])
      (.val (calendarEvents none)))

theorem finishReader_evaluates (r : Reader) (input : Code (runtimeRegisters r)) (s : State) :
    Evaluates (.app (.val finishReaderFn) input.expr) s
      (calendarEvents (if r.phase = .finished then some r.recorded.reverse else none)) s := by
  apply Evaluates.app (.value _ _) (input.correct s)
  let data := literal (runtimeRegisters r)
  let phase := projectCode data 0 (v := num (phaseId r.phase)) rfl
  let events := projectCode data 3 (v := busyStream r.recorded) rfl
  have cond := (op .eq phase (literal (num (phaseId .finished))) (phase_test r.phase .finished)).correct s
  by_cases h : r.phase = .finished
  · rw [if_pos h]
    exact .if_true (by simpa only [h, decide_true] using cond)
      (.struct_cons (.value _ _) (.struct_cons
        (reverseStream_evaluates eventVal r.recorded events s) (.struct_nil _ _)))
  · rw [if_neg h]
    exact .if_false (by simpa only [decide_eq_false h] using cond) (.value _ _)

def readerCalendarCall (tokens : Expr) : Expr := .app (.val finishReaderFn) (readerStreamCall tokens)

theorem readerCalendar_evaluates (tokens : List Token) (input : Code (streamValue tokenValue tokens)) (s : State) :
    Evaluates (readerCalendarCall input.expr) s (calendarEvents (readTokens tokens)) s := by
  rw [readTokens_correct]
  let result : Code (runtimeRegisters (tokens.foldl advance {})) :=
    ⟨readerStreamCall input.expr, readerStream_evaluates tokens input⟩
  exact finishReader_evaluates _ result s

private def decodeEvent : Val → Option Busy
  | .struct [start, stop] => return ⟨← readNum start, ← readNum stop⟩
  | _ => none

def decodeCalendarEvents : Val → Option (Option (List Busy))
  | .struct [.lit (.int 0), _] => some none
  | .struct [.lit (.int 1), xs] => (decodeStream decodeEvent xs).map some
  | _ => none

theorem readerCalendar_matches (tokens : List Token) (input : Code (streamValue tokenValue tokens)) (s : State) :
    ∃ result, Evaluates (readerCalendarCall input.expr) s result s ∧
      decodeCalendarEvents result = some (readTokens tokens) := by
  refine ⟨_, readerCalendar_evaluates tokens input s, ?_⟩
  cases readTokens tokens with
  | none => rfl
  | some events =>
    change (decodeStream decodeEvent (streamValue eventVal events)).map some = _
    rw [decode_stream eventVal decodeEvent (fun ev => by cases ev; rfl)]
    rfl

end Scheduling.ICS
