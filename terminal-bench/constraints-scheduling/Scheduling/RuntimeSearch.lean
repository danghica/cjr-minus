import Scheduling.Order
import Cjr.Cangjie.Emit

namespace Scheduling
open Cjr

/-- The runner supplies a contiguous array of candidate ranks in minute order.
An infeasible minute occupies its own cell and has rank -1. -/
def storesRanks (s : State) (base : Loc) (candidates : List (Option Nat)) : Prop :=
  ∀ (i : Nat) value, candidates[i]? = some value →
    s.raw.lookup ⟨base + (i : Int)⟩ = some (tag value)

private def selectBody (pair : Expr) : Expr :=
  let base := Expr.structLoad pair 0
  let length := Expr.structLoad pair 1
  .ifE (.binOp .le (.val (num 1)) length)
    (.app (.val bestFn) (.struct []
      [.load base, .app (.var "selectRanks") (.struct []
        [.offset base (.val (num 1)), .binOp .minus length (.val (num 1))])]))
    (.val (tag none))

private def selectFn := Val.recE (some "selectRanks") (some "pair") (selectBody (.var "pair"))

def selectRanksCall (base : Expr) (length : Expr) : Expr :=
  .app (.val selectFn) (.struct [] [base, length])

def rankProgram : Cjr.Cangjie.Prog := {
  fns := [
    { name := "selectRankPair", arg := some "pair", tys := ["Int64", "Int64"], ret := "Int64"
      body := match bestFn with | .recE _ _ body => body | _ => .val (tag none) },
    { name := "selectRanks", arg := some "pair", tys := ["CPointer<Int64>", "Int64"], ret := "Int64"
      body := selectBody (.var "pair") }]
}

private def pointer (l : Loc) : Val := .lit (.ptr l)

private theorem readRank (s : State) (base : Loc) {e : Expr} (result : Val)
    (he : Evaluates e s (pointer base) s) (hr : s.raw.lookup ⟨base⟩ = some result) :
    Evaluates (.load e) s result s := by
  apply steps_trans (steps_under .loadCtx he)
  apply steps_one
  have hh : baseStep (.load (.val (pointer base))) s = some (.val result, s) := by
    change (s.raw.lookup ⟨base⟩).bind (fun v => some (Expr.val v, s)) = _
    rw [hr]
    rfl
  simp only [Step, step, fillItem, decompose, hh]
  rfl

set_option maxHeartbeats 1200000 in
private theorem nextPointer (s : State) (base : Loc) {e : Expr}
    (he : Evaluates e s (pointer base) s) :
    Evaluates (.offset e (.val (num 1))) s (pointer (base + 1)) s := by
  have h : Steps (.offset (.val (pointer base)) (.val (num 1))) s
      (.val (pointer (base + 1))) s := steps_one (by rfl)
  exact steps_trans (steps_under (.offsetL (.val (num 1))) he) h

theorem select_rank_array (s : State) (base : Loc) (ranks : List (Option Nat))
    (input : storesRanks s base ranks) {ptr count : Expr}
    (hp : Evaluates ptr s (pointer base) s)
    (hl : Evaluates count s (num ranks.length) s) :
    Evaluates (selectRanksCall ptr count) s (tag (minimum (ranks.filterMap id))) s := by
  induction ranks generalizing base ptr count with
  | nil =>
    apply Evaluates.app (.value _ _)
      (.struct_cons hp (.struct_cons hl (.struct_nil _ _)))
    let args := [pointer base, num 0]
    have len := Evaluates.struct_field args (i := 1) rfl s
    exact Evaluates.if_false (.binop (.value _ _) len rfl) (.value _ _)
  | cons top tail ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons hp (.struct_cons hl (.struct_nil _ _)))
    let args := [pointer base, num (tail.length + 1 : Nat)]
    have head := Evaluates.struct_field args (i := 0) (v := pointer base) rfl s
    have len := Evaluates.struct_field args (i := 1) (v := num (tail.length + 1 : Nat)) rfl s
    have test : binOpEval .le (num 1) (num (tail.length + 1 : Nat)) = some (flag true) := by
      simp [binOpEval, flag]
      omega
    apply Evaluates.if_true (.binop (.value _ _) len test)
    have firstCell : s.raw.lookup ⟨base⟩ = some (tag top) := by
      simpa using input 0 top rfl
    have restCells : storesRanks s (base+1) tail := by
      intro i v h
      have whereAt := input (i+1) v h
      have address : base + ((i+1 : Nat) : Int) = base+1+(i : Int) := by
        simp only [Int.natCast_succ]
        ac_rfl
      rwa [address] at whereAt
    have remaining : Evaluates
        (.binOp .minus (.structLoad (.val (.struct args)) 1) (.val (num 1)))
        s (num tail.length) s :=
      .binop len (.value _ _) (by simp [num, binOpEval])
    have hx := readRank s base (tag top) head firstCell
    have hy := ih (base+1) restCells (nextPointer s base head) remaining
    have combined := best_evaluates hx hy
    have folded :
        minimum ((top :: tail).filterMap id) = better top (minimum (tail.filterMap id)) := by
      cases top with
      | none => simp [better]
      | some value => rfl
    rw [folded]
    exact combined

/-- For a request's minute-ordered ranks, the same operational entry
point selects exactly the key used by the existing scheduling specification. -/
theorem select_request_ranks (q : Request) (s : State) (base : Loc)
    (input : storesRanks s base (q.grid.map q.candidate)) :
    Evaluates (selectRanksCall (.val (pointer base)) (.val (num q.grid.length))) s
      (tag (solution q)) s := by
  have count : (q.grid.map q.candidate).length = q.grid.length := List.length_map _
  have key := select_rank_array s base (q.grid.map q.candidate) input
    (Evaluates.value (pointer base) s)
    (Evaluates.value (num (q.grid.map q.candidate).length) s)
  simpa only [count, List.filterMap_map, Function.id_comp, solution] using key

/-- Packing the lexicographic rank with its minute fits the signed native
representation whenever the request's rank capacity fits. -/
theorem key_fits_signed_word (q : Request) (m : Nat) (hm : m < q.endMinute)
    (capacityBound : capacity q.tiers * (q.endMinute + 1) ≤ 2^63) :
    q.key m < 2^63 := by
  have penaltyBound := penalty_lt ⟨m, q.duration⟩ q.tiers
  have productBound := Nat.mul_le_mul_right (q.endMinute+1) (Nat.succ_le_of_lt penaltyBound)
  rw [Nat.succ_mul] at productBound
  unfold Request.key
  omega

end Scheduling
