import Scheduling.RuntimeMeeting
import Scheduling.RuntimeRange

namespace Scheduling
open Cjr ICS

private def meetingResult : Option Meeting → Val
  | none => .struct [num 0, .lit .unit]
  | some m => .struct [num 1, meetingValue m]

private def hasDate (date : Expr) : Expr :=
  .binOp .eq (.structLoad date 0) (.val (num 1))

private theorem hasDate_evaluates (f : Option UTC.Fields) (date : Code (UTC.fieldsValue f)) (s : State) :
    Evaluates (hasDate date.expr) s (flag f.isSome) s := by
  cases f with
  | none => exact .binop ((projectCode date 0 (v := num 0) rfl).correct s) (.value _ _) rfl
  | some => exact .binop ((projectCode date 0 (v := num 1) rfl).correct s) (.value _ _) rfl

private def datesToMeeting (q : Request) (env : Envelope) (stamp start finish : Option UTC.Fields) : Option Meeting := do
  return ⟨env.title, env.organizer, q.attendees.map Attendee.email, env.uid, ← stamp, ← start, ← finish⟩

private def collectMeetingFn : Val :=
  let args := Expr.var "collectMeeting"
  let q := Expr.structLoad args 0
  let env := Expr.structLoad args 1
  let stamp := Expr.structLoad args 2
  let start := Expr.structLoad args 3
  let finish := Expr.structLoad args 4
  let failed := Expr.val (meetingResult none)
  .recE none (some "collectMeeting")
    (.ifE (hasDate stamp) (.ifE (hasDate start) (.ifE (hasDate finish)
      (.struct [] [.val (num 1), .struct []
        [.structLoad env 0, .structLoad env 1, addressesCall (.structLoad q 4), .structLoad env 2,
         stamp, start, finish]]) failed) failed) failed)

private theorem collectMeeting_evaluates (q : Request) (env : Envelope) (stamp start finish : Option UTC.Fields)
    (request : Code (requestValue q)) (envelope : Code (envelopeValue env)) (made : Code (UTC.fieldsValue stamp))
    (begins : Code (UTC.fieldsValue start)) (ends : Code (UTC.fieldsValue finish)) (s : State) :
    Evaluates (.app (.val collectMeetingFn) (.struct [] [request.expr,envelope.expr,made.expr,begins.expr,ends.expr])) s
      (meetingResult (datesToMeeting q env stamp start finish)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (request.correct s) (.struct_cons (envelope.correct s) (.struct_cons (made.correct s)
      (.struct_cons (begins.correct s) (.struct_cons (ends.correct s) (.struct_nil _ _))))))
  let args := literal (.struct [requestValue q, envelopeValue env, UTC.fieldsValue stamp,
    UTC.fieldsValue start, UTC.fieldsValue finish])
  let request := projectCode args 0 (v := requestValue q) rfl
  let metadata := projectCode args 1 (v := envelopeValue env) rfl
  let x := projectCode args 2 (v := UTC.fieldsValue stamp) rfl
  let y := projectCode args 3 (v := UTC.fieldsValue start) rfl
  let z := projectCode args 4 (v := UTC.fieldsValue finish) rfl
  cases stamp with
  | none => exact .if_false (hasDate_evaluates none x s) (.value _ _)
  | some a =>
    apply Evaluates.if_true (hasDate_evaluates (some a) x s)
    cases start with
    | none => exact .if_false (hasDate_evaluates none y s) (.value _ _)
    | some b =>
      apply Evaluates.if_true (hasDate_evaluates (some b) y s)
      cases finish with
      | none => exact .if_false (hasDate_evaluates none z s) (.value _ _)
      | some c =>
        apply Evaluates.if_true (hasDate_evaluates (some c) z s)
        let title := projectCode metadata 0 (v := textValue env.title) rfl
        let organizer := projectCode metadata 1 (v := textValue env.organizer) rfl
        let uid := projectCode metadata 2 (v := textValue env.uid) rfl
        let roster := projectCode request 4 (v := rosterValue q.attendees) rfl
        let data : Evaluates
            (.struct [] [title.expr, organizer.expr, addressesCall roster.expr, uid.expr, x.expr, y.expr, z.expr]) s
            (meetingValue ⟨env.title, env.organizer, q.attendees.map Attendee.email, env.uid, a,b,c⟩) s :=
          .struct_cons (title.correct s) (.struct_cons (organizer.correct s)
            (.struct_cons (addresses_evaluates q.attendees roster s)
              (.struct_cons (uid.correct s) (.struct_cons (x.correct s) (.struct_cons (y.correct s)
                (.struct_cons (z.correct s) (.struct_nil _ _)))))))
        exact .struct_cons (.value _ _) (.struct_cons data (.struct_nil _ _))

private def meetingFn : Val :=
  let args := Expr.var "meetingArgs"
  let q := Expr.structLoad args 0
  let env := Expr.structLoad args 1
  let minute := Expr.structLoad args 2
  let table := Expr.structLoad args 3
  let start := Expr.binOp .mul minute (.val (num 60))
  let finish := Expr.binOp .mul (.binOp .plus minute (.structLoad q 2)) (.val (num 60))
  .recE none (some "meetingArgs")
    (.app (.val collectMeetingFn) (.struct [] [q,env,UTC.fieldsWithYearsCall (.structLoad env 3) table,
      UTC.fieldsWithYearsCall start table, UTC.fieldsWithYearsCall finish table]))

def runtimeMeetingCall (request envelope minute table : Expr) : Expr :=
  .app (.val meetingFn) (.struct [] [request,envelope,minute,table])

theorem runtimeMeeting_evaluates (q : Request) (env : Envelope) (m : Nat) (request : Code (requestValue q))
    (envelope : Code (envelopeValue env)) (minute : Code (num m)) (table : Code (UTC.natList UTC.years))
    (s : State) :
    Evaluates (runtimeMeetingCall request.expr envelope.expr minute.expr table.expr) s
      (meetingResult (meeting q env m)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (request.correct s) (.struct_cons (envelope.correct s) (.struct_cons (minute.correct s)
      (.struct_cons (table.correct s) (.struct_nil _ _)))))
  let args := literal (.struct [requestValue q, envelopeValue env, num m, UTC.natList UTC.years])
  let qCode := projectCode args 0 (v := requestValue q) rfl
  let envCode := projectCode args 1 (v := envelopeValue env) rfl
  let min := projectCode args 2 (v := num m) rfl
  let table := projectCode args 3 (v := UTC.natList UTC.years) rfl
  let length := projectCode qCode 2 (v := num q.duration) rfl
  let stampSecond := projectCode envCode 3 (v := num env.stampSecond) rfl
  let starts := times min (literal (num 60))
  let ends := times (plus min length) (literal (num 60))
  let fields (n : Nat) (time : Code (num n)) : Code (UTC.fieldsValue (UTC.fields n)) :=
    ⟨UTC.fieldsWithYearsCall time.expr table.expr, UTC.fieldsWithYears_evaluates n time table⟩
  exact collectMeeting_evaluates q env _ _ _ qCode envCode
    (fields env.stampSecond stampSecond) (fields (m*60) starts) (fields ((m+q.duration)*60) ends) s

private def outsideCalendar := "timestamp outside four-digit Gregorian year range"

private def renderMeeting (event : Option Meeting) : Except String (Option ByteArray) :=
  match event with
  | none => .error outsideCalendar
  | some m => .ok (some (pack (write m)))

private def renderChosen (q : Request) (env : Envelope) : Option Nat → Except String (Option ByteArray)
  | none => .ok none
  | some t => renderMeeting (meeting q env t)

private def emitMeetingFn : Val :=
  let args := Expr.var "emitMeeting"
  let result := Expr.structLoad args 1
  .recE none (some "emitMeeting")
    (.ifE (.binOp .eq (.structLoad result 0) (.val (num 1)))
      (okResult (.struct [] [.val (num 1), writeMeetingCall (.structLoad args 0) (.structLoad result 1) (.structLoad args 2)]))
      (.val (runtimeResult (.error outsideCalendar))))

set_option maxRecDepth 4096 in
private theorem emitMeeting_evaluates (escape : Val) (escapes : EscapesText escape) (event : Option Meeting)
    (encoder : Code escape) (input : Code (meetingResult event)) (constants : Code meetingConstants) (s : State) :
    Evaluates (.app (.val emitMeetingFn) (.struct [] [encoder.expr,input.expr,constants.expr])) s
      (runtimeResult (renderMeeting event)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (encoder.correct s) (.struct_cons (input.correct s)
      (.struct_cons (constants.correct s) (.struct_nil _ _))))
  let args := literal (.struct [escape, meetingResult event, meetingConstants])
  let encode := projectCode args 0 (v := escape) rfl
  let result := projectCode args 1 (v := meetingResult event) rfl
  let store := projectCode args 2 (v := meetingConstants) rfl
  cases event with
  | none =>
    let mark := projectCode result 0 (v := num 0) rfl
    exact .if_false (.binop (mark.correct s) (.value _ _) rfl) (.value _ _)
  | some m =>
    let mark := projectCode result 0 (v := num 1) rfl
    apply Evaluates.if_true (.binop (mark.correct s) (.value _ _) rfl)
    let event := projectCode result 1 (v := meetingValue m) rfl
    change Evaluates _ s (.struct [num 0, .struct [num 1, byteStream (unpackBytes (pack (write m)))]]) s
    rw [written_bytes_exact]
    exact .struct_cons (.value _ _) (.struct_cons
      (.struct_cons (.value _ _) (.struct_cons (writeMeeting_evaluates escape escapes m encode event store s) (.struct_nil _ _)))
      (.struct_nil _ _))

private def afterSearchFn : Val :=
  let args := Expr.var "afterSearch"
  let minute := Expr.structLoad args 0
  .recE none (some "afterSearch")
    (.ifE (.binOp .le (.val (num 0)) minute)
      (.app (.val emitMeetingFn) (.struct []
        [.structLoad args 4, runtimeMeetingCall (.structLoad args 1) (.structLoad args 2) minute (.structLoad args 3),
         .structLoad args 5]))
      (.val (runtimeResult (.ok none))))

set_option maxRecDepth 4096 in
private theorem afterSearch_evaluates (escape : Val) (escapes : EscapesText escape) (q : Request) (env : Envelope)
    (m : Option Nat) (minute : Code (tag m)) (request : Code (requestValue q)) (envelope : Code (envelopeValue env))
    (table : Code (UTC.natList UTC.years)) (encoder : Code escape) (store : Code meetingConstants) (s : State) :
    Evaluates (.app (.val afterSearchFn)
      (.struct [] [minute.expr,request.expr,envelope.expr,table.expr,encoder.expr,store.expr])) s
      (runtimeResult (renderChosen q env m)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (minute.correct s) (.struct_cons (request.correct s)
      (.struct_cons (envelope.correct s) (.struct_cons (table.correct s)
        (.struct_cons (encoder.correct s) (.struct_cons (store.correct s) (.struct_nil _ _)))))))
  let args := literal (.struct [tag m, requestValue q, envelopeValue env, UTC.natList UTC.years, escape, meetingConstants])
  let t := projectCode args 0 (v := tag m) rfl
  let req := projectCode args 1 (v := requestValue q) rfl
  let info := projectCode args 2 (v := envelopeValue env) rfl
  let years := projectCode args 3 (v := UTC.natList UTC.years) rfl
  let write := projectCode args 4 (v := escape) rfl
  let constants := projectCode args 5 (v := meetingConstants) rfl
  cases m with
  | none => exact .if_false (.binop (.value _ _) (t.correct s) rfl) (.value _ _)
  | some m =>
    have test : binOpEval .le (num 0) (num m) = some (flag true) := by simp [binOpEval]
    apply Evaluates.if_true (.binop (.value _ _) (t.correct s) test)
    let event : Code (meetingResult (meeting q env m)) :=
      ⟨runtimeMeetingCall req.expr info.expr t.expr years.expr, runtimeMeeting_evaluates q env m req info t years⟩
    exact emitMeeting_evaluates escape escapes _ write event constants s

private def renderRequestFn : Val :=
  let args := Expr.var "renderRequest"
  let q := Expr.structLoad args 0
  .recE none (some "renderRequest")
    (.app (.val afterSearchFn) (.struct []
      [requestMinuteCall q,q,.structLoad args 1,.structLoad args 2,.structLoad args 3,.structLoad args 4]))

def runtimeRenderCall (request envelope table escape constants : Expr) : Expr :=
  .app (.val renderRequestFn) (.struct [] [request,envelope,table,escape,constants])

set_option maxRecDepth 4096 in
theorem runtimeRender_evaluates (escape : Val) (escapes : EscapesText escape) (q : Request) (env : Envelope)
    (request : Code (requestValue q)) (envelope : Code (envelopeValue env))
    (table : Code (UTC.natList UTC.years)) (encoder : Code escape) (store : Code meetingConstants) (s : State) :
    Evaluates (runtimeRenderCall request.expr envelope.expr table.expr encoder.expr store.expr) s
      (runtimeResult ((render q env).map (Option.map pack))) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (request.correct s) (.struct_cons (envelope.correct s)
      (.struct_cons (table.correct s) (.struct_cons (encoder.correct s)
        (.struct_cons (store.correct s) (.struct_nil _ _))))))
  let args := literal (.struct [requestValue q, envelopeValue env, UTC.natList UTC.years, escape, meetingConstants])
  let req := projectCode args 0 (v := requestValue q) rfl
  let info := projectCode args 1 (v := envelopeValue env) rfl
  let years := projectCode args 2 (v := UTC.natList UTC.years) rfl
  let write := projectCode args 3 (v := escape) rfl
  let constants := projectCode args 4 (v := meetingConstants) rfl
  let chosen : Code (tag (runSearch q)) := ⟨requestMinuteCall req.expr, requestMinute_evaluates q req⟩
  have h := afterSearch_evaluates escape escapes q env (runSearch q) chosen req info years write constants s
  have eq : (render q env).map (Option.map pack) = renderChosen q env (runSearch q) := by
    unfold render
    cases runSearch q with
    | none => rfl
    | some m => cases hm : meeting q env m <;> simp [hm, renderChosen, renderMeeting, outsideCalendar] <;> rfl
  exact eq ▸ h

end Scheduling
