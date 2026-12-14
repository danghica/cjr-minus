import Cjr.Cangjie.ByteArtifact

namespace PytorchModelCli
open Cjr Cjr.Cangjie.ByteArtifact

def relu (x : Int) := if 0 ≤ x then x else 0

def reluCode (x : Expr) : Expr := .ifE (.binOp .le (int 0) x) x (int 0)

theorem relu_evaluates (x : Int) (s : State) :
    Evaluates (reluCode (int x)) s (.lit (.int (relu x))) s := by
  by_cases hx : 0 ≤ x
  · simpa [reluCode,relu,hx] using
      Evaluates.if_true (Evaluates.binop (.value _ _) (.value _ _) (by simp [binOpEval,hx]))
        (.value (.lit (.int x)) s)
  · simpa [reluCode,relu,hx] using
      Evaluates.if_false (Evaluates.binop (.value _ _) (.value _ _) (by simp [binOpEval,hx]))
        (.value (.lit (.int 0)) s)

def choose (best candidate : Nat × Int) :=
  if best.2 < candidate.2 then candidate else best

theorem ties_keep_first (a b : Nat × Int) (h : b.2 ≤ a.2) : choose a b = a := by
  simp [choose, show ¬a.2 < b.2 by omega]

theorem best_score (a : Nat × Int) (rest : List (Nat × Int)) :
    a.2 ≤ (rest.foldl choose a).2 ∧ ∀ p ∈ rest, p.2 ≤ (rest.foldl choose a).2 := by
  induction rest generalizing a with
  | nil => simp
  | cons b bs ih =>
    have h := ih (choose a b)
    have ha : a.2 ≤ (choose a b).2 := by unfold choose; split <;> simp_all <;> omega
    have hb : b.2 ≤ (choose a b).2 := by unfold choose; split <;> simp_all <;> omega
    exact ⟨Int.le_trans ha h.1, fun p hp => by
      rcases List.mem_cons.mp hp with hp | hp
      · subst p; exact Int.le_trans hb h.1
      · exact h.2 p hp⟩

/-- Torch supplies the model's weights as plain arrays, the bundled PNG decoder supplies
pixels, and the native compiler supplies IEEE arithmetic. The implementation
evaluates two affine-ReLU layers followed by the output affine layer. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "export DEBIAN_FRONTEND=noninteractive\napt-get update\napt-get install -y --no-install-recommends g++ gcc python3 python3-venv ca-certificates\n" ++
  "python3 -m venv /tmp/mnist-convert\n/tmp/mnist-convert/bin/pip install --index-url https://download.pytorch.org/whl/cpu torch==2.7.1\n" ++
  "/tmp/mnist-convert/bin/python - <<'PY'\nimport json\nimport torch\nfrom pathlib import Path\n" ++
  "state = torch.load('model.pth', map_location='cpu', weights_only=True)\n" ++
  "Path('weights.json').write_text(json.dumps({k:v.tolist() for k,v in state.items()}, allow_nan=False), encoding='utf-8')\nPY\n" ++
  "cat > cli.cpp <<'CJR_CPP'\n" ++ (include_str "cli.cpp.inc") ++ "CJR_CPP\n" ++
  "gcc -O2 -c cJSON.c -o cJSON.o\ng++ -O2 -std=c++17 -ffp-contract=off cli.cpp lodepng.cpp cJSON.o -o cli_tool\n" ++
  "./cli_tool weights.json image.png > prediction.txt\n"

def bytes := script.toUTF8.data.toList
theorem emitted_cli (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end PytorchModelCli
