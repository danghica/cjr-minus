import Proofs

def main (args : List String) : IO Unit := do
  let [path] := args | throw (IO.userError "usage: export PATH")
  let source ← match Cjr.Cangjie.emit DbWalRecovery.program with
    | .ok text => pure text
    | .error errors => throw (IO.userError (String.intercalate "\n" errors))
  let head :: [_] := source.splitOn "\nmain(): Unit {" |
    throw (IO.userError "unexpected emitter entry point")
  IO.FS.writeFile path ("import std.fs.File\n" ++ head ++
    "\nmain(): Unit {\n    let input = File.readFrom(\"main.db-wal.encrypted\")\n    for (byte in input) {\n        println(recoverByte(Int64(byte)))\n    }\n}\n")
