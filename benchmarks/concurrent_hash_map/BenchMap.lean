import Cjr.Concurrent.Examples.ConcurrentHashMap

open Cjr Cjr.Concurrent Cjr.Concurrent.Examples
open Cjr.Exceptions.Examples (int initial)

namespace BenchMap

private def table := Expr.var "table"
private def index := Expr.var "i"

private def number (option : Expr) : Expr :=
  .letE (some "result") option
    (.ifE (.structLoad (.var "result") 0) (.structLoad (.var "result") 1) (int 0))

-- Keep the loop inside the object language. The size of the input term is
-- independent of n, and every iteration executes real map operations.
private def sum (n : Nat) (body : Expr) : Expr :=
  .app (.recE (some "loop") (some "i")
    (.ifE (.binOp .le (int n) index) (int 0)
      (.binOp .plus body (.app (.var "loop") (.binOp .plus index (int 1)))))) (int 0)

private def write (key first : Int) (n : Nat) : Expr :=
  sum n (number (ConcurrentHashMap.add table (int key)
    (.binOp .plus (int first) (.binOp .mul (int 2) index))))

private def workload (name : String) (n : Nat) : Expr :=
  let read := fun key => number (ConcurrentHashMap.get table key)
  let total : Expr :=
    if name == "lookup" then
      .seq (ConcurrentHashMap.add table (int 0) (int 7))
        (sum n (read (.binOp .rem index (int 2))))
    else if name == "grow" then
      let value := Expr.binOp .plus index (int 1)
      .binOp .plus (sum n (number (ConcurrentHashMap.add table index value)))
        (sum n (.binOp .mul value (read index)))
    else
      let other := if name == "hot" then 0 else 1
      let left := write 0 1 n
      let right := write other 2 n
      let both := if name == "serial" then Expr.binOp .plus left right else
        bindFuture "left" left (bindFuture "right" right
          (.binOp .plus (getVar "left") (getVar "right")))
      let first := Expr.binOp .plus both (read (int 0))
      if other == 0 then first else .binOp .plus first (read (int other))
  .letE (some "table") (ConcurrentHashMap.newMap 16 16)
    (.struct [] [total, ConcurrentHashMap.size table])

-- Mirror runTrace's scheduler and termination conditions while omitting
-- event history and the race detector. Reject any incomplete execution.
private def ordinary : Nat → ThreadId → World → Option Val
  | 0, _, w => match mainResult w with
    | some (.returned v) => some v
    | _ => none
  | fuel+1, previous, w => match mainResult w with
    | some (.returned v) => some v
    | some (.raised _) => none
    | none => do
      let choices := enabled w
      guard (!choices.isEmpty)
      let tid := roundRobin previous choices
      guard (choices.contains tid && (invalidAccess w tid).isNone)
      ordinary fuel tid (← step tid w)

@[noinline] private def execute (checked : Bool) (e : Expr) (fuel : Nat) : IO (Int × Int) := do
  let result : Option Val ← if checked then
      match Concurrent.run fuel e initial with
      | .done v _ => pure (some v)
      | .diagnostic reason _ => throw (IO.userError s!"diagnostic {repr reason}")
      | _ => throw (IO.userError "checked execution did not finish")
    else
      unless Exceptions.validDeclarations initial.exceptionTypes && (Captures.check e).isEmpty do
        throw (IO.userError "invalid program")
      pure (ordinary fuel ⟨0⟩ (start e initial))
  let some (.struct [.lit (.int total), .lit (.int count)]) := result
    | throw (IO.userError "incomplete execution or unexpected result")
  return (total, count)

def measure (checked : Bool) (name : String) (n batch samples : Nat) : IO Unit := do
  let e := workload name n
  let fuel := 5000 + 5000 * n
  let expected ← execute checked e fuel
  for sample in [0:samples+1] do
    let start ← IO.monoNanosNow
    for _ in [0:batch] do
      unless (← execute checked e fuel) == expected do
        throw (IO.userError "inconsistent map result")
    let ns := (← IO.monoNanosNow) - start
    if sample > 0 then IO.println s!"{ns},{expected.1},{expected.2}"

end BenchMap

def main (args : List String) : IO Unit := do
  let [mode, name, n, batch, samples] := args
    | throw (IO.userError "expected mode, workload, n, batch and samples")
  unless ["ordinary", "checked"].contains mode &&
      ["lookup", "grow", "serial", "split", "hot"].contains name do
    throw (IO.userError "unknown mode or workload")
  BenchMap.measure (mode == "checked") name n.toNat! batch.toNat! samples.toNat!
