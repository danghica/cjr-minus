import Scheduling.RuntimeAttach
import Scheduling.Transport

namespace Scheduling
open Cjr ICS

def requestValue (q : Request) : Val :=
  .struct [num q.firstMinute, num q.endMinute, num q.duration, ruleValue q.business,
    rosterValue q.attendees, streamValue textValue q.priorities]

def envelopeValue (env : Envelope) : Val :=
  .struct [textValue env.title, textValue env.organizer, textValue env.uid, num env.stampSecond]

private def outputValue : Option ByteArray → Val
  | none => .struct [num 0, emptyStream]
  | some bs => .struct [num 1, byteStream (unpackBytes bs)]

def runtimeResult : Except String (Option ByteArray) → Val := calendarResult outputValue

private def readCharacter (v : Val) : Option Char := (readNum v).map Char.ofNat

private def decodeOutput : Val → Option (Option ByteArray)
  | .struct [.lit (.int 0), _] => some none
  | .struct [.lit (.int 1), result] => (decodeStream readNum result).map fun xs => some (pack xs)
  | _ => none

def decodeResult : Val → Option (Except String (Option ByteArray))
  | .struct [.lit (.int 0), value] => (decodeOutput value).map Except.ok
  | .struct [.lit (.int 1), error] => (decodeStream readCharacter error).map fun cs => .error (String.mk cs)
  | _ => none

private theorem pack_unpack (bs : ByteArray) : pack (unpackBytes bs) = bs := by
  cases bs
  simp [pack, unpackBytes, List.map_map, Function.comp_def, UInt8.ofNat_toNat]

theorem decodeResult_correct (r : Except String (Option ByteArray)) :
    decodeResult (runtimeResult r) = some r := by
  cases r with
  | error e =>
    change (decodeStream readCharacter (streamValue (fun c : Char => num c.toNat) e.toList)).map
      (fun cs => Except.error (String.mk cs)) = _
    rw [decode_stream (fun c : Char => num c.toNat) readCharacter
      (fun c => by simp [readCharacter, readNum, Char.ofNat_toNat])]
    cases e
    rfl
  | ok r =>
    cases r with
    | none => rfl
    | some bs =>
      change ((decodeStream readNum (streamValue (fun n : Nat => num n) (unpackBytes bs))).map
        fun xs => some (pack xs)).map Except.ok = _
      rw [decode_stream (fun n : Nat => num n) readNum (fun _ => rfl)]
      simp [pack_unpack]

private def addressStepFn : Val :=
  let args := Expr.var "addressStep"
  .recE none (some "addressStep")
    (streamCons (.structLoad (.structLoad args 1) 0) (.structLoad args 0))

private theorem addressStep_evaluates (as : List String) (p : Attendee)
    (acc : Code (streamValue textValue as)) (person : Code (attendeeValue p)) (s : State) :
    Evaluates (.app (.val addressStepFn) (.struct [] [acc.expr,person.expr])) s
      (streamValue textValue (p.email :: as)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (person.correct s) (.struct_nil _ _)))
  let args := literal (.struct [streamValue textValue as, attendeeValue p])
  let addresses := projectCode args 0 (v := streamValue textValue as) rfl
  let pCode := projectCode args 1 (v := attendeeValue p) rfl
  exact streamCons_evaluates textValue (projectCode pCode 0 (v := textValue p.email) rfl) addresses s

def addressesCall (roster : Expr) : Expr :=
  foldStreamCall (.val addressStepFn) (.val emptyStream) (reverseStreamCall roster)

theorem addresses_evaluates (ps : List Attendee) (roster : Code (rosterValue ps)) (s : State) :
    Evaluates (addressesCall roster.expr) s (streamValue textValue (ps.map Attendee.email)) s := by
  let input : Code (rosterValue ps.reverse) :=
    ⟨reverseStreamCall roster.expr, reverseStream_evaluates attendeeValue ps roster⟩
  have h (ps : List Attendee) : ps.foldr (fun p as => p.email :: as) [] = ps.map Attendee.email := by
    induction ps with
    | nil => rfl
    | cons p ps ih => simp [ih]
  simpa only [List.foldl_reverse, h] using
    foldStream_evaluates (streamValue textValue) attendeeValue (fun as p => p.email :: as)
      addressStepFn addressStep_evaluates [] ps.reverse (literal addressStepFn) (literal emptyStream) input s

end Scheduling
