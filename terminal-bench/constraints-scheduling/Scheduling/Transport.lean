import Scheduling.Requirements

namespace Scheduling
open ICS

def pack (xs : Bytes) : ByteArray := ⟨(xs.map UInt8.ofNat).toArray⟩
def unpackBytes (bs : ByteArray) : Bytes := bs.data.toList.map UInt8.toNat

private theorem utf8_bound {s : String} {x} (h : x ∈ utf8 s) : x < 256 := by
  obtain ⟨b,_,rfl⟩ := List.mem_map.mp h
  exact b.toFin.isLt

private theorem digit_bound {n w x} (h : x ∈ UTC.digits w n) : x < 256 := by
  induction w generalizing n with
  | zero => simp [UTC.digits] at h
  | succ w ih =>
    simp [UTC.digits] at h
    rcases h with h | h
    · exact ih h
    · omega

private theorem time_bound {f : UTC.Fields} {x} (h : x ∈ f.bytes) : x < 256 := by
  simp [UTC.Fields.bytes] at h
  rcases h with h | h | h | h | h | h | h | h <;> first | exact digit_bound h | omega

private theorem folded_bound {line : Bytes} (hl : ∀ x ∈ line, x < 256) :
    ∀ x ∈ physicalLine (chunks line), x < 256 := by
  obtain ⟨he,_,hn⟩ := chunks_contents line
  cases hc : chunks line with
  | nil => contradiction
  | cons p ps =>
    rw [hc] at he
    intro x hx
    rw [← he] at hl
    simp [physicalLine,crlf] at hx
    simp only [List.flatten_cons,List.mem_append,List.mem_flatten] at hl
    grind

private theorem wire_bound (p : Property) : ∀ x ∈ p.wire, x < 256 := by
  cases p with
  | text t => exact folded_bound (fun _ h => utf8_bound h)
  | utc name f =>
    intro x hx
    simp [Property.wire,crlf] at hx
    rcases hx with h | h | h | h <;> first | exact utf8_bound h | exact time_bound h | omega

theorem written_bytes_exact (m : Meeting) : unpackBytes (pack (write m)) = write m := by
  simp only [pack,unpackBytes,List.toList_toArray,List.map_map]
  conv => rhs; rw [← List.map_id (write m)]
  apply List.map_congr_left
  intro x hx
  rw [write_exact] at hx
  obtain ⟨p,_,hp⟩ := List.mem_flatMap.mp hx
  simp [Nat.mod_eq_of_lt (wire_bound p x hp)]

/-- The CLI hands original byte arrays in and writes this returned byte array verbatim. -/
def scheduleBytes (q : Request) (inputs : List ByteArray) (env : Envelope) : Except String (Option ByteArray) :=
  (schedule q (inputs.map unpackBytes) env).map (Option.map pack)

private theorem successful_write {q bs env wire} (h : schedule q bs env = .ok (some wire)) :
    ∃ m, write m = wire := by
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
      exact ⟨_,h⟩
  · contradiction

theorem file_bytes_correct {q inputs env output} (h : scheduleBytes q inputs env = .ok (some output)) :
    ∃ as m, Decoded q.attendees (inputs.map unpackBytes) as ∧ Optimal {q with attendees := as} m ∧
      Output {q with attendees := as} env m (unpackBytes output) := by
  unfold scheduleBytes at h
  cases hs : schedule q (inputs.map unpackBytes) env with
  | error e => simp [hs,Except.map] at h
  | ok v =>
    cases v with
    | none => simp [hs,Except.map] at h
    | some bs =>
      simp [hs,Except.map] at h
      subst output
      obtain ⟨m,hm⟩ := successful_write hs
      rw [← hm,written_bytes_exact,hm]
      exact schedule_correct hs

theorem file_delimiters_and_metadata {q inputs env output}
    (h : scheduleBytes q inputs env = .ok (some output)) :
    env.valid ∧ (∀ a ∈ q.attendees, mailbox a.email = true) ∧
      (utf8 "BEGIN:VCALENDAR" ++ crlf) <+: unpackBytes output ∧
      (utf8 "END:VCALENDAR" ++ crlf) <:+ unpackBytes output := by
  unfold scheduleBytes at h
  cases hs : schedule q (inputs.map unpackBytes) env with
  | error e => simp [hs,Except.map] at h
  | ok v =>
    cases v with
    | none => simp [hs,Except.map] at h
    | some bs =>
      simp [hs,Except.map] at h
      subst output
      obtain ⟨m,hm⟩ := successful_write hs
      rw [← hm,written_bytes_exact]
      unfold schedule at hs
      split at hs
      · rename_i valid
        simp [admissible] at valid
        exact ⟨by grind, by grind, boundary_bytes m⟩
      · contradiction

end Scheduling
