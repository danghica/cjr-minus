import Scheduling.Policy

namespace Scheduling
open Cjr

def Request.key (q : Request) (m : Nat) :=
  penalty ⟨m, q.duration⟩ q.tiers * (q.endMinute + 1) + m

def Request.candidate (q : Request) (m : Nat) : Option Nat :=
  if q.hard.holds ⟨m, q.duration⟩ then some (q.key m) else none

def candidateCode (q : Request) (m : Nat) : Code (tag (q.candidate m)) := by
  let s : Slot := ⟨m, q.duration⟩
  let k := plus (times (penaltyCode s q.tiers) (literal (num (q.endMinute + 1 : Nat)))) (literal (num m))
  have c := branch (q.hard.code s) k (literal (tag none))
  have eqn : (if q.hard.holds s then num (q.key m) else tag none) = tag (q.candidate m) := by
    unfold Request.candidate
    split <;> rfl
  exact eqn ▸ c

def Request.grid (q : Request) := List.range' q.firstMinute (q.endMinute - q.firstMinute)

def minimum : List Nat → Option Nat
  | [] => none
  | a :: as => better (some a) (minimum as)

theorem minimum_none (xs : List Nat) : minimum xs = none ↔ xs = [] := by
  cases xs with
  | nil => simp [minimum]
  | cons a xs => cases h : minimum xs <;> simp [minimum, h, better]

theorem minimum_spec (xs : List Nat) (k : Nat) :
    minimum xs = some k ↔ k ∈ xs ∧ ∀ x ∈ xs, k ≤ x := by
  induction xs generalizing k with
  | nil => simp [minimum]
  | cons a xs ih =>
    cases he : minimum xs with
    | none =>
      have := (minimum_none xs).mp he
      subst xs
      simp [minimum, better, eq_comm]
      omega
    | some b =>
      obtain ⟨hb, hle⟩ := (ih b).mp he
      simp only [minimum, he, better, Option.some.injEq, List.mem_cons]
      constructor
      · rintro rfl
        by_cases h : a ≤ b
        · rw [Nat.min_eq_left h]
          refine ⟨Or.inl rfl, fun x hx => ?_⟩
          rcases hx with rfl | hx
          · exact Nat.le_refl _
          · exact Nat.le_trans h (hle x hx)
        · have hh : b ≤ a := by omega
          rw [Nat.min_eq_right hh]
          refine ⟨Or.inr hb, fun x hx => ?_⟩
          rcases hx with rfl | hx
          · exact hh
          · exact hle x hx
      · rintro ⟨hk, hkxs⟩
        have hka := hkxs a (Or.inl rfl)
        have hkb := hkxs b (Or.inr hb)
        rcases hk with rfl | hk
        · exact Nat.min_eq_left hkb
        · have := hle k hk
          omega

def searchCode (q : Request) : (ms : List Nat) → Code (tag (minimum (ms.filterMap q.candidate)))
  | [] => literal (tag none)
  | m :: ms => by
    have combined :=  best (candidateCode q m) (searchCode q ms)
    have eqn : better (q.candidate m) (minimum (ms.filterMap q.candidate)) =
        minimum ((m :: ms).filterMap q.candidate) := by
      cases h : q.candidate m with
      | none => cases hh : minimum (ms.filterMap q.candidate) <;> simp [h, hh, better]
      | some v => simp [h, minimum]
    exact eqn ▸ combined

def Feasible (q : Request) (m : Nat) : Prop :=
  q.firstMinute ≤ m ∧ m < q.endMinute ∧ 0 < q.duration ∧ m + q.duration ≤ q.endMinute ∧
  q.business.holds ⟨m,q.duration⟩ ∧ ∀ a ∈ q.attendees,
    a.availability.holds ⟨m,q.duration⟩ ∧ ∀ e ∈ a.meetings, (clearOf e a.buffer).holds ⟨m,q.duration⟩

theorem mem_grid (q : Request) (m : Nat) : m ∈ q.grid ↔ q.firstMinute ≤ m ∧ m < q.endMinute := by
  simp [Request.grid, List.mem_range'_1]
  omega

theorem feasible_iff (q : Request) (m : Nat) :
    Feasible q m ↔ m ∈ q.grid ∧ q.hard.holds ⟨m,q.duration⟩ := by
  simp [Feasible, Request.hard, mem_grid, Attendee.hard, Rule.holds, Clock.read]
  constructor
  · rintro ⟨a,b,c,d,rest⟩
    exact ⟨⟨a,b⟩, by omega, by omega, rest⟩
  · rintro ⟨⟨a,b⟩,c,d,rest⟩
    exact ⟨a,b, by omega, by omega, rest⟩

theorem mem_keys (q : Request) (k : Nat) :
    k ∈ q.grid.filterMap q.candidate ↔ ∃ m, Feasible q m ∧ q.key m = k := by
  simp only [List.mem_filterMap, feasible_iff, Request.candidate]
  constructor
  · rintro ⟨m, hm, h⟩
    split at h <;> simp_all
    exact ⟨m, ⟨hm, by assumption⟩, by assumption⟩
  · rintro ⟨m, ⟨hm, h⟩, rfl⟩
    exact ⟨m, hm, by simp [h]⟩

def solution (q : Request) := minimum (q.grid.filterMap q.candidate)

theorem key_decode (q : Request) (m : Nat) (h : Feasible q m) :
    q.key m % (q.endMinute + 1) = m := by
  have hm := h.2.1
  simp [Request.key, Nat.mod_eq_of_lt (by omega : m < q.endMinute + 1)]

theorem solution_optimal (q : Request) {k : Nat} (h : solution q = some k) :
    let m := k % (q.endMinute + 1)
    Feasible q m ∧ q.key m = k ∧ ∀ t, Feasible q t → k ≤ q.key t := by
  obtain ⟨hk, hall⟩ := (minimum_spec _ _).mp h
  obtain ⟨m, hm, rfl⟩ := (mem_keys _ _).mp hk
  simp only [key_decode q m hm]
  exact ⟨hm, trivial, fun t ht => hall _ ((mem_keys _ _).mpr ⟨t, ht, rfl⟩)⟩

theorem no_slot_iff (q : Request) : solution q = none ↔ ∀ m, ¬ Feasible q m := by
  rw [solution, minimum_none, List.eq_nil_iff_forall_not_mem]
  constructor
  · intro h m hm
    exact h _ ((mem_keys _ _).mpr ⟨m, hm, rfl⟩)
  · intro h k hk
    obtain ⟨m, hm, _⟩ := (mem_keys _ _).mp hk
    exact h m hm

/-- The single composed CJR search expression terminates without changing any heap. -/
theorem search_correct (q : Request) (s : State) :
    Evaluates (searchCode q q.grid).expr s (tag (solution q)) s :=
  (searchCode q q.grid).correct s

end Scheduling
