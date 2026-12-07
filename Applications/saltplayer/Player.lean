import Cjr.LinkedList.Export
import Webview

namespace SaltPlayer
open Cjr
open Cjr.LinkedList (integer flag reference refExpr)

def call (name : String) (args : List Expr) : Expr := .app (.var name) (.struct [] args)
def v := Expr.var
def n := integer
def unit : Expr := .val (.lit .unit)
def yes : Expr := .val (flag true)
def no : Expr := .val (flag false)
def seqs : List Expr → Expr
  | [] => unit
  | [x] => x
  | x :: xs => .seq x (seqs xs)
def eq (a b : Expr) := Expr.binOp .eq a b
def le (a b : Expr) := Expr.binOp .le a b
def add (a b : Expr) := Expr.binOp .plus a b
def sub (a b : Expr) := Expr.binOp .minus a b

/-- Persistent insertion. Nonpositive offsets insert at the front; offsets past
the end append. This exact body is both proved and emitted. -/
def insertBody : Expr :=
  .letE (some "p") (.structLoad (v "args") 0)
  (.letE (some "i") (.structLoad (v "args") 1)
  (.letE (some "x") (.structLoad (v "args") 2)
  (.ifE (le (v "i") (n 0))
    (.new [] [yes, v "x", v "p"])
    (.ifE (.fieldLoad (v "p") 0)
      (.new [] [yes, .fieldLoad (v "p") 1,
        call "queueInsert" [.fieldLoad (v "p") 2, sub (v "i") (n 1), v "x"]])
      (.new [] [yes, v "x", v "p"])))))
def insertFn : Val := .recE (some "queueInsert") (some "args") insertBody
def insertCall (p : Loc) (i x : Int) : Expr :=
  .app (.val insertFn) (.val (.struct [reference p, .lit (.int i), .lit (.int x)]))

def removeBody : Expr :=
  .letE (some "p") (.structLoad (v "args") 0)
  (.letE (some "i") (.structLoad (v "args") 1)
  (.ifE (.fieldLoad (v "p") 0)
    (.ifE (le (v "i") (n 0)) (.fieldLoad (v "p") 2)
      (.new [] [yes, .fieldLoad (v "p") 1,
        call "queueRemove" [.fieldLoad (v "p") 2, sub (v "i") (n 1)]]))
    (v "p")))

def atBody : Expr :=
  .letE (some "p") (.structLoad (v "args") 0)
  (.letE (some "i") (.structLoad (v "args") 1)
  (.ifE (.fieldLoad (v "p") 0)
    (.ifE (le (v "i") (n 0)) (.fieldLoad (v "p") 1)
      (call "queueAt" [.fieldLoad (v "p") 2, sub (v "i") (n 1)])) (n (-1))))

/-- Canonical selected position. Empty queues have -1; nonempty queues select a
bounded position even after removal or adversarial input. -/
def positionBody : Expr :=
  .letE (some "size") (.structLoad (v "args") 0)
  (.letE (some "index") (.structLoad (v "args") 1)
    (.ifE (le (v "size") (n 0)) (n (-1))
      (.ifE (le (v "index") (n 0)) (n 0)
        (.ifE (le (v "size") (v "index")) (sub (v "size") (n 1)) (v "index")))))
def positionFn : Val := .recE none (some "args") positionBody

/-- event 0=stop/failure, 1=acknowledged play, 2=pause. Everything else is a
no-op. Native playback is acknowledged before reporting Playing. -/
def statusBody : Expr :=
  .letE (some "old") (.structLoad (v "args") 0)
  (.letE (some "event") (.structLoad (v "args") 1)
    (.ifE (eq (v "event") (n 0)) (n 0)
      (.ifE (eq (v "event") (n 1)) (n 1)
        (.ifE (eq (v "event") (n 2))
          (.ifE (eq (v "old") (n 1)) (n 2) (v "old")) (v "old")))))
def statusFn : Val := .recE none (some "args") statusBody

/-- One complete shuffle-loop iteration, exported from the proof subject. -/
def shuffleStepBody : Expr :=
  .letE (some "source") (.structLoad (v "args") 0)
  (.letE (some "acc") (.structLoad (v "args") 1)
  (.letE (some "i") (.structLoad (v "args") 2)
  (.struct [] [
    .app (.val insertFn) (.struct [] [v "acc", v "i", .fieldLoad (v "source") 1]),
    .fieldLoad (v "source") 2])))
def shuffleStepFn : Val := .recE none (some "args") shuffleStepBody

def start : Expr := seqs [
  .assign "index" (call "queuePosition" [call "length" [v "queue"], v "index"]),
  .ifE (le (n 0) (v "index"))
    (seqs [.assign "generation" (add (v "generation") (n 1)),
      .ifE (call "saltPlay" [v "host", call "queueAt" [v "queue", v "index"], v "generation"])
        (.assign "status" (call "playbackStatus" [v "status", n 1]))
        (.assign "status" (call "playbackStatus" [v "status", n 0]))])
    (seqs [call "saltCommand" [v "host", n 0, n 0], .assign "status" (n 0)])]

def advance : Expr :=
  .ifE (eq (v "repeatMode") (n 2)) start
    (.ifE (le (add (v "index") (n 1)) (sub (call "length" [v "queue"]) (n 1)))
      (seqs [.assign "index" (add (v "index") (n 1)), start])
      (.ifE (eq (v "repeatMode") (n 1)) (seqs [.assign "index" (n 0), start])
        (seqs [call "saltCommand" [v "host", n 0, n 0], .assign "status" (n 0)])))

def contextQueue : Expr :=
  .varBind "cursor" (sub (call "saltContextSize" [v "host"]) (n 1))
  (seqs [.assign "queue" (call "empty" []),
    .whileE (le (n 0) (v "cursor"))
      (seqs [.assign "queue" (call "cons" [call "saltContextAt" [v "host", v "cursor"], v "queue"]),
        .assign "cursor" (sub (v "cursor") (n 1))])])

/-- Random insertion shuffle. Each move takes the original head and inserts it
at a bounded random position in a new queue. No native host can reorder it. -/
def shuffle : Expr :=
  .varBind "source" (v "queue")
  (.varBind "shuffled" (call "empty" [])
  (seqs [.whileE (eq (call "isEmpty" [v "source"]) no)
    (.letE (some "shuffleResult")
      (call "queueShuffleStep" [v "source", v "shuffled",
        call "saltRandom" [add (call "length" [v "shuffled"]) (n 1)]])
      (seqs [.assign "shuffled" (.structLoad (v "shuffleResult") 0),
        .assign "source" (.structLoad (v "shuffleResult") 1)])),
    .assign "queue" (v "shuffled"), .assign "index" (n 0), start]))

def dispatch : Expr := Id.run do
  let handlers : List (Int × Expr) := [
    (0, .ifE (eq (call "saltFinished" [v "host"]) (v "generation"))
      (.ifE (eq (v "status") (n 1)) advance unit) unit),
    (1, .ifE (.binOp .and (le (n 0) (v "value"))
       (le (v "value") (sub (call "saltContextSize" [v "host"]) (n 1))))
       (seqs [contextQueue, .assign "index" (v "value"), start]) unit),
    (2, .ifE (eq (v "status") (n 1))
      (seqs [call "saltCommand" [v "host", n 2, n 0],
        .assign "status" (call "playbackStatus" [v "status", n 2])])
      (.ifE (eq (v "status") (n 2))
        (.ifE (call "saltResume" [v "host"])
          (.assign "status" (call "playbackStatus" [v "status", n 1]))
          (.assign "status" (call "playbackStatus" [v "status", n 0]))) start)),
    (3, seqs [.assign "index" (sub (v "index") (n 1)), start]),
    (4, advance),
    (5, call "saltCommand" [v "host", n 5, v "value"]),
    (6, call "saltCommand" [v "host", n 6, v "value"]),
    (7, .ifE (.binOp .and (call "saltHasTrack" [v "host", v "value"])
        (le (call "length" [v "queue"]) (n 9999)))
      (seqs [.assign "queue" (call "queueInsert" [v "queue", add (v "index") (n 1), v "value"]),
        .assign "index" (call "queuePosition" [call "length" [v "queue"], v "index"])]) unit),
    (8, .ifE (.binOp .and (le (n 0) (v "value"))
      (le (v "value") (sub (call "length" [v "queue"]) (n 1))))
      (seqs [.assign "queue" (call "queueRemove" [v "queue", v "value"]),
        .ifE (eq (v "value") (v "index")) start
          (.ifE (le (v "value") (v "index")) (.assign "index" (sub (v "index") (n 1))) unit)]) unit),
    (9, seqs [.assign "queue" (call "empty" []), .assign "index" (n (-1)), start]),
    (10, shuffle),
    (11, .assign "repeatMode" (.binOp .rem (add (v "repeatMode") (n 1)) (n 3))),
    (12, .ifE (.binOp .and (le (n 0) (v "value"))
      (le (v "value") (sub (call "length" [v "queue"]) (n 1))))
      (seqs [.assign "index" (v "value"), start]) unit),
    -- Hosted playback is acknowledged by the browser after audio.play succeeds.
    -- Generation checks make late acknowledgement/error/end events harmless.
    (13, .ifE (.binOp .and (eq (v "value") (v "generation")) (le (n 0) (v "index")))
      (.assign "status" (call "playbackStatus" [v "status", n 1])) unit),
    (14, .ifE (eq (v "value") (v "generation"))
      (seqs [call "saltCommand" [v "host", n 0, n 0],
        .assign "status" (call "playbackStatus" [v "status", n 0])]) unit),
    (15, .ifE (.binOp .and (eq (v "value") (v "generation")) (eq (v "status") (n 1))) advance unit),
    (99, .assign "running" no)]
  return handlers.foldr (fun (code, body) rest => .ifE (eq (v "code") (n code)) body rest) unit

def program : Cangjie.Prog := {
  classes := Cjr.LinkedList.program.classes
  fns := Cjr.LinkedList.program.fns ++ [
    { name := "queueInsert", arg := some "args", body := insertBody, tys := ["ListNode", "Int64", "Int64"], ret := "ListNode" },
    { name := "queueRemove", arg := some "args", body := removeBody, tys := ["ListNode", "Int64"], ret := "ListNode" },
    { name := "queueAt", arg := some "args", body := atBody, tys := ["ListNode", "Int64"], ret := "Int64" },
    { name := "queuePosition", arg := some "args", body := positionBody, tys := ["Int64", "Int64"], ret := "Int64" },
    { name := "playbackStatus", arg := some "args", body := statusBody, tys := ["Int64", "Int64"], ret := "Int64" },
    { name := "queueShuffleStep", arg := some "args", body := shuffleStepBody, tys := ["ListNode", "ListNode", "Int64"], ret := "(ListNode, ListNode)" }]
  main := .letE (some "host") (call "saltOpen" [])
    (.varBind "queue" (call "empty" [])
    (.varBind "index" (n (-1))
    (.varBind "status" (n 0)
    (.varBind "generation" (n 0)
    (.varBind "page" (n 0)
    (.varBind "repeatMode" (n 0)
    (.varBind "running" yes
    (.tryE
      (.whileE (v "running")
        (.letE (some "event") (call "saltNext" [v "host"])
        (.letE (some "code") (.structLoad (v "event") 0)
        (.letE (some "value") (.structLoad (v "event") 1)
        (seqs [
          .ifE (eq (v "code") (n 20))
            (.ifE (.binOp .and (le (n 0) (v "value")) (le (v "value") (n 4)))
              (.assign "page" (v "value")) unit) unit,
          call "saltPrepare" [v "host", v "page"], dispatch,
          call "saltRender" [v "host", v "queue", v "index", v "status", v "generation", v "repeatMode"]])))))
      [] (some (call "saltClose" [v "host"])))))))))) }

end SaltPlayer

def main (args : List String) : IO Unit := do
  let [output] := args | throw (IO.userError "Expected output .cj path")
  match Cjr.Cangjie.emit SaltPlayer.program with
  | .ok source => IO.FS.writeFile output source
  | .error errors => throw (IO.userError (String.intercalate "\n" errors))
