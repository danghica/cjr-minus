import Scheduling.Config
import Scheduling.Grammar
import Scheduling.Order

namespace Scheduling
open ICS

/-- Every calendar must accompany exactly one roster entry, in roster order. -/
def attachWith (readCalendar : Bytes → Except String (List Busy)) :
    List Attendee → List Bytes → Except String (List Attendee)
  | [], [] => .ok []
  | p :: ps, b :: bs => do
    let events ← (readCalendar b).mapError (fun e => p.email ++ ": " ++ e)
    return {p with meetings := events} :: (← attachWith readCalendar ps bs)
  | _, _ => .error "number of calendars differs from roster size"

def attach := attachWith calendar

inductive Decoded : List Attendee → List Bytes → List Attendee → Prop where
  | nil : Decoded [] [] []
  | cons (h : Describes b events) (tail : Decoded ps bs out) :
    Decoded (p :: ps) (b :: bs) ({p with meetings := events} :: out)

theorem attach_iff (ps : List Attendee) (bs : List Bytes) (out : List Attendee) :
    attach ps bs = .ok out ↔ Decoded ps bs out := by
  simp only [attach]
  induction ps generalizing bs out with
  | nil =>
    cases bs <;> cases out <;> constructor <;> intro h <;> cases h <;> constructor
  | cons p ps ih =>
    cases bs with
    | nil => constructor <;> intro h <;> cases h
    | cons b bs =>
      constructor
      · intro h
        cases he : calendar b with
        | error e => simp [attachWith,he,Except.mapError,Bind.bind,Except.bind] at h
        | ok es =>
          cases ht : attachWith calendar ps bs with
          | error e => simp [attachWith,he,ht,Except.mapError,Bind.bind,Except.bind] at h
          | ok as =>
            simp [attachWith,he,ht,Except.mapError,Bind.bind,Except.bind,Pure.pure,Except.pure] at h
            subst out
            exact .cons ((calendar_iff _ _).mp he) ((ih _ _).mp ht)
      · intro h
        cases h with
        | cons he ht =>
          rw [← calendar_iff] at he
          simp [attachWith,he,(ih _ _).mpr ht,Except.mapError,Bind.bind,Except.bind,Pure.pure,Except.pure]

theorem Decoded.emails (h : Decoded ps bs out) : out.map Attendee.email = ps.map Attendee.email := by
  induction h <;> simp [*]

structure Envelope where
  title : String
  organizer : String
  uid : String
  stampSecond : Nat

def Envelope.valid (env : Envelope) :=
  mailbox env.organizer && !env.title.isEmpty && env.title.toList.all
    (fun c => (c.toNat ≥ 32 && c.toNat != 127) || c == '\n') &&
    !env.uid.isEmpty && env.uid.toList.all
      (fun c => c.toNat < 128 && (c.isAlphanum || ['-','@','.'].contains c))

def meeting (q : Request) (env : Envelope) (m : Nat) : Option Meeting := do
  return ⟨env.title,env.organizer,q.attendees.map Attendee.email,env.uid,
    ← UTC.fields env.stampSecond,← UTC.fields (m*60),← UTC.fields ((m+q.duration)*60)⟩

def render (q : Request) (env : Envelope) : Except String (Option Bytes) := do
  let some m := runSearch q | return none
  let some event := meeting q env m | throw "timestamp outside four-digit Gregorian year range"
  return some (write event)

def admissible (q : Request) (env : Envelope) :=
  env.valid && !q.attendees.isEmpty && (q.attendees.map (·.email.toLower)).Nodup &&
  q.attendees.all (mailbox ·.email) && 0 < q.duration && q.firstMinute < q.endMinute

/-- Public, byte-to-byte scheduling entry point. Output bytes exist only on success. -/
def schedule (q : Request) (calendars : List Bytes) (env : Envelope) : Except String (Option Bytes) :=
  if admissible q env then do
    let roster ← attach q.attendees calendars
    render {q with attendees := roster} env
  else .error "invalid meeting envelope, roster or horizon"

def Optimal (q : Request) (m : Nat) := Feasible q m ∧ ∀ t, Feasible q t →
    ¬ Preferred ⟨t,q.duration⟩ ⟨m,q.duration⟩ q.tiers ∧
    (penalty ⟨t,q.duration⟩ q.tiers = penalty ⟨m,q.duration⟩ q.tiers → m ≤ t)

structure Output (q : Request) (env : Envelope) (m : Nat) (wire : Bytes) : Prop where
  calendar : ∃ stamp start finish : UTC.Fields,
    UTC.read stamp.bytes = some env.stampSecond ∧ UTC.read start.bytes = some (m*60) ∧
    UTC.read finish.bytes = some ((m+q.duration)*60) ∧
    WireLines ((properties ⟨env.title,env.organizer,q.attendees.map Attendee.email,env.uid,
      stamp,start,finish⟩).map Property.logical) wire

private theorem rendered {q env m event} (h : meeting q env m = some event) :
    Output q env m (write event) := by
  unfold meeting at h
  cases ht : UTC.fields env.stampSecond <;> simp [ht] at h
  cases hs : UTC.fields (m*60) <;> simp [hs] at h
  cases he : UTC.fields ((m+q.duration)*60) <;> simp [he] at h
  subst event
  exact ⟨⟨_,_,_,UTC.read_formatted ht,UTC.read_formatted hs,UTC.read_formatted he,output_format _⟩⟩

/-- The same file-to-file computation called by the CLI, excluding OS I/O. -/
theorem schedule_correct {q bs env wire} (h : schedule q bs env = .ok (some wire)) :
    ∃ as m, Decoded q.attendees bs as ∧ Optimal {q with attendees := as} m ∧
      Output {q with attendees := as} env m wire := by
  unfold schedule at h
  split at h
  · cases ha : attach q.attendees bs with
    | error e => simp [ha,Bind.bind,Except.bind] at h
    | ok as =>
      simp only [ha,Bind.bind,Except.bind] at h
      let r := {q with attendees := as}
      change render r env = .ok (some wire) at h
      unfold render at h
      cases hm : runSearch r <;> simp [hm,Pure.pure,Except.pure] at h
      rename_i m
      cases he : meeting r env m <;> simp [he] at h
      subst wire
      exact ⟨as,m,(attach_iff _ _ _).mp ha,run_optimal hm,rendered he⟩
  · contradiction

theorem render_none_iff (q : Request) (env : Envelope) :
    render q env = .ok none ↔ ∀ m, ¬Feasible q m := by
  rw [← run_no_slot]
  unfold render
  cases hm : runSearch q with
  | none => simp [Pure.pure,Except.pure]
  | some m => cases he : meeting q env m <;> simp [he,Pure.pure,Except.pure]

/-- A feasible minute in a representable horizon always produces output. -/
theorem render_exists (q : Request) (env : Envelope) (stamp : UTC.inRange env.stampSecond)
    (endDate : UTC.inRange (q.endMinute*60)) (h : ∃ m, Feasible q m) :
    ∃ bytes, render q env = .ok (some bytes) := by
  cases hm : runSearch q with
  | none => obtain ⟨m,ht⟩ := h; exact False.elim ((run_no_slot q).mp hm m ht)
  | some m =>
    have hf := (run_optimal hm).1
    have h1 := hf.2.1
    have h2 := hf.2.2.2.1
    obtain ⟨_,ht⟩ := UTC.fields_exist stamp
    obtain ⟨_,hs⟩ := UTC.fields_exist (t := m*60) (by unfold UTC.inRange at *; omega)
    obtain ⟨_,he⟩ := UTC.fields_exist (t := (m+q.duration)*60) (by unfold UTC.inRange at *; omega)
    simp [render,hm,meeting,ht,hs,he,Pure.pure,Except.pure]

end Scheduling
