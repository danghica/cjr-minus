import Scheduling.Lexer

namespace Scheduling.ICS
open Cjr

def crlf : Bytes := [13,10]

private def continuation (b : Option Nat) := b.any fun n => 128 ≤ n && n < 192

/-- Back up to a UTF-8 boundary when the next physical line would start inside
a code point. Reserve one byte for the continuation space. -/
def cutAt (xs : Bytes) :=
  if !continuation xs[74]? then 74 else if !continuation xs[73]? then 73
  else if !continuation xs[72]? then 72 else 71

private theorem cut_bounds (xs : Bytes) : 0 < cutAt xs ∧ cutAt xs ≤ 74 := by
  unfold cutAt
  split <;> first | decide | split <;> first | decide | split <;> decide

def chunks (xs : Bytes) : List Bytes :=
  if xs.length ≤ 74 then [xs] else xs.take (cutAt xs) :: chunks (xs.drop (cutAt xs))
termination_by xs.length
decreasing_by have := cut_bounds xs; simp; omega

theorem chunks_contents (xs : Bytes) : (chunks xs).flatten = xs ∧
    (∀ p ∈ chunks xs, p.length ≤ 74) ∧ chunks xs ≠ [] := by
  fun_induction chunks with
  | case1 xs h => simp [h]
  | case2 xs h ih =>
    obtain ⟨contents,bounds,_⟩ := ih
    simp [contents]
    exact ⟨Nat.le_trans (Nat.min_le_left _ _) (cut_bounds xs).2, bounds⟩

def physicalLine : List Bytes → Bytes
  | [] => []
  | p :: ps => p ++ crlf ++ (ps.flatMap fun part => [32] ++ part ++ crlf)

inductive Property where
  | text (line : String)
  | utc (name : String) (value : UTC.Fields)

def Property.logical : Property → Bytes
  | .text t => utf8 t
  | .utc name time => utf8 (name ++ ":") ++ time.bytes

def Property.wire : Property → Bytes
  | .text t => physicalLine (chunks (utf8 t))
  | .utc name f => utf8 (name ++ ":") ++ f.bytes ++ crlf

private def prependProp (p : Property) {tail : Bytes} (c : Code (byteCells tail)) :
    Code (byteCells (p.wire ++ tail)) :=
  match p with
  | .text text => prepend (physicalLine (chunks (utf8 text))) c
  | .utc name f => by
    have line := prepend (utf8 (name ++ ":")) (utcPrefix f (prepend crlf c))
    simpa only [Property.wire,List.append_assoc] using line

/-- Interpret one output property at a time. Each instruction prepends to the
already evaluated tail, so the CJR evaluation context does not grow with the roster. -/
private def assemble (tail : Bytes) (c : Code (byteCells tail)) : (ps : List Property) →
    Code (byteCells (ps.reverse.flatMap Property.wire ++ tail))
  | [] => c
  | p :: ps => by
    simpa only [List.reverse_cons,List.flatMap_append,List.flatMap_cons,List.flatMap_nil,
      List.append_nil,List.append_assoc] using
      assemble (p.wire ++ tail) (evaluated (prependProp p c)) ps

def writeProps (ps : List Property) : Code (byteCells (ps.flatMap Property.wire)) := by
  simpa using assemble [] (literal (byteCells [])) ps.reverse

structure Meeting where
  title : String
  organizer : String
  attendees : List String
  uid : String
  stamp : UTC.Fields
  start : UTC.Fields
  finish : UTC.Fields

def escapeText (s : String) := (((s.replace "\\" "\\\\").replace ";" "\\;").replace "," "\\,").replace "\n" "\\n"

def properties (m : Meeting) : List Property :=
  [.text "BEGIN:VCALENDAR", .text "VERSION:2.0", .text "PRODID:-//cjrminus//Scheduling//EN",
   .text "BEGIN:VEVENT", .text ("UID:" ++ m.uid), .utc "DTSTAMP" m.stamp,
   .utc "DTSTART" m.start, .utc "DTEND" m.finish, .text ("SUMMARY:" ++ escapeText m.title),
   .text ("ORGANIZER:mailto:" ++ m.organizer)] ++
  (m.attendees.map fun a => .text ("ATTENDEE:mailto:" ++ a)) ++
  [.text "END:VEVENT", .text "END:VCALENDAR"]

def write (m : Meeting) : Bytes :=
  (decodeCells readNum (interpret (writeProps (properties m)))).getD []

theorem write_exact (m : Meeting) : write m = (properties m).flatMap Property.wire := by
  simp [write,interpret_correct,decode_cells (enc := fun n : Nat => num n) (dec := readNum) (fun _ => rfl)]

/-- Declarative wire grammar. Each logical content line has one or more
physical pieces, all within the RFC octet limit, unfolded by concatenation. -/
inductive WireLines : List Bytes → Bytes → Prop where
  | nil : WireLines [] []
  | cons (parts : List Bytes) (hne : parts ≠ []) (hsize : ∀ p ∈ parts, p.length ≤ 74)
      (h : WireLines ls bs) :
      WireLines (parts.flatten :: ls) (physicalLine parts ++ bs)

private theorem prop_lines (ps : List Property)
    (ht : ∀ n f, Property.utc n f ∈ ps → (utf8 (n ++ ":")).length + 16 ≤ 74) :
    WireLines (ps.map Property.logical) (ps.flatMap Property.wire) := by
  induction ps with
  | nil => exact .nil
  | cons p ps ih =>
    have tail := ih (fun n f h => ht n f (.tail _ h))
    cases p with
    | text t =>
      obtain ⟨he,hb,hn⟩ := chunks_contents (utf8 t)
      simpa only [he] using WireLines.cons (chunks (utf8 t)) hn hb tail
    | utc n f =>
      have size := ht n f (.head _)
      have length : f.bytes.length = 16 := by simp [UTC.Fields.bytes, UTC.digits_length]
      have hb : ∀ p ∈ [utf8 (n ++ ":") ++ f.bytes], p.length ≤ 74 := by simp [length,size]
      simpa [physicalLine,Property.logical,Property.wire,List.append_assoc] using
        WireLines.cons [utf8 (n ++ ":") ++ f.bytes] (by simp) hb tail

theorem output_format (m : Meeting) : WireLines ((properties m).map Property.logical) (write m) := by
  rw [write_exact]
  apply prop_lines
  intro n f h
  simp [properties] at h
  rcases h with ⟨rfl,_⟩ | ⟨rfl,_⟩ | ⟨rfl,_⟩ <;> decide

end Scheduling.ICS
