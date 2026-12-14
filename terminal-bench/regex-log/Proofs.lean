import Cjr.Cangjie.ByteArtifact

namespace RegexLog
open Cjr
open Cjr.Cangjie.ByteArtifact

def octets := List.range 256

theorem valid_octet (n : Nat) : n ∈ octets ↔ n ≤ 255 := by
  simp [octets]
  omega

def monthGroups : List (List Nat × Nat) :=
  [([1, 3, 5, 7, 8, 10, 12], 31), ([4, 6, 9, 11], 30), ([2], 29)]

def days (m : Nat) : Nat :=
  if m = 2 then 29 else if m = 4 ∨ m = 6 ∨ m = 9 ∨ m = 11 then 30 else 31

theorem valid_month_day (m d : Nat) :
    (∃ months maxDay, (months, maxDay) ∈ monthGroups ∧ m ∈ months ∧
      d ∈ List.range' 1 maxDay) ↔ 1 ≤ m ∧ m ≤ 12 ∧ 1 ≤ d ∧ d ≤ days m := by
  simp [monthGroups, days, List.mem_range'_1, or_and_right, exists_or, and_assoc]
  (repeat' split) <;> omega

def alternatives (tokens : List String) := "(?:" ++ String.intercalate "|" tokens ++ ")"

def twoDigits (n : Nat) := if n < 10 then "0" ++ toString n else toString n

def octetPattern := alternatives (octets.reverse.map toString)

def ipPattern := "(?<![^\\W_])(?<![0-9]\\.)" ++ octetPattern ++
  "(?:\\." ++ octetPattern ++ "){3}(?![^\\W_])(?!\\.[0-9])"

def datePattern := "[0-9]{4}-" ++ alternatives (monthGroups.map fun (months, maxDay) =>
  alternatives (months.map twoDigits) ++ "-" ++ alternatives ((List.range' 1 maxDay).map twoDigits))

/-- An anchored positive lookahead checks the whole line for an IPv4 address.
A greedy, newline-excluding prefix backtracks to the last eligible date. The
date is the only capture group, so Python's findall yields the date itself. -/
def pattern := "^(?=[^\\n]*" ++ ipPattern ++ ")[^\\n]*(?<![^\\W_])(" ++ datePattern ++ ")(?![^\\W_])\n"

/-- The boundary assertion uses Python's Unicode alphanumeric class, with
underscore excluded from `\w`. Dots are only disallowed when they continue a
numeric component of a dotted address. -/
def bounded (previousAlnum nextAlnum : Bool) : Bool :=
  !previousAlnum && !nextAlnum

theorem rejects_alnum_neighbors (prev next : Bool) :
    bounded prev next = true ↔ prev = false ∧ next = false := by
  cases prev <;> cases next <;> decide

/-- Model of greedy prefix selection given eligible date matches in source
order. The external regex engine supplies character matching and backtracking. -/
def matchLine (hasAddress : Bool) (dates : List String) :=
  if hasAddress then dates.getLast? else none

theorem line_has_only_last_date (hasAddress : Bool) (dates : List String) (date : String) :
    matchLine hasAddress dates = some date ↔ hasAddress = true ∧ ∃ pre, dates = pre ++ [date] := by
  cases hasAddress <;> simp [matchLine, List.getLast?_eq_some_iff]

def patternBytes := pattern.toUTF8.data.toList

theorem emitted_regex_bytes (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction patternBytes).body)) (int pos)) s
      (.lit (.int ((patternBytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct patternBytes pos s

end RegexLog
