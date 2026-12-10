import Scheduling.Bytes

namespace Scheduling.ICS
open Cjr

inductive Token where
  | beginCalendar | endCalendar | beginEvent | endEvent | start (time : Nat) | stop (time : Nat)
  | metadata
  deriving DecidableEq, Repr, BEq

inductive Phase where
  | initial | calendar | emptyEvent | hasStart | hasStop | hasBoth | finished | invalid
  deriving DecidableEq, BEq, Repr, Inhabited

structure Reader where
  phase : Phase := .initial
  start : Nat := 0
  stop : Nat := 0
  recorded : List Busy := []
  deriving Repr, Inhabited

def phaseId : Phase → Nat
  | .initial => 0 | .calendar => 1 | .emptyEvent => 2 | .hasStart => 3
  | .hasStop => 4 | .hasBoth => 5 | .finished => 6 | .invalid => 7

def eventVal (b : Busy) := Val.struct [num b.start,num b.stop]
def registers (r : Reader) := Val.struct [num (phaseId r.phase),num r.start,num r.stop,cells eventVal r.recorded]

inductive Action where
  | go (phase : Phase)
  | saveStart (phase : Phase) (t : Nat)
  | saveStop (phase : Phase) (t : Nat)
  | record
  | keep
  | whenPhase (p : Phase) (yes no : Action)
  | whenOrdered (yes no : Action)

def Action.apply (r : Reader) : Action → Reader
  | .go p => { r with phase := p }
  | .saveStart p t => { r with phase := p, start := t }
  | .saveStop p t => { r with phase := p, stop := t }
  | .record => { r with phase := .calendar, recorded := ⟨r.start,r.stop⟩ :: r.recorded }
  | .keep => r
  | .whenPhase p a b => if r.phase = p then a.apply r else b.apply r
  | .whenOrdered a b => if r.start < r.stop then a.apply r else b.apply r

def invalid := Action.go .invalid

def instruction : Token → Action
  | .beginCalendar => .whenPhase .initial (.go .calendar) invalid
  | .endCalendar => .whenPhase .calendar (.go .finished) invalid
  | .beginEvent => .whenPhase .calendar (.go .emptyEvent) invalid
  | .endEvent => .whenPhase .hasBoth (.whenOrdered .record invalid) invalid
  | .start t => .whenPhase .emptyEvent (.saveStart .hasStart t)
      (.whenPhase .hasStop (.saveStart .hasBoth t) invalid)
  | .stop t => .whenPhase .emptyEvent (.saveStop .hasStop t)
      (.whenPhase .hasStart (.saveStop .hasBoth t) invalid)
  | .metadata => .whenPhase .initial invalid (.whenPhase .finished invalid .keep)

private def select {α : Type} {enc : α → Val} {p : Prop} [Decidable p] {x y : α}
    (c : Code (flag (decide p))) (a : Code (enc x)) (b : Code (enc y)) :
    Code (enc (if p then x else y)) := by
  have h := branch c a b
  have eqn : (if decide p then enc x else enc y) = enc (if p then x else y) := by
    by_cases p <;> simp [*]
  exact eqn ▸ h

private def buildRegs {p : Phase} {a b : Nat} {xs : List Busy}
    (ph : Code (num (phaseId p))) (x : Code (num a)) (y : Code (num b))
    (events : Code (cells eventVal xs)) : Code (registers ⟨p,a,b,xs⟩) :=
  ⟨.struct [] [ph.expr,x.expr,y.expr,events.expr], fun s =>
    Evaluates.struct_cons (ph.correct s) (Evaluates.struct_cons (x.correct s)
      (Evaluates.struct_cons (y.correct s) (Evaluates.struct_cons (events.correct s) (Evaluates.struct_nil _ s))))⟩

private def projection {vs : List Val} {v : Val} (r : Code (.struct vs)) (i : Nat)
    (h : vs[i]? = some v) : Code v :=
  ⟨.structLoad r.expr i, fun s => steps_trans (steps_under (.structLoadCtx i) (r.correct s))
    (Evaluates.struct_field vs h s)⟩

def Action.code (r : Reader) (input : Code (registers r)) : (a : Action) → Code (registers (a.apply r))
  | .keep => input
  | .go p => buildRegs (literal (num (phaseId p))) (projection input 1 (by rfl))
      (projection input 2 (by rfl)) (projection input 3 (by rfl))
  | .saveStart p t => buildRegs (literal (num (phaseId p))) (literal (num t))
      (projection input 2 (by rfl)) (projection input 3 (by rfl))
  | .saveStop p t => buildRegs (literal (num (phaseId p))) (projection input 1 (by rfl))
      (literal (num t)) (projection input 3 (by rfl))
  | .record => by
    let a := projection input 1 (v := num r.start) (by rfl)
    let b := projection input 2 (v := num r.stop) (by rfl)
    let event : Code (eventVal ⟨r.start,r.stop⟩) :=
      ⟨.struct [] [a.expr,b.expr], fun s =>
        Evaluates.struct_cons (a.correct s) (Evaluates.struct_cons (b.correct s) (Evaluates.struct_nil _ s))⟩
    exact buildRegs (p := .calendar) (literal (num (phaseId .calendar))) a b
      (consCode event (projection input 3 (by rfl)))
  | .whenPhase p a b => by
    have cond : Code (flag (decide (r.phase = p))) :=
      op .eq (projection input 0 (v := num (phaseId r.phase)) (by rfl)) (literal (num (phaseId p)))
        (by cases r with | mk q _ _ _ => cases p <;> cases q <;> rfl)
    exact select cond (a.code r input) (b.code r input)
  | .whenOrdered a b => by
    have cond := leq (plus (projection input 1 (v := num r.start) (by rfl)) (literal (num 1)))
      (projection input 2 (v := num r.stop) (by rfl))
    apply select _ (a.code r input) (b.code r input)
    have eqn : ((↑(r.start+1 : Nat) : Int) ≤ ↑r.stop) = (r.start < r.stop) := propext (by omega)
    simpa only [eqn] using cond

def advance (r : Reader) (t : Token) := (instruction t).apply r

/-- Interpret one instruction at a time to keep the working expression small.
All branches inspect CJR registers, including both time endpoints. -/
def parseCode (r : Reader) (c : Code (registers r)) :
    (ts : List Token) → Code (registers (ts.foldl advance r))
  | [] => c
  | t :: ts => parseCode (advance r t) (evaluated ((instruction t).code r c)) ts

private def unpackEvent : Val → Option Busy
  | .struct [a,b] => return ⟨← readNum a, ← readNum b⟩
  | _ => none

def unpack : Val → Option (List Busy)
  | .struct [.lit (.int 6),_,_,xs] => (decodeCells unpackEvent xs).map List.reverse
  | _ => none

def readTokens (ts : List Token) : Option (List Busy) :=
  unpack (interpret (parseCode {} (literal (registers {})) ts))

theorem readTokens_correct (ts : List Token) :
    let r := ts.foldl advance {}
    readTokens ts = if r.phase = .finished then some r.recorded.reverse else none := by
  unfold readTokens
  rw [interpret_correct]
  generalize ts.foldl advance {} = r
  cases r with
  | mk p x y xs =>
    cases p <;> first | rfl | simp [registers,unpack,phaseId,decode_cells (enc := eventVal)
      (dec := unpackEvent) (fun a => by cases a; rfl)]

end Scheduling.ICS
