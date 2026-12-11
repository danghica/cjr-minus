import Lean.Data.Json
import Scheduling.Writer

namespace Scheduling
open Lean

/-- ISO weekdays, Monday=1 through Sunday=7. Times are UTC HH:MM. -/
structure WeeklyWindow where
  days : List Nat
  opens : String
  closes : String
  deriving FromJson

structure Preference where
  tier : String
  windows : Option (List WeeklyWindow) := none
  avoidDays : Option (List Nat) := none
  deriving FromJson

structure GapConfig where
  after : String
  minutes : Nat
  deriving FromJson

structure PersonConfig where
  email : String
  calendar : String
  availability : List WeeklyWindow
  breaks : Option (List WeeklyWindow) := none
  buffer : Option GapConfig := none
  preferences : Option (List Preference) := none
  deriving FromJson

structure Roster where
  startUTC : String
  endUTC : String
  durationMinutes : Nat
  businessHours : List WeeklyWindow
  priorities : Option (List String) := none
  title : String
  organizer : String
  attendees : List PersonConfig
  deriving FromJson

def clockSecond (value : String) : Except String Nat := do
  let [a,b,':',c,d] := value.toList | throw s!"invalid HH:MM time {value}"
  unless [a,b,c,d].all Char.isDigit do throw s!"invalid HH:MM time {value}"
  let h := UTC.decimal [a.toNat,b.toNat]
  let m := UTC.decimal [c.toNat,d.toNat]
  unless (h < 24 && m < 60) || (h == 24 && m == 0) do throw s!"invalid clock time {value}"
  return (h*60+m)*60

private def isoDays (ds : List Nat) : Except String (List Nat) := do
  unless ds.all (fun d => 1 ≤ d && d ≤ 7) do throw "weekdays must be ISO values from 1 to 7"
  return ds.map (· - 1)

def WeeklyWindow.rule (w : WeeklyWindow) (exclude : Bool) : Except String Rule := do
  let ds ← isoDays w.days
  let o ← clockSecond w.opens
  let c ← clockSecond w.closes
  unless o < c do throw "weekly windows require opens < closes"
  if exclude then
    -- All candidates already fit in one UTC day's business window.
    let dayEnd := Clock.add (daySecond .start) .duration
    return .or (.neg (anyRule (ds.map onDay)))
      (.or (.le dayEnd (.const o)) (.le (.const c) (daySecond .start)))
  return anyRule (ds.map fun d => window d o c)

def Preference.rule (p : Preference) : Except String (String × Rule) := do
  let avoid ← isoDays (p.avoidDays.getD [])
  let allowed ← (p.windows.getD []).mapM (·.rule false)
  return (p.tier, .and (.neg (anyRule (avoid.map onDay))) (if allowed.isEmpty then .yes else anyRule allowed))

/-- A deliberately simple mailto-compatible ASCII mailbox profile. -/
def mailbox (s : String) : Bool := Id.run do
  let [localPart, domain] := s.splitOn "@" | return false
  let alnum := fun (c : Char) => c.toNat < 128 && c.isAlphanum
  let atoms := localPart.splitOn "."
  let labels := domain.splitOn "."
  return atoms.all (fun a => !a.isEmpty && a.toList.all (fun c => alnum c || ['-','_','+'].contains c)) &&
    labels.all (fun a => !a.isEmpty && !a.startsWith "-" && !a.endsWith "-" &&
      a.toList.all (fun c => alnum c || c == '-'))

def PersonConfig.attendee (p : PersonConfig) : Except String Attendee := do
  unless mailbox p.email && !p.calendar.isEmpty do throw s!"invalid attendee address or calendar path: {p.email}"
  let windows ← p.availability.mapM (·.rule false)
  let breaks ← (p.breaks.getD []).mapM (·.rule true)
  let buffer ← match p.buffer with
    | none => pure (⟨0,0⟩ : Buffer)
    | some b => do pure ⟨← clockSecond b.after, b.minutes*60⟩
  return ⟨p.email, .and (anyRule windows) (allRules breaks), [], buffer, ← (p.preferences.getD []).mapM Preference.rule⟩

def Roster.request (r : Roster) : Except String Request := do
  let some a := ICS.timestamp (utf8 r.startUTC) | throw "invalid UTC horizon start"
  let some z := ICS.timestamp (utf8 r.endUTC) | throw "invalid UTC horizon end"
  unless a < z && a%60 == 0 && z%60 == 0 && r.durationMinutes > 0 do
    throw "the horizon must increase on whole minutes and duration must be positive"
  unless !r.attendees.isEmpty && (r.attendees.map (·.email.toLower)).Nodup do
    throw "supply at least one attendee and unique email addresses"
  unless mailbox r.organizer && !r.title.isEmpty && r.title.toList.all
      (fun c => (c.toNat ≥ 32 && c.toNat != 127) || c == '\n') do
    throw "invalid organizer address or meeting title"
  let priorities := r.priorities.getD []
  unless priorities.Nodup && priorities.all (!·.isEmpty) do throw "priority names must be nonempty and unique"
  let business ← r.businessHours.mapM (·.rule false)
  return ⟨a/60,z/60,r.durationMinutes,anyRule business,← r.attendees.mapM PersonConfig.attendee,priorities⟩

end Scheduling
