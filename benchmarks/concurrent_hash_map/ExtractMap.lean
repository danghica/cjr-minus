import Cjr.Concurrent.Examples.ConcurrentHashMap
import Cjr.Cangjie.Printer

/-! A monomorphic backend for the map benchmark. Input is the executable
Cjr− syntax, before substitutions. No map operation is supplied by the host.
The target runs the same Cangjie client as the standard library. -/
open Cjr Cjr.Cangjie
open Cjr.Concurrent.Examples.ConcurrentHashMap

namespace ExtractMap

-- Recognize the complete allocate / fill / return idiom. Array's initializer
-- creates each mutex and bucket separately, in increasing index order.
private def arrayInit : Expr → Option (Expr × Expr)
  | .app (.recE none (some "arrayArgs")
      (.letE (some "arrayBase") (.alloc (.structLoad (.var "arrayArgs") 0))
        (.seq (.app (.recE (some "fillArray") (some "fillIndex")
          (.ifE (.binOp .le (.structLoad (.var "arrayArgs") 0) (.var "fillIndex")) (.val (.lit .unit))
            (.seq (.store (.offset (.var "arrayBase") (.var "fillIndex"))
                    (.app (.structLoad (.var "arrayArgs") 1) (.val (.lit .unit))))
                  (.app (.var "fillArray")
                    (.binOp .plus (.var "fillIndex") (.val (.lit (.int 1))))))))
          (.val (.lit (.int 0)))) (.var "arrayBase"))))
      (.struct [] [length, .recE none none make]) => some (length, make)
  | _ => none

private def signature : String → Except String (String × String)
  | "findEntry" => pure ("?Node", "Choice")
  | "editChain" => pure ("?Node", "(?Node, Choice, Choice, Int64)")
  | "filterBucket" => pure ("?Node", "?Node")
  | "finishMigration" | "lockStripes" => pure ("Int64", "Unit")
  | "nextBucket" => pure ("Unit", "(Bool, KeyPair)")
  | f => throw s!"unknown recursive function {f}"

private def project (e : Expr) (source : String) (i : Nat) : Except String String := do
  if let .var x := e then
    if ["node", "sourceNode", "scan", "cursorChain"].contains x then
      if i == 0 then return source ++ ".isSome()"
      let some field := ["hash", "key", "value", "tail"][i-1]?
        | throw s!"unknown chain field {i}"
      return source ++ ".getOrThrow()." ++ field
  return source ++ "[" ++ toString i ++ "]"

-- Turn a sequence used as an operand into a Cangjie expression. Blocks,
-- branches and local functions can instead contain its statements directly.
private def statements : Expr → Bool
  | .letE .. | .seq .. | .app (.recE ..) _ => true
  | _ => false

private partial def render (cursor : Bool) (ind : String) (e : Expr)
    (value : Bool := false) : Except String String := do
  let deeper := ind ++ "    "
  let arg := fun x => render cursor ind x true
  let block := fun x => render cursor deeper x false
  if let some (length, make) := arrayInit e then
    let elem ← match make with
      | .mutexNew => pure "Mutex"
      | .new [] [_, _] => pure "Bucket"
      | _ => throw "unknown array element type"
    return "Array<" ++ elem ++ ">(" ++ (← arg length) ++ ", { _ => " ++ (← arg make) ++ " })"
  if value && statements e then
    return lam ind (← block e)
  match e with
  | .val (.lit l) =>
    match l with
    | .int _ | .bool _ | .unit => return lit l
    | _ => throw "unsupported literal"
  | .var x => return if x == "receiver" then "this" else sanitize x
  | .mutexNew => return "Mutex()"
  | .binOp op a b =>
    return paren ((← arg a) ++ sym op ++ (← arg b))
  | .letE (some x) a b | .app (.recE none (some x) b) a =>
    return "let " ++ sanitize x ++ " = " ++ (← arg a) ++ nl ++ ind ++ (← render cursor ind b)
  | .seq a b =>
    return (← render cursor ind a) ++ nl ++ ind ++ (← render cursor ind b)
  | .ifE c yes no =>
    return "if (" ++ (← arg c) ++ ") {\n" ++ deeper ++ (← block yes) ++ nl ++ ind ++
      "} else {\n" ++ deeper ++ (← block no) ++ nl ++ ind ++ "}"
  | .lockE m (some body) =>
    return "synchronized(" ++ (← arg m) ++ ") {\n" ++ deeper ++ (← block body) ++ nl ++ ind ++ "}"
  | .load (.offset base i) => return (← arg base) ++ "[" ++ (← arg i) ++ "]"
  | .new [] fields =>
    let cls ← match fields.length with
      | 2 => pure "Bucket"
      | 3 => pure "Cursor"
      | 7 => pure "Table"
      | _ => throw "unknown object layout"
    return cls ++ paren (comma (← fields.mapM arg))
  | .fieldLoad obj i => return (← arg obj) ++ ".f" ++ toString i
  | .fieldStore obj i x => return (← arg obj) ++ ".f" ++ toString i ++ " = " ++ (← arg x)
  | .struct [] [.val (.lit (.bool false))] => return "emptyChain()"
  | .struct [] [.val (.lit (.bool true)), h, k, v, tail] =>
    return "Some(Node(" ++ comma (← [h,k,v,tail].mapM arg) ++ "))"
  | .struct [] [.val (.lit (.bool false)), .val (.lit .unit)] =>
    return if cursor then "(false, (0, 0))" else "(false, 0)"
  | .struct [] [buckets, mask, .val (.lit .unit), prevMask] =>
    return paren (comma [← arg buckets, ← arg mask, "Array<Bucket>()", ← arg prevMask])
  | .struct [] fields => return paren (comma (← fields.mapM arg))
  | .structLoad x i =>
    let text ← arg x
    project x (if let .var _ := x then text else paren text) i
  | .recE none (some x) body =>
    let ty ← match x with
      | "key" => pure "Int64"
      | "keyPair" => pure "KeyPair"
      | _ => throw s!"unknown closure parameter {x}"
    return "{ " ++ sanitize x ++ ": " ++ ty ++ " => " ++ (← arg body) ++ " }"
  | .app (.recE (some f) x body) start =>
    let (param, result) ← signature f
    let formal := match x with
      | some name => sanitize name ++ ": " ++ param
      | none => "_: Unit"
    return "func " ++ f ++ paren formal ++ ": " ++ result ++ " {\n" ++ deeper ++
      (← block body) ++ nl ++ ind ++ "}\n" ++ ind ++ f ++ paren (← arg start)
  | .app f x => return (← arg f) ++ paren (← arg x)
  | other => throw s!"unsupported expression {repr other}"


private def layouts := "import std.sync.Mutex

type Choice = (Bool, Int64)
type KeyPair = (Int64, Int64)
type Head = (Array<Bucket>, Int64, Array<Bucket>, Int64)
type View = (Int64, Choice)

class Node {
    Node(let hash: Int64, let key: Int64, let value: Int64, let tail: ?Node) {}
}

func emptyChain(): ?Node { None }

class Bucket {
    Bucket(let f0: Mutex, var f1: (Bool, ?Node)) {}
}

func asOption<T>(pair: (Bool, T)): ?T {
    if (pair[0]) { Some(pair[1]) } else { None }
}

class Table {
    Table(let f0: Mutex, var f1: Head, var f2: Int64, let f3: Array<Mutex>,
        let f4: Int64, let f5: (Int64) -> Int64, let f6: (KeyPair) -> Bool) {}
"

private def method (header : String) (body : Expr) (option := false) (cursor := false) :
    Except String String := do
  let text ← if option then do
      pure ("asOption(" ++ (← render cursor "        " body true) ++ ")")
    else render cursor "        " body
  return "\n    " ++ header ++ " {\n        " ++ text ++ "\n    }\n"

def source : Except String String := do
  let m := Expr.var "receiver"
  let k := Expr.var "key"
  let v := Expr.var "value"
  let mut code := "// Generated from Cjr.Concurrent.Examples.ConcurrentHashMap by ExtractMap.lean\n" ++ layouts
  code := code ++ (← method "func get(key: Int64): ?Int64" (get m k) true)
  for (name, op) in [("add", add), ("addIfAbsent", addIfAbsent), ("replace", replace)] do
    code := code ++ (← method ("func " ++ name ++ "(key: Int64, value: Int64): ?Int64") (op m k v) true)
  code := code ++ (← method "func remove(key: Int64): ?Int64" (remove m k) true)
  code := code ++ (← method "func entryView(key: Int64, callback: (View) -> Choice): ?Int64"
    (entryView m k (.var "callback")) true)
  code := code ++ (← method "func contains(key: Int64): Bool" (contains m k))
  code := code ++ (← method "func isEmpty(): Bool" (isEmpty m))
  code := code ++ "\n    prop size: Int64 {\n        get() {\n            " ++
    (← render false "            " (size m)) ++ "\n        }\n    }\n"
  code := code ++ (← method "func iterator(): Cursor" (iterator m))
  code := code ++ "}\n\nclass Cursor {\n    Cursor(let f0: Head, var f1: Int64, var f2: ?Node) {}\n"
  code := code ++ (← method "func next(): ?KeyPair" (next m) true true)
  code := code ++ "}\n\nfunc makeTable(): Table {\n    " ++
    (← render false "    " (newMap 2 2)) ++ "\n}\n"
  if code.contains "/* unsupported:" then throw "unsupported Cangjie primitive"
  return code

end ExtractMap

def main (args : List String) : IO Unit := do
  let [path] := args | throw (IO.userError "expected a destination .cj file")
  match ExtractMap.source with
  | .ok text => IO.FS.writeFile path text
  | .error msg => throw (IO.userError msg)
