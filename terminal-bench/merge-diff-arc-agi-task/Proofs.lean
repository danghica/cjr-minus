import Cjr.Cangjie.ByteArtifact
import Lean.Data.Json

namespace MergeDiffArcAgiTask
open Cjr Cjr.Cangjie.ByteArtifact

def period : Nat := 3
def phase (row col : Nat) := (row + col) % period

def phaseExpr (r c : Expr) : Expr :=
  .binOp .rem (.binOp .plus r c) (int period)

theorem phase_eval (row col : Nat) (s : State) :
    Evaluates (phaseExpr (int row) (int col)) s (.lit (.int (phase row col))) s := by
  unfold phaseExpr phase
  exact .binop (.binop (.value _ _) (.value _ _) rfl) (.value _ _) (by
    simp [binOpEval, period]
    exact Int.tmod_eq_emod_of_nonneg (by omega))

abbrev Grid := List (List Nat)
def colorTable (g : Grid) : List (Nat × Nat) :=
  (g.zipIdx.flatMap fun (row,i) =>
    row.zipIdx.filterMap fun (c,j) => if c = 0 then none else some (phase i j, c))

def fill (g : Grid) : Grid :=
  let table := colorTable g
  g.zipIdx.map fun (row, i) =>
    (List.range row.length).map fun j =>
      ((table.find? (fun (p,_) => p == phase i j)).map Prod.snd).getD 0

structure Example where
  input : Grid
  output : Grid
  deriving Lean.FromJson

def examples : Except String (List Example) := do
  Lean.fromJson? (← Lean.Json.parse (include_str "upstream/environment/task-deps/examples.json"))

theorem correct_on_examples :
    (match examples with | .ok ex => ex.all (fun e => fill e.input == e.output) | .error _ => false) = true := by native_decide

/-- Git supplies bundle transport and merging. The implementation infers
one color per anti-diagonal residue from the non-background cells. -/
def script := "#!/bin/sh\nset -eu\ncd /app\napt-get update\napt-get install -y --no-install-recommends git python3\n" ++
  "mkdir -p repo\ncd repo\ngit init -q\ngit config user.name 'CJR Benchmark'\ngit config user.email 'merge@local.test'\n" ++
  "git fetch -q /app/bundle1.bundle HEAD:refs/heads/branch1\n" ++
  "git fetch -q /app/bundle2.bundle HEAD:refs/heads/branch2\ngit switch branch1\n" ++
  "if ! git merge --no-ff --no-commit branch2; then\n" ++
  "    test \"$(git diff --name-only --diff-filter=U)\" = algo.py\nfi\n" ++
  "cat > algo.py <<'CJR_ARC'\n" ++ (include_str "algo.py.inc").replace "PERIOD" (toString period) ++
  "CJR_ARC\ngit add algo.py\ngit commit -qm 'Merge branch2 and complete the grid mapping'\n" ++
  "python3 - <<'CJR_EXAMPLES'\nimport json\nfrom algo import map\n" ++
  "with open('/app/examples.json', encoding='utf-8') as source:\n    examples = json.load(source)\n" ++
  "assert all(map(example['input']) == example['output'] for example in examples)\nCJR_EXAMPLES\n"

def bytes := script.toUTF8.data.toList
theorem emitted_merge (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end MergeDiffArcAgiTask
