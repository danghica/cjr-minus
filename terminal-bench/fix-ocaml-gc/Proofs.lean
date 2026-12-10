import Std
namespace SweepPool

inductive Block where
  | live (id : Nat)
  | freeRun (extra : Nat)
  deriving DecidableEq

def slots : Block → List (Option Nat)
  | .live i => [some i]
  | .freeRun extra => List.replicate (extra+1) none

def width : Block → Nat
  | .live _ => 1
  | .freeRun extra => extra+1

def advance (p stride : Nat) : Block → Nat
  | .live _ => p+stride
  | .freeRun n => p+stride*n+stride

/-- The fixed increment reaches the boundary after the first free slot and all encoded extra slots. -/
theorem next_boundary (b : Block) : advance p stride b = p + stride*(slots b).length := by
  cases b <;> simp [advance, slots, Nat.mul_add, Nat.add_assoc]

/-- A sweep over compressed blocks ends at the same address as a slot-by-slot traversal. -/
theorem sweep_extent (bs : List Block) (p stride : Nat) :
    bs.foldl (fun a b => advance a stride b) p = p + stride*(bs.flatMap slots).length := by
  induction bs generalizing p with
  | nil => simp
  | cons b bs ih =>
    rw [List.foldl_cons, ih, next_boundary]
    simp [Nat.mul_add, Nat.add_assoc]

/-- Expanding free runs contributes no live object and preserves live-object order. -/
theorem live_projection (bs : List Block) :
    (bs.flatMap slots).filterMap id = bs.filterMap (fun | .live i => some i | .freeRun _ => none) := by
  induction bs with
  | nil => rfl
  | cons b bs ih =>
    cases b <;> simp [slots, List.filterMap_append, ih]
end SweepPool
