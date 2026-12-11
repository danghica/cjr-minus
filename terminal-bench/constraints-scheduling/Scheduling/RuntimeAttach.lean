import Scheduling.RuntimeCalendar
import Scheduling.Application

namespace Scheduling
open Cjr ICS

def clockValue : Clock → Val
  | .start => .struct [num 0]
  | .finish => .struct [num 1]
  | .duration => .struct [num 2]
  | .const n => .struct [num 3, num n]
  | .add a b => .struct [num 4, clockValue a, clockValue b]
  | .divBy a n _ => .struct [num 5, clockValue a, num n]
  | .modBy a n _ => .struct [num 6, clockValue a, num n]

def ruleValue : Rule → Val
  | .le a b => .struct [num 0, clockValue a, clockValue b]
  | .yes => .struct [num 1]
  | .no => .struct [num 2]
  | .and a b => .struct [num 3, ruleValue a, ruleValue b]
  | .or a b => .struct [num 4, ruleValue a, ruleValue b]
  | .neg a => .struct [num 5, ruleValue a]

def preferenceValue (p : String × Rule) : Val := .struct [textValue p.1, ruleValue p.2]

def bufferValue (b : Buffer) : Val := .struct [num b.afterSecond, num b.gapSeconds]

def attendeeValue (p : Attendee) : Val :=
  .struct [textValue p.email, ruleValue p.availability, busyStream p.meetings,
    num p.buffer.afterSecond, num p.buffer.gapSeconds, streamValue preferenceValue p.preferences]

def rosterValue (ps : List Attendee) : Val := streamValue attendeeValue ps

private def updatedAttendee (a events : Expr) : Expr :=
  .struct [] [.structLoad a 0, .structLoad a 1, events, .structLoad a 3, .structLoad a 4, .structLoad a 5]

private theorem updatedAttendee_evaluates (p : Attendee) (events : List Busy)
    (attendee : Code (attendeeValue p)) (calendar : Code (busyStream events)) (s : State) :
    Evaluates (updatedAttendee attendee.expr calendar.expr) s
      (attendeeValue {p with meetings := events}) s := by
  let addr := projectCode attendee 0 (v := textValue p.email) rfl
  let avail := projectCode attendee 1 (v := ruleValue p.availability) rfl
  let after := projectCode attendee 3 (v := num p.buffer.afterSecond) rfl
  let gap := projectCode attendee 4 (v := num p.buffer.gapSeconds) rfl
  let prefs := projectCode attendee 5 (v := streamValue preferenceValue p.preferences) rfl
  exact .struct_cons (addr.correct s) (.struct_cons (avail.correct s) (.struct_cons (calendar.correct s)
    (.struct_cons (after.correct s) (.struct_cons (gap.correct s) (.struct_cons (prefs.correct s) (.struct_nil _ _))))))

private def calendarError (attendee result : Expr) : Expr :=
  .struct [] [.val (num 1), appendStreamCall (.structLoad attendee 0)
    (streamCons (.val (num 58)) (streamCons (.val (num 32)) (.structLoad result 1)))]

private theorem calendarError_evaluates (p : Attendee) (e : String) (attendee : Code (attendeeValue p))
    (result : Code (calendarResult busyStream (.error e))) (s : State) :
    Evaluates (calendarError attendee.expr result.expr) s
      (calendarResult rosterValue (.error (p.email ++ ": " ++ e))) s := by
  let address := projectCode attendee 0 (v := textValue p.email) rfl
  let message := projectCode result 1 (v := textValue e) rfl
  let encode := fun c : Char => num c.toNat
  let space : Code (streamValue encode (' ' :: e.toList)) :=
    ⟨streamCons (.val (num 32)) message.expr,
      streamCons_evaluates encode (literal (encode ' ')) message⟩
  let colon : Code (streamValue encode (':' :: ' ' :: e.toList)) :=
    ⟨streamCons (.val (num 58)) space.expr,
      streamCons_evaluates encode (literal (encode ':')) space⟩
  change Evaluates _ s (.struct [num 1, streamValue encode ((p.email ++ ": " ++ e).toList)]) s
  simp only [String.toList, String.data_append, List.append_assoc]
  exact .struct_cons (.value _ _) (.struct_cons
    (appendStream_evaluates encode p.email.toList (':' :: ' ' :: e.toList) address colon s)
    (.struct_nil _ _))

private def countError := "number of calendars differs from roster size"

private def attachResultFn : Val :=
  let args := Expr.var "attachResultArgs"
  let r := Expr.structLoad args 0
  let p := Expr.structLoad args 1
  .recE none (some "attachResultArgs")
    (.ifE (resultOk r)
      (.app (.structLoad args 2) (.struct []
        [.structLoad args 3, .structLoad args 4, .structLoad args 5,
         streamCons (updatedAttendee p (.structLoad r 1)) (.structLoad args 6)]))
      (calendarError p r))

private def attachBody (args : Expr) : Expr :=
  let f := Expr.structLoad args 0
  let roster := Expr.structLoad args 1
  let calendars := Expr.structLoad args 2
  let done := Expr.structLoad args 3
  let person := Expr.structLoad roster 1
  let mismatch := Expr.val (calendarResult rosterValue (.error countError))
  .ifE (streamEmpty roster)
    (.ifE (streamEmpty calendars) (okResult (reverseStreamCall done)) mismatch)
    (.ifE (streamEmpty calendars) mismatch
      (.app (.val attachResultFn) (.struct []
        [readCalendarCall f (.structLoad calendars 1), person, .var "attachCalendars", f,
         .structLoad roster 2, .structLoad calendars 2, done])))

private def attachFn : Val :=
  .recE (some "attachCalendars") (some "attachArgs") (attachBody (.var "attachArgs"))

private def attachFromCall (fn roster calendars done : Expr) : Expr :=
  .app (.val attachFn) (.struct [] [fn, roster, calendars, done])

set_option maxRecDepth 4096 in
private theorem attachFrom_evaluates (f : Val) (classifies : Classifies f)
    (ps : List Attendee) (bs : List Bytes) (done : List Attendee) (classifier : Code f)
    (roster : Code (rosterValue ps)) (calendars : Code (lineStream bs)) (prior : Code (rosterValue done)) (s : State) :
    Evaluates (attachFromCall classifier.expr roster.expr calendars.expr prior.expr) s
      (calendarResult rosterValue ((attach ps bs).map (done.reverse ++ ·))) s := by
  induction ps generalizing bs done classifier with
  | nil =>
    apply Evaluates.app (.value _ _) (.struct_cons (classifier.correct s)
      (.struct_cons (roster.correct s) (.struct_cons (calendars.correct s) (.struct_cons (prior.correct s) (.struct_nil _ _)))))
    let args := literal (.struct [f, rosterValue [], lineStream bs, rosterValue done])
    let attendees := projectCode args 1 (v := rosterValue []) rfl
    let cals := projectCode args 2 (v := lineStream bs) rfl
    let old := projectCode args 3 (v := rosterValue done) rfl
    apply Evaluates.if_true (streamEmpty_evaluates attendeeValue [] attendees s)
    cases bs with
    | nil =>
      rw [show (attach [] []).map (done.reverse ++ ·) = .ok done.reverse by simp [attach, attachWith, Except.map]]
      exact .if_true (streamEmpty_evaluates byteStream [] cals s)
        (okResult_evaluates rosterValue _ ⟨reverseStreamCall old.expr,
          reverseStream_evaluates attendeeValue done old⟩ s)
    | cons b bs =>
      exact .if_false (streamEmpty_evaluates byteStream (b :: bs) cals s) (.value _ _)
  | cons p ps ih =>
    apply Evaluates.app (.value _ _) (.struct_cons (classifier.correct s)
      (.struct_cons (roster.correct s) (.struct_cons (calendars.correct s) (.struct_cons (prior.correct s) (.struct_nil _ _)))))
    let args := literal (.struct [f, rosterValue (p :: ps), lineStream bs, rosterValue done])
    let dispatcher := projectCode args 0 (v := f) rfl
    let attendees := projectCode args 1 (v := rosterValue (p :: ps)) rfl
    let cals := projectCode args 2 (v := lineStream bs) rfl
    let old := projectCode args 3 (v := rosterValue done) rfl
    apply Evaluates.if_false (streamEmpty_evaluates attendeeValue (p :: ps) attendees s)
    cases bs with
    | nil => exact .if_true (streamEmpty_evaluates byteStream [] cals s) (.value _ _)
    | cons bytes bs =>
      apply Evaluates.if_false (streamEmpty_evaluates byteStream (bytes :: bs) cals s)
      let pCode := projectCode attendees 1 (v := attendeeValue p) rfl
      let input := projectCode cals 1 (v := byteStream bytes) rfl
      let tail := projectCode attendees 2 (v := rosterValue ps) rfl
      let rest := projectCode cals 2 (v := lineStream bs) rfl
      apply Evaluates.app (.value _ _)
        (.struct_cons (readCalendar_evaluates f classifies bytes dispatcher input s)
          (.struct_cons (pCode.correct s) (.struct_cons (.value _ _) (.struct_cons (dispatcher.correct s)
            (.struct_cons (tail.correct s) (.struct_cons (rest.correct s) (.struct_cons (old.correct s)
              (.struct_nil _ _))))))))
      let resultArgs := fun r => literal (.struct [calendarResult busyStream r, attendeeValue p,
        attachFn, f, rosterValue ps, lineStream bs, rosterValue done])
      cases hc : calendar bytes with
      | error e =>
        let args := resultArgs (.error e)
        let r := projectCode args 0 (v := calendarResult busyStream (.error e)) rfl
        let pCode := projectCode args 1 (v := attendeeValue p) rfl
        have cond := resultOk_evaluates busyStream (.error e) r s
        have h : (attach (p :: ps) (bytes :: bs)).map (done.reverse ++ ·) = .error (p.email ++ ": " ++ e) := by
          simp [attach, attachWith, hc, Except.mapError, Bind.bind, Except.bind, Except.map]
        rw [h]
        exact .if_false cond (calendarError_evaluates p e pCode r s)
      | ok meetings =>
        let args := resultArgs (.ok meetings)
        let r := projectCode args 0 (v := calendarResult busyStream (.ok meetings)) rfl
        let pCode := projectCode args 1 (v := attendeeValue p) rfl
        let loop := projectCode args 2 (v := attachFn) rfl
        let classify := projectCode args 3 (v := f) rfl
        let tail := projectCode args 4 (v := rosterValue ps) rfl
        let rest := projectCode args 5 (v := lineStream bs) rfl
        let old := projectCode args 6 (v := rosterValue done) rfl
        apply Evaluates.if_true (resultOk_evaluates busyStream (.ok meetings) r s)
        let events := projectCode r 1 (v := busyStream meetings) rfl
        let p' := {p with meetings := meetings}
        let attached : Code (attendeeValue p') :=
          ⟨updatedAttendee pCode.expr events.expr, updatedAttendee_evaluates p meetings pCode events⟩
        let advanced : Code (rosterValue (p' :: done)) :=
          ⟨streamCons attached.expr old.expr, streamCons_evaluates attendeeValue attached old⟩
        have h : (attach (p :: ps) (bytes :: bs)).map (done.reverse ++ ·) =
            (attach ps bs).map ((p' :: done).reverse ++ ·) := by
          cases ht : attach ps bs with
          | error e =>
            simp [attach, attachWith, hc, show attachWith calendar ps bs = .error e from ht,
              Except.mapError, Bind.bind, Except.bind, Except.map]
          | ok xs =>
            simp [attach, attachWith, hc, show attachWith calendar ps bs = .ok xs from ht,
              Except.mapError, Bind.bind, Except.bind, Except.map,
              Pure.pure, Except.pure, List.reverse_cons, List.append_assoc, p']
        rw [h]
        exact steps_trans (steps_under (.appL _) (loop.correct s)) (ih bs (p' :: done) classify tail rest advanced)

def attachCalendarsCall (classifier roster calendars : Expr) : Expr :=
  attachFromCall classifier roster calendars (.val emptyStream)

theorem attachCalendars_evaluates (f : Val) (classifies : Classifies f)
    (ps : List Attendee) (bs : List Bytes) (classifier : Code f)
    (roster : Code (rosterValue ps)) (calendars : Code (lineStream bs)) (s : State) :
    Evaluates (attachCalendarsCall classifier.expr roster.expr calendars.expr) s
      (calendarResult rosterValue (attach ps bs)) s := by
  have h := attachFrom_evaluates f classifies ps bs [] classifier roster calendars (literal emptyStream) s
  cases ht : attach ps bs <;> simpa [ht, Except.map] using h

end Scheduling
