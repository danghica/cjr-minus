import Scheduling.RuntimeTransport
import Scheduling.RuntimeRuleData
import Scheduling.RuntimeText

namespace Scheduling
open Cjr ICS

private def selectedRule (tier : String) (prefs : List (String × Rule)) : Rule :=
  allRules ((prefs.filter (fun p => p.1 == tier)).map Prod.snd)

private def updatePreference (tier : String) (slot : Slot) (found : Bool) (p : String × Rule) :=
  found && (if p.1 == tier then p.2.holds slot else true)

private def preferenceState (tier : String) (slot : Slot) (found : Bool) : Val :=
  .struct [textValue tier, num slot.minute, num slot.lengthMinutes, flag found]

private def preferenceStepFn : Val :=
  let args := Expr.var "preferenceStep"
  let acc := Expr.structLoad args 0
  let p := Expr.structLoad args 1
  let tier := Expr.structLoad acc 0
  let m := Expr.structLoad acc 1
  let d := Expr.structLoad acc 2
  .recE none (some "preferenceStep")
    (.ifE (.structLoad acc 3)
      (.ifE (equalNumbersCall (.structLoad p 0) tier)
        (.struct [] [tier, m, d, holdsRuleCall (.structLoad p 1) m d])
        acc) acc)

private theorem preferenceStep_evaluates (tier : String) (slot : Slot) (found : Bool) (p : String × Rule)
    (acc : Code (preferenceState tier slot found)) (item : Code (preferenceValue p)) (s : State) :
    Evaluates (.app (.val preferenceStepFn) (.struct [] [acc.expr, item.expr])) s
      (preferenceState tier slot (updatePreference tier slot found p)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [preferenceState tier slot found, preferenceValue p])
  let acc := projectCode args 0 (v := preferenceState tier slot found) rfl
  let pCode := projectCode args 1 (v := preferenceValue p) rfl
  let label := projectCode acc 0 (v := textValue tier) rfl
  let minute := projectCode acc 1 (v := num slot.minute) rfl
  let duration := projectCode acc 2 (v := num slot.lengthMinutes) rfl
  let old := projectCode acc 3 (v := flag found) rfl
  let pLabel := projectCode pCode 0 (v := textValue p.1) rfl
  cases found with
  | false => exact .if_false (old.correct s) (acc.correct s)
  | true =>
    apply Evaluates.if_true (old.correct s)
    have test := strings_equal_evaluates p.1 tier pLabel label s
    cases h : p.1 == tier with
    | false =>
      simp only [updatePreference, h, Bool.false_eq_true, ↓reduceIte, Bool.true_and]
      exact .if_false (by simpa only [h] using test) (acc.correct s)
    | true =>
      simp only [updatePreference, h, ↓reduceIte, Bool.true_and]
      let r := projectCode pCode 1 (v := ruleValue p.2) rfl
      exact .if_true (by simpa only [h] using test) (.struct_cons (label.correct s) (.struct_cons (minute.correct s)
        (.struct_cons (duration.correct s)
          (.struct_cons (holdsRule_evaluates p.2 slot r minute duration s) (.struct_nil _ _)))))

def holdsPreferenceCall (tier prefs m d : Expr) : Expr :=
  .structLoad (foldStreamCall (.val preferenceStepFn) (.struct [] [tier,m,d,.val (flag true)]) prefs) 3

theorem holdsPreference_evaluates (tier : String) (prefs : List (String × Rule)) (slot : Slot)
    (label : Code (textValue tier)) (input : Code (streamValue preferenceValue prefs))
    (minute : Code (num slot.minute)) (duration : Code (num slot.lengthMinutes)) (s : State) :
    Evaluates (holdsPreferenceCall label.expr input.expr minute.expr duration.expr) s
      (flag ((selectedRule tier prefs).holds slot)) s := by
  have fold_eq (ps : List (String × Rule)) (seen : Bool) :
      ps.foldl (updatePreference tier slot) seen = (seen && (selectedRule tier ps).holds slot) := by
    induction ps generalizing seen with
    | nil => cases seen <;> rfl
    | cons p ps ih =>
      rw [List.foldl_cons, ih]
      cases h : p.1 == tier <;> simp [updatePreference, selectedRule, h, allRules, Rule.holds, Bool.and_assoc]
  let start : Code (preferenceState tier slot true) :=
    ⟨.struct [] [label.expr,minute.expr,duration.expr,.val (flag true)], fun s =>
      .struct_cons (label.correct s) (.struct_cons (minute.correct s)
        (.struct_cons (duration.correct s) (.struct_cons (.value _ _) (.struct_nil _ _))))⟩
  let out : Code (preferenceState tier slot ((selectedRule tier prefs).holds slot)) :=
    ⟨foldStreamCall (.val preferenceStepFn) start.expr input.expr, fun s => by
      simpa only [fold_eq, Bool.true_and] using
        foldStream_evaluates (preferenceState tier slot) preferenceValue (updatePreference tier slot)
          preferenceStepFn (preferenceStep_evaluates tier slot) true prefs (literal preferenceStepFn) start input s⟩
  exact (projectCode out 3 (v := flag ((selectedRule tier prefs).holds slot)) rfl).correct s

private def missesState (tier : String) (slot : Slot) (count : Nat) : Val :=
  .struct [textValue tier, num slot.minute, num slot.lengthMinutes, num count]

private def countMiss (tier : String) (slot : Slot) (count : Nat) (p : Attendee) :=
  count + if (selectedRule tier p.preferences).holds slot then 0 else 1

private def missStepFn : Val :=
  let args := Expr.var "missStep"
  let acc := Expr.structLoad args 0
  let prefs := Expr.structLoad (.structLoad args 1) 5
  let tier := Expr.structLoad acc 0
  let m := Expr.structLoad acc 1
  let d := Expr.structLoad acc 2
  let count := Expr.structLoad acc 3
  .recE none (some "missStep")
    (.ifE (holdsPreferenceCall tier prefs m d) acc
      (.struct [] [tier,m,d,.binOp .plus count (.val (num 1))]))

private theorem missStep_evaluates (tier : String) (slot : Slot) (n : Nat) (p : Attendee)
    (acc : Code (missesState tier slot n)) (item : Code (attendeeValue p)) (s : State) :
    Evaluates (.app (.val missStepFn) (.struct [] [acc.expr, item.expr])) s
      (missesState tier slot (countMiss tier slot n p)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [missesState tier slot n, attendeeValue p])
  let state := projectCode args 0 (v := missesState tier slot n) rfl
  let attendee := projectCode args 1 (v := attendeeValue p) rfl
  let prefs := projectCode attendee 5 (v := streamValue preferenceValue p.preferences) rfl
  let label := projectCode state 0 (v := textValue tier) rfl
  let m := projectCode state 1 (v := num slot.minute) rfl
  let d := projectCode state 2 (v := num slot.lengthMinutes) rfl
  let count := projectCode state 3 (v := num n) rfl
  have test := holdsPreference_evaluates tier p.preferences slot label prefs m d s
  cases h : (selectedRule tier p.preferences).holds slot with
  | false =>
    simp only [countMiss, h, Bool.false_eq_true, ↓reduceIte]
    exact .if_false (by simpa only [h] using test) (.struct_cons (label.correct s)
      (.struct_cons (m.correct s) (.struct_cons (d.correct s)
        (.struct_cons ((plus count (literal (num 1))).correct s) (.struct_nil _ _)))))
  | true =>
    simp only [countMiss, h, ↓reduceIte, Nat.add_zero]
    exact .if_true (by simpa only [h] using test) (state.correct s)

private def missesCall (tier roster m d : Expr) : Expr :=
  .structLoad (foldStreamCall (.val missStepFn) (.struct [] [tier,m,d,.val (num 0)]) roster) 3

private theorem tierMisses_evaluates (tier : String) (people : List Attendee) (slot : Slot)
    (label : Code (textValue tier)) (input : Code (rosterValue people))
    (minute : Code (num slot.minute)) (duration : Code (num slot.lengthMinutes)) (s : State) :
    Evaluates (missesCall label.expr input.expr minute.expr duration.expr) s
      (num (misses slot (people.map fun p => selectedRule tier p.preferences))) s := by
  have fold_eq (ps : List Attendee) (n : Nat) :
      ps.foldl (countMiss tier slot) n = n + misses slot (ps.map fun p => selectedRule tier p.preferences) := by
    induction ps generalizing n with
    | nil => simp [misses]
    | cons p ps ih => rw [List.foldl_cons, ih]; simp [countMiss, misses, Nat.add_assoc]
  let start : Code (missesState tier slot 0) :=
    ⟨.struct [] [label.expr,minute.expr,duration.expr,.val (num 0)], fun s =>
      .struct_cons (label.correct s) (.struct_cons (minute.correct s)
        (.struct_cons (duration.correct s) (.struct_cons (.value _ _) (.struct_nil _ _))))⟩
  let count := misses slot (people.map fun p => selectedRule tier p.preferences)
  let out : Code (missesState tier slot count) :=
    ⟨foldStreamCall (.val missStepFn) start.expr input.expr, fun s => by
      simpa only [fold_eq, Nat.zero_add] using
        foldStream_evaluates (missesState tier slot) attendeeValue (countMiss tier slot)
          missStepFn (missStep_evaluates tier slot) 0 people (literal missStepFn) start input s⟩
  exact (projectCode out 3 (v := num count) rfl).correct s

private def rosterCountFn : Val :=
  .recE none (some "rosterCount")
    (.binOp .plus (.structLoad (.var "rosterCount") 0) (.val (num 1)))

private theorem rosterCountStep_evaluates (n : Nat) (p : Attendee) (acc : Code (num n))
    (item : Code (attendeeValue p)) (s : State) :
    Evaluates (.app (.val rosterCountFn) (.struct [] [acc.expr, item.expr])) s (num (n+1 : Nat)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [num n, attendeeValue p])
  let count := projectCode args 0 (v := num n) rfl
  exact (plus count (literal (num 1))).correct s

private def tierBaseCall (roster : Expr) : Expr :=
  foldStreamCall (.val rosterCountFn) (.val (num 1)) roster

private theorem tierBase_evaluates (people : List Attendee) (input : Code (rosterValue people)) (s : State) :
    Evaluates (tierBaseCall input.expr) s (num (people.length+1 : Nat)) s := by
  have fold_eq (ps : List Attendee) (n : Nat) :
      ps.foldl (fun a _ => a+1) n = ps.length + n := by
    induction ps generalizing n with
    | nil => simp
    | cons p ps ih => rw [List.foldl_cons, ih]; simp; omega
  simpa only [fold_eq] using foldStream_evaluates (fun n : Nat => num n) attendeeValue
    (fun n _ => n+1) rosterCountFn rosterCountStep_evaluates 1 people (literal rosterCountFn) (literal (num 1)) input s

private def tierState (people : List Attendee) (slot : Slot) (rank : Nat) : Val :=
  .struct [rosterValue people, num slot.minute, num slot.lengthMinutes, num (people.length+1 : Nat), num rank]

private def tierUpdate (people : List Attendee) (slot : Slot) (rank : Nat) (tier : String) :=
  rank * (people.length + 1) + misses slot (people.map fun p => selectedRule tier p.preferences)

private def tierStepFn : Val :=
  let args := Expr.var "tierStep"
  let acc := Expr.structLoad args 0
  let roster := Expr.structLoad acc 0
  let m := Expr.structLoad acc 1
  let d := Expr.structLoad acc 2
  let base := Expr.structLoad acc 3
  let rank := Expr.structLoad acc 4
  .recE none (some "tierStep")
    (.struct [] [roster,m,d,base,.binOp .plus (.binOp .mul rank base) (missesCall (.structLoad args 1) roster m d)])

private theorem tierStep_evaluates (people : List Attendee) (slot : Slot) (rank : Nat) (tier : String)
    (acc : Code (tierState people slot rank)) (item : Code (textValue tier)) (s : State) :
    Evaluates (.app (.val tierStepFn) (.struct [] [acc.expr, item.expr])) s
      (tierState people slot (tierUpdate people slot rank tier)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [tierState people slot rank, textValue tier])
  let state := projectCode args 0 (v := tierState people slot rank) rfl
  let label := projectCode args 1 (v := textValue tier) rfl
  let roster := projectCode state 0 (v := rosterValue people) rfl
  let m := projectCode state 1 (v := num slot.minute) rfl
  let d := projectCode state 2 (v := num slot.lengthMinutes) rfl
  let base := projectCode state 3 (v := num (people.length+1 : Nat)) rfl
  let old := projectCode state 4 (v := num rank) rfl
  let count : Code (num (misses slot (people.map fun p => selectedRule tier p.preferences))) :=
    ⟨missesCall label.expr roster.expr m.expr d.expr, tierMisses_evaluates tier people slot label roster m d⟩
  exact .struct_cons (roster.correct s) (.struct_cons (m.correct s) (.struct_cons (d.correct s)
    (.struct_cons (base.correct s) (.struct_cons ((plus (times old base) count).correct s) (.struct_nil _ _)))))

private def tiersFor (people : List Attendee) (tiers : List String) :=
  tiers.map fun tier => people.map fun p => selectedRule tier p.preferences

private theorem tierFold_eq (people : List Attendee) (slot : Slot) (tiers : List String) (rank : Nat) :
    tiers.foldl (tierUpdate people slot) rank =
      rank * capacity (tiersFor people tiers) + penalty slot (tiersFor people tiers) := by
  induction tiers generalizing rank with
  | nil => simp [tiersFor, capacity, penalty]
  | cons tier tiers ih =>
    rw [List.foldl_cons, ih]
    simp [tierUpdate, tiersFor, capacity, penalty, Nat.add_mul, Nat.mul_assoc, Nat.add_assoc]

private def penaltyFn : Val :=
  let args := Expr.var "penaltyArgs"
  let q := Expr.structLoad args 0
  let roster := Expr.structLoad q 4
  .recE none (some "penaltyArgs")
    (.structLoad (foldStreamCall (.val tierStepFn)
      (.struct [] [roster,.structLoad args 1,.structLoad q 2,tierBaseCall roster,.val (num 0)])
      (.structLoad q 5)) 4)

def requestPenaltyCall (q m : Expr) : Expr := .app (.val penaltyFn) (.struct [] [q,m])

theorem requestPenalty_evaluates (q : Request) (m : Nat) (req : Code (requestValue q))
    (minute : Code (num m)) (s : State) :
    Evaluates (requestPenaltyCall req.expr minute.expr) s (num (penalty ⟨m,q.duration⟩ q.tiers)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (req.correct s) (.struct_cons (minute.correct s) (.struct_nil _ _)))
  let args := literal (.struct [requestValue q, num m])
  let request := projectCode args 0 (v := requestValue q) rfl
  let mCode := projectCode args 1 (v := num m) rfl
  let d := projectCode request 2 (v := num q.duration) rfl
  let roster := projectCode request 4 (v := rosterValue q.attendees) rfl
  let tiers := projectCode request 5 (v := streamValue textValue q.priorities) rfl
  let slot : Slot := ⟨m,q.duration⟩
  let initial : Code (tierState q.attendees slot 0) :=
    ⟨.struct [] [roster.expr, mCode.expr, d.expr, tierBaseCall roster.expr, .val (num 0)], fun s =>
      .struct_cons (roster.correct s) (.struct_cons (mCode.correct s) (.struct_cons (d.correct s)
        (.struct_cons (tierBase_evaluates q.attendees roster s) (.struct_cons (.value _ _) (.struct_nil _ _)))))⟩
  let out : Code (tierState q.attendees slot (penalty slot q.tiers)) :=
    ⟨foldStreamCall (.val tierStepFn) initial.expr tiers.expr, fun s => by
      simpa only [tierFold_eq, Nat.zero_mul, Nat.zero_add, Request.tiers, tiersFor, selectedRule] using
        foldStream_evaluates (tierState q.attendees slot) textValue (tierUpdate q.attendees slot)
          tierStepFn (tierStep_evaluates q.attendees slot) 0 q.priorities (literal tierStepFn) initial tiers s⟩
  exact (projectCode out 4 (v := num (penalty slot q.tiers)) rfl).correct s

end Scheduling
