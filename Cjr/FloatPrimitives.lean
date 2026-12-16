import FloatLib.Floats.Formats.BinaryInterchange.Transcendentals.Recommended.Runtime
import FloatLib.Floats.Formats.BinaryInterchange.Algebraic.Directed.Runtime
import FloatLib.Floats.Formats.BinaryInterchange.Arithmetic.Runtime
import FloatLib.Floats.Formats.BinaryInterchange.Conversion.Cast.Runtime
import FloatLib.Floats.Formats.BinaryInterchange.Operations.Compare.Runtime
import FloatLib.Floats.Formats.BinaryInterchange.Format.Catalog

namespace Cjr

open FloatLib.Floats.Formats.BinaryInterchange

/-- Formats used by explicit floating-point primitive calls. The wide format uses a
canonical sign/exponent/fraction word, with binary80's explicit leading bit omitted. -/
inductive FPFormat where
  | binary16 | binary32 | binary64 | wide
  deriving BEq, DecidableEq, Repr

def FPFormat.format : FPFormat → FloatFormat
  | .binary16 => .binary16
  | .binary32 => .binary32
  | .binary64 => .binary64
  | .wide => .ieee 15 63

inductive FPOp where
  | neg | abs | sqrt | exp | exp2 | expm1 | log | log1p
  | sin | cos | tan | atan | acos | tanh
  | plus | minus | mul | div | pow | min | max | copySign | atan2 | hypot
  | lt | le | eq | ne | ge | gt | cast
  deriving BEq, DecidableEq, Repr

inductive FPOperand where
  | integer (n : Int)
  | word (format : FPFormat) (bits : Nat)

def FPOperand.lift (f : FloatFormat) : FPOperand → Model f
  | .integer n => Model.roundRat f (n < 0) n.natAbs 1
  | .word g bits => Model.cast g.format f (Model.ofNatBits bits)

private def FPOp.relation (op : FPOp) (order : Option Ordering) : Option Bool :=
  match op with
  | .lt => some (order == some .lt)
  | .le => some (order.any Ordering.isLE)
  | .eq => some (order == some .eq)
  | .ne => some (order != some .eq)
  | .ge => some (order.any Ordering.isGE)
  | .gt => some (order == some .gt)
  | _ => none

open Model.Transcendentals.CorrectlyRounded in
private def FPOp.rounded (op : FPOp) (a b : Model f) : Model f :=
  let unary (u : UnaryFunction) := (u.apply a).value
  match op with
  | .neg => Model.ofNatBits (a.toNatBits ^^^ (2 ^ (f.bitWidth - 1)))
  | .abs => Model.ofNatBits (a.toNatBits % (2 ^ (f.bitWidth - 1)))
  | .sqrt => Model.sqrt a
  | .exp => unary .exp
  | .exp2 => unary (.recommended .exp2)
  | .expm1 => unary .expm1
  | .log => unary .log
  | .log1p => unary .logp1
  | .sin => unary (.recommended .sin)
  | .cos => unary (.recommended .cos)
  | .tan => unary (.recommended .tan)
  | .atan => unary (.recommended .atan)
  | .acos => unary (.recommended .acos)
  | .tanh => unary (.recommended .tanh)
  | .plus => Model.add a b
  | .minus => Model.sub a b
  | .mul => Model.mul a b
  | .div => Model.div a b
  | .pow => (Model.Transcendentals.CorrectlyRounded.pow a b).value
  | .min => Model.Internal.Value.minimumNumber a b
  | .max => Model.Internal.Value.maximumNumber a b
  | .copySign =>
    let sign := 2 ^ (f.bitWidth - 1)
    Model.ofNatBits (a.toNatBits % sign + b.toNatBits / sign * sign)
  | .atan2 => (Model.Transcendentals.CorrectlyRounded.atan2 a b).value
  | .hypot => (Model.Algebraic.Directed.hypot a b).value
  | _ => a

/-- The working format is explicit. A wider result is rounded to the destination
format after the operation. -/
def FPOp.eval (op : FPOp) (work out : FPFormat) (left right : FPOperand) : Bool ⊕ Nat :=
  let a := left.lift work.format
  let b := right.lift work.format
  match op.relation (Model.compare a b) with
  | some result => .inl result
  | none =>
    let result := op.rounded a b
    .inr ((if work == out then result.toNatBits else
      (Model.cast work.format out.format result).toNatBits))

end Cjr
