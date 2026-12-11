import Cjr.Cangjie.ByteArtifact

namespace CaffeCifar10
open Cjr Cjr.Cangjie.ByteArtifact

def iterations : Nat := 500
def testBatches : Nat := 100

def snapshotStem := "examples/cifar10/cifar10_quick"
def snapshot := snapshotStem ++ "_iter_" ++ toString iterations ++ ".caffemodel"

theorem snapshot_name :
    snapshot = "examples/cifar10/cifar10_quick_iter_500.caffemodel" := rfl

def solver := "net: \"examples/cifar10/cifar10_quick_train_test.prototxt\"\n" ++
    s!"test_iter: {testBatches}\nmax_iter: {iterations}\nsnapshot: {iterations}\n" ++
    "test_interval: 500\nbase_lr: 0.003\ntype: \"Adam\"\n" ++
    "lr_policy: \"fixed\"\nweight_decay: 0.0001\n" ++
    s!"display: 20\nrandom_seed: 21\nsolver_mode: CPU\nsnapshot_prefix: \"{snapshotStem}\"\n"

theorem exact_iteration_limit :
    (solver.splitOn "\n").count "max_iter: 500" = 1 ∧
    (solver.splitOn "\n").count "test_iter: 100" = 1 ∧
    (solver.splitOn "\n").count "solver_mode: CPU" = 1 := by native_decide

/-- Caffe and the dataset supply the measured counts. Both sets use
the same 100-batch denominator when applying the accuracy checks. -/
def accuracyAccepted (train test count : Nat) : Prop :=
  45 * count < 100 * test ∧ 100 * train ≤ 100 * test + 5 * count

theorem same_evaluation_denominator (batchSize : Nat) :
    iterations / 5 * batchSize = testBatches * batchSize := rfl

theorem spatial_reduction : 32 / 2 / 2 / 2 = (4 : Nat) := rfl

theorem nontrivial_parameter_count :
    3*32*9 + 32*64*9 + 64*112*9 + 4*4*112*10 > (25000 : Nat) := by decide

def script := "#!/bin/bash\nset -euo pipefail\n" ++ (include_str "train.sh.inc") ++
    "cat > examples/cifar10/cifar10_quick_solver.prototxt <<'CJR_SOLVER'\n" ++
    solver ++ "CJR_SOLVER\n" ++
    "cat > examples/cifar10/cifar10_quick_train_test.prototxt <<'CJR_NETWORK'\n" ++
    (include_str "network.prototxt.inc") ++ "CJR_NETWORK\n" ++
    ".build_release/tools/caffe.bin train -solver examples/cifar10/cifar10_quick_solver.prototxt" ++
    " 2>&1 | tee training_output.txt\n" ++ s!"test -s {snapshot}\nsnapshot={snapshot}\ntest_batches={testBatches}\n" ++
    (include_str "check-accuracy.sh.inc")

def bytes := script.toUTF8.data.toList
theorem emitted_training (pos : Nat) (state : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) state
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) state :=
  byteFunction_correct bytes pos state

end CaffeCifar10
