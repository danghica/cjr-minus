import Cjr.Concurrent.Examples.ConcurrentHashMap
import Cjr.Cangjie.Printer

/-! A generic backend for the map benchmark. Input is the executable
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
  | "findEntry" => pure ("?Node<K, V>", "?V")
  | "editChain" => pure ("?Node<K, V>", "(?Node<K, V>, ?V, ?V, Int64)")
  | "filterBucket" => pure ("?Node<K, V>", "?Node<K, V>")
  | "finishMigration" | "lockStripes" => pure ("Int64", "Unit")
  | "nextBucket" => pure ("Unit", "?(K, V)")
  | f => throw s!"unknown recursive function {f}"

private def project (e : Expr) (source : String) (i : Nat) : Except String String := do
  -- Cjr− encodes options as tagged structs with an untyped absent payload.
  -- Native Option avoids inventing a default value of an arbitrary type V.
  let option := match e with
    | .var x => ["oldValue", "newValue", "oldOption"].contains x
    | .app (.recE none (some "getArgs") _) _ => true
    | .structLoad (.var "editResult") i => i == 1 || i == 2
    | _ => false
  if option then
    match i with
    | 0 => return source ++ ".isSome()"
    | 1 => return source ++ ".getOrThrow()"
    | _ => throw s!"unknown option field {i}"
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

private partial def render (payload : String) (ind : String) (e : Expr)
    (value : Bool := false) : Except String String := do
  let deeper := ind ++ "    "
  let arg := fun x => render payload ind x true
  let block := fun x => render payload deeper x false
  if let some (length, make) := arrayInit e then
    let elem ← match make with
      | .mutexNew => pure "Mutex"
      | .new [] [_, _] => pure "Bucket<K, V>"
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
    let annotation := if ["oldValue", "newValue", "oldOption"].contains x then ": ?V" else ""
    return "let " ++ sanitize x ++ annotation ++ " = " ++ (← arg a) ++ nl ++ ind ++ (← render payload ind b)
  | .seq a b =>
    return (← render payload ind a) ++ nl ++ ind ++ (← render payload ind b)
  | .ifE c yes no =>
    return "if (" ++ (← arg c) ++ ") {\n" ++ deeper ++ (← block yes) ++ nl ++ ind ++
      "} else {\n" ++ deeper ++ (← block no) ++ nl ++ ind ++ "}"
  | .lockE m (some body) =>
    return "synchronized(" ++ (← arg m) ++ ") {\n" ++ deeper ++ (← block body) ++ nl ++ ind ++ "}"
  | .load (.offset base i) => return (← arg base) ++ "[" ++ (← arg i) ++ "]"
  -- Bucket readiness is a tuple, not an optional map value.
  | .new [] [lock, .struct [] [ready, chain]] =>
    return "Bucket<K, V>" ++ paren (comma [← arg lock, paren (comma [← arg ready, ← arg chain])])
  | .new [] fields =>
    let cls ← match fields.length with
      | 3 => pure "Cursor<K, V>"
      | 7 => pure "Table<K, V>"
      | _ => throw "unknown object layout"
    return cls ++ paren (comma (← fields.mapM arg))
  | .fieldLoad obj i => return (← arg obj) ++ ".f" ++ toString i
  | .fieldStore obj 1 (.struct [] [.val (.lit (.bool true)), chain]) =>
    return (← arg obj) ++ ".f1 = (true, " ++ (← arg chain) ++ ")"
  | .fieldStore obj i x => return (← arg obj) ++ ".f" ++ toString i ++ " = " ++ (← arg x)
  | .struct [] [.val (.lit (.bool false))] => return "emptyChain<K, V>()"
  | .struct [] [.val (.lit (.bool true)), h, k, v, tail] =>
    return "Some(Node<K, V>(" ++ comma (← [h,k,v,tail].mapM arg) ++ "))"
  | .struct [] [.val (.lit (.bool false)), .val (.lit .unit)] =>
    return "None<" ++ payload ++ ">"
  | .struct [] [.val (.lit (.bool true)), payload] => return "Some(" ++ (← arg payload) ++ ")"
  | .struct [] [buckets, mask, .val (.lit .unit), prevMask] =>
    return paren (comma [← arg buckets, ← arg mask, "Array<Bucket<K, V>>()", ← arg prevMask])
  | .struct [] fields => return paren (comma (← fields.mapM arg))
  | .structLoad x i =>
    let text ← arg x
    project x (if let .var _ := x then text else paren text) i
  | .recE none (some x) body =>
    let ty ← match x with
      | "key" => pure "K"
      | "keyPair" => pure "(K, K)"
      | _ => throw s!"unknown closure parameter {x}"
    return "{ " ++ sanitize x ++ ": " ++ ty ++ " => " ++ (← arg body) ++ " }"
  -- Cangjie does not eliminate this captured local function's tail call.
  -- Preserve the Cjr− bucket traversal without a native stack frame per bucket.
  | .app (.recE (some "finishMigration") (some "migrationIndex")
      (.ifE condition (.seq visit (.app (.var "finishMigration") increment))
        (.val (.lit .unit)))) start =>
    return "var migrationIndex = " ++ (← arg start) ++ nl ++ ind ++
      "while (" ++ (← arg condition) ++ ") {\n" ++ deeper ++ (← block visit) ++ nl ++ deeper ++
      "migrationIndex = " ++ (← arg increment) ++ nl ++ ind ++ "}"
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

type Head<K, V> = (Array<Bucket<K, V>>, Int64, Array<Bucket<K, V>>, Int64)

class Node<K, V> {
    Node(let hash: Int64, let key: K, let value: V, let tail: ?Node<K, V>) {}
}

func emptyChain<K, V>(): ?Node<K, V> { None }

class Bucket<K, V> {
    Bucket(let f0: Mutex, var f1: (Bool, ?Node<K, V>)) {}
}

class Table<K, V> {
    Table(let f0: Mutex, var f1: Head<K, V>, var f2: Int64, let f3: Array<Mutex>,
        let f4: Int64, let f5: (K) -> Int64, let f6: ((K, K)) -> Bool) {}
"

private def method (header : String) (body : Expr) (payload := "V") :
    Except String String := do
  let text ← render payload "        " body
  return "\n    " ++ header ++ " {\n        " ++ text ++ "\n    }\n"

def source : Except String String := do
  let m := Expr.var "receiver"
  let k := Expr.var "key"
  let v := Expr.var "value"
  let mut code := "// Generated from Cjr.Concurrent.Examples.ConcurrentHashMap by ExtractMap.lean\n" ++ layouts
  code := code ++ (← method "func get(key: K): ?V" (get m k))
  for (name, op) in [("add", add), ("addIfAbsent", addIfAbsent), ("replace", replace)] do
    code := code ++ (← method ("func " ++ name ++ "(key: K, value: V): ?V") (op m k v))
  code := code ++ (← method "func remove(key: K): ?V" (remove m k))
  code := code ++ (← method "func entryView(key: K, callback: ((K, ?V)) -> ?V): ?V"
    (entryView m k (.var "callback")))
  code := code ++ (← method "func contains(key: K): Bool" (contains m k))
  code := code ++ (← method "func isEmpty(): Bool" (isEmpty m))
  code := code ++ "\n    prop size: Int64 {\n        get() {\n            " ++
    (← render "V" "            " (size m)) ++ "\n        }\n    }\n"
  code := code ++ (← method "func iterator(): Cursor<K, V>" (iterator m))
  code := code ++ "}\n\nclass Cursor<K, V> {\n    Cursor(let f0: Head<K, V>, var f1: Int64, var f2: ?Node<K, V>) {}\n"
  code := code ++ (← method "func next(): ?(K, V)" (next m) "(K, V)")
  code := code ++ "}\n\nfunc makeTableWithKeyOps<K, V>(hash: (K) -> Int64, equal: ((K, K)) -> Bool): Table<K, V> {\n    " ++
    (← render "V" "    " (newWithKeyOps (.var "hash") (.var "equal") 16 16)) ++ "\n}\n"
  code := code ++ "
func makeTable<K, V>(): Table<K, V> where K <: Hashable & Equatable<K> {
    makeTableWithKeyOps<K, V>({ key: K => key.hashCode() }, { pair: (K, K) => pair[0] == pair[1] })
}
"
  if code.contains "/* unsupported:" then throw "unsupported Cangjie primitive"
  return code

end ExtractMap

def main (args : List String) : IO Unit := do
  let [path] := args | throw (IO.userError "expected a destination .cj file")
  match ExtractMap.source with
  | .ok text => IO.FS.writeFile path text
  | .error msg => throw (IO.userError msg)
