import Cjr.Cangjie.ByteArtifact

namespace TorchTensorParallelism
open Cjr Cjr.Cangjie.ByteArtifact

def start (rank width : Nat) := rank * width

theorem adjacent_partitions (rank width : Nat) :
    start rank width + width = start (rank + 1) width := by simp [start, Nat.add_mul]

theorem local_gradient_index (rank width i : Nat) (h : i < width) :
    start rank width ≤ start rank width + i ∧ start rank width + i < start (rank + 1) width := by
  rw [← adjacent_partitions]
  omega

def dot (pairs : List (Int × Int)) := (pairs.map fun (x,w) => x*w).sum

theorem partial_dot_add (a b : List (Int × Int)) :
    dot (a ++ b) = dot a + dot b := by
  induction a with
  | nil => simp [dot]
  | cons x xs ih => simpa [dot, Int.add_assoc] using congrArg (fun v => x.1*x.2 + v) ih

theorem replicated_bias_once (a b : List (Int × Int)) (bias : Int) :
    (dot a + dot b) + bias = dot (a ++ b) + bias := by rw [partial_dot_add]

/-- Torch supplies real-valued tensor math and the collective operations.
The equal-width shard uses consecutive rank intervals.
The adjoints select the corresponding column slice or forward the shared
gradient after sum. Replicated input gradients sum their shard contributions. -/
def implementation := include_str "parallel_linear.py.inc"
def bytes := implementation.toUTF8.data.toList

theorem emitted_layer (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end TorchTensorParallelism
