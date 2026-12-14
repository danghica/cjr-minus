import Scheduling.Lexer

namespace Scheduling.ICS

/-- Independent grammar for a single calendar with explicit event intervals.
Either order of the two time properties is legal. Only closing a complete,
positive-duration event adds a busy interval. Metadata cannot open a component. -/
def grammarStep (r : Reader) (t : Token) : Option Reader :=
  match r.phase,t with
  | .initial, .beginCalendar => some {r with phase := .calendar}
  | .calendar, .endCalendar => some {r with phase := .finished}
  | .calendar, .beginEvent => some {r with phase := .emptyEvent}
  | .emptyEvent, .start n => some {r with phase := .hasStart, start := n}
  | .emptyEvent, .stop n => some {r with phase := .hasStop, stop := n}
  | .hasStart, .stop n => some {r with phase := .hasBoth, stop := n}
  | .hasStop, .start n => some {r with phase := .hasBoth, start := n}
  | .hasBoth, .endEvent =>
    if r.start < r.stop then some {r with phase := .calendar, recorded := ⟨r.start,r.stop⟩ :: r.recorded}
    else none
  | .calendar, .metadata | .emptyEvent, .metadata | .hasStart, .metadata
  | .hasStop, .metadata | .hasBoth, .metadata => some r
  | _, _ => none

inductive Derives : Reader → List Token → List Busy → Prop where
  | complete (h : r.phase = .finished) : Derives r [] r.recorded.reverse
  | next (h : grammarStep r t = some s) (tail : Derives s ts es) : Derives r (t :: ts) es

private def accept (r : Reader) : Option (List Busy) :=
  if r.phase = .finished then some r.recorded.reverse else none

private theorem step_spec (r : Reader) (t : Token) :
    grammarStep r t = if (advance r t).phase = .invalid then none else some (advance r t) := by
  obtain ⟨p,x,y,es⟩ := r
  cases t <;> cases p <;> simp [grammarStep,advance,instruction,Action.apply,invalid]
  split <;> rfl

private theorem invalid_stays (r : Reader) (h : r.phase = .invalid) (ts : List Token) :
    (ts.foldl advance r).phase = .invalid := by
  induction ts generalizing r with
  | nil => exact h
  | cons t ts ih =>
    apply ih
    obtain ⟨p,x,y,es⟩ := r
    dsimp at h
    subst p
    cases t <;> rfl

private theorem derives_iff (r : Reader) (ts : List Token) (es : List Busy) :
    Derives r ts es ↔ accept (ts.foldl advance r) = some es := by
  induction ts generalizing r with
  | nil =>
    constructor
    · intro h; cases h with | complete h => simp [accept,h]
    · intro h
      simp [accept] at h
      exact h.2 ▸ Derives.complete h.1
  | cons t ts ih =>
    constructor
    · intro deriv
      cases deriv with
      | next h tail =>
        rw [step_spec] at h
        split at h <;> cases h
        exact (ih _).mp tail
    · intro h
      have hv : (advance r t).phase ≠ .invalid := by
        intro bad
        have hb := invalid_stays _ bad ts
        simp [List.foldl_cons,accept,hb] at h
      exact .next (by rw [step_spec,if_neg hv]) ((ih _).mpr h)

theorem parser_iff (ts : List Token) (es : List Busy) :
    readTokens ts = some es ↔ Derives {} ts es := by
  rw [readTokens_correct,derives_iff]
  rfl

/-- Executable reference parser, composed independently of the CJR expressions. -/
def referenceCalendar (bytes : Bytes) : Except String (List Busy) := do
  let lines ← specifiedLines bytes
  let tokens ← lines.mapM (classifyWith UTC.read)
  let some events := accept (tokens.foldl advance {}) |
    throw "invalid VCALENDAR/VEVENT structure or interval"
  return events

theorem calendar_eq_reference (bytes : Bytes) : calendar bytes = referenceCalendar bytes := by
  simp only [calendar, referenceCalendar, logicalLines_correct, classify_correct, readTokens_correct]
  rfl

def Describes (bytes : Bytes) (events : List Busy) : Prop :=
  ∃ lines ts, specifiedLines bytes = .ok lines ∧ lines.mapM (classifyWith UTC.read) = .ok ts ∧ Derives {} ts events

theorem calendar_iff (bytes : Bytes) (events : List Busy) :
    calendar bytes = .ok events ↔ Describes bytes events := by
  unfold calendar Describes
  rw [← logicalLines_correct, ← classify_correct]
  cases hl : logicalLines bytes with
  | error e => simp [Bind.bind, Except.bind]
  | ok ls =>
    cases ht : ls.mapM classify with
    | error e => simp [ht, Bind.bind, Except.bind]
    | ok ts =>
      cases he : readTokens ts with
      | none => simp [ht,← parser_iff,he,Bind.bind,Except.bind]
      | some es => simp [ht,← parser_iff,he,Bind.bind,Except.bind,Pure.pure,Except.pure]

end Scheduling.ICS
