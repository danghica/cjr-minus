import Cjr.Execution
import Cjr.Cangjie.Emit

namespace LogSummary
open Cjr

def literal (n : Int) : Expr := .val (.lit (.int n))

/-- These are the filename dates as ordered YYYYMMDD integers. -/
structure Period where
  label : String
  first : Int
  last : Int

def periods : List Period :=
  [⟨"today", 20250812, 20250812⟩,
   ⟨"last_7_days", 20250806, 20250812⟩,
   ⟨"last_30_days", 20250714, 20250812⟩,
   ⟨"month_to_date", 20250801, 20250812⟩,
   ⟨"total", 0, 99991231⟩]

def packToken (bs : List UInt8) : Int := bs.foldl (fun acc b => acc * 256 + b.toNat) 0
def severities : List (String × Int) :=
  ["ERROR", "WARNING", "INFO"].map fun name => (name, packToken name.toUTF8.data.toList)

def csvRows := periods.flatMap fun p => severities.map fun (name, code) => (p, name, code)

theorem csv_layout : csvRows.map (fun (p, severity, _) => (p.label, severity)) =
    [("today", "ERROR"), ("today", "WARNING"), ("today", "INFO"),
     ("last_7_days", "ERROR"), ("last_7_days", "WARNING"), ("last_7_days", "INFO"),
     ("last_30_days", "ERROR"), ("last_30_days", "WARNING"), ("last_30_days", "INFO"),
     ("month_to_date", "ERROR"), ("month_to_date", "WARNING"), ("month_to_date", "INFO"),
     ("total", "ERROR"), ("total", "WARNING"), ("total", "INFO")] := by rfl

structure Event where
  day : Int
  severity : Int

def qualifies (first last target : Int) (event : Event) : Bool :=
  event.severity == target && decide (first ≤ event.day) && decide (event.day ≤ last)

def expected (first last target : Int) (events : List Event) : Int :=
  (events.filter (qualifies first last target)).length

private def update (count day level first last target : Expr) : Expr :=
  .ifE (.binOp .eq level target)
    (.ifE (.binOp .le first day)
      (.ifE (.binOp .le day last) (.binOp .plus count (literal 1)) count) count) count

theorem update_correct (count first last target : Int) (event : Event) (s : State)
    {c d l a z t : Expr}
    (hc : Evaluates c s (.lit (.int count)) s)
    (hd : Evaluates d s (.lit (.int event.day)) s)
    (hlv : Evaluates l s (.lit (.int event.severity)) s)
    (ha : Evaluates a s (.lit (.int first)) s)
    (hz : Evaluates z s (.lit (.int last)) s)
    (ht : Evaluates t s (.lit (.int target)) s) :
    Evaluates (update c d l a z t) s
      (.lit (.int (count + if qualifies first last target event then 1 else 0))) s := by
  by_cases he : event.severity = target
  · apply Evaluates.if_true (Evaluates.binop hlv ht (by simp [binOpEval, he]))
    by_cases hl : first ≤ event.day
    · apply Evaluates.if_true (Evaluates.binop ha hd (by simp [binOpEval, hl]))
      by_cases hr : event.day ≤ last
      · simp [qualifies, he, hl, hr]
        exact .if_true (.binop hd hz (by simp [binOpEval, hr]))
          (.binop hc (.value _ _) rfl)
      · simp [qualifies, he, hl, hr]
        exact .if_false (.binop hd hz (by simp [binOpEval, hr])) hc
    · simp [qualifies, he, hl]
      exact .if_false (.binop ha hd (by simp [binOpEval, hl])) hc
  · simp [qualifies, he]
    exact .if_false (.binop hlv ht (by simp [binOpEval, he])) hc

private def arg (i : Nat) : Expr := .structLoad (.var "args") i
def updateFunction : Cjr.Cangjie.Fn := {
  name := "countLogEvent", arg := some "args", tys := ["LogCountArgs"], ret := "Int64",
  body := update (arg 0) (arg 1) (arg 2) (arg 3) (arg 4) (arg 5)
}

def program : Cjr.Cangjie.Prog := {
  structs := [⟨"LogCountArgs", ["count", "day", "severity", "first", "last", "target"].map
    fun name => (name, "Int64")⟩],
  fns := [updateFunction], main := .val (.lit .unit)
}

def invocation (count : Expr) (first last target : Int) (e : Event) : Expr :=
  .app (.val (.recE none (some "args") updateFunction.body))
    (.struct [] [count, literal e.day, literal e.severity, literal first, literal last, literal target])

theorem emitted_update (count first last target : Int) (e : Event) (s : State)
    {input : Expr} (h : Evaluates input s (.lit (.int count)) s) :
    Evaluates (invocation input first last target e) s
      (.lit (.int (count + if qualifies first last target e then 1 else 0))) s := by
  let vs := [count, e.day, e.severity, first, last, target].map (fun i => Val.lit (.int i))
  have hv : Evaluates (.struct [] [input, literal e.day, literal e.severity,
      literal first, literal last, literal target]) s (.struct vs) s :=
    .struct_cons h (.struct_cons (.value _ _) (.struct_cons (.value _ _)
      (.struct_cons (.value _ _) (.struct_cons (.value _ _) (.struct_cons (.value _ _)
        (.struct_nil _ _))))))
  apply Evaluates.app (.value _ _) hv
  change Evaluates (update (.structLoad (.val (.struct vs)) 0) (.structLoad (.val (.struct vs)) 1)
    (.structLoad (.val (.struct vs)) 2) (.structLoad (.val (.struct vs)) 3)
    (.structLoad (.val (.struct vs)) 4) (.structLoad (.val (.struct vs)) 5)) _ _ _
  exact update_correct count first last target e s
    (.struct_field vs (i := 0) rfl s) (.struct_field vs (i := 1) rfl s)
    (.struct_field vs (i := 2) rfl s) (.struct_field vs (i := 3) rfl s)
    (.struct_field vs (i := 4) rfl s) (.struct_field vs (i := 5) rfl s)

def scan (first last target : Int) (start : Expr) (events : List Event) : Expr :=
  events.foldl (fun acc event => invocation acc first last target event) start

theorem scan_correct (first last target : Int) (events : List Event) (s : State)
    {start : Expr} {count : Int} (h : Evaluates start s (.lit (.int count)) s) :
    Evaluates (scan first last target start events) s
      (.lit (.int (count + expected first last target events))) s := by
  induction events generalizing start count with
  | nil => simpa [scan, expected] using h
  | cons e rest ih =>
    have step := emitted_update count first last target e s h
    have tail := ih step
    have total : (count + if qualifies first last target e then 1 else 0) +
        expected first last target rest = count + expected first last target (e :: rest) := by
      by_cases he : qualifies first last target e <;> simp [expected, he] <;> omega
    rw [total] at tail
    exact tail

end LogSummary
