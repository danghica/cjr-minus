import Cjr.Cangjie.ByteArtifact

namespace PytorchModelRecovery
open Cjr Cjr.Cangjie.ByteArtifact

def layerHeads : Nat := 4
def target := "output_layer.weight"

def commit (old candidate : String → List Int) (oldLoss newLoss : Nat) :=
  if newLoss < oldLoss then some (fun key => if key = target then candidate key else old key) else none

theorem accepted_strictly_improves {old candidate : String → List Int}
    {oldLoss newLoss : Nat} {result : String → List Int}
    (h : commit old candidate oldLoss newLoss = some result) :
    newLoss < oldLoss ∧ result target = candidate target ∧
      ∀ key, key ≠ target → result key = old key := by
  unfold commit at h
  split at h
  · rename_i better
    cases h
    exact ⟨better, by simp, by intro key hk; simp [hk]⟩
  · contradiction

theorem compatible_head_partition : 128 % layerHeads = 0 := by decide

/-- Torch supplies the fitted least-squares candidate and numerical MSE.
Publication checks strict improvement and equality of every tensor except
the output-layer weight. -/
def script := "#!/bin/sh\nset -eu\ncd /app\ncat > recover.py <<'CJR_MODEL'\n" ++
  ((include_str "recover.py.inc").replace "ATTENTION_HEADS" (toString layerHeads)) ++
  "CJR_MODEL\npython3 recover.py\n"

def bytes := script.toUTF8.data.toList
theorem emitted_tuning (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end PytorchModelRecovery
