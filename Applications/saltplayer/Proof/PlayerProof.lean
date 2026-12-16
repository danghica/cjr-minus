import Player
import Cjr.LinkedList.Correctness

/-! Proofs below concern the expressions exported by Player.lean, under CJR's
actual small-step semantics. Native runtime, compiler and platform I/O remain
explicit trust boundaries; no axiom about a native audio decoder is introduced. -/
namespace SaltPlayer.Proof
open Cjr Cjr.Evaluates Cjr.LinkedList

def insertModel (xs : List Int) (i : Nat) (x : Int) : List Int :=
  xs.take i ++ x :: xs.drop i

theorem insertModel_length (xs : List Int) (i : Nat) (x : Int) :
    (insertModel xs i x).length = xs.length + 1 := by
  simp only [insertModel, List.length_append, List.length_cons]
  have := congrArg List.length (List.take_append_drop i xs)
  simp only [List.length_append] at this
  omega

theorem insertModel_perm (xs : List Int) (i : Nat) (x : Int) :
    (insertModel xs i x).Perm (x :: xs) := by
  unfold insertModel
  have h := List.perm_middle (l₁ := xs.take i) (l₂ := xs.drop i) (a := x)
  simpa only [List.take_append_drop] using h

/-- Play Next preserves the entire original prefix and suffix, including
duplicate occurrences, and leaves the selected position unchanged. -/
theorem playNext_order (xs : List Int) (current : Nat) (x : Int) :
    insertModel xs (current + 1) x = xs.take (current + 1) ++ [x] ++ xs.drop (current + 1) := by
  simp [insertModel, List.append_assoc]

def insertBranch (p : Loc) (i x : Int) : Expr :=
  .ifE (le (n i) (n 0)) (.new [] [yes, n x, refExpr p])
    (.ifE (.fieldLoad (refExpr p) 0)
      (.new [] [yes, .fieldLoad (refExpr p) 1,
        .app (.val insertFn) (.struct [] [.fieldLoad (refExpr p) 2, sub (n i) (n 1), n x])])
      (.new [] [yes, n x, refExpr p]))

theorem insert_unfold (p : Loc) (i x : Int) (s : State) :
    Steps (insertCall p i x) s (insertBranch p i x) s := by
  apply Steps.cons (show Step (insertCall p i x) s
    (substBinder (some "args") (.struct [reference p, .lit (.int i), .lit (.int x)])
      (substBinder (some "queueInsert") insertFn insertBody)) s from rfl)
  apply steps_trans (steps_under (.letCtx (some "p") _) (struct_field _ (i := 0) (by rfl) s))
  apply Steps.cons (by rfl)
  apply steps_trans (steps_under (.letCtx (some "i") _) (struct_field _ (i := 1) (by rfl) s))
  apply Steps.cons (by rfl)
  apply steps_trans (steps_under (.letCtx (some "x") _) (struct_field _ (i := 2) (by rfl) s))
  exact .cons (by rfl) .refl

theorem le_eval (a b : Int) (s : State) :
    Evaluates (le (n a) (n b)) s (.lit (.bool (decide (a ≤ b)))) s :=
  binop (value _ _) (value _ _) (by rfl)

theorem eq_eval (a b : Int) (s : State) :
    Evaluates (eq (n a) (n b)) s (.lit (.bool (decide (a = b)))) s :=
  binop (value _ _) (value _ _) (by
    change some (Val.lit (.bool (a == b))) = some (Val.lit (.bool (decide (a = b))))
    congr 3)

/-- Total correctness of the very same persistent queue insertion that the
generated native controller calls. Old nodes are preserved and can be shared. -/
theorem insert_correct (hp : Represents s p xs) (hb : Bounded s) (i : Nat) (x : Int) :
    ∃ r t, Evaluates (insertCall p i x) s (reference r) t ∧
      Represents t r (insertModel xs i x) ∧ Preserves s t := by
  induction i generalizing xs s p with
  | zero =>
    refine ⟨s.next, nodeState s true x (reference p), ?_, ?_, Preserves.node hb⟩
    · apply steps_trans (insert_unfold _ _ _ _)
      apply Evaluates.if_true (le_eval 0 0 s)
      exact new_cons (value _ _) (new_cons (value _ _) (new_cons (value _ _) (new_nil _ _)))
    · simpa [insertModel] using cons_rep hp hb
  | succ i ih =>
    have notNonpositive : ¬ (i : Int) + 1 ≤ 0 := by omega
    have test : Evaluates (le (n (i+1)) (n 0)) s (.lit (.bool false)) s := by
      simpa only [notNonpositive, decide_false] using le_eval (i+1) 0 s
    cases hp with
    | nil hf =>
      refine ⟨s.next, nodeState s true x (reference p), ?_, ?_, Preserves.node hb⟩
      · apply steps_trans (insert_unfold _ _ _ _)
        apply Evaluates.if_false test
        apply Evaluates.if_false (field (value _ _) hf)
        exact new_cons (value _ _) (new_cons (value _ _) (new_cons (value _ _) (new_nil _ _)))
      · simpa [insertModel] using cons_rep (Represents.nil hf) hb
    | @cons p a q xs hf hv hn ht =>
      obtain ⟨r,t,he,hr,hpres⟩ := ih ht hb
      refine ⟨t.next, nodeState t true a (reference r), ?_, ?_, hpres.trans (Preserves.node hpres.bounded)⟩
      · apply steps_trans (insert_unfold _ _ _ _)
        apply Evaluates.if_false test
        apply Evaluates.if_true (field (value _ _) hf)
        apply new_cons (value _ _)
        apply new_cons (field (value _ _) hv)
        apply new_cons (app_arg insertFn ?_ he)
        · exact new_nil _ _
        · apply struct_cons (field (value _ _) hn)
          apply struct_cons (binop (value _ _) (value _ _) ?_)
          · exact struct_cons (value _ _) (struct_nil _ _)
          · simp [binOpEval, Int.natCast_add]
      · simpa [insertModel] using cons_rep hr hpres.bounded

/-- A random-insertion shuffle trace consumes each source occurrence exactly
once. The indices need not be uniformly distributed for permutation safety. -/
inductive Shuffle : List Int → List Int → List Int → Prop where
  | done : Shuffle [] acc acc
  | step : Shuffle xs (insertModel acc i x) result → Shuffle (x :: xs) acc result

theorem shuffle_perm (h : Shuffle source acc result) : result.Perm (source ++ acc) := by
  induction h with
  | done => simp
  | @step xs acc i x result h ih =>
    exact ih.trans ((List.Perm.append_left xs (insertModel_perm acc i x)).trans
      (by simpa [List.append_assoc] using (List.perm_middle (l₁ := xs) (l₂ := acc) (a := x))))

/-- The insertion step used in shuffle executes in CJR and preserves the
permutation relation, rather than assuming a host-provided reorder operation. -/
theorem shuffle_step_exec (hp : Represents s p acc) (hb : Bounded s) (i : Nat) (x : Int) :
    ∃ r t, Evaluates (insertCall p i x) s (reference r) t ∧
      ∃ output, Represents t r output ∧ output.Perm (x :: acc) ∧ Preserves s t := by
  obtain ⟨r,t,he,hr,hp'⟩ := insert_correct hp hb i x
  exact ⟨r,t,he,_,hr,insertModel_perm _ _ _,hp'⟩

def shuffleStepCall (source acc : Loc) (i : Nat) : Expr :=
  .app (.val shuffleStepFn) (.val (.struct [reference source, reference acc, .lit (.int i)]))

theorem shuffle_step_body_correct (hs : Represents s source (x :: xs))
    (ha : Represents s acc ys) (hb : Bounded s) (i : Nat) :
    ∃ r tail t, Evaluates (shuffleStepCall source acc i) s (.struct [reference r, reference tail]) t ∧
      Represents t r (insertModel ys i x) ∧ Represents t tail xs ∧ Preserves s t := by
  cases hs with
  | @cons _ _ tail _ _ hv hn ht =>
    obtain ⟨r,t,he,hr,hp⟩ := insert_correct ha hb i x
    refine ⟨r,tail,t,?_,hr,represents_mono ht hp.extension,hp⟩
    apply Steps.cons (show Step (shuffleStepCall source acc i) s
      (substBinder (some "args") (.struct [reference source, reference acc, .lit (.int i)]) shuffleStepBody) s from rfl)
    apply Evaluates.letE (struct_field _ (i := 0) (by rfl) s)
    apply Evaluates.letE (struct_field _ (i := 1) (by rfl) s)
    apply Evaluates.letE (struct_field _ (i := 2) (by rfl) s)
    apply struct_cons (app_arg insertFn ?_ he)
    · exact struct_cons (field (value _ _) (hp.extension _ _ _ hn)) (struct_nil _ _)
    · exact struct_cons (value _ _) (struct_cons (value _ _) (struct_cons (field (value _ _) hv) (struct_nil _ _)))

/-- The complete shuffle trace is made of the actual exported CJR loop step. -/
inductive ShuffleRun : State → Loc → Loc → State → Loc → Prop where
  | done : Represents s source [] → ShuffleRun s source acc s acc
  | step : Evaluates (shuffleStepCall source acc i) s (.struct [reference r, reference nextSource]) t →
      ShuffleRun t nextSource r u result → ShuffleRun s source acc u result

theorem shuffle_run_correct (hs : Represents s source xs) (ha : Represents s acc ys)
    (hb : Bounded s) (choose : Nat → Nat) :
    ∃ result t output, ShuffleRun s source acc t result ∧ Represents t result output ∧
      output.Perm (xs ++ ys) ∧ Preserves s t := by
  induction xs generalizing s source acc ys with
  | nil => exact ⟨acc,s,ys,.done hs,ha,by simp,Preserves.refl hb⟩
  | cons x xs ih =>
    obtain ⟨r,tail,t,he,hr,ht,hp⟩ := shuffle_step_body_correct hs ha hb (choose xs.length)
    obtain ⟨result,u,output,run,rep,perm,pres⟩ := ih ht hr hp.bounded
    refine ⟨result,u,output,.step he run,rep,?_,hp.trans pres⟩
    exact perm.trans ((List.Perm.append_left xs (insertModel_perm ys (choose xs.length) x)).trans
      (by simpa [List.append_assoc] using (List.perm_middle (l₁ := xs) (l₂ := ys) (a := x))))

def positionModel (size index : Int) : Int :=
  if size ≤ 0 then -1 else if index ≤ 0 then 0 else if size ≤ index then size - 1 else index

theorem position_valid (size index : Int) :
    (size ≤ 0 → positionModel size index = -1) ∧
    (0 < size → 0 ≤ positionModel size index ∧ positionModel size index < size) := by
  unfold positionModel
  by_cases hs : size ≤ 0 <;> by_cases hi : index ≤ 0 <;> by_cases he : size ≤ index <;>
    simp [hs,hi,he] <;> omega

theorem position_keeps_valid (hs : 0 < size) (hi : 0 ≤ index) (hb : index < size) :
    positionModel size index = index := by
  unfold positionModel
  rw [if_neg (by omega)]
  by_cases h : index ≤ 0
  · rw [if_pos h]; omega
  · rw [if_neg h, if_neg (by omega)]

/-- Insertion after an existing selected occurrence cannot move the selection.
The empty-queue insertion selects its first entry while remaining stopped. -/
theorem playNext_keeps_current (xs : List Int) (i : Nat) (h : i < xs.length) (x : Int) :
    positionModel (insertModel xs (i+1) x).length i = i := by
  rw [insertModel_length]
  apply position_keeps_valid <;> omega

theorem empty_playNext_selects_first (x : Int) :
    positionModel (insertModel [] 0 x).length (-1) = 0 := by simp [insertModel, positionModel]

def positionBranch (size index : Int) : Expr :=
  .ifE (le (n size) (n 0)) (n (-1))
    (.ifE (le (n index) (n 0)) (n 0)
      (.ifE (le (n size) (n index)) (sub (n size) (n 1)) (n index)))

theorem position_exec (size index : Int) (s : State) :
    Evaluates (.app (.val positionFn) (.val (.struct [.lit (.int size), .lit (.int index)]))) s
      (.lit (.int (positionModel size index))) s := by
  apply Steps.cons (show Step (.app (.val positionFn) (.val (.struct [.lit (.int size), .lit (.int index)]))) s (substBinder (some "args")
    (.struct [.lit (.int size), .lit (.int index)]) positionBody) s from rfl)
  apply Evaluates.letE (struct_field _ (i := 0) (by rfl) s)
  apply Evaluates.letE (struct_field _ (i := 1) (by rfl) s)
  change Evaluates (positionBranch size index) s _ s
  by_cases hs : size ≤ 0
  · simpa [positionModel,hs] using! Evaluates.if_true (by simpa [hs] using le_eval size 0 s) (value (.lit (.int (-1))) s)
  · apply Evaluates.if_false (by simpa [hs] using le_eval size 0 s)
    by_cases hi : index ≤ 0
    · simpa [positionModel,hs,hi] using! Evaluates.if_true (by simpa [hi] using le_eval index 0 s) (value (.lit (.int 0)) s)
    · apply Evaluates.if_false (by simpa [hi] using le_eval index 0 s)
      by_cases he : size ≤ index
      · apply Evaluates.if_true (by simpa [he] using le_eval size index s)
        simpa [positionModel,hs,hi,he] using! binop (value (.lit (.int size)) s) (value (.lit (.int 1)) s) (op := .minus) (by rfl)
      · simpa [positionModel,hs,hi,he] using! Evaluates.if_false (by simpa [he] using le_eval size index s) (value (.lit (.int index)) s)

def statusModel (old event : Int) : Int :=
  if event = 0 then 0 else if event = 1 then 1 else if event = 2 then (if old = 1 then 2 else old) else old

theorem status_valid (h : old = 0 ∨ old = 1 ∨ old = 2) :
    statusModel old event = 0 ∨ statusModel old event = 1 ∨ statusModel old event = 2 := by
  rcases h with h | h | h <;> subst old <;>
    by_cases h0 : event = 0 <;> by_cases h1 : event = 1 <;> by_cases h2 : event = 2 <;>
    simp [statusModel,h0,h1,h2]

theorem pause_only_from_playing : statusModel old 2 = (if old = 1 then 2 else old) := by simp [statusModel]
theorem stop_is_stopped : statusModel old 0 = 0 := by simp [statusModel]
theorem acknowledged_play : statusModel old 1 = 1 := by simp [statusModel]

/-- Safety at completed transition boundaries composes for arbitrarily many
events. Host acknowledgements determine which status event is supplied. -/
def ValidBoundary (size index status : Int) : Prop :=
  (if size ≤ 0 then index = -1 else 0 ≤ index ∧ index < size) ∧
    (status = 0 ∨ status = 1 ∨ status = 2)

theorem boundary_preserved (size index old event : Int)
    (h : old = 0 ∨ old = 1 ∨ old = 2) :
    ValidBoundary size (positionModel size index) (statusModel old event) := by
  constructor
  · split
    · exact (position_valid size index).1 ‹_›
    · exact (position_valid size index).2 (by omega)
  · exact status_valid h

theorem status_trace_valid (events : List Int) (h : old = 0 ∨ old = 1 ∨ old = 2) :
    let result := events.foldl statusModel old
    result = 0 ∨ result = 1 ∨ result = 2 := by
  induction events generalizing old with
  | nil => exact h
  | cons e es ih => exact ih (status_valid h)

theorem status_exec (old event : Int) (s : State) :
    Evaluates (.app (.val statusFn) (.val (.struct [.lit (.int old), .lit (.int event)]))) s
      (.lit (.int (statusModel old event))) s := by
  apply Steps.cons (show Step (.app (.val statusFn) (.val (.struct [.lit (.int old), .lit (.int event)]))) s (substBinder (some "args")
    (.struct [.lit (.int old), .lit (.int event)]) statusBody) s from rfl)
  apply Evaluates.letE (struct_field _ (i := 0) (by rfl) s)
  apply Evaluates.letE (struct_field _ (i := 1) (by rfl) s)
  by_cases h0 : event = 0
  · apply Evaluates.if_true (by simpa [h0] using! eq_eval event 0 s)
    simpa [statusModel,h0] using! value (.lit (.int 0)) s
  · apply Evaluates.if_false (by simpa [h0] using! eq_eval event 0 s)
    by_cases h1 : event = 1
    · apply Evaluates.if_true (by simpa [h1] using! eq_eval event 1 s)
      simpa [statusModel,h0,h1] using! value (.lit (.int 1)) s
    · apply Evaluates.if_false (by simpa [h1] using! eq_eval event 1 s)
      by_cases h2 : event = 2
      · apply Evaluates.if_true (by simpa [h2] using! eq_eval event 2 s)
        by_cases ho : old = 1
        · apply Evaluates.if_true (by simpa [ho] using! eq_eval old 1 s)
          simpa [statusModel,h0,h1,h2,ho] using! value (.lit (.int 2)) s
        · apply Evaluates.if_false (by simpa [ho] using! eq_eval old 1 s)
          simpa [statusModel,h0,h1,h2,ho] using! value (.lit (.int old)) s
      · apply Evaluates.if_false (by simpa [h2] using! eq_eval event 2 s)
        simpa [statusModel,h0,h1,h2] using! value (.lit (.int old)) s

-- The native export uses exactly the proof subjects, not an alternative body.
example : (SaltPlayer.program.fns[9]).body = insertBody := by rfl
example : (SaltPlayer.program.fns[12]).body = positionBody := by rfl
example : (SaltPlayer.program.fns[13]).body = statusBody := by rfl
example : (SaltPlayer.program.fns[14]).body = shuffleStepBody := by rfl

#print axioms insert_correct
#print axioms shuffle_step_exec
#print axioms shuffle_run_correct
#print axioms position_exec
#print axioms status_exec
end SaltPlayer.Proof
