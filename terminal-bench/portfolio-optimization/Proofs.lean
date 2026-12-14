import Cjr.Cangjie.ByteArtifact

namespace PortfolioOptimization
open Cjr Cjr.Cangjie.ByteArtifact

def fold (combine : α → α → α) (mul : α → α → α) (acc : α) (pairs : List (α × α)) :=
  pairs.foldl (fun r (x,y) => combine r (mul x y)) acc

def dotStep (sum x y : Expr) : Expr := .binOp .plus sum (.binOp .mul x y)

def dotCode (acc : Expr) : List (Int × Int) → Expr
  | [] => acc
  | (x,y)::tail => dotCode (dotStep acc (int x) (int y)) tail

theorem evaluates_dot (pairs : List (Int × Int)) (s : State) (sum : Int) {acc : Expr}
    (h : Evaluates acc s (.lit (.int sum)) s) :
    Evaluates (dotCode acc pairs) s (.lit (.int (fold Int.add Int.mul sum pairs))) s := by
  induction pairs generalizing sum acc with
  | nil => exact h
  | cons pair tail ih =>
    obtain ⟨x,y⟩ := pair
    exact ih (sum + x*y) (.binop h (.binop (.value _ _) (.value _ _) rfl) rfl)

def riskSquared (zero : α) (add mul : α → α → α) (x : List α) (matrix : List (List α)) : α :=
  fold add mul zero (x.zip (matrix.map fun row => fold add mul zero (row.zip x)))

private theorem zip_map_right (left : List α) (right : List β) (f : β → γ) :
    left.zip (right.map f) = (left.zip right).map (fun (x,y) => (x,f y)) := by
  induction left generalizing right with
  | nil => rfl
  | cons x xs ih =>
    cases right with
    | nil => rfl
    | cons y ys => exact congrArg ((x,f y) :: ·) (ih ys)

theorem risk_folds_same_order (zero : α) (add mul : α → α → α)
    (weights : List α) (matrix : List (List α)) :
    riskSquared zero add mul weights matrix =
      (weights.zip matrix).foldl
        (fun acc (wi,row) => add acc (mul wi (fold add mul zero (row.zip weights)))) zero := by
  unfold riskSquared
  rw [zip_map_right]
  simp only [fold, List.foldl_map]

/-- NumPy supplies contiguous binary64 views and C supplies the binary64
operations and square root. Disabling reassociation and contraction preserves
the baseline's left-to-right binary64 recurrence. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "cat > portfolio_optimized.c <<'CJR_C'\n" ++ (include_str "portfolio_optimized.c.inc") ++ "CJR_C\n" ++
  "cat > portfolio_optimized.py <<'CJR_PY'\n" ++ (include_str "portfolio_optimized.py.inc") ++ "CJR_PY\n" ++
  "sed -i \"s/'-ffast-math'/'-fno-fast-math', '-ffp-contract=off'/\" setup.py\n" ++
  "python3 setup.py build_ext --inplace\n"

def bytes := script.toUTF8.data.toList
theorem emitted_extension (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end PortfolioOptimization
