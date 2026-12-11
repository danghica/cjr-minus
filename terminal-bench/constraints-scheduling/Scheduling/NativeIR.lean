import Scheduling.RuntimeApplication
import Std.Data.HashMap

namespace Scheduling.NativeIR
open Cjr

/-- An ordered graph for the pure CJR fragment. Rows refer only to earlier rows.
The exporter rejects constructors outside the fragment the native evaluator handles. -/
private structure Graph where
  rows : Array String := #[]
  index : Std.HashMap String Nat := {}

private abbrev Emit := StateT Graph (Except String)

private def row (opcode : String) (args : List String) : Emit Nat := do
  let g ← get
  let line := String.intercalate " " (opcode :: args)
  if let some i := g.index[line]? then return i
  let i := g.rows.size
  set ({rows := g.rows.push line, index := g.index.insert line i} : Graph)
  return i

private def nameToken (name : String) : Emit String :=
  if !name.isEmpty && name.toList.all (fun c => c.isAlphanum || c == '_') then
    pure name
  else throw s!"unsupported CJR binding name {name}"

private def binderToken : Binder → Emit String
  | none => pure "-"
  | some x => nameToken x

private def operation : BinOp → Except String String
  | .plus => pure "+"
  | .minus => pure "-"
  | .mul => pure "*"
  | .div => pure "/"
  | .rem => pure "%"
  | .le => pure "<="
  | .eq => pure "=="
  | .and => pure "&&"
  | .bitXor => pure "^"
  | .bitAnd => pure "&"
  | .refEq => throw "native scheduler encountered reference equality"

-- Byte streams and the Gregorian table are deep chains of CJR records.
private def collectStream (v : Val) (reversed : List Val) : List Val × Val :=
  match v with
  | .struct [.lit (.int 1), item, tail] => collectStream tail (item :: reversed)
  | _ => (reversed, v)
termination_by structural v

mutual
private partial def val (v : Val) : Emit Nat := do
  match v with
  | .lit (.int n) => row "int" [toString n]
  | .lit (.bool b) => row "bool" [if b then "1" else "0"]
  | .lit .unit => row "unit" []
  | .lit _ => throw "native scheduler encountered a non-pure literal"
  | .struct [.lit (.int 1), item, tail] =>
    let (items, base) := collectStream tail [item]
    let one ← row "int" ["1"]
    items.foldlM (fun next field => do
      let head ← val field
      row "record" [toString one, toString head, toString next]) (← val base)
  | .struct values => row "record" ((← values.mapM val).map toString)
  | .recE f x body => closure f x body

private partial def closure (f x : Binder) (body : Expr) : Emit Nat := do
  if f.isSome && f == x then
    throw "native scheduler encountered a shared self and argument binder"
  row "fn" [← binderToken f, ← binderToken x, toString (← expr body)]

private partial def expr (e : Expr) : Emit Nat := do
  match e with
  | .val v => val v
  | .var x => row "var" [← nameToken x]
  | .recE f x body => closure f x body
  | .app f x => row "app" [toString (← expr f), toString (← expr x)]
  | .letE x a b => row "let" [← binderToken x, toString (← expr a), toString (← expr b)]
  | .ifE p a b => row "if" [toString (← expr p), toString (← expr a), toString (← expr b)]
  | .binOp op a b =>
    row "bin" [← liftM (operation op), toString (← expr a), toString (← expr b)]
  | .struct done rest => row "struct" (((← done.mapM val) ++ (← rest.mapM expr)).map toString)
  | .structLoad e i => row "get" [toString (← expr e), toString i]
  | _ => throw "native scheduler encountered a CJR expression outside the pure fragment"
end

private def encode (build : Emit Nat) : Except String String := do
  let (root, g) ← build.run {}
  return String.intercalate "\n" (toString root :: g.rows.toList)

def program : Except String String :=
  encode (expr (standaloneSchedule (.var "request") (.var "calendars") (.var "envelope")))

def inputs (q : Request) (files : List ByteArray) (env : Envelope) : Except String String :=
  encode (val (.struct [requestValue q, ICS.lineStream (files.map unpackBytes), envelopeValue env]))

end Scheduling.NativeIR
