import Scheduling.Transport

namespace Scheduling

/-- With no required gap, adjacent meetings are legal on either side. -/
theorem zero_gap_iff (e : Busy) (s : Slot) (threshold : Nat) :
    (clearOf e ⟨threshold,0⟩).holds s ↔
    e.stop ≤ s.minute*60 ∨ (s.minute+s.lengthMinutes)*60 ≤ e.start := by
  simp [clearOf_iff]

theorem one_second_overlap (m duration : Nat) (hd : 0 < duration) :
    ¬ (clearOf ⟨m*60,m*60+1⟩ ⟨0,0⟩).holds ⟨m,duration⟩ := by
  rw [zero_gap_iff]
  dsimp
  omega

theorem buffer_at_threshold (e : Busy) (b : Buffer) (s : Slot)
    (threshold : e.stop % 86400 = b.afterSecond) (past : e.start < (s.minute+s.lengthMinutes)*60) :
    (clearOf e b).holds s ↔ e.stop + b.gapSeconds ≤ s.minute*60 := by
  rw [clearOf_iff]
  simp [threshold]
  omega

/-- File-level technical requirements, including the original roster in the
attendee fields and the declared UTC seconds for all three timestamps. -/
theorem technical_requirements {q inputs env output}
    (h : scheduleBytes q inputs env = .ok (some output)) :
    ∃ roster m stamp start finish,
      Decoded q.attendees (inputs.map unpackBytes) roster ∧ Optimal {q with attendees := roster} m ∧
      UTC.read stamp.bytes = some env.stampSecond ∧ UTC.read start.bytes = some (m*60) ∧
      UTC.read finish.bytes = some ((m+q.duration)*60) ∧
      ICS.WireLines (requiredLines ⟨env.title,env.organizer,q.attendees.map Attendee.email,
        env.uid,stamp,start,finish⟩) (unpackBytes output) := by
  obtain ⟨roster,m,hd,ho,hout⟩ := file_bytes_correct h
  obtain ⟨stamp,start,finish,ht,hs,he,wire⟩ := hout.calendar
  refine ⟨roster,m,stamp,start,finish,hd,ho,ht,hs,he,?_⟩
  simpa [ICS.properties,requiredLines,ICS.Property.logical,List.map_map,Function.comp_def,
    hd.emails] using wire

end Scheduling
