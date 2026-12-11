import Proofs

def main (args : List String) : IO Unit := do
  let [out] := args | throw (IO.userError "usage: export PATH")
  let source ← match Cjr.Cangjie.emit CountDatasetTokens.program with
    | .ok source => pure source
    | .error errors => throw (IO.userError (String.intercalate "\n" errors))
  let head :: [_] := source.splitOn "\nmain(): Unit {" |
    throw (IO.userError "unexpected emitter entry point")
  let adapter := include_str "file-io.cj.inc"
  IO.FS.writeFile out ("import std.fs.File\nimport std.convert.Parsable\n" ++ head ++ adapter)
