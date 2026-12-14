import Scheduling.Policy

namespace Scheduling
open Cjr

/-- Lower a clock without substituting a concrete minute or meeting
duration into the source. Both expressions are evaluated by the caller. -/
def Clock.lower (minute duration : Expr) : Clock → Expr
  | .start => .binOp .mul minute (.val (num 60))
  | .duration => .binOp .mul duration (.val (num 60))
  | .finish => .binOp .mul (.binOp .plus minute duration) (.val (num 60))
  | .const n => .val (num n)
  | .add a b => .binOp .plus (a.lower minute duration) (b.lower minute duration)
  | .divBy a n _ => .binOp .div (a.lower minute duration) (.val (num n))
  | .modBy a n _ => .binOp .rem (a.lower minute duration) (.val (num n))

theorem Clock.lower_evaluates (s : Slot) (state : State) {minute duration : Expr}
    (hm : Evaluates minute state (num s.minute) state)
    (hd : Evaluates duration state (num s.lengthMinutes) state) (clock : Clock) :
    Evaluates (clock.lower minute duration) state (num (clock.read s)) state := by
  induction clock with
  | start =>
    exact .binop hm (.value _ _) (by simp [num, binOpEval, Clock.read])
  | duration =>
    exact .binop hd (.value _ _) (by simp [num, binOpEval, Clock.read])
  | finish =>
    exact .binop (.binop hm hd rfl) (.value _ _) (by simp [num, binOpEval, Clock.read])
  | const =>
    exact .value _ _
  | add a b ha hb =>
    exact .binop ha hb (by simp [num, binOpEval, Clock.read])
  | divBy a n positive ha =>
    exact .binop ha (.value _ _) (by simp [num, binOpEval, Clock.read, Nat.ne_of_gt positive])
  | modBy a n positive ha =>
    exact .binop ha (.value _ _) (by
      simp [num, binOpEval, Clock.read, Nat.ne_of_gt positive,
        Int.tmod_eq_emod_of_nonneg (Int.natCast_nonneg _)])

def Rule.lower (minute duration : Expr) : Rule → Expr
  | .le a b => .binOp .le (a.lower minute duration) (b.lower minute duration)
  | .yes => .val (flag true)
  | .no => .val (flag false)
  | .and a b => .ifE (a.lower minute duration) (b.lower minute duration) (.val (flag false))
  | .or a b => .ifE (a.lower minute duration) (.val (flag true)) (b.lower minute duration)
  | .neg a => .ifE (a.lower minute duration) (.val (flag false)) (.val (flag true))

theorem Rule.lower_evaluates (s : Slot) (state : State) {minute duration : Expr}
    (hm : Evaluates minute state (num s.minute) state)
    (hd : Evaluates duration state (num s.lengthMinutes) state) (r : Rule) :
    Evaluates (r.lower minute duration) state (flag (r.holds s)) state := by
  induction r with
  | le a b =>
    exact .binop (a.lower_evaluates s state hm hd) (b.lower_evaluates s state hm hd)
      (by simp [flag, binOpEval, Rule.holds])
  | yes | no =>
    exact .value _ _
  | and a b ha hb =>
    cases h : a.holds s with
    | false =>
      simp [Rule.holds, h]
      exact .if_false (h ▸ ha) (.value _ _)
    | true =>
      simp [Rule.holds, h]
      exact .if_true (h ▸ ha) hb
  | or a b ha hb =>
    cases h : a.holds s with
    | false =>
      simp [Rule.holds, h]
      exact .if_false (h ▸ ha) hb
    | true =>
      simp [Rule.holds, h]
      exact .if_true (h ▸ ha) (.value _ _)
  | neg a ha =>
    cases h : a.holds s with
    | false =>
      simp [Rule.holds, h]
      exact .if_false (h ▸ ha) (.value _ _)
    | true =>
      simp [Rule.holds, h]
      exact .if_true (h ▸ ha) (.value _ _)

end Scheduling
