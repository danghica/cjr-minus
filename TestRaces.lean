import Cjr.Concurrent.Examples

open Cjr Cjr.Concurrent
open Cjr.Concurrent.Examples
open Cjr.Exceptions.Examples (int unit initial)
open Cjr.Concurrent.Examples.Memory

private def execute (e : Expr) := runWith mainFirst 5000 e initial

private def check (name : String) (ok : Bool) : IO Unit :=
  unless ok do throw (IO.userError ("Race check failed: " ++ name))

private def finished (e : Expr) := match execute e with | .done .. => true | _ => false

private def reports (e : Expr) (cell : Race.Cell) (a b : Race.Kind) : Bool :=
  match execute e with
  | .diagnostic (.raceError err) _ =>
    decide (err.first = ⟨cell, a⟩ ∧ err.second = ⟨cell, b⟩ ∧
      err.prior.thread ≠ err.attempted.thread ∧ err.prior.id < err.attempted.id)
  | _ => false

private def checkConcurrentHashMap : IO Unit := do
  let map := Expr.var "map"
  let onMap := Expr.letE (some "map") (ConcurrentHashMap.newMap 2 2)
  let addKey := fun key value => ConcurrentHashMap.add map (int key) (int value)
  let getKey := fun key => ConcurrentHashMap.get map (int key)
  let insertIfAbsent := fun value => ConcurrentHashMap.addIfAbsent map (int 1) (int value)
  let tuple := Val.struct
  let num := fun n => Val.lit (.int n)
  let boolean := fun b => Val.lit (.bool b)
  let noneValue := tuple [boolean false, .lit .unit]
  let someValue := fun value => tuple [boolean true, value]
  let nextEntry := fun key value => someValue (tuple [num key, num value])
  let cursor := Expr.var "cursor"
  let contents := Expr.letE (some "cursor") (ConcurrentHashMap.iterator map)
    (.struct [] (List.replicate 6 (ConcurrentHashMap.next cursor)))
  let operations := onMap (.struct [] [
    ConcurrentHashMap.isEmpty map, addKey (-1) 30, addKey 1 10, addKey 0 20,
    getKey (-1), getKey 1, getKey 0, insertIfAbsent 99,
    ConcurrentHashMap.replace map (int 1) (int 11), ConcurrentHashMap.remove map (int (-1)),
    ConcurrentHashMap.contains map (int (-1)),
    ConcurrentHashMap.entryView map (int 9) (.recE none (some "view")
      (ConcurrentHashMap.present (.binOp .mul (.structLoad (.var "view") 0) (int 10)))),
    addKey 2 40, addKey 3 50, ConcurrentHashMap.size map, contents])
  let expected := tuple [boolean true, noneValue, noneValue, noneValue,
    someValue (num 30), someValue (num 10), someValue (num 20), someValue (num 10),
    someValue (num 10), someValue (num 30), boolean false, someValue (num 90),
    noneValue, noneValue, num 5,
    tuple [nextEntry 0 20, nextEntry 1 11, nextEntry 9 90, nextEntry 2 40, nextEntry 3 50, noneValue]]
  let sameKey := onMap (bindFuture "left" (insertIfAbsent 10) (bindFuture "right" (insertIfAbsent 20)
    (.struct [] [getVar "left", getVar "right", getKey 1, ConcurrentHashMap.size map])))
  let duringGrowth := onMap (.seq (addKey (-1) 30) (.seq (addKey 1 10)
    (bindFuture "grow" (addKey 0 20) (bindFuture "update"
      (ConcurrentHashMap.replace map (int 1) (int 11))
      (.struct [] [getKey (-1), getVar "grow", getVar "update", getKey 0, getKey 1,
        ConcurrentHashMap.size map])))))
  check "concurrent hash map operations, collisions, growth, and iteration"
    (match runWith mainFirst 30000 operations initial with | .done v _ => v == expected | _ => false)
  let key := fun tag label => Expr.struct [] [int tag, int label]
  let keyComponent := fun side => Expr.structLoad (.structLoad (.var "pair") side) 0
  let equality := Expr.recE none (some "pair") (.binOp .eq (keyComponent 0) (keyComponent 1))
  let customKeys := Expr.letE (some "map") (ConcurrentHashMap.newWithKeyOps (.recE none none (int 0)) equality 1 1)
    (.struct [] [ConcurrentHashMap.add map (key 7 70) (int 10),
      ConcurrentHashMap.add map (key 8 80) (int 20),
      ConcurrentHashMap.addIfAbsent map (key 7 71) (int 30),
      ConcurrentHashMap.get map (key 7 72), ConcurrentHashMap.get map (key 8 81),
      ConcurrentHashMap.size map])
  check "concurrent hash map custom equality survives identical hashes and growth"
    (match execute customKeys with
     | .done v _ => v == tuple [noneValue, noneValue, someValue (num 10), someValue (num 10),
        someValue (num 20), num 2]
     | _ => false)
  for scheduler in [mainFirst, roundRobin, workerFirst 1, workerFirst 2] do
    check "concurrent hash map addIfAbsent has exactly one winner"
      (match runWith scheduler 5000 sameKey initial with
       | .done v _ => v == tuple [noneValue, someValue (num 10), someValue (num 10), num 1] ||
          v == tuple [someValue (num 20), noneValue, someValue (num 20), num 1]
       | _ => false)
    check "concurrent hash map lookup and update during growth"
      (match runWith scheduler 5000 duringGrowth initial with
       | .done v _ => v == tuple [someValue (num 30), noneValue, someValue (num 10),
          someValue (num 20), someValue (num 11), num 3]
       | _ => false)

def main : IO Unit := do
  let cell := Race.Cell.object ⟨0⟩ 0
  let ww := withBox (siblings (writeAt 0 1) (writeAt 0 2))
  check "write/write witnesses" (reports ww cell .write .write)
  check "the attempted store has not changed memory" (match execute ww with
    | .diagnostic (.raceError _) w => w.state.obj.lookup (⟨0⟩,0) == some (.lit (.int 1))
    | _ => false)
  check "read/write" (reports (withBox (siblings (readAt 0) (writeAt 0 1))) cell .read .write)
  check "read/read with initialization published by spawn" (finished (withBox (siblings (readAt 0) (readAt 0))))
  check "distinct object fields" (finished (withBox (siblings (writeAt 0 1) (writeAt 1 2))))
  check "object alias" (reports (withBox (.letE (some "alias") box
    (siblings (.fieldStore (.var "alias") 0 (int 1)) (readAt 0)))) cell .write .read)
  check "exception handler cannot catch a race"
    (reports (.tryE ww [.handler [] none unit] none) cell .write .write)
  check "same mutex" (finished (withBox (withLock "m"
    (siblings (guarded "m" (writeAt 0 1)) (guarded "m" (readAt 0))))))
  check "different mutexes" (reports (withBox (withLock "m" (withLock "n"
    (siblings (guarded "m" (writeAt 0 1)) (guarded "n" (readAt 0)))))) cell .write .read)
  check "transitive get then spawn" (finished (withBox
    (.seq (.get (.spawn (writeAt 0 1))) (.get (.spawn (readAt 0))))))
  check "failed get alone leaves ordering unresolved"
    (match execute failedGetRead with
     | .diagnostic (.unresolvedOrdering err) _ => decide (err.second.cell = cell)
     | _ => false)
  check "exceptional unlock supplies independent ordering" (finished (withBox
    (withLock "m" (afterFailure (guarded "m" failedWrite) (guarded "m" (readAt 0))))))
  check "pointer alias" (reports (withRaw (siblings (.store offset (int 1))
    (.load (.offset raw (int 1))))) (.raw 1) .write .read)
  check "distinct raw cells" (finished (withRaw (siblings (.store raw (int 1)) (.load offset))))
  check "unordered read then free" (reports (withRaw (siblings (.load offset) (.free raw)))
    (.raw 1) .read .deallocate)
  check "unordered free then read of interior cell"
    (reports freeRead (.raw 1) .deallocate .read)
  check "ordered use after free is invalid memory"
    (match execute (withRaw (.seq (.get (.spawn (.free raw))) (.load offset))) with
     | .diagnostic (.invalidMemory _ 1 .read) _ => true | _ => false)
  check "interior free is invalid" (match execute (withRaw (.free offset)) with
    | .diagnostic (.invalidMemory _ 1 .deallocate) _ => true | _ => false)
  check "unordered double free" (reports (withRaw (siblings (.free raw) (.free raw)))
    (.raw 0) .deallocate .deallocate)
  check "unordered initialization of raw memory"
    (reports (siblings (.alloc (int 2)) (.load (.val (.lit (.ptr 1))))) (.raw 1) .initialize .read)
  check "unordered initialization of object field"
    (reports (siblings (.new [] [int 7]) (.fieldLoad (.val (.lit (.obj 0))) 0)) cell .initialize .read)
  check "unordered free then write" (reports (withRaw (siblings (.free raw) (.store offset (int 3))))
    (.raw 1) .deallocate .write)
  check "raw invalid address" (match execute (.load (.val (.lit (.ptr 99)))) with
    | .diagnostic (.invalidMemory _ 99 .read) _ => true | _ => false)
  check "failed get without conflicting accesses is allowed"
    (finished (withBox (afterFailure failedWrite (readAt 1))))
  check "fresh allocation after free" (finished (withRaw (.seq (.get (.spawn (.free raw)))
    (.letE (some "new") (.alloc (int 1)) (.load (.var "new"))))))
  check "stack whole/field overlap; separate fields and thread stacks"
    (Race.overlaps (.stack ⟨0⟩ ⟨3⟩ none) (.stack ⟨0⟩ ⟨3⟩ (some 1)) &&
     !Race.overlaps (.stack ⟨0⟩ ⟨3⟩ (some 0)) (.stack ⟨0⟩ ⟨3⟩ (some 1)) &&
     !Race.overlaps (.stack ⟨0⟩ ⟨3⟩ none) (.stack ⟨1⟩ ⟨3⟩ none))
  checkConcurrentHashMap
  IO.println "Race checks passed for conflicting accesses, synchronization, failed futures, memory lifetimes, and the concurrent hash map."
