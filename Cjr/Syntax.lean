import Std
import Cjr.FloatPrimitives
import FloatLib.Floats.Formats.BinaryInterchange.Arithmetic.Runtime
import FloatLib.Floats.Formats.BinaryInterchange.Format.Catalog
import FloatLib.Floats.Formats.BinaryInterchange.Operations.Compare.Runtime

namespace Cjr

abbrev Loc := Int
abbrev Binder := Option String
structure StackId where
  loc : Loc
  deriving DecidableEq, Repr
structure RawId where
  loc : Loc
  deriving DecidableEq, Repr
structure ObjId where
  loc : Loc
  deriving DecidableEq, Repr

/-- Exception declarations describe only the selected nominal exception fragment. -/
structure ExceptionDecl where
  name : String
  parent : String := "Exception"
  deriving Repr, BEq

structure ExceptionId where
  id : Nat
  deriving DecidableEq, Repr, BEq

structure FutureId where
  id : Nat
  deriving DecidableEq, Repr, BEq

structure MutexId where
  id : Nat
  deriving DecidableEq, Repr, BEq

inductive Ty where
  | int | float | bool | unit
  | float16 | float32 | float64
  | struct (fields : List Ty)
  | ptr (target : Ty)
  | obj (nfields : Nat)
  | fn (arg result : Ty)
  deriving Repr

inductive Lit where
  | int (n : Int) | float (n : Int) | bool (b : Bool) | unit
  /-- IEEE storage words. Literal identity preserves signed zeros and NaN payloads. -/
  | float16 (bits : BitVec 16)
  | float32 (bits : BitVec 32)
  | float64 (bits : BitVec 64)
  | ptr (l : Loc) | null | obj (o : Loc) | stack (l : Loc)
  | exception (id : ExceptionId)
  | mutex (id : MutexId)
  | future (id : FutureId)
  deriving DecidableEq, Repr
inductive BinOp where
  | plus | minus | mul | div | rem | le | eq | and | bitXor | bitAnd | refEq
  | fp (op : FPOp) (work out : FPFormat) (wideLeft wideRight : Bool)
  deriving DecidableEq, Repr

mutual
inductive Val where
  | lit (l : Lit)
  | recE (f x : Binder) (body : Expr)
  | struct (fields : List Val)
  deriving Repr, BEq
inductive Expr where
  | val (v : Val)
  | var (x : String)
  | recE (f x : Binder) (body : Expr)
  | app (fn arg : Expr)
  | letE (x : Binder) (init body : Expr)
  | varBind (x : String) (init body : Expr)
  | assign (x : String) (rhs : Expr)
  | pop (l : StackId) (body : Expr)
  | stackLoad (e : Expr)
  | stackAssign (lhs rhs : Expr)
  | stackFieldStore (lhs : Expr) (i : Nat) (rhs : Expr)
  | ifE (cond yes no : Expr)
  | whileE (cond body : Expr)
  | seq (first second : Expr)
  | binOp (op : BinOp) (lhs rhs : Expr)
  | alloc (n : Expr) | free (p : Expr) | load (p : Expr)
  | store (p value : Expr) | offset (p index : Expr)
  | struct (done : List Val) (todo : List Expr)
  | structLoad (e : Expr) (i : Nat)
  | structStore (x : String) (i : Nat) (rhs : Expr)
  | new (done : List Val) (todo : List Expr)
  | fieldLoad (e : Expr) (i : Nat)
  | fieldStore (obj : Expr) (i : Nat) (rhs : Expr)
  | exceptionNew (typeName : String)
  | throwE (operand : Expr)
  | tryE (body : Expr) (handlers : List Catch) (cleanup : Option Expr)
  | spawn (body : Expr)
  | mutexNew
  /-- A body requests synchronized acquisition with automatic release. -/
  | lockE (receiver : Expr) (body : Option Expr)
  | unlockE (receiver : Expr)
  | get (future : Expr)
  deriving Repr, BEq
inductive Catch where
  /-- An empty type list is the wildcard pattern; none omits the binding. -/
  | handler (types : List String) (binder : Binder) (body : Expr)
  deriving Repr, BEq
end

def toVal : Expr → Option Val
  | .val v => some v
  | _ => none

def binds (x : String) (b : Binder) : Bool := b == some x

/-- A single traversal implements both upstream substitutions. Immutable substitution
leaves assignment targets alone; mutable substitution rewrites them to stack operations. -/
inductive Replacement where
  | immutable (v : Val)
  | mutable (l : Loc)

def replacementExpr : Replacement → Expr
  | .immutable v => .val v
  | .mutable l => .stackLoad (.val (.lit (.stack l)))

mutual
 def substitute (x : String) (r : Replacement) : Expr → Expr
  | .val v => .val (substituteVal x r v)
  | .var y => if x == y then replacementExpr r else .var y
  | .recE f y e => .recE f y (if binds x f || binds x y then e else substitute x r e)
  | .app a b => .app (substitute x r a) (substitute x r b)
  | .letE b a e => .letE b (substitute x r a) (if binds x b then e else substitute x r e)
  | .varBind y a e => .varBind y (substitute x r a) (if x == y then e else substitute x r e)
  | .assign y e => match r with
    | .mutable l => if x == y then .stackAssign (.val (.lit (.stack l))) (substitute x r e)
                     else .assign y (substitute x r e)
    | .immutable _ => .assign y (substitute x r e)
  | .pop l e => .pop l (substitute x r e)
  | .stackLoad e => .stackLoad (substitute x r e)
  | .stackAssign a b => .stackAssign (substitute x r a) (substitute x r b)
  | .stackFieldStore a i b => .stackFieldStore (substitute x r a) i (substitute x r b)
  | .ifE a b c => .ifE (substitute x r a) (substitute x r b) (substitute x r c)
  | .whileE a b => .whileE (substitute x r a) (substitute x r b)
  | .seq a b => .seq (substitute x r a) (substitute x r b)
  | .binOp op a b => .binOp op (substitute x r a) (substitute x r b)
  | .alloc e => .alloc (substitute x r e)
  | .free e => .free (substitute x r e)
  | .load e => .load (substitute x r e)
  | .store a b => .store (substitute x r a) (substitute x r b)
  | .offset a b => .offset (substitute x r a) (substitute x r b)
  | .struct vs es => .struct (substituteVals x r vs) (substituteExprs x r es)
  | .structLoad e i => .structLoad (substitute x r e) i
  | .structStore y i e => match r with
    | .mutable l => if x == y then .stackFieldStore (.val (.lit (.stack l))) i (substitute x r e)
                     else .structStore y i (substitute x r e)
    | .immutable _ => .structStore y i (substitute x r e)
  | .new vs es => .new (substituteVals x r vs) (substituteExprs x r es)
  | .fieldLoad e i => .fieldLoad (substitute x r e) i
  | .fieldStore a i b => .fieldStore (substitute x r a) i (substitute x r b)
  | .exceptionNew name => .exceptionNew name
  | .throwE e => .throwE (substitute x r e)
  | .tryE e hs cleanup => .tryE (substitute x r e)
      (substituteCatches x r hs) (substituteCleanup x r cleanup)
  | .spawn e => .spawn (substitute x r e)
  | .mutexNew => .mutexNew
  | .lockE e body => .lockE (substitute x r e) (substituteCleanup x r body)
  | .unlockE e => .unlockE (substitute x r e)
  | .get e => .get (substitute x r e)
 termination_by structural e => e
 def substituteVal (x : String) (r : Replacement) : Val → Val
  | .lit l => .lit l
  | .recE f y e => .recE f y (if binds x f || binds x y then e else substitute x r e)
  | .struct vs => .struct (substituteVals x r vs)
 termination_by structural w => w
 def substituteVals (x : String) (r : Replacement) : List Val → List Val
  | [] => []
  | v :: vs => substituteVal x r v :: substituteVals x r vs
 termination_by structural vs => vs
 def substituteExprs (x : String) (r : Replacement) : List Expr → List Expr
  | [] => []
  | e :: es => substitute x r e :: substituteExprs x r es
 termination_by structural es => es
 def substituteCatches (x : String) (r : Replacement) : List Catch → List Catch
  | [] => []
  | .handler ts b e :: hs => .handler ts b (if binds x b then e else substitute x r e) ::
      substituteCatches x r hs
 termination_by structural hs => hs
 def substituteCleanup (x : String) (r : Replacement) : Option Expr → Option Expr
  | none => none
  | some e => some (substitute x r e)
 termination_by structural e => e
end

def subst (x : String) (v : Val) := substitute x (.immutable v)
def substVar (x : String) (l : Loc) := substitute x (.mutable l)
def substBinder (b : Binder) (v : Val) (e : Expr) : Expr :=
  match b with
  | none => e
  | some x => subst x v e

/-- The parameter is the innermost binder and shadows an identically named self binder. -/
def applyRecBody (self param : Binder) (body : Expr) (arg : Val) : Expr :=
  substBinder param arg
    (if self == param then body else substBinder self (.recE self param body) body)

/-- Unbounded two's-complement operations, using the complement encoding
`Int.negSucc n = ~n`. Lean's natural-number bit operations supply the finite bits. -/
def intXor : Int → Int → Int
  | .ofNat a, .ofNat b => .ofNat (a ^^^ b)
  | .negSucc a, .negSucc b => .ofNat (a ^^^ b)
  | .ofNat a, .negSucc b => .negSucc (a ^^^ b)
  | .negSucc a, .ofNat b => .negSucc (a ^^^ b)
def intAnd : Int → Int → Int
  | .ofNat a, .ofNat b => .ofNat (a &&& b)
  | .negSucc a, .negSucc b => .negSucc (a ||| b)
  | .ofNat a, .negSucc b => .ofNat (a - (a &&& b))
  | .negSucc a, .ofNat b => .ofNat (b - (a &&& b))

open FloatLib.Floats.Formats.BinaryInterchange in
/-- CJR floating-point arithmetic uses FloatLib's default round-to-nearest, ties-to-even
mode. Comparisons use IEEE numerical order, independently of literal identity. -/
private def floatBinOp (fmt : FloatFormat) (literal : BitVec fmt.bitWidth → Lit)
    (op : BinOp) (left right : BitVec fmt.bitWidth) : Option Val :=
  let a := Model.ofBits (fmt := fmt) left
  let b := Model.ofBits (fmt := fmt) right
  let result (v : Model fmt) := some (Val.lit (literal v.toBits))
  match op with
  | .plus => result (Model.add a b)
  | .minus => result (Model.sub a b)
  | .mul => result (Model.mul a b)
  | .div => result (Model.div a b)
  | .le => some (.lit (.bool ((Model.compare a b).any Ordering.isLE)))
  | .eq => some (.lit (.bool (Model.compare a b == some .eq)))
  | _ => none

open FloatLib.Floats.Formats.BinaryInterchange in
private def fpOperand (wide : Bool) : Val → Option FPOperand
  | .lit (.float16 b) => some (.word .binary16 b.toNat)
  | .lit (.float32 b) => some (.word .binary32 b.toNat)
  | .lit (.float64 b) => some (.word .binary64 b.toNat)
  | .lit (.int n) => some (if wide then .word .wide n.toNat else .integer n)
  | _ => none

private def fpResult (out : FPFormat) (bits : Nat) : Lit :=
  match out with
  | .binary16 => .float16 (BitVec.ofNat 16 bits)
  | .binary32 => .float32 (BitVec.ofNat 32 bits)
  | .binary64 => .float64 (BitVec.ofNat 64 bits)
  | .wide => .int bits

open FloatLib.Floats.Formats.BinaryInterchange in
def binOpEval : BinOp → Val → Val → Option Val
  | .fp op work out wideLeft wideRight, a, b => do
    let left ← fpOperand wideLeft a
    let right ← fpOperand wideRight b
    return .lit (match op.eval work out left right with
      | .inl comparison => .bool comparison
      | .inr word => fpResult out word)
  | .plus, .lit (.int a), .lit (.int b) => some (.lit (.int (a + b)))
  | .minus, .lit (.int a), .lit (.int b) => some (.lit (.int (a - b)))
  | .mul, .lit (.int a), .lit (.int b) => some (.lit (.int (a * b)))
  | .div, .lit (.int a), .lit (.int b) => if b == 0 then none else some (.lit (.int (a.tdiv b)))
  | .rem, .lit (.int a), .lit (.int b) => if b == 0 then none else some (.lit (.int (a.tmod b)))
  | .bitXor, .lit (.int a), .lit (.int b) => some (.lit (.int (intXor a b)))
  | .bitAnd, .lit (.int a), .lit (.int b) => some (.lit (.int (intAnd a b)))
  | .le, .lit (.int a), .lit (.int b) => some (.lit (.bool (a ≤ b)))
  | .eq, .lit (.int a), .lit (.int b) => some (.lit (.bool (a == b)))
  | op, .lit (.float16 a), .lit (.float16 b) => floatBinOp .binary16 .float16 op a b
  | op, .lit (.float32 a), .lit (.float32 b) => floatBinOp .binary32 .float32 op a b
  | op, .lit (.float64 a), .lit (.float64 b) => floatBinOp .binary64 .float64 op a b
  | .and, .lit (.bool a), .lit (.bool b) => some (.lit (.bool (a && b)))
  | .refEq, .lit (.exception a), .lit (.exception b) => some (.lit (.bool (a == b)))
  | .refEq, .lit (.obj a), .lit (.obj b) => some (.lit (.bool (a == b)))
  | .refEq, .lit (.mutex a), .lit (.mutex b) => some (.lit (.bool (a == b)))
  | .refEq, .lit (.future a), .lit (.future b) => some (.lit (.bool (a == b)))
  | _, _, _ => none

@[simp] theorem toVal_val (v : Val) : toVal (.val v) = some v := rfl
 theorem of_toVal {e : Expr} {v : Val} (h : toVal e = some v) : e = .val v := by
  cases e <;> simp_all [toVal]
end Cjr
