import Cjr.Concurrent.Examples.Common

namespace Cjr.Concurrent.Examples.ConcurrentHashMap
open Exceptions.Examples (int unit)

private def bind (name : String) (value body : Expr) : Expr := .letE (some name) value body
private def fn (arg : String) (body : Expr) : Expr := .recE none (some arg) body
private def pack (fields : List Expr) : Expr := .struct [] fields
private def arg (name : String) (i : Nat) : Expr := .structLoad (.var name) i
private def guarded (lock body : Expr) : Expr := .lockE lock (some body)
private def cell (base index : Expr) : Expr := .offset base index
private def atIndex (base index : Expr) : Expr := .load (cell base index)
private def plusOne (n : Expr) : Expr := .binOp .plus n (int 1)
private def bits (key mask : Expr) : Expr := .binOp .bitAnd key mask
private def flag (b : Bool) : Expr := .val (.lit (.bool b))

/-- Optional values use `(present, value)`, with unit as the absent payload. -/
def absent : Expr := pack [flag false, unit]
def present (value : Expr) : Expr := pack [flag true, value]

-- Persistent collision chains. Rebuilding a prefix shares the untouched suffix.
private def emptyChain : Expr := pack [flag false]
private def entry (hash key value tail : Expr) : Expr := pack [flag true, hash, key, value, tail]

private def matchesKey (node : String) (key hash equal : Expr) : Expr :=
  .ifE (.binOp .eq (arg node 1) hash) (.app equal (pack [key, arg node 2])) (flag false)

private def findEntry (chain key hash equal : Expr) : Expr :=
  .app (.recE (some "findEntry") (some "scan")
    (.ifE (arg "scan" 0)
      (.ifE (matchesKey "scan" key hash equal) (present (arg "scan" 3))
        (.app (.var "findEntry") (arg "scan" 4))) absent)) chain

-- Return the path-copied chain, the old and new options, and the change in size.
private def editChain (chain key hash equal update : Expr) : Expr :=
  let body := Expr.ifE (arg "node" 0)
    (.ifE (matchesKey "node" key hash equal)
      (bind "oldValue" (present (arg "node" 3))
        (bind "newValue" (.app update (.var "oldValue"))
          (.ifE (arg "newValue" 0)
            (pack [entry hash key (arg "newValue" 1) (arg "node" 4), .var "oldValue", .var "newValue", int 0])
            (pack [arg "node" 4, .var "oldValue", .var "newValue", int (-1)]))))
      (bind "editedTail" (.app (.var "editChain") (arg "node" 4))
        (pack [entry (arg "node" 1) (arg "node" 2) (arg "node" 3) (arg "editedTail" 0),
          arg "editedTail" 1, arg "editedTail" 2, arg "editedTail" 3])))
    (bind "newValue" (.app update absent)
      (.ifE (arg "newValue" 0)
        (pack [entry hash key (arg "newValue" 1) emptyChain, absent, .var "newValue", int 1])
        (pack [emptyChain, absent, absent, int 0])))
  .app (.recE (some "editChain") (some "node") body) chain

private def filterBucket (chain mask index : Expr) : Expr :=
  let body := Expr.ifE (arg "sourceNode" 0)
    (bind "filteredTail" (.app (.var "filterBucket") (arg "sourceNode" 4))
      (.ifE (.binOp .eq (bits (arg "sourceNode" 1) mask) index)
        (entry (arg "sourceNode" 1) (arg "sourceNode" 2) (arg "sourceNode" 3) (.var "filteredTail"))
        (.var "filteredTail"))) emptyChain
  .app (.recE (some "filterBucket") (some "sourceNode") body) chain

-- The array cells are initialized before their address is published.
private def arrayOf (length makeElement : Expr) : Expr :=
  let fill := Expr.recE (some "fillArray") (some "fillIndex")
    (.ifE (.binOp .le (arg "arrayArgs" 0) (.var "fillIndex")) unit
      (.seq (.store (cell (.var "arrayBase") (.var "fillIndex")) (.app (arg "arrayArgs" 1) unit))
        (.app (.var "fillArray") (plusOne (.var "fillIndex")))))
  .app (fn "arrayArgs" (bind "arrayBase" (.alloc (arg "arrayArgs" 0))
    (.seq (.app fill (int 0)) (.var "arrayBase")))) (pack [length, .recE none none makeElement])

-- A bucket holds a publication mutex and the current (ready, chain) snapshot.
private def bucketArray (length ready : Expr) : Expr :=
  arrayOf length (.new [] [.mutexNew, pack [ready, emptyChain]])

private def readBucket (bucket : Expr) : Expr :=
  guarded (.fieldLoad bucket 0) (.fieldLoad bucket 1)

private def publishBucket (bucket chain : Expr) : Expr :=
  guarded (.fieldLoad bucket 0) (.fieldStore bucket 1 (pack [flag true, chain]))

-- Map fields are [metadata mutex, table, count, stripes, stripe count, hash, equality].
-- A table is (bucket array, mask, predecessor array, predecessor mask).
private def metadata (map body : Expr) : Expr := guarded (.fieldLoad map 0) body
private def tableOf (map : Expr) : Expr := metadata map (.fieldLoad map 1)

private def stripe (map hash : Expr) : Expr :=
  atIndex (.fieldLoad map 3) (bits hash (.binOp .minus (.fieldLoad map 4) (int 1)))

private def roundCapacity (n : Nat) : Nat := if n ≤ 1 then 1 else 2 ^ ((n - 1).log2 + 1)

/-- The pure `hash` function maps a key to an integer. The pure `equal` function
takes a pair of keys, and equal keys must have the same hash. -/
def newWithKeyOps (hash equal : Expr) (capacity : Nat := 16) (concurrencyLevel : Nat := 16) : Expr :=
  let stripes := roundCapacity concurrencyLevel
  let buckets := max stripes (roundCapacity capacity)
  .new [] [.mutexNew,
    pack [bucketArray (int buckets) (flag true), int (buckets - 1 : Nat), unit, int 0],
    int 0, arrayOf (int stripes) .mutexNew, int stripes, hash, equal]

/-- Convenience constructor for integer keys, with the key itself as its hash. -/
def newMap (capacity : Nat := 16) (concurrencyLevel : Nat := 16) : Expr :=
  newWithKeyOps (fn "key" (.var "key")) (fn "keyPair" (.binOp .eq (arg "keyPair" 0) (arg "keyPair" 1)))
    capacity concurrencyLevel

private def previousChain (table : String) (hash : Expr) : Expr :=
  .structLoad (readBucket (atIndex (arg table 2) (bits hash (arg table 3)))) 1

/-- Lookup takes a snapshot of the head and then of one bucket. An unmigrated
bucket falls back to the corresponding frozen bucket in the predecessor. -/
def get (map key : Expr) : Expr :=
  let mapRef := arg "getArgs" 0
  let keyRef := arg "getArgs" 1
  let hash := Expr.var "readHash"
  let read := bind "readTable" (tableOf mapRef)
    (bind "readSnapshot" (readBucket (atIndex (arg "readTable" 0) (bits hash (arg "readTable" 1))))
      (findEntry (.ifE (arg "readSnapshot" 0) (arg "readSnapshot" 1) (previousChain "readTable" hash))
        keyRef hash (.fieldLoad mapRef 6)))
  .app (fn "getArgs" (bind "readHash" (.app (.fieldLoad mapRef 5) keyRef) read)) (pack [map, key])

def contains (map key : Expr) : Expr := .structLoad (get map key) 0
def size (map : Expr) : Expr :=
  .app (fn "sizeMap" (metadata (.var "sizeMap") (.fieldLoad (.var "sizeMap") 2))) map
def isEmpty (map : Expr) : Expr := .binOp .eq (size map) (int 0)

-- The index and the hash share the same writer stripe. The predecessor is frozen.
private def materialized (table : String) (index bucket : Expr) : Expr :=
  bind "beforeMigration" (readBucket bucket)
    (.ifE (arg "beforeMigration" 0) (arg "beforeMigration" 1)
      (bind "migratedChain" (filterBucket (previousChain table index) (arg table 1) index)
        (.seq (publishBucket bucket (.var "migratedChain")) (.var "migratedChain"))))

private def finishMigration (table : String) : Expr :=
  let index := Expr.var "migrationIndex"
  let body := Expr.ifE (.binOp .le index (arg table 1))
    (.seq (materialized table index (atIndex (arg table 0) index))
      (.app (.var "finishMigration") (plusOne index))) unit
  .app (.recE (some "finishMigration") (some "migrationIndex") body) (int 0)

private def allStripes (map body : Expr) : Expr :=
  let index := Expr.var "stripeIndex"
  let locked := guarded (atIndex (.fieldLoad map 3) index)
    (.app (.var "lockStripes") (plusOne index))
  .app (.recE (some "lockStripes") (some "stripeIndex")
    (.ifE (.binOp .le (.fieldLoad map 4) index) body locked)) (int 0)

private def overCapacity (map mask : Expr) : Expr :=
  .binOp .le (.binOp .plus mask (int 2)) (.fieldLoad map 2)

-- Finish the current migration before retiring its table. Readers that already
-- hold it can still use it while the next generation is installed.
private def growIfNeeded (map : Expr) : Expr :=
  let head := Expr.fieldLoad map 1
  let needed := metadata map (overCapacity map (.structLoad head 1))
  let grow := bind "retiring" (tableOf map)
    (.ifE (metadata map (overCapacity map (arg "retiring" 1)))
      (bind "grownCapacity" (.binOp .mul (plusOne (arg "retiring" 1)) (int 2))
        (.seq (finishMigration "retiring")
          (bind "grownBuckets" (bucketArray (.var "grownCapacity") (flag false))
            (metadata map (.fieldStore map 1
              (pack [.var "grownBuckets", .binOp .minus (.var "grownCapacity") (int 1),
                arg "retiring" 0, arg "retiring" 1])))))) unit)
  .ifE needed (allStripes map grow) unit

private inductive Update where
  | add | addIfAbsent | replace | remove | entryView

private def updateMap (mode : Update) (map key operand : Expr) : Expr :=
  let mapRef := arg "writeArgs" 0
  let keyRef := arg "writeArgs" 1
  let hash := Expr.var "writeHash"
  let old := Expr.var "oldOption"
  let proposed := present (arg "writeArgs" 2)
  let update := fn "oldOption" (match mode with
    | .add => proposed
    | .addIfAbsent => .ifE (arg "oldOption" 0) old proposed
    | .replace => .ifE (arg "oldOption" 0) proposed absent
    | .remove => absent
    | .entryView => .app (arg "writeArgs" 2) (pack [keyRef, old]))
  let bucket := Expr.var "writeBucket"
  let delta := arg "editResult" 3
  let hadValue := Expr.structLoad (arg "editResult" 1) 0
  let publish := publishBucket bucket (arg "editResult" 0)
  let commitUpdate := Expr.ifE (.binOp .eq delta (int 0)) publish
    (metadata mapRef (.seq publish
      (.fieldStore mapRef 2 (.binOp .plus (.fieldLoad mapRef 2) delta))))
  let commit := match mode with
    | .addIfAbsent => Expr.ifE hadValue unit commitUpdate
    | .replace | .remove => Expr.ifE hadValue commitUpdate unit
    | .add | .entryView => commitUpdate
  let index := Expr.var "writeIndex"
  let write := guarded (stripe mapRef hash) (bind "writeTable" (tableOf mapRef)
    (bind "writeIndex" (bits hash (arg "writeTable" 1))
      (bind "writeBucket" (atIndex (arg "writeTable" 0) index)
        (bind "editResult" (editChain (materialized "writeTable" index bucket) keyRef hash
            (.fieldLoad mapRef 6) update)
          (.seq commit (.var "editResult"))))))
  let result := match mode with | .entryView => 2 | _ => 1
  let operation := bind "writeHash" (.app (.fieldLoad mapRef 5) keyRef) (bind "writeResult" write
    (.seq (.ifE (.binOp .eq (arg "writeResult" 3) (int 1)) (growIfNeeded mapRef) unit)
      (arg "writeResult" result)))
  .app (fn "writeArgs" operation) (pack [map, key, operand])

/-- These operations return the previous optional value. -/
def add (map key value : Expr) : Expr := updateMap .add map key value
def addIfAbsent (map key value : Expr) : Expr := updateMap .addIfAbsent map key value
def replace (map key value : Expr) : Expr := updateMap .replace map key value
def remove (map key : Expr) : Expr := updateMap .remove map key unit

/-- The callback maps `(key, oldOption)` to the desired option under the writer
stripe and must avoid reentering the map. The resulting option is returned. -/
def entryView (map key callback : Expr) : Expr := updateMap .entryView map key callback

/-- An iterator retains the table generation, and takes a fresh snapshot when
it enters each bucket. The cursor belongs to its caller. -/
def iterator (map : Expr) : Expr := .new [] [tableOf map, int 0, emptyChain]

/-- Return the next optional `(key, value)` pair from a caller-owned cursor. -/
def next (iteratorRef : Expr) : Expr :=
  let cursor := Expr.var "cursor"
  let index := Expr.var "cursorIndex"
  let advance := Expr.app (.var "nextBucket") unit
  let readChain := bind "cursorSnapshot"
    (readBucket (atIndex (arg "iteratorTable" 0) index))
    (.ifE (arg "cursorSnapshot" 0) (arg "cursorSnapshot" 1)
      (filterBucket (previousChain "iteratorTable" index) (arg "iteratorTable" 1) index))
  let scan := bind "cursorChain" (.fieldLoad cursor 2)
    (.ifE (arg "cursorChain" 0)
      (.seq (.fieldStore cursor 2 (arg "cursorChain" 4))
        (present (pack [arg "cursorChain" 2, arg "cursorChain" 3])))
      (bind "cursorIndex" (.fieldLoad cursor 1)
        (.ifE (.binOp .le index (arg "iteratorTable" 1))
          (.seq (.fieldStore cursor 2 readChain)
            (.seq (.fieldStore cursor 1 (plusOne index)) advance)) absent)))
  .app (fn "cursor" (bind "iteratorTable" (.fieldLoad cursor 0)
    (.app (.recE (some "nextBucket") none scan) unit))) iteratorRef

end Cjr.Concurrent.Examples.ConcurrentHashMap
