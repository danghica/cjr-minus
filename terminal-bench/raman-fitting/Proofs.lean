import Cjr.Cangjie.ByteArtifact

namespace RamanFitting
open Cjr Cjr.Cangjie.ByteArtifact

def spectrumScale : Nat := 10000000

theorem scale_positive : 0 < spectrumScale := by decide

def windows : List (String × Nat × Nat) := [("G",1510,1650), ("2D",2520,2820)]

def denominator (distance gamma : Nat) := distance * distance + gamma * gamma

theorem denominator_positive (d g : Nat) (h : 0 < g) : 0 < denominator d g := by
  have hp := Nat.mul_pos h h
  unfold denominator
  omega

theorem full_peak_at_center (gamma : Nat) (h : 0 < gamma) :
    denominator 0 gamma = gamma * gamma ∧ 0 < denominator 0 gamma :=
  ⟨by simp [denominator], denominator_positive 0 gamma h⟩

theorem distinct_bands :
    ∀ x : Nat, 1510 ≤ x → x ≤ 1650 → ¬(2520 ≤ x ∧ x ≤ 2820) := by omega

/-- SciPy supplies the nonlinear fit of Lorentzian height, center, width and
offset in each disjoint band. Float decoding and JSON use NumPy and Python. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "python3 -m pip install scipy==1.15.3\npython3 - <<'CJR_FIT'\n" ++
  ((include_str "fit.py.inc") |>.replace "SPECTRUM_SCALE" (toString spectrumScale) |>.replace "WINDOWS" ("[" ++ String.intercalate ", "
    (windows.map fun (label, first, last) => s!"('{label}', {first}, {last})") ++ "]")) ++
  "CJR_FIT\n"
def bytes := script.toUTF8.data.toList
theorem emitted_fit (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end RamanFitting
