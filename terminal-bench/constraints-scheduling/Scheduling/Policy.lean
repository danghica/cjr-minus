import Scheduling.Kernel

namespace Scheduling
open Cjr

/-- UTC seconds from 0001-01-01 (a Monday). The search grid is in minutes. -/
structure Slot where
  minute : Nat
  lengthMinutes : Nat
  deriving Repr, DecidableEq

inductive Clock where
  | start | finish | duration | const (seconds : Nat)
  | add (a b : Clock)
  | divBy (a : Clock) (n : Nat) (positive : 0 < n)
  | modBy (a : Clock) (n : Nat) (positive : 0 < n)
  deriving Inhabited

def Clock.read (s : Slot) : Clock → Nat
  | .duration => s.lengthMinutes * 60
  | .start => s.minute * 60
  | .finish => (s.minute + s.lengthMinutes) * 60
  | .const n => n
  | .add a b => a.read s + b.read s
  | .divBy a n _ => a.read s / n
  | .modBy a n _ => a.read s % n

def Clock.code (s : Slot) : (c : Clock) → Code (num (c.read s))
  | .duration => times (literal (num s.lengthMinutes)) (literal (num 60))
  | .start => times (literal (num s.minute)) (literal (num 60))
  | .finish => times (plus (literal (num s.minute)) (literal (num s.lengthMinutes))) (literal (num 60))
  | .const n => literal (num n)
  | .add a b => plus (a.code s) (b.code s)
  | .divBy a n h => op .div (a.code s) (literal (num n)) (by
      simp [binOpEval, num, read, Nat.ne_of_gt h])
  | .modBy a n h => op .rem (a.code s) (literal (num n)) (by
      simp [binOpEval, num, read, Nat.ne_of_gt h, Int.tmod_eq_emod_of_nonneg (Int.natCast_nonneg _)])

inductive Rule where
  | le (a b : Clock)
  | yes | no | and (a b : Rule) | or (a b : Rule) | neg (a : Rule)
  deriving Inhabited

def Rule.holds (s : Slot) : Rule → Bool
  | .le a b => decide (a.read s ≤ b.read s)
  | .yes => true
  | .no => false
  | .and a b => a.holds s && b.holds s
  | .or a b => a.holds s || b.holds s
  | .neg a => !a.holds s

def Rule.code (s : Slot) : (r : Rule) → Code (flag (r.holds s))
  | .le a b => by simpa [holds] using leq (a.code s) (b.code s)
  | .yes => literal (flag true)
  | .no => literal (flag false)
  | .and a b => by
    have k := branch (a.code s) (b.code s) (literal (flag false))
    cases h : a.holds s <;> simpa [holds, h] using k
  | .or a b => by
    have k := branch (a.code s) (literal (flag true)) (b.code s)
    cases h : a.holds s <;> simpa [holds, h] using k
  | .neg a => by
    have k := branch (a.code s) (literal (flag false)) (literal (flag true))
    cases h : a.holds s <;> simpa [holds, h] using k

def allRules (rs : List Rule) := rs.foldr Rule.and .yes
def anyRule (rs : List Rule) := rs.foldr Rule.or .no

@[simp] theorem allRules_holds (rs : List Rule) (s : Slot) :
    (allRules rs).holds s = true ↔ ∀ r ∈ rs, r.holds s = true := by
  induction rs with
  | nil => simp [allRules, Rule.holds]
  | cons r rs ih => simpa [allRules, Rule.holds] using and_congr_right (fun _ => ih)

def daySecond (t : Clock) := Clock.modBy t 86400 (by decide)
def weekday : Clock := .modBy (.divBy .start 86400 (by decide)) 7 (by decide)
def onDay (d : Nat) := Rule.and (.le (.const d) weekday) (.le weekday (.const d))

/-- A weekly window contains the entire meeting. A close of 86400 allows midnight. -/
def window (d opens closes : Nat) : Rule :=
  .and (onDay d) (.and (.le (.const opens) (daySecond .start))
    (.le (.add (daySecond .start) .duration) (.const closes)))

structure Busy where
  start : Nat
  stop : Nat
  deriving Repr, DecidableEq

structure Buffer where
  afterSecond : Nat
  gapSeconds : Nat
  deriving Repr, Inhabited

/-- Either the old meeting and its buffer finish first, or the new one and its
buffer finish first. Endpoints are half open. -/
def clearOf (e : Busy) (b : Buffer) : Rule :=
  let afterOld := e.stop + if b.afterSecond ≤ e.stop % 86400 then b.gapSeconds else 0
  .or (.le (.const afterOld) .start)
    (.and (.le .finish (.const e.start))
      (.or (.neg (.le (.const b.afterSecond) (daySecond .finish)))
        (.le (.add .finish (.const b.gapSeconds)) (.const e.start))))

structure Attendee where
  email : String
  availability : Rule
  meetings : List Busy
  buffer : Buffer := ⟨0, 0⟩
  preferences : List (String × Rule) := []

structure Request where
  firstMinute : Nat
  endMinute : Nat
  duration : Nat
  business : Rule
  attendees : List Attendee
  /-- Most important first. Unlisted preferences are informational. -/
  priorities : List String

def Attendee.hard (a : Attendee) := Rule.and a.availability (allRules (a.meetings.map (clearOf · a.buffer)))
def Request.hard (q : Request) := allRules <|
  [.le (.const 60) (.const (q.duration * 60)), .le .finish (.const (q.endMinute * 60)), q.business] ++
  q.attendees.map Attendee.hard

def Request.tiers (q : Request) : List (List Rule) :=
  q.priorities.map fun priority => q.attendees.map fun a =>
    allRules ((a.preferences.filter (fun p => p.1 == priority)).map Prod.snd)

def misses (s : Slot) : List Rule → Nat
  | [] => 0
  | r :: rs => (if r.holds s then 0 else 1) + misses s rs

def missCode (s : Slot) : (rs : List Rule) → Code (num (misses s rs))
  | [] => literal (num 0)
  | r :: rs => by
    have p := branch (r.code s) (literal (num 0)) (literal (num 1))
    have c : Code (num ((if r.holds s then 0 else 1) : Nat)) := by
      cases h : r.holds s <;> simpa [h] using p
    exact plus c (missCode s rs)

def capacity : List (List Rule) → Nat
  | [] => 1
  | rs :: rest => (rs.length + 1) * capacity rest

def penalty (s : Slot) : List (List Rule) → Nat
  | [] => 0
  | rs :: rest => misses s rs * capacity rest + penalty s rest

def penaltyCode (s : Slot) : (ts : List (List Rule)) → Code (num (penalty s ts))
  | [] => literal (num 0)
  | rs :: rest => plus (times (missCode s rs) (literal (num (capacity rest)))) (penaltyCode s rest)

end Scheduling
