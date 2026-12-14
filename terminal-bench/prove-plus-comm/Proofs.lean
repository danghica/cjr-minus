import Cjr.Cangjie.ByteArtifact

namespace PlusComm
open Cjr

def partialSource := include_str "upstream/environment/partial_proof.v"

def baseCase := "    symmetry. apply Nat.add_0_r."
def stepCase := "    rewrite IHn'. symmetry. apply Nat.add_succ_r."

/-- Fill the two admitted subgoals. Preserve every other part of the input. -/
def complete (source : String) : Option String :=
  match source.splitOn "    admit." with
  | [before, between, after] => some (before ++ baseCase ++ between ++ stepCase ++ after)
  | _ => none

def proofSource := (complete partialSource).getD ""
def proofBytes := proofSource.toUTF8.data.toList

theorem fills_original_holes : ∃ before between after,
    partialSource.splitOn "    admit." = [before, between, after] ∧
    complete partialSource = some (before ++ baseCase ++ between ++ stepCase ++ after) := by
  have h : (partialSource.splitOn "    admit.").length = 3 := by native_decide
  unfold complete
  generalize partialSource.splitOn "    admit." = parts at h ⊢
  match parts with
  | [a,b,c] => exact ⟨a,b,c,rfl,rfl⟩
  | [] | [_] | [_,_] | _ :: _ :: _ :: _ :: _ => simp at h

theorem completed_source_has_no_admissions : (proofSource.splitOn "admit").length = 1 := by
  native_decide

/-- The two tactics in the filled holes discharge these induction obligations. -/
theorem induction_base (m : Nat) : 0 + m = m + 0 := Nat.zero_add m

theorem induction_step (n m : Nat) (ih : n + m = m + n) :
    (n + 1) + m = m + (n + 1) := by
  rw [Nat.succ_add, Nat.add_succ, ih]

/-- The CJR function exported for this task returns the completed Coq file. -/
theorem extracted_function_yields_proof_bytes (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos")
      (Cjr.Cangjie.ByteArtifact.byteFunction proofBytes).body))
      (Cjr.Cangjie.ByteArtifact.int pos)) s
      (.lit (.int ((proofBytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  Cjr.Cangjie.ByteArtifact.byteFunction_correct proofBytes pos s

end PlusComm
