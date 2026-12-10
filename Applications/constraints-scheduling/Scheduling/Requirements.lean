import Scheduling.Application

namespace Scheduling
open ICS

/-- The logical record required from the writer, specified independently of its instructions. -/
def requiredLines (m : Meeting) : List Bytes :=
  [utf8 "BEGIN:VCALENDAR", utf8 "VERSION:2.0", utf8 "PRODID:-//cjrminus//Scheduling//EN",
   utf8 "BEGIN:VEVENT", utf8 ("UID:" ++ m.uid), utf8 "DTSTAMP:" ++ m.stamp.bytes,
   utf8 "DTSTART:" ++ m.start.bytes, utf8 "DTEND:" ++ m.finish.bytes,
   utf8 ("SUMMARY:" ++ escapeText m.title), utf8 ("ORGANIZER:mailto:" ++ m.organizer)] ++
  m.attendees.map (fun email => utf8 ("ATTENDEE:mailto:" ++ email)) ++
  [utf8 "END:VEVENT", utf8 "END:VCALENDAR"]

theorem required_headers_event_attendees (m : Meeting) : WireLines (requiredLines m) (write m) := by
  simpa [properties,requiredLines,Property.logical,List.map_map,Function.comp_def] using output_format m

theorem boundary_bytes (m : Meeting) :
    (utf8 "BEGIN:VCALENDAR" ++ crlf) <+: write m ∧ (utf8 "END:VCALENDAR" ++ crlf) <:+ write m := by
  rw [write_exact]
  constructor
  · change List.IsPrefix _ (Property.wire (.text "BEGIN:VCALENDAR") ++ _)
    have h : Property.wire (.text "BEGIN:VCALENDAR") = utf8 "BEGIN:VCALENDAR" ++ crlf := by
      simp [Property.wire, chunks, show (utf8 "BEGIN:VCALENDAR").length ≤ 74 by decide, physicalLine]
    rw [h]
    exact ⟨_,rfl⟩
  · unfold properties
    have h : Property.wire (.text "END:VCALENDAR") = utf8 "END:VCALENDAR" ++ crlf := by
      simp [Property.wire, chunks, show (utf8 "END:VCALENDAR").length ≤ 74 by decide, physicalLine]
    simp only [List.flatMap_append, List.flatMap_cons, List.flatMap_nil, List.append_nil, ← List.append_assoc]
    rw [← h]
    exact ⟨_,rfl⟩

/-- Altering preferences outside the active tiers has no effect on selection.
Availability and imported intervals are represented together by 'hard'. -/
theorem same_scheduling_rules {a b : Request} (g : a.grid = b.grid) (e : a.endMinute = b.endMinute)
    (duration : a.duration = b.duration) (hard : a.hard = b.hard) (rank : a.tiers = b.tiers) :
    runSearch a = runSearch b := by
  have hc : a.candidate = b.candidate := by
    funext m
    simp [Request.candidate,Request.key,duration,hard,rank,e]
  simp [runSearch_eq,solution,g,hc,e]

def addPreference (q : Request) (who tier : String) (r : Rule) :=
  { q with attendees := q.attendees.map fun (a : Attendee) =>
      {a with preferences := if a.email = who then (tier,r) :: a.preferences else a.preferences} }

theorem informational_ignored (q : Request) (who tier : String) (r : Rule) (h : tier ∉ q.priorities) :
    runSearch (addPreference q who tier r) = runSearch q := by
  apply same_scheduling_rules (a := addPreference q who tier r) (b := q) rfl rfl rfl
  · simp [Request.hard,addPreference,Attendee.hard,List.map_map,Function.comp_def]
    rfl
  · simp only [Request.tiers,addPreference,List.map_map,Function.comp_def]
    apply List.map_congr_left
    intro name hn
    apply List.map_congr_left
    intro person _
    have ht : tier ≠ name := fun he => h (he ▸ hn)
    by_cases he : person.email = who <;> simp [he,ht]

theorem earliest_without_ranked_preferences (q : Request) (h : q.priorities = [])
    (selected : runSearch q = some m) : ∀ t, Feasible q t → m ≤ t := by
  intro t ht
  exact ((run_optimal selected).2 t ht).2 (by simp [Request.tiers,h,penalty])

theorem no_slot_from_bytes {q bs env roster} (h : admissible q env = true)
    (d : Decoded q.attendees bs roster) :
    schedule q bs env = .ok none ↔ ∀ m, ¬Feasible {q with attendees := roster} m := by
  simp [schedule,h,(attach_iff _ _ _).mpr d,Bind.bind,Except.bind,render_none_iff]

theorem feasible_from_bytes {q bs env roster} (h : admissible q env = true)
    (d : Decoded q.attendees bs roster) (stamp : UTC.inRange env.stampSecond)
    (last : UTC.inRange (q.endMinute*60)) (feasible : ∃ m, Feasible {q with attendees := roster} m) :
    ∃ bytes, schedule q bs env = .ok (some bytes) := by
  simp only [schedule,h,if_true,(attach_iff _ _ _).mpr d,Bind.bind,Except.bind]
  exact render_exists _ _ stamp last feasible

end Scheduling
