import Cjr.Cangjie.ByteArtifact

namespace LargestEigenval
open Cjr Cjr.Cangjie.ByteArtifact

def magnitudeSquared (real imag : Int) := real * real + imag * imag

def maxScore (first : Int) (rest : List Int) := rest.foldl max first

theorem maximum (first : Int) (rest : List Int) :
    first ≤ maxScore first rest ∧ ∀ score ∈ rest, score ≤ maxScore first rest := by
  induction rest generalizing first with
  | nil => simp [maxScore]
  | cons k tail ih =>
    have h := ih (max first k)
    refine ⟨Int.le_trans (Int.le_max_left _ _) h.1, ?_⟩
    intro v hv
    rcases List.mem_cons.mp hv with rfl | ht
    · exact Int.le_trans (Int.le_max_right _ _) h.1
    · exact h.2 v ht

/-- Paired real and imaginary LAPACK columns satisfy the real and imaginary
parts of Av = λv. The conjugate uses the same real part and opposite signs. -/
theorem reconstruct_imaginary_part (aAv aBv real imag a b : Int)
    (hr : aAv = real * a - imag * b)
    (hi : aBv = real * b + imag * a) :
    aAv = real * a - (-imag) * (-b) ∧ -aBv = real * (-b) + (-imag) * a := by
  constructor
  · simpa only [Int.neg_mul, Int.mul_neg, Int.neg_neg] using hr
  · rw [hi, Int.mul_neg, Int.neg_mul, Int.neg_add]

/-- LAPACK supplies the decomposition and convergence status. NumPy
computes magnitudes using hypot and chooses an index attaining the maximum. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "python3 -m pip install 'numpy==2.3.0' 'scipy==1.15.3'\ncat > eigen.py <<'CJR_EIGEN'\n" ++
  (include_str "eigen.py.inc") ++ "CJR_EIGEN\n"

def bytes := script.toUTF8.data.toList
theorem emitted_eigen_solver (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end LargestEigenval
