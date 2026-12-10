import Std
namespace Pipeline

def start (q r rank : Nat) := rank*q + min rank r
def count (q r rank : Nat) := q + if rank < r then 1 else 0

theorem contiguous (q r rank : Nat) : start q r (rank+1) = start q r rank + count q r rank := by
  simp [start, count, Nat.add_mul]; split <;> omega

theorem last_boundary (n world : Nat) (hw : 0 < world) :
    start (n/world) (n%world) world = n := by
  have h := Nat.mod_lt n hw
  simp [start, Nat.min_eq_right (Nat.le_of_lt h), Nat.mul_comm world, Nat.div_add_mod']

/-- Applying two contiguous stage lists gives the same result as applying their concatenation. -/
theorem forward_stages (a b : List (α → α)) (x : α) :
    (a++b).foldl (fun v f => f v) x =
    b.foldl (fun v f => f v) (a.foldl (fun v f => f v) x) := by simp

/-- A reverse pass composes the later stage's pullbacks before the earlier stage's. -/
theorem backward_stages (a b : List (α → α)) (g : α) :
    (a++b).foldr (fun f v => f v) g =
    a.foldr (fun f v => f v) (b.foldr (fun f v => f v) g) := by simp
end Pipeline
