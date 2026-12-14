import Cjr.Cangjie.ByteArtifact

namespace DistributionSearch
open Cjr Cjr.Cangjie.ByteArtifact

def size : Nat := 150000
def denominator : Nat := 10^12
def middleMass : Nat := 66898152751
def tailMass : Nat := 45355591
def headMass := denominator - middleMass - tailMass

def p : Rat := (headMass : Rat) / (6 * denominator)
def q : Rat := (middleMass : Rat) / denominator
def r : Rat := (tailMass : Rat) / ((size - 7 : Nat) * denominator)

theorem rational_distribution :
    6 + 1 + (size - 7) = size ∧
      0 < p ∧ p ≤ 1 ∧ 0 < q ∧ q ≤ 1 ∧ 0 < r ∧ r ≤ 1 ∧
      6 * p + q + (size - 7 : Nat) * r = 1 := by native_decide

/-- Log x = 2 * sum z^(2i+1)/(2i+1), where z=(x-1)/(x+1). For 1 ≤ x ≤ 2,
the omitted tail after 12 terms is at most 1/3^25. This follows by bounding
the odd denominators by 25 and summing the remaining geometric series. -/
def series (x : Rat) : Rat :=
  let z := (x - 1) / (x + 1)
  2 * ((List.range 12).map fun i => z ^ (2*i + 1) / (2*i + 1 : Nat)).sum

def tailBound : Rat := 1 / (3 ^ (25 : Nat))

def scaledHead := (size : Rat) * p / 2 ^ (14 : Nat)
def scaledMiddle := (size : Rat) * q / 2 ^ (13 : Nat)
def scaledTail := (size : Rat) * r * 2 ^ (15 : Nat)

theorem scaled_arguments :
    1 ≤ scaledHead ∧ scaledHead ≤ 2 ∧ 1 ≤ scaledMiddle ∧ scaledMiddle ≤ 2 ∧
      1 ≤ scaledTail ∧ scaledTail ≤ 2 := by native_decide

structure Logs where
  head : Rat
  middle : Rat
  tail : Rat

def low : Logs :=
  ⟨series scaledHead + 14 * series 2, series scaledMiddle + 13 * series 2,
    series scaledTail - 15 * (series 2 + tailBound)⟩

def high : Logs :=
  ⟨low.head + 15 * tailBound, low.middle + 14 * tailBound, series scaledTail - 15 * series 2 + tailBound⟩

def weighted (u v w : Rat) (l : Logs) := u*l.head + v*l.middle + w*l.tail
def forward (l : Logs) := weighted (6*p) q ((size - 7 : Nat)*r) l
def backward (l : Logs) := -weighted (6 / size) (1 / size) ((size - 7 : Nat) / (size : Rat)) l

def within (lo x hi : Rat) := lo ≤ x ∧ x ≤ hi

theorem rational_certificate :
    9999/1000 ≤ forward low ∧ forward high ≤ 10001/1000 ∧
      9999/1000 ≤ backward high ∧ backward low ≤ 10001/1000 := by native_decide

private theorem addMono {a b c d : Rat} (hab : a ≤ b) (hcd : c ≤ d) : a+c ≤ b+d :=
  Rat.le_trans (Rat.add_le_add_right.mpr hab) (Rat.add_le_add_left.mpr hcd)

private theorem weightedMono {u v w : Rat} (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w)
    {a b : Logs} (hh : a.head ≤ b.head) (hm : a.middle ≤ b.middle) (ht : a.tail ≤ b.tail) :
    weighted u v w a ≤ weighted u v w b :=
  addMono (addMono (Rat.mul_le_mul_of_nonneg_left hh hu) (Rat.mul_le_mul_of_nonneg_left hm hv))
    (Rat.mul_le_mul_of_nonneg_left ht hw)

private theorem negateOrder {a b : Rat} (h : a ≤ b) : -b ≤ -a := by
  apply (Rat.add_le_add_right (c := b)).mp
  simpa [Rat.add_comm, Rat.neg_add_cancel, Rat.add_neg_cancel] using (Rat.add_le_add_left (c := -a)).mpr h

/-- Assuming the external logarithm supplies its value inside the certified
series intervals, each divergence lies inside the benchmark tolerance. -/
theorem kl_tolerance (logs : Logs) (hh : within low.head logs.head high.head)
    (hm : within low.middle logs.middle high.middle) (ht : within low.tail logs.tail high.tail) :
    within (9999/1000) (forward logs) (10001/1000) ∧
      within (9999/1000) (backward logs) (10001/1000) := by
  obtain ⟨flo, fhi, blo, bhi⟩ := rational_certificate
  have ⟨f1, f2, f3⟩ : 0 ≤ 6*p ∧ 0 ≤ q ∧ 0 ≤ ((size - 7 : Nat) * r) := by native_decide
  have ⟨b1, b2, b3⟩ : 0 ≤ (6 : Rat)/size ∧ 0 ≤ (1 : Rat)/size ∧
      0 ≤ ((size - 7 : Nat) / (size : Rat)) := by native_decide
  have fwLo : forward low ≤ forward logs := weightedMono f1 f2 f3 hh.1 hm.1 ht.1
  have fwHi : forward logs ≤ forward high := weightedMono f1 f2 f3 hh.2 hm.2 ht.2
  have bwLo : backward high ≤ backward logs :=
    negateOrder (weightedMono b1 b2 b3 hh.2 hm.2 ht.2)
  have bwHi : backward logs ≤ backward low :=
    negateOrder (weightedMono b1 b2 b3 hh.1 hm.1 ht.1)
  exact ⟨⟨Rat.le_trans flo fwLo, Rat.le_trans fwHi fhi⟩, ⟨Rat.le_trans blo bwLo, Rat.le_trans bwHi bhi⟩⟩

def pythonSource := "import numpy as np\n\n" ++ s!"size = {size}\n" ++
  s!"p = {headMass} / (6 * {denominator})\nq = {middleMass} / {denominator}\n" ++
  s!"r = {tailMass} / ((size - 7) * {denominator})\n" ++
  "distribution = np.full(size, r, dtype=np.float64)\ndistribution[:6] = p\ndistribution[6] = q\n" ++
  "np.save('/app/dist.npy', distribution, allow_pickle=False)\n"
def bytes := pythonSource.toUTF8.data.toList

theorem emitted_distribution_script (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end DistributionSearch
