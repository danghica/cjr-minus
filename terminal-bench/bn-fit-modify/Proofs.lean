import Cjr.Cangjie.ByteArtifact

namespace BnFitModify
open Cjr Cjr.Cangjie.ByteArtifact

abbrev Edge := String × String
def intervention := "Y"
def samples : Nat := 10000
def edgeCount : Nat := 6

def cut (edges : List Edge) := edges.filter (fun e => e.2 != intervention)

theorem intervened_edges (edges : List Edge) (e : Edge) :
    e ∈ cut edges ↔ e ∈ edges ∧ e.2 ≠ intervention := by
  simp [cut]

def respects (rank : String → Nat) (edges : List Edge) :=
  ∀ e ∈ edges, rank e.1 < rank e.2

theorem intervention_preserves_acyclic_order (rank : String → Nat) (edges : List Edge)
    (h : respects rank edges) : respects rank (cut edges) := by
  intro e he
  exact h e ((intervened_edges _ _).mp he).1

theorem no_parents_at_first_position (rank : String → Nat) (edges : List Edge)
    (h : respects rank edges) (root : rank "U" = 0) : ∀ p, (p,"U") ∉ edges := by
  intro p hp
  have hh := h (p,"U") hp
  simp [root] at hh

def override (val : String → Int) (node : String) :=
  if node = intervention then 0 else val node

theorem exact_zero_intervention (val : String → Int) : override val "Y" = 0 := rfl

/-- The least-squares boundary supplies linear Gaussian fits for every
candidate parent set. The fixed edge count makes the BIC penalty identical
across candidates, so ranking by residual log variance selects the fit. -/
def script := "#!/bin/sh\nset -eu\ncd /app\npython3 -m pip install --break-system-packages numpy==2.3.0\n" ++
  "python3 - <<'CJR_BN'\n" ++ ((include_str "fit.py.inc")
    |>.replace "EDGE_COUNT" (toString edgeCount) |>.replace "ROW_COUNT" (toString samples)
    |>.replace "INTERVENTION" intervention) ++ "CJR_BN\n"

def bytes := script.toUTF8.data.toList
theorem emitted_intervention (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end BnFitModify
