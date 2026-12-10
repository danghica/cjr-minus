import Std
namespace Rejection

/-- Cross-multiplied slope monotonicity on three ordered sample points. -/
def ConcaveTriple (u v : Int) (a b c : Int) := (c-b)*u ≤ (b-a)*v

/-- The previous chord extrapolated to the right dominates the next log height. -/
theorem chord_upper (u v a b c : Int) (h : ConcaveTriple u v a b c) :
    c*u ≤ b*u + (b-a)*v := by
  unfold ConcaveTriple at h; grind

/-- Symmetrically, extrapolating the following chord leftward dominates the previous log height. -/
theorem left_chord_upper (u v a b c : Int) (h : ConcaveTriple u v a b c) :
    a*v ≤ b*v - (c-b)*u := by
  unfold ConcaveTriple at h; grind

/-- In a finite exact rejection experiment, accepting f slots for a cell of envelope mass g
gives that cell exactly f accepted outcomes out of the g possible tickets. -/
theorem accepted_mass (f g : Nat) (h : f ≤ g) :
    ((List.range g).filter (fun u => decide (u < f))).length = f := by
  have eq : (List.range g).filter (fun u => decide (u < f)) = List.range f := by
    induction g with
    | zero =>
      have hf : f = 0 := by omega
      subst f
      rfl
    | succ g ih =>
      by_cases hl : f ≤ g
      · rw [List.range_succ, List.filter_append, ih hl]; simp [show ¬g < f by omega]
      · have hf : f = g+1 := by omega
        rw [hf]; apply List.filter_eq_self.mpr; intro x hx; simpa using List.mem_range.mp hx
  simp [eq]
/-- Number of length-n ticket sequences whose first accepted ticket belongs to this cell.
There are a accepted tickets in total, of which f belong to this cell, and r rejected tickets. -/
def firstAccept (a r f : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => f * (a+r)^n + r * firstAccept a r f n

/-- Finite-horizon rejection has the target proportions, including paths with no acceptance. -/
theorem finite_horizon_mass (a r f n : Nat) :
    a * firstAccept a r f n + f * r^n = f * (a+r)^n := by
  induction n with
  | zero => simp [firstAccept]
  | succ n ih =>
    simp only [firstAccept, Nat.pow_succ]
    calc
      _ = a * (f*(a+r)^n) + r * (a*firstAccept a r f n + f*r^n) := by grind
      _ = f * ((a+r)^n*(a+r)) := by rw [ih]; grind

end Rejection
