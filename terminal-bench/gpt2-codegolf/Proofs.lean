import Cjr.Cangjie.ByteArtifact

namespace Gpt2Codegolf
open Cjr Cjr.Cangjie.ByteArtifact

def width : Nat := 768
def context : Nat := 1024
def vocabulary : Nat := 50257
def outputTokens : Nat := 20

def perLayer : Nat :=
  3*width + width*(3*width) + width + width*width +
  4*width + 4*width + width*(4*width) + width + (4*width)*width

theorem checkpoint_layout :
    perLayer = 7087872 ∧
    12 * perLayer = 85054464 ∧
    12 * perLayer + 2 * width = 85056000 ∧
    12 * perLayer + 2 * width + context * width = 85842432 ∧
    4 * (12 * perLayer + 2 * width + (context + vocabulary) * width) = 497759232 := by
  decide

def fileLayer (i : Nat) : Nat := if i < 2 then i else if i < 10 then i+2 else i-8

theorem lexicographic_checkpoint_order :
    (List.range 12).map fileLayer = [0, 1, 4, 5, 6, 7, 8, 9, 10, 11, 2, 3] := by decide

theorem generated_positions_in_context (prompt position : Nat)
    (bound : prompt ≤ context - outputTokens) (generated : position < outputTokens) :
    prompt + position < context := by
  unfold context outputTokens at *
  omega

/-- The next-token policy keeps the first index on a score tie.
The C runtime supplies the weights and the floating-point logits. -/
def betterLogit (old new : Int) (oldId newId : Nat) :=
  if old < new then newId else oldId

theorem choose_logit_evaluates (old new : Int) (oldId newId : Nat) (state : State) :
    Evaluates (.ifE (.binOp .le (int new) (int old)) (int oldId) (int newId)) state
      (.lit (.int (betterLogit old new oldId newId : Nat))) state := by
  by_cases h : new ≤ old
  · have hn : ¬ old < new := by omega
    simpa [betterLogit, hn] using
      Evaluates.if_true
        (.binop (.value _ _) (.value _ _) (show binOpEval .le (.lit (.int new)) (.lit (.int old)) =
          some (.lit (.bool true)) by simp [binOpEval, h]))
        (Evaluates.value (.lit (.int oldId)) state)
  · have hn : old < new := by omega
    simpa [betterLogit, hn] using
      Evaluates.if_false
        (.binop (.value _ _) (.value _ _) (show binOpEval .le (.lit (.int new)) (.lit (.int old)) =
          some (.lit (.bool false)) by simp [binOpEval, h]))
        (Evaluates.value (.lit (.int newId)) state)

def source := String.intercalate "\n"
  (((include_str "inference.c.inc").splitOn "\n").map (fun line => String.mk (line.toList.dropWhile (· == ' '))))

def bytes := source.toUTF8.data.toList

theorem source_budget : bytes.length < 5000 := by native_decide

theorem emitted_source (pos : Nat) (state : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) state
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) state :=
  byteFunction_correct bytes pos state

end Gpt2Codegolf
