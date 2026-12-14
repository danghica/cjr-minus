import Scheduling.RuntimeRender
import Scheduling.RuntimeEscape
import Scheduling.RuntimeValidation
import Scheduling.RuntimeClassify

namespace Scheduling
open Cjr ICS

private def replaceRoster (q roster : Expr) : Expr :=
  .struct [] [.structLoad q 0, .structLoad q 1, .structLoad q 2, .structLoad q 3, roster, .structLoad q 5]

private theorem replaceRoster_evaluates (q : Request) (ps : List Attendee) (request : Code (requestValue q))
    (roster : Code (rosterValue ps)) (s : State) :
    Evaluates (replaceRoster request.expr roster.expr) s (requestValue {q with attendees := ps}) s := by
  let first := projectCode request 0 (v := num q.firstMinute) rfl
  let last := projectCode request 1 (v := num q.endMinute) rfl
  let duration := projectCode request 2 (v := num q.duration) rfl
  let rules := projectCode request 3 (v := ruleValue q.business) rfl
  let prefs := projectCode request 5 (v := streamValue textValue q.priorities) rfl
  exact .struct_cons (first.correct s) (.struct_cons (last.correct s) (.struct_cons (duration.correct s)
    (.struct_cons (rules.correct s) (.struct_cons (roster.correct s) (.struct_cons (prefs.correct s) (.struct_nil _ _))))))

private def renderAttachedFn : Val :=
  let args := Expr.var "renderAttached"
  let attached := Expr.structLoad args 0
  .recE none (some "renderAttached")
    (.ifE (resultOk attached)
      (runtimeRenderCall (replaceRoster (.structLoad args 1) (.structLoad attached 1)) (.structLoad args 2)
        (.structLoad args 3) (.structLoad args 4) (.structLoad args 5))
      attached)

set_option maxRecDepth 4096 in
private theorem renderAttached_evaluates (r : Except String (List Attendee)) (q : Request) (env : Envelope)
    (attachment : Code (calendarResult rosterValue r))
    (request : Code (requestValue q)) (envelope : Code (envelopeValue env))
    (years : Code (UTC.natList UTC.years)) (escape : Code escapeFn) (constants : Code meetingConstants)
    (s : State) :
    Evaluates (.app (.val renderAttachedFn)
      (.struct [] [attachment.expr, request.expr, envelope.expr, years.expr, escape.expr, constants.expr])) s
      (runtimeResult ((r.bind fun ps => render {q with attendees := ps} env).map (Option.map pack))) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (attachment.correct s) (.struct_cons (request.correct s)
      (.struct_cons (envelope.correct s) (.struct_cons (years.correct s) (.struct_cons (escape.correct s)
        (.struct_cons (constants.correct s) (.struct_nil _ _)))))))
  let args := literal (.struct [calendarResult rosterValue r, requestValue q, envelopeValue env,
    UTC.natList UTC.years, escapeFn, meetingConstants])
  let attached := projectCode args 0 (v := calendarResult rosterValue r) rfl
  let old := projectCode args 1 (v := requestValue q) rfl
  let metadata := projectCode args 2 (v := envelopeValue env) rfl
  let table := projectCode args 3 (v := UTC.natList UTC.years) rfl
  let encoder := projectCode args 4 (v := escapeFn) rfl
  let store := projectCode args 5 (v := meetingConstants) rfl
  have test := resultOk_evaluates rosterValue r attached s
  cases r with
  | error e => exact .if_false test (attached.correct s)
  | ok ps =>
    apply Evaluates.if_true test
    let attendees := projectCode attached 1 (v := rosterValue ps) rfl
    let updated : Code (requestValue {q with attendees := ps}) :=
      ⟨replaceRoster old.expr attendees.expr, replaceRoster_evaluates q ps old attendees⟩
    exact runtimeRender_evaluates escapeFn escapeFn_escapes {q with attendees := ps} env
      updated metadata table encoder store s

private def rejected := "invalid meeting envelope, roster or horizon"

def scheduleFn : Val :=
  let args := Expr.var "scheduleArgs"
  let request := Expr.structLoad args 2
  let calendars := Expr.structLoad args 3
  let envelope := Expr.structLoad args 4
  .recE none (some "scheduleArgs")
    (.ifE (.app (.structLoad args 0) (.struct [] [request, envelope]))
      (.app (.val renderAttachedFn) (.struct []
        [attachCalendarsCall (.structLoad args 1) (.structLoad request 4) calendars,
         request, envelope, .structLoad args 5, .structLoad args 6, .structLoad args 7]))
      (.val (runtimeResult (.error rejected))))

def scheduleCall (classify : Val) (request calendars envelope : Expr) : Expr :=
  .app (.val scheduleFn) (.struct [] [.val validateRequestFn, .val classify, request, calendars, envelope,
    .val (UTC.natList UTC.years), .val escapeFn, .val meetingConstants])

set_option maxRecDepth 4096 in
/-- Composition theorem for the standalone entry point. The content-line
classifier must be proved before extracting the executable. -/
theorem scheduleCall_evaluates (classify : Val) (classifies : Classifies classify)
    (q : Request) (files : List ByteArray) (env : Envelope) (request : Code (requestValue q))
    (calendars : Code (lineStream (files.map unpackBytes))) (envelope : Code (envelopeValue env)) (s : State) :
    Evaluates (scheduleCall classify request.expr calendars.expr envelope.expr) s
      (runtimeResult (scheduleBytes q files env)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (.value _ _) (.struct_cons (.value _ _)
    (.struct_cons (request.correct s) (.struct_cons (calendars.correct s)
      (.struct_cons (envelope.correct s)
        (.struct_cons (.value _ _) (.struct_cons (.value _ _) (.struct_cons (.value _ _) (.struct_nil _ _)))))))))
  let args := literal (.struct [validateRequestFn, classify, requestValue q, lineStream (files.map unpackBytes),
    envelopeValue env, UTC.natList UTC.years, escapeFn, meetingConstants])
  let validator := projectCode args 0 (v := validateRequestFn) rfl
  let parser := projectCode args 1 (v := classify) rfl
  let req := projectCode args 2 (v := requestValue q) rfl
  let filesCode := projectCode args 3 (v := lineStream (files.map unpackBytes)) rfl
  let metadata := projectCode args 4 (v := envelopeValue env) rfl
  let years := projectCode args 5 (v := UTC.natList UTC.years) rfl
  let escape := projectCode args 6 (v := escapeFn) rfl
  let constants := projectCode args 7 (v := meetingConstants) rfl
  have test := steps_trans (steps_under (.appL _) (validator.correct s)) (validateRequest_evaluates q env req metadata s)
  cases h : admissible q env with
  | false =>
    rw [show scheduleBytes q files env = .error rejected by
      simp [scheduleBytes, schedule, h, Except.map, rejected]]
    exact .if_false (h ▸ test) (.value _ _)
  | true =>
    apply Evaluates.if_true (h ▸ test)
    let people := projectCode req 4 (v := rosterValue q.attendees) rfl
    let updated : Code (calendarResult rosterValue (attach q.attendees (files.map unpackBytes))) :=
      ⟨attachCalendarsCall parser.expr people.expr filesCode.expr,
        attachCalendars_evaluates classify classifies q.attendees (files.map unpackBytes) parser people filesCode⟩
    have eqn : scheduleBytes q files env =
        ((attach q.attendees (files.map unpackBytes)).bind fun ps =>
          render {q with attendees := ps} env).map (Option.map pack) := by
      simp [scheduleBytes, schedule, h, Bind.bind]
    rw [eqn]
    exact renderAttached_evaluates _ q env updated req metadata years escape constants s

theorem scheduleCall_matches (classify : Val) (classifies : Classifies classify)
    (q : Request) (files : List ByteArray) (env : Envelope) (initial : State) :
    ∃ output final,
      Evaluates (scheduleCall classify (.val (requestValue q))
        (.val (lineStream (files.map unpackBytes))) (.val (envelopeValue env))) initial output final ∧
      decodeResult output = some (scheduleBytes q files env) :=
  ⟨_, initial, scheduleCall_evaluates classify classifies q files env
    (literal (requestValue q)) (literal (lineStream (files.map unpackBytes))) (literal (envelopeValue env)) initial,
    decodeResult_correct _⟩

/-- The standalone CJR scheduler. Its three inputs contain only runtime data,
and the constant classifier, validator and writer all execute in CJR. -/
def standaloneSchedule (request calendars envelope : Expr) : Expr :=
  scheduleCall calendarClassifierFn request calendars envelope

/-- For every decoded request, list of raw calendar files, envelope and CJR
state, the standalone scheduler returns exactly the reference result. -/
theorem standaloneSchedule_matches (q : Request) (files : List ByteArray) (env : Envelope)
    (initial : State) :
    Evaluates (standaloneSchedule (.val (requestValue q))
      (.val (lineStream (files.map unpackBytes))) (.val (envelopeValue env)))
      initial (runtimeResult (scheduleBytes q files env)) initial ∧
    decodeResult (runtimeResult (scheduleBytes q files env)) = some (scheduleBytes q files env) :=
  ⟨scheduleCall_evaluates calendarClassifierFn calendarClassifier_correct q files env
    (literal (requestValue q)) (literal (lineStream (files.map unpackBytes))) (literal (envelopeValue env)) initial,
    decodeResult_correct _⟩


end Scheduling
