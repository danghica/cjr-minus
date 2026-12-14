import Scheduling.RuntimeRuleData
import Scheduling.RuntimeTransport
import Scheduling.Order

namespace Scheduling
open Cjr ICS

private theorem leNat_evaluates (a b : Nat) (left : Code (num a)) (right : Code (num b)) (s : State) :
    Evaluates (.binOp .le left.expr right.expr) s (flag (decide (a ≤ b))) s := by
  have h := (leq left right).correct s
  have eq : ((a : Int) ≤ (b : Int)) = (a ≤ b) := propext (by omega)
  simpa only [eq] using h

private def bufferEndBody (time buffer : Expr) : Expr :=
  let after := Expr.structLoad buffer 0
  let gap := Expr.structLoad buffer 1
  .binOp .plus time
    (.ifE (.binOp .le after (.binOp .rem time (.val (num 86400)))) gap (.val (num 0)))

private theorem bufferEnd_evaluates (t : Nat) (b : Buffer) (time : Code (num t))
    (buffer : Code (bufferValue b)) (s : State) :
    Evaluates (bufferEndBody time.expr buffer.expr) s
      (num (t + if b.afterSecond ≤ t % 86400 then b.gapSeconds else 0 : Nat)) s := by
  let after := projectCode buffer 0 (v := num b.afterSecond) rfl
  let gap := projectCode buffer 1 (v := num b.gapSeconds) rfl
  let day : Code (num (t % 86400 : Nat)) := op .rem time (literal (num 86400)) rfl
  let selected : Code (num (if b.afterSecond ≤ t % 86400 then b.gapSeconds else 0 : Nat)) :=
    ⟨.ifE (.binOp .le after.expr day.expr) gap.expr (.val (num 0)), fun s => by
      have h := leNat_evaluates b.afterSecond (t % 86400) after day s
      by_cases valid : b.afterSecond ≤ t % 86400
      · rw [if_pos valid]
        exact .if_true (by simpa only [valid, decide_true] using h) (gap.correct s)
      · rw [if_neg valid]
        exact .if_false (by simpa only [decide_eq_false valid] using h) (.value _ _)⟩
  exact (plus time selected).correct s

private def clearBody (args : Expr) : Expr :=
  let window := Expr.structLoad args 0
  let starts := Expr.structLoad window 0
  let finishes := Expr.structLoad window 1
  let old := Expr.structLoad args 1
  let buffer := Expr.structLoad args 2
  .ifE (.binOp .le (bufferEndBody (.structLoad old 1) buffer) starts)
    (.val (flag true)) (.binOp .le (bufferEndBody finishes buffer) (.structLoad old 0))

private def clearFn : Val := .recE none (some "clearCalendar") (clearBody (.var "clearCalendar"))

private def windowValue (s : Slot) : Val := .struct [num (s.minute*60 : Nat), num ((s.minute+s.lengthMinutes)*60 : Nat)]

def clearEventCall (window event buffer : Expr) : Expr :=
  .app (.val clearFn) (.struct [] [window, event, buffer])

theorem clearEvent_evaluates (e : Busy) (b : Buffer) (slot : Slot) (window : Code (windowValue slot))
    (event : Code (eventVal e)) (buffer : Code (bufferValue b)) (s : State) :
    Evaluates (clearEventCall window.expr event.expr buffer.expr) s (flag ((clearOf e b).holds slot)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (window.correct s) (.struct_cons (event.correct s)
      (.struct_cons (buffer.correct s) (.struct_nil _ _))))
  let args := literal (.struct [windowValue slot, eventVal e, bufferValue b])
  let window := projectCode args 0 (v := windowValue slot) rfl
  let event := projectCode args 1 (v := eventVal e) rfl
  let buffer := projectCode args 2 (v := bufferValue b) rfl
  let start := projectCode window 0 (v := num (slot.minute*60 : Nat)) rfl
  let finish := projectCode window 1 (v := num ((slot.minute+slot.lengthMinutes)*60 : Nat)) rfl
  let oldStart := projectCode event 0 (v := num e.start) rfl
  let oldFinish := projectCode event 1 (v := num e.stop) rfl
  let padded (t : Nat) (x : Code (num t)) : Code (num (t + if b.afterSecond ≤ t%86400 then b.gapSeconds else 0 : Nat)) :=
    ⟨bufferEndBody x.expr buffer.expr, bufferEnd_evaluates t b x buffer⟩
  let first := padded e.stop oldFinish
  let last := padded ((slot.minute+slot.lengthMinutes)*60) finish
  have periodTest := leNat_evaluates _ _ first start s
  have reverseTest := leNat_evaluates _ _ last oldStart s
  rw [show (clearOf e b).holds slot = decide
      (e.stop + (if b.afterSecond ≤ e.stop % 86400 then b.gapSeconds else 0) ≤ slot.minute*60 ∨
       ((slot.minute+slot.lengthMinutes)*60) +
        (if b.afterSecond ≤ ((slot.minute+slot.lengthMinutes)*60) % 86400 then b.gapSeconds else 0) ≤ e.start) by
      cases h : (clearOf e b).holds slot with
      | false => exact (decide_eq_false (fun g => Bool.false_ne_true (h.symm.trans ((clearOf_iff e b slot).mpr g)))) |>.symm
      | true => exact (decide_eq_true ((clearOf_iff e b slot).mp h)).symm]
  by_cases firstClear : e.stop + (if b.afterSecond ≤ e.stop % 86400 then b.gapSeconds else 0) ≤ slot.minute*60
  · simp only [firstClear, true_or, decide_true]
    exact .if_true (by simpa only [firstClear, decide_true] using periodTest) (.value _ _)
  · simp only [firstClear, false_or]
    exact .if_false (by simpa only [decide_eq_false firstClear] using periodTest) reverseTest

private def eventFoldValue (slot : Slot) (b : Buffer) (clear : Bool) : Val :=
  .struct [windowValue slot, bufferValue b, flag clear]

private def eventCheck (slot : Slot) (b : Buffer) (available : Bool) (e : Busy) :=
  available && (clearOf e b).holds slot

private def eventStepFn : Val :=
  let args := Expr.var "eventStep"
  let acc := Expr.structLoad args 0
  let window := Expr.structLoad acc 0
  let buffer := Expr.structLoad acc 1
  .recE none (some "eventStep")
    (.ifE (.structLoad acc 2)
      (.struct [] [window, buffer, clearEventCall window (.structLoad args 1) buffer])
      acc)

private theorem eventStep_evaluates (slot : Slot) (b : Buffer) (available : Bool) (e : Busy)
    (acc : Code (eventFoldValue slot b available)) (event : Code (eventVal e)) (s : State) :
    Evaluates (.app (.val eventStepFn) (.struct [] [acc.expr, event.expr])) s
      (eventFoldValue slot b (eventCheck slot b available e)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (event.correct s) (.struct_nil _ _)))
  let args := literal (.struct [eventFoldValue slot b available, eventVal e])
  let acc := projectCode args 0 (v := eventFoldValue slot b available) rfl
  let event := projectCode args 1 (v := eventVal e) rfl
  let window := projectCode acc 0 (v := windowValue slot) rfl
  let buffer := projectCode acc 1 (v := bufferValue b) rfl
  let good := projectCode acc 2 (v := flag available) rfl
  cases available
  · exact .if_false (good.correct s) (acc.correct s)
  · exact .if_true (good.correct s) (.struct_cons (window.correct s) (.struct_cons (buffer.correct s)
      (.struct_cons (clearEvent_evaluates e b slot window event buffer s) (.struct_nil _ _))))

private def eventsClearCall (window buffer events : Expr) : Expr :=
  .structLoad (foldStreamCall (.val eventStepFn) (.struct [] [window, buffer, .val (flag true)]) events) 2

private theorem eventsClear_evaluates (slot : Slot) (b : Buffer) (events : List Busy)
    (window : Code (windowValue slot)) (buffer : Code (bufferValue b)) (input : Code (busyStream events))
    (s : State) :
    Evaluates (eventsClearCall window.expr buffer.expr input.expr) s
      (flag ((allRules (events.map (clearOf · b))).holds slot)) s := by
  let start : Code (eventFoldValue slot b true) :=
    ⟨.struct [] [window.expr, buffer.expr, .val (flag true)], fun s =>
      .struct_cons (window.correct s) (.struct_cons (buffer.correct s) (.struct_cons (.value _ _) (.struct_nil _ _)))⟩
  have h (seen : Bool) (events : List Busy) :
      events.foldl (eventCheck slot b) seen = (seen && (allRules (events.map (clearOf · b))).holds slot) := by
    induction events generalizing seen with
    | nil => cases seen <;> rfl
    | cons e es ih =>
      rw [List.foldl_cons, ih]
      simp [eventCheck, allRules, Rule.holds, Bool.and_assoc]
  let result : Code (eventFoldValue slot b ((allRules (events.map (clearOf · b))).holds slot)) :=
    ⟨foldStreamCall (.val eventStepFn) start.expr input.expr, fun s => by
      simpa only [h, Bool.true_and] using foldStream_evaluates (eventFoldValue slot b) eventVal (eventCheck slot b)
        eventStepFn (eventStep_evaluates slot b) true events (literal eventStepFn) start input s⟩
  exact (projectCode result 2 (v := flag ((allRules (events.map (clearOf · b))).holds slot)) rfl).correct s

private def windowBody (m d : Expr) : Expr :=
  .struct [] [.binOp .mul m (.val (num 60)), .binOp .mul (.binOp .plus m d) (.val (num 60))]

private theorem window_evaluates (slot : Slot) (minute : Code (num slot.minute))
    (duration : Code (num slot.lengthMinutes)) (s : State) :
    Evaluates (windowBody minute.expr duration.expr) s (windowValue slot) s :=
  .struct_cons ((times minute (literal (num 60))).correct s)
    (.struct_cons ((times (plus minute duration) (literal (num 60))).correct s) (.struct_nil _ _))

private def attendeeHardFn : Val :=
  let args := Expr.var "attendeeHard"
  let attendee := Expr.structLoad args 0
  let m := Expr.structLoad args 1
  let d := Expr.structLoad args 2
  let buffer := Expr.struct [] [.structLoad attendee 3, .structLoad attendee 4]
  .recE none (some "attendeeHard")
    (.ifE (holdsRuleCall (.structLoad attendee 1) m d)
      (eventsClearCall (windowBody m d) buffer (.structLoad attendee 2))
      (.val (flag false)))

def attendeeHardCall (attendee m d : Expr) : Expr :=
  .app (.val attendeeHardFn) (.struct [] [attendee, m, d])

theorem attendeeHard_evaluates (p : Attendee) (slot : Slot) (attendee : Code (attendeeValue p))
    (minute : Code (num slot.minute)) (duration : Code (num slot.lengthMinutes)) (s : State) :
    Evaluates (attendeeHardCall attendee.expr minute.expr duration.expr) s (flag (p.hard.holds slot)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (attendee.correct s) (.struct_cons (minute.correct s)
      (.struct_cons (duration.correct s) (.struct_nil _ _))))
  let args := literal (.struct [attendeeValue p, num slot.minute, num slot.lengthMinutes])
  let person := projectCode args 0 (v := attendeeValue p) rfl
  let m := projectCode args 1 (v := num slot.minute) rfl
  let d := projectCode args 2 (v := num slot.lengthMinutes) rfl
  let rule := projectCode person 1 (v := ruleValue p.availability) rfl
  let events := projectCode person 2 (v := busyStream p.meetings) rfl
  let after := projectCode person 3 (v := num p.buffer.afterSecond) rfl
  let gap := projectCode person 4 (v := num p.buffer.gapSeconds) rfl
  let window : Code (windowValue slot) := ⟨windowBody m.expr d.expr, window_evaluates slot m d⟩
  let buffer : Code (bufferValue p.buffer) :=
    ⟨.struct [] [after.expr, gap.expr], fun s =>
      .struct_cons (after.correct s) (.struct_cons (gap.correct s) (.struct_nil _ _))⟩
  have test := holdsRule_evaluates p.availability slot rule m d s
  cases h : p.availability.holds slot
  · simp only [Attendee.hard, Rule.holds, h, Bool.false_and]
    exact .if_false (h ▸ test) (.value _ _)
  · simp only [Attendee.hard, Rule.holds, h, Bool.true_and]
    exact .if_true (h ▸ test) (eventsClear_evaluates slot p.buffer p.meetings window buffer events s)

private def attendeeState (slot : Slot) (available : Bool) : Val :=
  .struct [num slot.minute, num slot.lengthMinutes, flag available]

private def attendeeCheck (slot : Slot) (available : Bool) (attendee : Attendee) :=
  available && attendee.hard.holds slot

private def attendeeStepFn : Val :=
  let args := Expr.var "attendeeStep"
  let acc := Expr.structLoad args 0
  let m := Expr.structLoad acc 0
  let d := Expr.structLoad acc 1
  .recE none (some "attendeeStep")
    (.ifE (.structLoad acc 2)
      (.struct [] [m, d, attendeeHardCall (.structLoad args 1) m d]) acc)

private theorem attendeeStep_evaluates (slt : Slot) (available : Bool) (p : Attendee)
    (acc : Code (attendeeState slt available)) (item : Code (attendeeValue p)) (s : State) :
    Evaluates (.app (.val attendeeStepFn) (.struct [] [acc.expr, item.expr])) s
      (attendeeState slt (attendeeCheck slt available p)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [attendeeState slt available, attendeeValue p])
  let old := projectCode args 0 (v := attendeeState slt available) rfl
  let person := projectCode args 1 (v := attendeeValue p) rfl
  let m := projectCode old 0 (v := num slt.minute) rfl
  let d := projectCode old 1 (v := num slt.lengthMinutes) rfl
  let good := projectCode old 2 (v := flag available) rfl
  cases available
  · exact .if_false (good.correct s) (old.correct s)
  · exact .if_true (good.correct s) (.struct_cons (m.correct s) (.struct_cons (d.correct s)
      (.struct_cons (attendeeHard_evaluates p slt person m d s) (.struct_nil _ _))))

private def rosterHardCall (roster m d : Expr) : Expr :=
  .structLoad (foldStreamCall (.val attendeeStepFn) (.struct [] [m,d,.val (flag true)]) roster) 2

private theorem rosterHard_evaluates (ps : List Attendee) (slot : Slot) (roster : Code (rosterValue ps))
    (minute : Code (num slot.minute)) (duration : Code (num slot.lengthMinutes)) (s : State) :
    Evaluates (rosterHardCall roster.expr minute.expr duration.expr) s
      (flag ((allRules (ps.map Attendee.hard)).holds slot)) s := by
  let start : Code (attendeeState slot true) :=
    ⟨.struct [] [minute.expr, duration.expr, .val (flag true)], fun s =>
      .struct_cons (minute.correct s) (.struct_cons (duration.correct s) (.struct_cons (.value _ _) (.struct_nil _ _)))⟩
  have h (seen : Bool) (people : List Attendee) :
      people.foldl (attendeeCheck slot) seen = (seen && (allRules (people.map Attendee.hard)).holds slot) := by
    induction people generalizing seen with
    | nil => cases seen <;> rfl
    | cons p ps ih =>
      rw [List.foldl_cons, ih]
      simp [attendeeCheck, allRules, Rule.holds, Bool.and_assoc]
  let result : Code (attendeeState slot ((allRules (ps.map Attendee.hard)).holds slot)) :=
    ⟨foldStreamCall (.val attendeeStepFn) start.expr roster.expr, fun s => by
      simpa only [h, Bool.true_and] using foldStream_evaluates (attendeeState slot) attendeeValue (attendeeCheck slot)
        attendeeStepFn (attendeeStep_evaluates slot) true ps (literal attendeeStepFn) start roster s⟩
  exact (projectCode result 2 (v := flag ((allRules (ps.map Attendee.hard)).holds slot)) rfl).correct s

private def requestHardFn : Val :=
  let args := Expr.var "requestHard"
  let q := Expr.structLoad args 0
  let m := Expr.structLoad args 1
  let d := Expr.structLoad q 2
  let secs := fun x => Expr.binOp .mul x (.val (num 60))
  let no := Expr.val (flag false)
  .recE none (some "requestHard")
    (.ifE (.binOp .le (.val (num 60)) (secs d))
      (.ifE (.binOp .le (secs (.binOp .plus m d)) (secs (.structLoad q 1)))
        (.ifE (holdsRuleCall (.structLoad q 3) m d) (rosterHardCall (.structLoad q 4) m d) no) no)
      no)

def requestHardCall (q m : Expr) : Expr := .app (.val requestHardFn) (.struct [] [q,m])

theorem requestHard_evaluates (q : Request) (m : Nat) (input : Code (requestValue q))
    (minute : Code (num m)) (s : State) :
    Evaluates (requestHardCall input.expr minute.expr) s (flag (q.hard.holds ⟨m,q.duration⟩)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (input.correct s) (.struct_cons (minute.correct s) (.struct_nil _ _)))
  let args := literal (.struct [requestValue q, num m])
  let req := projectCode args 0 (v := requestValue q) rfl
  let start := projectCode args 1 (v := num m) rfl
  let length := projectCode req 2 (v := num q.duration) rfl
  let bound := projectCode req 1 (v := num q.endMinute) rfl
  let work := projectCode req 3 (v := ruleValue q.business) rfl
  let roster := projectCode req 4 (v := rosterValue q.attendees) rfl
  let slot : Slot := ⟨m,q.duration⟩
  let lengthSeconds := times length (literal (num 60))
  let finish := times (plus start length) (literal (num 60))
  let limit := times bound (literal (num 60))
  have minLength := leNat_evaluates 60 (q.duration*60) (literal (num 60)) lengthSeconds s
  have limitTest := leNat_evaluates ((m+q.duration)*60) (q.endMinute*60) finish limit s
  have workTest := holdsRule_evaluates q.business slot work start length s
  simp only [Request.hard, List.cons_append, List.nil_append, allRules, List.foldr_cons, Rule.holds, Clock.read]
  by_cases h : 60 ≤ q.duration*60
  · simp only [h, decide_true, Bool.true_and]
    apply Evaluates.if_true (by simpa only [h, decide_true] using minLength)
    by_cases hlim : (m+q.duration)*60 ≤ q.endMinute*60
    · simp only [hlim, decide_true, Bool.true_and]
      apply Evaluates.if_true (by simpa only [hlim, decide_true] using limitTest)
      cases hw : q.business.holds slot
      · simp only [slot] at hw
        simp only [Bool.false_and]
        exact .if_false (by simpa only [slot, hw] using workTest) (.value _ _)
      · simp only [slot] at hw
        simp only [Bool.true_and]
        exact .if_true (by simpa only [slot, hw] using workTest)
          (rosterHard_evaluates q.attendees slot roster start length s)
    · simp only [decide_eq_false hlim, Bool.false_and]
      exact .if_false (by simpa only [decide_eq_false hlim] using limitTest) (.value _ _)
  · simp only [decide_eq_false h, Bool.false_and]
    exact .if_false (by simpa only [decide_eq_false h] using minLength) (.value _ _)

end Scheduling
