import Cjr.Execution
import Cjr.Cangjie.Emit

namespace RecoverSQLite
open Cjr

def lit (n : Int) : Expr := .val (.lit (.int n))
def yes := Val.lit (.bool true)

/-- One-byte SQLite serial types used by the surviving leaf page. -/
def numBytes (serial : Int) : Int :=
  if serial = 1 then 1 else if serial = 7 then 8 else if serial = 8 ∨ serial = 9 then 0 else -1

def wordBytes (serial : Int) : Int := (serial - 13).tdiv 2

structure CellHeader where
  capacity : Int
  payload : Int
  rowid : Int
  headerSize : Int
  firstSerial : Int
  wordSerial : Int
  numberSerial : Int

def CellHeader.fields (h : CellHeader) : List Val :=
  [h.capacity, h.payload, h.rowid, h.headerSize, h.firstSerial, h.wordSerial, h.numberSerial].map
    fun i => .lit (.int i)

/-- The cell header uses short varints and stores both fields locally. -/
def valid (h : CellHeader) : Bool :=
  decide (h.payload ≤ 127) && decide (h.rowid ≤ 127) && (h.headerSize == 4) && (h.firstSerial == 0) &&
  decide (13 ≤ h.wordSerial) && decide (h.wordSerial ≤ 127) && (h.wordSerial.tmod 2 == 1) &&
  decide (0 ≤ numBytes h.numberSerial) && (h.payload == 4 + wordBytes h.wordSerial + numBytes h.numberSerial) &&
  decide (2 + h.payload ≤ h.capacity)

def textLength (h : CellHeader) : Int := if valid h then wordBytes h.wordSerial else -1

private def numberWidth (e : Expr) : Expr :=
  .ifE (.binOp .eq e (lit 1)) (lit 1)
    (.ifE (.binOp .eq e (lit 7)) (lit 8)
      (.ifE (.binOp .eq e (lit 8)) (lit 0) (.ifE (.binOp .eq e (lit 9)) (lit 0) (lit (-1)))))

private theorem width_correct {s : State} {e : Expr} (n : Int) (h : Evaluates e s (.lit (.int n)) s) :
    Evaluates (numberWidth e) s (.lit (.int (numBytes n))) s := by
  by_cases h1 : n = 1
  · exact .if_true (.binop h (.value _ _) (by simp [binOpEval, h1]))
      (by simpa [numBytes, h1] using Evaluates.value (.lit (.int 1)) s)
  · apply Evaluates.if_false (.binop h (.value _ _) (by simp [binOpEval, h1]))
    by_cases h7 : n = 7
    · exact .if_true (.binop h (.value _ _) (by simp [binOpEval, h7]))
        (by simpa [numBytes, h1, h7] using Evaluates.value (.lit (.int 8)) s)
    · apply Evaluates.if_false (.binop h (.value _ _) (by simp [binOpEval, h7]))
      by_cases h8 : n = 8
      · exact .if_true (.binop h (.value _ _) (by simp [binOpEval, h8]))
          (by simpa [numBytes, h1, h7, h8] using Evaluates.value (.lit (.int 0)) s)
      · apply Evaluates.if_false (.binop h (.value _ _) (by simp [binOpEval, h8]))
        by_cases h9 : n = 9
        · exact .if_true (.binop h (.value _ _) (by simp [binOpEval, h9]))
            (by simpa [numBytes, h1, h7, h8, h9] using Evaluates.value (.lit (.int 0)) s)
        · exact .if_false (.binop h (.value _ _) (by simp [binOpEval, h9]))
            (by simpa [numBytes, h1, h7, h8, h9] using Evaluates.value (.lit (.int (-1))) s)

def guard (args : Expr) : Expr :=
  let field := Expr.structLoad args
  let width := numberWidth (field 6)
  let word := .binOp .div (.binOp .minus (field 5) (lit 13)) (lit 2)
  let conditions := [
    Expr.binOp .le (field 1) (lit 127), Expr.binOp .le (field 2) (lit 127),
    Expr.binOp .eq (field 3) (lit 4), Expr.binOp .eq (field 4) (lit 0),
    Expr.binOp .le (lit 13) (field 5), Expr.binOp .le (field 5) (lit 127),
    Expr.binOp .eq (.binOp .rem (field 5) (lit 2)) (lit 1),
    Expr.binOp .le (lit 0) width,
    Expr.binOp .eq (field 1) (.binOp .plus (.binOp .plus (lit 4) word) width),
    Expr.binOp .le (.binOp .plus (lit 2) (field 1)) (field 0)]
  conditions.foldl (Expr.binOp .and) (.val yes)

def work (args : Expr) : Expr :=
  .ifE (guard args) (.binOp .div (.binOp .minus (.structLoad args 5) (lit 13)) (lit 2)) (lit (-1))

private theorem andEval {a b : Expr} {x y : Bool} {s : State}
    (ha : Evaluates a s (.lit (.bool x)) s) (hb : Evaluates b s (.lit (.bool y)) s) :
    Evaluates (.binOp .and a b) s (.lit (.bool (x && y))) s :=
  .binop ha hb rfl

private theorem eqEval {a b : Expr} {x y : Int} {s : State}
    (ha : Evaluates a s (.lit (.int x)) s) (hb : Evaluates b s (.lit (.int y)) s) :
    Evaluates (.binOp .eq a b) s (.lit (.bool (x == y))) s :=
  .binop ha hb rfl

private theorem leEval {a b : Expr} {x y : Int} {s : State}
    (ha : Evaluates a s (.lit (.int x)) s) (hb : Evaluates b s (.lit (.int y)) s) :
    Evaluates (.binOp .le a b) s (.lit (.bool (decide (x ≤ y)))) s :=
  .binop ha hb rfl

private theorem plusEval {a b : Expr} {x y : Int} {s : State}
    (ha : Evaluates a s (.lit (.int x)) s) (hb : Evaluates b s (.lit (.int y)) s) :
    Evaluates (.binOp .plus a b) s (.lit (.int (x+y))) s :=
  .binop ha hb rfl

def cellFunction : Cjr.Cangjie.Fn := {
  name := "validatedWordLength", arg := some "args", tys := ["CellHeader"], ret := "Int64", body := work (.var "args")
}

def program : Cjr.Cangjie.Prog := {
  structs := [⟨"CellHeader", ["capacity", "payload", "rowid", "headerSize", "firstSerial", "wordSerial", "numberSerial"].map
    fun name => (name, "Int64")⟩], fns := [cellFunction], main := .val (.lit .unit)
}

theorem validated_cell_layout (h : CellHeader) (s : State) :
    Evaluates (.app (.val (.recE none (some "args") cellFunction.body)) (.val (.struct h.fields)))
      s (.lit (.int (textLength h))) s := by
  apply Evaluates.app (.value _ _) (.value _ _)
  let a := Expr.val (.struct h.fields)
  change Evaluates (work a) _ _ _
  let f0 := Evaluates.struct_field h.fields (i := 0) (by rfl : h.fields[0]? = some (.lit (.int h.capacity))) s
  let f1 := Evaluates.struct_field h.fields (i := 1) (by rfl : h.fields[1]? = some (.lit (.int h.payload))) s
  let f2 := Evaluates.struct_field h.fields (i := 2) (by rfl : h.fields[2]? = some (.lit (.int h.rowid))) s
  let f3 := Evaluates.struct_field h.fields (i := 3) (by rfl : h.fields[3]? = some (.lit (.int h.headerSize))) s
  let f4 := Evaluates.struct_field h.fields (i := 4) (by rfl : h.fields[4]? = some (.lit (.int h.firstSerial))) s
  let f5 := Evaluates.struct_field h.fields (i := 5) (by rfl : h.fields[5]? = some (.lit (.int h.wordSerial))) s
  let f6 := Evaluates.struct_field h.fields (i := 6) (by rfl : h.fields[6]? = some (.lit (.int h.numberSerial))) s
  have w := width_correct h.numberSerial f6
  have hs : Evaluates (.binOp .minus (.structLoad a 5) (lit 13)) s (.lit (.int (h.wordSerial-13))) s :=
    .binop f5 (.value _ _) rfl
  have t : Evaluates (.binOp .div (.binOp .minus (.structLoad a 5) (lit 13)) (lit 2))
      s (.lit (.int (wordBytes h.wordSerial))) s := .binop hs (.value _ _) rfl
  have m : Evaluates (.binOp .rem (.structLoad a 5) (lit 2)) s (.lit (.int (h.wordSerial.tmod 2))) s :=
    .binop f5 (.value _ _) rfl
  have c1 := andEval (Evaluates.value yes s) (leEval f1 (Evaluates.value (.lit (.int 127)) s))
  have c2 := andEval c1 (leEval f2 (Evaluates.value (.lit (.int 127)) s))
  have c3 := andEval c2 (eqEval f3 (Evaluates.value (.lit (.int 4)) s))
  have c4 := andEval c3 (eqEval f4 (Evaluates.value (.lit (.int 0)) s))
  have c5 := andEval c4 (leEval (Evaluates.value (.lit (.int 13)) s) f5)
  have c6 := andEval c5 (leEval f5 (Evaluates.value (.lit (.int 127)) s))
  have c7 := andEval c6 (eqEval m (Evaluates.value (.lit (.int 1)) s))
  have c8 := andEval c7 (leEval (Evaluates.value (.lit (.int 0)) s) w)
  have c9 := andEval c8 (eqEval f1 (plusEval (plusEval (Evaluates.value (.lit (.int 4)) s) t) w))
  have c10 := andEval c9 (leEval (plusEval (Evaluates.value (.lit (.int 2)) s) f1) f0)
  have c : Evaluates (guard a) s (.lit (.bool (valid h))) s := by
    simpa only [guard, List.foldl_cons, List.foldl_nil, valid, Bool.true_and, Bool.and_assoc] using c10
  unfold work textLength
  cases hc : valid h
  · exact .if_false (hc ▸ c) (.value _ _)
  · exact .if_true (hc ▸ c) t

theorem accepted_payload_is_in_bounds (h : CellHeader) (ok : valid h = true) :
    2 + h.payload ≤ h.capacity := by
  simp [valid] at ok
  exact ok.2

theorem accepted_field_fits (h : CellHeader) (ok : valid h = true) :
    6 + wordBytes h.wordSerial ≤ h.capacity := by
  have fit := accepted_payload_is_in_bounds h ok
  simp [valid] at ok
  have width := ok.1.1.2
  have bytes := ok.1.2
  omega

end RecoverSQLite
