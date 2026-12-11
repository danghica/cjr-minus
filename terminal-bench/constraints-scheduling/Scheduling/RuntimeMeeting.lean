import Scheduling.RuntimeWriter
import Scheduling.RuntimeEncode
import Scheduling.RuntimeAttach

namespace Scheduling.ICS
open Cjr

private theorem utf8_append (a b : String) : utf8 (a ++ b) = utf8 a ++ utf8 b := by
  cases a
  cases b
  simp [utf8, String.toUTF8, List.flatMap_append]

private abbrev byteValue (n : Nat) : Val := num n

private def textLineCall (prefixBytes value : Expr) : Expr :=
  foldLineCall (appendStreamCall prefixBytes (utf8Call value (.val emptyStream)))

private theorem textLine_evaluates (name value : String) (header : Code (byteStream (utf8 name)))
    (text : Code (textValue value)) (s : State) :
    Evaluates (textLineCall header.expr text.expr) s (byteStream ((Property.text (name ++ value)).wire)) s := by
  let body : Code (byteStream (utf8 value)) :=
    ⟨utf8Call text.expr (.val emptyStream), fun s => by
      simpa only [List.append_nil] using utf8_evaluates value [] text (literal emptyStream) s⟩
  let combined : Code (byteStream (utf8 (name ++ value))) :=
    ⟨appendStreamCall header.expr body.expr, fun s => by
      rw [utf8_append]
      exact appendStream_evaluates byteValue (utf8 name) (utf8 value) header body s⟩
  exact foldLine_evaluates _ combined s

private def utcLineCall (prefixBytes fields : Expr) : Expr :=
  appendStreamCall prefixBytes (writeUtcCall fields (.val (byteStream crlf)))

private theorem utcLine_evaluates (name : String) (f : UTC.Fields)
    (header : Code (byteStream (utf8 (name ++ ":")))) (date : Code (UTC.fieldsValue (some f))) (s : State) :
    Evaluates (utcLineCall header.expr date.expr) s (byteStream ((Property.utc name f).wire)) s := by
  let suffix : Code (byteStream (f.bytes ++ crlf)) :=
    ⟨writeUtcCall date.expr (.val (byteStream crlf)), writeUtc_evaluates f crlf date (literal (byteStream crlf))⟩
  simpa only [Property.wire, List.append_assoc] using
    appendStream_evaluates byteValue (utf8 (name ++ ":")) (f.bytes ++ crlf) header suffix s

private def attendeeLine (a : String) := Property.text ("ATTENDEE:mailto:" ++ a)

private def attendeeLineFn : Val :=
  let args := Expr.var "writeAttendee"
  .recE none (some "writeAttendee")
    (appendStreamCall (textLineCall (.val (byteStream (utf8 "ATTENDEE:mailto:"))) (.structLoad args 1))
      (.structLoad args 0))

private theorem attendeeLine_evaluates (xs : Bytes) (a : String) (tail : Code (byteStream xs))
    (address : Code (textValue a)) (s : State) :
    Evaluates (.app (.val attendeeLineFn) (.struct [] [tail.expr,address.expr])) s
      (byteStream ((attendeeLine a).wire ++ xs)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (tail.correct s) (.struct_cons (address.correct s) (.struct_nil _ _)))
  let args := literal (.struct [byteStream xs, textValue a])
  let next := projectCode args 0 (v := byteStream xs) rfl
  let email := projectCode args 1 (v := textValue a) rfl
  let header := literal (byteStream (utf8 "ATTENDEE:mailto:"))
  let line : Code (byteStream ((attendeeLine a).wire)) :=
    ⟨textLineCall header.expr email.expr, textLine_evaluates "ATTENDEE:mailto:" a header email⟩
  exact appendStream_evaluates byteValue (attendeeLine a).wire xs line next s

private def attendeesCall (attendees tail : Expr) : Expr :=
  foldStreamCall (.val attendeeLineFn) tail (reverseStreamCall attendees)

private theorem attendees_evaluates (as : List String) (xs : Bytes) (addresses : Code (streamValue textValue as))
    (tail : Code (byteStream xs)) (s : State) :
    Evaluates (attendeesCall addresses.expr tail.expr) s
      (byteStream ((as.map attendeeLine).flatMap Property.wire ++ xs)) s := by
  let rev : Code (streamValue textValue as.reverse) :=
    ⟨reverseStreamCall addresses.expr, reverseStream_evaluates textValue as addresses⟩
  have h (as : List String) :
      as.foldr (fun a bytes => (attendeeLine a).wire ++ bytes) xs =
        (as.map attendeeLine).flatMap Property.wire ++ xs := by
    induction as with
    | nil => rfl
    | cons a as ih => simp [ih, List.append_assoc]
  simpa only [List.foldl_reverse, h] using
    foldStream_evaluates byteStream textValue (fun xs a => (attendeeLine a).wire ++ xs)
      attendeeLineFn attendeeLine_evaluates xs as.reverse (literal attendeeLineFn) tail rev s

def meetingValue (m : Meeting) : Val :=
  .struct [textValue m.title, textValue m.organizer, streamValue textValue m.attendees, textValue m.uid,
    UTC.fieldsValue (some m.stamp), UTC.fieldsValue (some m.start), UTC.fieldsValue (some m.finish)]

def EscapesText (escape : Val) : Prop :=
  ∀ (str : String) (text : Code (textValue str)) (s : State),
    Evaluates (.app (.val escape) text.expr) s (textValue (escapeText str)) s

private def firstProperties : List Property :=
  [.text "BEGIN:VCALENDAR", .text "VERSION:2.0", .text "PRODID:-//cjrminus//Scheduling//EN", .text "BEGIN:VEVENT"]

private def lastProperties : List Property := [.text "END:VEVENT", .text "END:VCALENDAR"]

def meetingConstants : Val :=
  .struct [byteStream (firstProperties.flatMap Property.wire), byteStream (lastProperties.flatMap Property.wire),
    byteStream (utf8 "UID:"), byteStream (utf8 "DTSTAMP:"), byteStream (utf8 "DTSTART:"),
    byteStream (utf8 "DTEND:"), byteStream (utf8 "SUMMARY:"), byteStream (utf8 "ORGANIZER:mailto:")]

private def writeMeetingFn : Val :=
  let args := Expr.var "writeMeeting"
  let escape := Expr.structLoad args 0
  let m := Expr.structLoad args 1
  let store := Expr.structLoad args 2
  let part := fun i => Expr.structLoad store i
  let textLine := fun i value => textLineCall (part i) value
  let utcLine := fun i j => utcLineCall (part i) (.structLoad m j)
  let footer := part 1
  let attendees := attendeesCall (.structLoad m 2) footer
  let organizer := appendStreamCall (textLine 7 (.structLoad m 1)) attendees
  let summary := appendStreamCall (textLine 6 (.app escape (.structLoad m 0))) organizer
  let finish := appendStreamCall (utcLine 5 6) summary
  let start := appendStreamCall (utcLine 4 5) finish
  let stamp := appendStreamCall (utcLine 3 4) start
  let uid := appendStreamCall (textLine 2 (.structLoad m 3)) stamp
  .recE none (some "writeMeeting")
    (appendStreamCall (part 0) uid)

def writeMeetingCall (escape meeting constants : Expr) : Expr :=
  .app (.val writeMeetingFn) (.struct [] [escape,meeting,constants])

set_option maxRecDepth 4096 in
theorem writeMeeting_evaluates (escape : Val) (escapes : EscapesText escape) (m : Meeting)
    (encoder : Code escape) (meeting : Code (meetingValue m)) (constants : Code meetingConstants) (s : State) :
    Evaluates (writeMeetingCall encoder.expr meeting.expr constants.expr) s (byteStream (write m)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (encoder.correct s) (.struct_cons (meeting.correct s)
      (.struct_cons (constants.correct s) (.struct_nil _ _))))
  let args := literal (.struct [escape, meetingValue m, meetingConstants])
  let e := projectCode args 0 (v := escape) rfl
  let event := projectCode args 1 (v := meetingValue m) rfl
  let title := projectCode event 0 (v := textValue m.title) rfl
  let organizer := projectCode event 1 (v := textValue m.organizer) rfl
  let attendees := projectCode event 2 (v := streamValue textValue m.attendees) rfl
  let uid := projectCode event 3 (v := textValue m.uid) rfl
  let stamp := projectCode event 4 (v := UTC.fieldsValue (some m.stamp)) rfl
  let start := projectCode event 5 (v := UTC.fieldsValue (some m.start)) rfl
  let finish := projectCode event 6 (v := UTC.fieldsValue (some m.finish)) rfl
  let store := projectCode args 2 (v := meetingConstants) rfl
  let escaped : Code (textValue (escapeText m.title)) :=
    ⟨.app e.expr title.expr, fun s => steps_trans (steps_under (.appL _) (e.correct s)) (escapes m.title title s)⟩
  let textLine (header value : String) (prefixCode : Code (byteStream (utf8 header))) (text : Code (textValue value)) :
      Code (byteStream ((Property.text (header ++ value)).wire)) :=
    ⟨textLineCall prefixCode.expr text.expr, textLine_evaluates header value prefixCode text⟩
  let utcLine (header : String) (f : UTC.Fields) (prefixCode : Code (byteStream (utf8 (header ++ ":"))))
      (fields : Code (UTC.fieldsValue (some f))) :
      Code (byteStream ((Property.utc header f).wire)) :=
    ⟨utcLineCall prefixCode.expr fields.expr, utcLine_evaluates header f prefixCode fields⟩
  let append {xs ys : Bytes} (a : Code (byteStream xs)) (b : Code (byteStream ys)) : Code (byteStream (xs ++ ys)) :=
    ⟨appendStreamCall a.expr b.expr, appendStream_evaluates byteValue xs ys a b⟩
  let footer := lastProperties.flatMap Property.wire
  let footerCode := projectCode store 1 (v := byteStream footer) rfl
  let people : Code (byteStream ((m.attendees.map attendeeLine).flatMap Property.wire ++ footer)) :=
    ⟨attendeesCall attendees.expr footerCode.expr, attendees_evaluates m.attendees footer attendees footerCode⟩
  let organizerLine := append (textLine "ORGANIZER:mailto:" m.organizer (projectCode store 7 rfl) organizer) people
  let summary := append (textLine "SUMMARY:" (escapeText m.title) (projectCode store 6 rfl) escaped) organizerLine
  let endLine := append (utcLine "DTEND" m.finish (projectCode store 5 rfl) finish) summary
  let startLine := append (utcLine "DTSTART" m.start (projectCode store 4 rfl) start) endLine
  let stampLine := append (utcLine "DTSTAMP" m.stamp (projectCode store 3 rfl) stamp) startLine
  let uidLine := append (textLine "UID:" m.uid (projectCode store 2 rfl) uid) stampLine
  let output := append (projectCode store 0 (v := byteStream (firstProperties.flatMap Property.wire)) rfl) uidLine
  change Evaluates output.expr s (byteStream (write m)) s
  rw [write_exact]
  have h : (properties m).flatMap Property.wire =
      firstProperties.flatMap Property.wire ++ (Property.text ("UID:" ++ m.uid)).wire ++
        (Property.utc "DTSTAMP" m.stamp).wire ++ (Property.utc "DTSTART" m.start).wire ++
        (Property.utc "DTEND" m.finish).wire ++ (Property.text ("SUMMARY:" ++ escapeText m.title)).wire ++
        (Property.text ("ORGANIZER:mailto:" ++ m.organizer)).wire ++ (m.attendees.map attendeeLine).flatMap Property.wire ++
        lastProperties.flatMap Property.wire := by
    simp only [properties, List.flatMap_append, List.flatMap_cons, List.flatMap_nil, List.append_nil,
      List.append_assoc, firstProperties, lastProperties]
    rfl
  rw [h]
  simpa only [List.append_assoc] using output.correct s

end Scheduling.ICS
