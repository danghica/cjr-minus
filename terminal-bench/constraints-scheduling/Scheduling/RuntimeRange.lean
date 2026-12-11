import Scheduling.RuntimeAvailability
import Scheduling.RuntimePreferences

namespace Scheduling
open Cjr

private def candidateFn : Val :=
  let args := Expr.var "candidateArgs"
  let q := Expr.structLoad args 0
  let m := Expr.structLoad args 1
  .recE none (some "candidateArgs")
    (.ifE (requestHardCall q m)
      (.binOp .plus
        (.binOp .mul (requestPenaltyCall q m) (.binOp .plus (.structLoad q 1) (.val (num 1))))
        m)
      (.val (tag none)))

private theorem candidate_evaluates (q : Request) (m : Nat) (input : Code (requestValue q))
    (minute : Code (num m)) (s : State) :
    Evaluates (.app (.val candidateFn) (.struct [] [input.expr, minute.expr])) s (tag (q.candidate m)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (input.correct s) (.struct_cons (minute.correct s) (.struct_nil _ _)))
  let args := literal (.struct [requestValue q, num m])
  let req := projectCode args 0 (v := requestValue q) rfl
  let start := projectCode args 1 (v := num m) rfl
  let finish := projectCode req 1 (v := num q.endMinute) rfl
  have feasible := requestHard_evaluates q m req start s
  cases h : q.hard.holds ⟨m,q.duration⟩ with
  | false =>
    simp only [Request.candidate, h, Bool.false_eq_true, ↓reduceIte]
    exact .if_false (by simpa only [h] using feasible) (.value _ _)
  | true =>
    simp only [Request.candidate, h, ↓reduceIte]
    let score : Code (num (penalty ⟨m,q.duration⟩ q.tiers)) :=
      ⟨requestPenaltyCall req.expr start.expr, requestPenalty_evaluates q m req start⟩
    exact .if_true (by simpa only [h] using feasible)
      ((plus (times score (plus finish (literal (num 1)))) start).correct s)

private def rangeBody (args : Expr) : Expr :=
  let first := Expr.structLoad args 0
  let count := Expr.structLoad args 1
  let score := Expr.structLoad args 2
  let request := Expr.structLoad args 3
  let bestSoFar := Expr.structLoad args 4
  .ifE (.binOp .le (.val (num 1)) count)
    (.app (.var "searchRange") (.struct []
      [.binOp .plus first (.val (num 1)), .binOp .minus count (.val (num 1)), score, request,
       .app (.val bestFn) (.struct [] [bestSoFar, .app score (.struct [] [request, first])])]))
    bestSoFar

def rangeFn : Val := .recE (some "searchRange") (some "args") (rangeBody (.var "args"))

private def rangeFromCall (first count score request prior : Expr) : Expr :=
  .app (.val rangeFn) (.struct [] [first, count, score, request, prior])

def rangeCall (first count score request : Expr) : Expr :=
  rangeFromCall first count score request (.val (tag none))

private theorem better_assoc (a b c : Option Nat) : better (better a b) c = better a (better b c) := by
  cases a <;> cases b <;> cases c <;> simp [better, Nat.min_assoc]

private theorem rangeFrom_evaluates (score request : Val) (candidate : Nat → Option Nat) (s : State)
    (scoreCorrect : ∀ (m : Nat) (input : Code request) (minute : Code (num m)),
      Evaluates (.app (.val score) (.struct [] [input.expr, minute.expr])) s (tag (candidate m)) s)
    (first count : Nat) (prior : Option Nat) {start size scorer bestSoFar : Expr}
    (hStart : Evaluates start s (num first) s) (hSize : Evaluates size s (num count) s)
    (hFn : Evaluates scorer s score s) (hContext : Code request) (hBest : Evaluates bestSoFar s (tag prior) s) :
    Evaluates (rangeFromCall start size scorer hContext.expr bestSoFar) s
      (tag (better prior (minimum ((List.range' first count).filterMap candidate)))) s := by
  induction count generalizing first start size scorer prior bestSoFar hContext with
  | zero =>
    apply Evaluates.app (.value _ _)
      (.struct_cons hStart (.struct_cons hSize (.struct_cons hFn (.struct_cons (hContext.correct s) (.struct_cons hBest (.struct_nil _ _))))))
    let args := [num first, num 0, score, request, tag prior]
    have len := Evaluates.struct_field args (i := 1) rfl s
    have bestSoFar := Evaluates.struct_field args (i := 4) (v := tag prior) rfl s
    have eqn : better prior (minimum ((List.range' first 0).filterMap candidate)) = prior := by
      cases prior <;> rfl
    exact .if_false (.binop (.value _ _) len rfl) (eqn.symm ▸ bestSoFar)
  | succ count ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons hStart (.struct_cons hSize (.struct_cons hFn (.struct_cons (hContext.correct s) (.struct_cons hBest (.struct_nil _ _))))))
    let args := [num first, num (count + 1 : Nat), score, request, tag prior]
    have minute := Evaluates.struct_field args (i := 0) (v := num first) rfl s
    have len := Evaluates.struct_field args (i := 1) (v := num (count + 1 : Nat)) rfl s
    have fn := Evaluates.struct_field args (i := 2) (v := score) rfl s
    let runtimeArgs := literal (.struct args)
    let rc := projectCode runtimeArgs 3 (v := request) rfl
    have found := Evaluates.struct_field args (i := 4) (v := tag prior) rfl s
    have test : binOpEval .le (num 1) (num (count + 1 : Nat)) = some (flag true) := by
      simp [binOpEval, flag]
      omega
    apply Evaluates.if_true (.binop (.value _ _) len test)
    have advance : Evaluates (.binOp .plus (.structLoad (.val (.struct args)) 0) (.val (num 1)))
        s (num (first+1 : Nat)) s := .binop minute (.value _ _) rfl
    have remaining : Evaluates (.binOp .minus (.structLoad (.val (.struct args)) 1) (.val (num 1)))
        s (num count) s := .binop len (.value _ _) (by simp [binOpEval, num])
    have head : Evaluates (.app (.structLoad (.val (.struct args)) 2)
        (.struct [] [rc.expr, .structLoad (.val (.struct args)) 0])) s (tag (candidate first)) s :=
      steps_trans (steps_under (.appL _) fn) (scoreCorrect first rc (projectCode runtimeArgs 0 rfl))
    have he : minimum ((List.range' first (count+1)).filterMap candidate) =
        better (candidate first) (minimum ((List.range' (first+1) count).filterMap candidate)) := by
      rw [List.range'_succ]
      cases hc : candidate first with
      | none => simp [hc, better]
      | some k => simp [hc, minimum]
    rw [he, ← better_assoc]
    exact ih (first+1) (better prior (candidate first)) advance remaining fn rc (best_evaluates found head)

theorem rangeCall_evaluates (score request : Val) (candidate : Nat → Option Nat) (s : State)
    (scoreCorrect : ∀ (m : Nat) (input : Code request) (minute : Code (num m)),
      Evaluates (.app (.val score) (.struct [] [input.expr, minute.expr])) s (tag (candidate m)) s)
    (first count : Nat) {start size scorer : Expr}
    (hStart : Evaluates start s (num first) s) (hSize : Evaluates size s (num count) s)
    (hFn : Evaluates scorer s score s) (hContext : Code request) :
    Evaluates (rangeCall start size scorer hContext.expr) s
      (tag (minimum ((List.range' first count).filterMap candidate))) s := by
  have h := rangeFrom_evaluates score request candidate s scoreCorrect first count none hStart hSize hFn hContext (.value _ _)
  cases he : minimum ((List.range' first count).filterMap candidate) <;> simpa only [he, better] using h


private def chosenMinuteFn : Val :=
  let args := Expr.var "chosenMinute"
  let result := Expr.structLoad args 0
  .recE none (some "chosenMinute")
    (.ifE (.binOp .le (.val (num 0)) result)
      (.binOp .rem result (.structLoad args 1))
      (.val (tag none)))

private theorem chosenMinute_evaluates (key : Option Nat) (n : Nat) (rank : Code (tag key))
    (base : Code (num (n+1 : Nat))) (s : State) :
    Evaluates (.app (.val chosenMinuteFn) (.struct [] [rank.expr, base.expr])) s
      (tag (key.map (· % (n+1)))) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (rank.correct s) (.struct_cons (base.correct s) (.struct_nil _ _)))
  let args := literal (.struct [tag key, num (n+1 : Nat)])
  let result := projectCode args 0 (v := tag key) rfl
  let divisor := projectCode args 1 (v := num (n+1 : Nat)) rfl
  cases key with
  | none => exact .if_false (.binop (.value _ _) (result.correct s) rfl) (.value _ _)
  | some k =>
    have nonnegative : binOpEval .le (num 0) (num k) = some (flag true) := by simp [binOpEval]
    apply Evaluates.if_true (.binop (.value _ _) (result.correct s) nonnegative)
    have nonzero : (n : Int) + 1 ≠ 0 := by omega
    exact .binop (result.correct s) (divisor.correct s) (by
      simp [binOpEval, tag, nonzero, Int.tmod_eq_emod_of_nonneg (Int.natCast_nonneg _)])

private def requestMinuteFn : Val :=
  let q := Expr.var "requestMinute"
  let first := Expr.structLoad q 0
  let last := Expr.structLoad q 1
  .recE none (some "requestMinute")
    (.ifE (.binOp .le last first) (.val (tag none))
      (.app (.val chosenMinuteFn) (.struct []
        [rangeCall first (.binOp .minus last first) (.val candidateFn) q,
         .binOp .plus last (.val (num 1))])))

def requestMinuteCall (request : Expr) : Expr := .app (.val requestMinuteFn) request

/-- Search takes a runtime request with its attached agendas. The CJR loop
evaluates feasibility and priority groups for each minute it visits. -/
theorem requestMinute_evaluates (q : Request) (source : Code (requestValue q)) (s : State) :
    Evaluates (requestMinuteCall source.expr) s (tag (runSearch q)) s := by
  apply Evaluates.app (.value _ _) (source.correct s)
  let request := literal (requestValue q)
  let first := projectCode request 0 (v := num q.firstMinute) rfl
  let last := projectCode request 1 (v := num q.endMinute) rfl
  have test := (leq last first).correct s
  rw [runSearch_eq]
  by_cases h : q.endMinute ≤ q.firstMinute
  · have hnone : solution q = none := by
      simp [solution, Request.grid, Nat.sub_eq_zero_of_le h, minimum]
    rw [hnone]
    exact .if_true (by simpa [h] using test) (.value _ _)
  · apply Evaluates.if_false (by simpa [h] using test)
    let width : Code (num (q.endMinute-q.firstMinute : Nat)) :=
      op .minus last first (by simp [binOpEval, Int.ofNat_sub (show q.firstMinute ≤ q.endMinute by omega)])
    let result : Code (tag (solution q)) :=
      ⟨rangeCall first.expr width.expr (.val candidateFn) request.expr, fun s =>
        rangeCall_evaluates candidateFn (requestValue q) q.candidate s
          (fun m input minute => candidate_evaluates q m input minute s)
          q.firstMinute (q.endMinute-q.firstMinute) (first.correct s) (width.correct s) (.value _ _) request⟩
    exact chosenMinute_evaluates (solution q) q.endMinute result (plus last (literal (num 1))) s

end Scheduling
