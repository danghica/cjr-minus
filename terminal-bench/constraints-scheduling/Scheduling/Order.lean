import Scheduling.Run

namespace Scheduling

theorem misses_le (s : Slot) (rs : List Rule) : misses s rs ≤ rs.length := by
  induction rs with
  | nil => simp [misses]
  | cons r rs ih => simp only [misses,List.length_cons]; split <;> omega

theorem penalty_lt (s : Slot) (ts : List (List Rule)) : penalty s ts < capacity ts := by
  induction ts with
  | nil => simp [penalty, capacity]
  | cons rs ts ih =>
    have h := Nat.mul_le_mul_right (capacity ts) (misses_le s rs)
    simp only [penalty,capacity,Nat.add_mul,Nat.one_mul]
    omega

/-- A direct lexicographic order on the successive counts of unmet preferences. -/
def Preferred (s t : Slot) : List (List Rule) → Prop
  | [] => False
  | rs :: ts => misses s rs < misses t rs ∨ (misses s rs = misses t rs ∧ Preferred s t ts)

theorem penalty_lt_iff (s t : Slot) (ts : List (List Rule)) :
    penalty s ts < penalty t ts ↔ Preferred s t ts := by
  induction ts with
  | nil => simp [penalty,Preferred]
  | cons rs ts ih =>
    have hs := penalty_lt s ts
    have ht := penalty_lt t ts
    by_cases h : misses s rs < misses t rs
    · have hh := Nat.mul_le_mul_right (capacity ts) (Nat.succ_le_of_lt h)
      simp [Nat.succ_mul] at hh
      simp [Preferred, h, penalty]
      omega
    · by_cases he : misses s rs = misses t rs
      · simp [Preferred, he, penalty, ih]
      · have hh := Nat.mul_le_mul_right (capacity ts) (show misses t rs + 1 ≤ misses s rs by omega)
        simp [Nat.succ_mul] at hh
        simp [Preferred, h, he, penalty]
        omega

theorem key_lt_iff (q : Request) {a b : Nat} (ha : Feasible q a) (hb : Feasible q b) :
    q.key a < q.key b ↔ Preferred ⟨a,q.duration⟩ ⟨b,q.duration⟩ q.tiers ∨
      (penalty ⟨a,q.duration⟩ q.tiers = penalty ⟨b,q.duration⟩ q.tiers ∧ a < b) := by
  rw [← penalty_lt_iff]
  have h1 := ha.2.1
  have h2 := hb.2.1
  let x := penalty ⟨a,q.duration⟩ q.tiers
  let y := penalty ⟨b,q.duration⟩ q.tiers
  change x * (q.endMinute+1) + a < y * (q.endMinute+1) + b ↔ x < y ∨ (x = y ∧ a < b)
  by_cases h : x < y
  · have hh := Nat.mul_le_mul_right (q.endMinute+1) (Nat.succ_le_of_lt h)
    rw [Nat.succ_mul] at hh
    omega
  · by_cases he : x = y
    · simp [he]
    · have hh := Nat.mul_le_mul_right (q.endMinute+1) (show y+1 ≤ x by omega)
      rw [Nat.succ_mul] at hh
      omega

theorem run_optimal {q : Request} {m : Nat} (h : runSearch q = some m) :
    Feasible q m ∧ ∀ t, Feasible q t → ¬ Preferred ⟨t,q.duration⟩ ⟨m,q.duration⟩ q.tiers ∧
      (penalty ⟨t,q.duration⟩ q.tiers = penalty ⟨m,q.duration⟩ q.tiers → m ≤ t) := by
  rw [runSearch_eq, Option.map_eq_some_iff] at h
  obtain ⟨k,h, rfl⟩ := h
  obtain ⟨hm,he,hl⟩ := solution_optimal q h
  refine ⟨hm, fun t ht => ?_⟩
  have hk := hl t ht
  rw [← he] at hk
  have hnot := mt (key_lt_iff q ht hm).mpr (Nat.not_lt.mpr hk)
  constructor
  · exact fun h => hnot (Or.inl h)
  · intro h
    exact Nat.le_of_not_gt fun hh => hnot (Or.inr ⟨h,hh⟩)

theorem run_no_slot (q : Request) : runSearch q = none ↔ ∀ m, ¬ Feasible q m := by
  simp [runSearch_eq, no_slot_iff]

theorem clearOf_iff (e : Busy) (b : Buffer) (s : Slot) :
    (clearOf e b).holds s ↔
    e.stop + (if b.afterSecond ≤ e.stop % 86400 then b.gapSeconds else 0) ≤ s.minute * 60 ∨
    (s.minute+s.lengthMinutes)*60 +
      (if b.afterSecond ≤ ((s.minute+s.lengthMinutes)*60) % 86400 then b.gapSeconds else 0) ≤ e.start := by
  simp [clearOf,Rule.holds,Clock.read,daySecond]
  (repeat' split) <;> omega

theorem window_iff (d o c : Nat) (s : Slot) : (window d o c).holds s ↔
    s.minute*60/86400%7 = d ∧ o ≤ s.minute*60%86400 ∧
    s.minute*60%86400 + s.lengthMinutes*60 ≤ c := by
  simp [window,onDay,weekday,Rule.holds,Clock.read,daySecond]
  omega

end Scheduling
