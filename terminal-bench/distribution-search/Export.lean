import Proofs

def main (args : List String) : IO Unit := do
  let [path] := args | throw (IO.userError "usage: export PATH")
  let source ← match Cjr.Cangjie.ByteArtifact.emitWithTransport DistributionSearch.bytes with
    | .ok source => pure source
    | .error errors => throw (IO.userError (String.intercalate "\n" errors))
  IO.FS.writeFile path source
