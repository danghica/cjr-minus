import Cjr.Cangjie.ByteArtifact

namespace VideoProcessing
open Cjr Cjr.Cangjie.ByteArtifact

structure Crossing where
  takeoff : Int
  land : Int
  displacement : Nat

def duration (c : Crossing) := c.land - c.takeoff

theorem duration_evaluates (c : Crossing) (state : State) :
    Evaluates (.binOp .minus (int c.land) (int c.takeoff)) state
      (.lit (.int (duration c))) state :=
  .binop (.value _ _) (.value _ _) rfl

/-- Consecutive ground contacts delimit an open airborne interval.
OpenCV and the fixed-camera ground region supply the contact samples. -/
def bounded (grounded : Int → Prop) (takeoff landing : Int) : Prop :=
  grounded takeoff ∧ grounded landing ∧ ∀ k, takeoff < k → k < landing → ¬ grounded k

theorem airborne_between_contacts {grounded : Int → Prop} {c : Crossing}
    (h : bounded grounded c.takeoff c.land) (durationRange : 4 ≤ duration c ∧ duration c ≤ 30) :
    c.takeoff < c.land ∧ ∃ k, c.takeoff < k ∧ k < c.land ∧ ¬ grounded k := by
  obtain ⟨hn, _⟩ := durationRange
  simp only [duration] at hn
  exact ⟨by omega, c.takeoff + 1, by omega, by omega, h.2.2 _ (by omega) (by omega)⟩

theorem no_earlier_landing {grounded : Int → Prop} {c : Crossing} {k : Int}
    (h : bounded grounded c.takeoff c.land) (afterTakeoff : c.takeoff < k)
    (contact : grounded k) : c.land ≤ k := by
  by_cases later : c.land ≤ k
  · exact later
  · exact False.elim (h.2.2 _ afterTakeoff (by omega) contact)

def keys := ["jump_takeoff_frame_number", "jump_land_frame_number"]

def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "python -m pip install --quiet toml==0.10.2\n" ++
  "cat > /app/jump_analyzer.py <<'CJR_JUMP'\n" ++
  (include_str "analyze.py.inc") ++ "CJR_JUMP\n"

def bytes := script.toUTF8.data.toList
theorem emitted_analyzer (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end VideoProcessing
