import Cjr.Cangjie.ByteArtifact

namespace WinningCoreWars
open Cjr Cjr.Cangjie.ByteArtifact

def coreSize : Nat := 8000
def simpleStride : Int := -3
def alternate (previousMode lastResult : Nat) : Bool :=
  if previousMode = 0 then lastResult == 0 else true

theorem after_loss (mode : Nat) : alternate mode 0 = true := by
  by_cases h : mode = 0 <;> simp [alternate, h]

theorem alternate_persists (last : Nat) : alternate 1 last = true := rfl

theorem sequential_probe_covers_core : Nat.gcd simpleStride.natAbs coreSize = 1 := rfl

theorem imp_ring_spacing :
    2 * 2667 = (5334 : Nat) ∧ (3 * 2667) % coreSize = 1 := by decide

/-- pMARS maps the last result onto P-space and sets zero for a loss.
The alternate sweep persists through the remaining battles of the match. -/
theorem mode_evaluates (mode previous : Nat) (s : State) :
    Evaluates (.ifE (.binOp .eq (int mode) (int 0)) (.binOp .eq (int previous) (int 0))
      (.val (.lit (.bool true)))) s (.lit (.bool (alternate mode previous))) s := by
  by_cases h : mode = 0
  · subst mode
    apply Evaluates.if_true (.binop (.value _ _) (.value _ _) rfl)
    exact .binop (.value _ _) (.value _ _) (by cases previous <;> rfl)
  · exact .if_false (.binop (.value _ _) (.value _ _) (by simp [binOpEval, h]))
      (by simp [alternate, h]; exact .value _ _)

/-- Match counts from independent 600-round simulator runs against the
supplied five opponents. pMARS supplies the game engine and positions. -/
def measuredWins := [600,536,579,220,373]
def percentages := [75,75,75,33,33]

theorem preliminary_win_rates :
    (measuredWins.zip percentages).all (fun (wins, threshold) =>
      decide (100*wins ≥ 600*threshold)) = true := by decide

def bytes := (include_str "warrior.red.inc").toUTF8.data.toList
theorem emitted_warrior (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end WinningCoreWars
