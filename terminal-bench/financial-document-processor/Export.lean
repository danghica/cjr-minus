import Proofs

def main (args : List String) : IO Unit := do
  let [path] := args | throw (IO.userError "usage: export PATH")
  let source ← match Cjr.Cangjie.ByteArtifact.emitWithTransport FinancialDocumentProcessor.bytes with
    | .ok text => pure text
    | .error errors => throw (IO.userError (String.intercalate "\n" errors))
  IO.FS.writeFile path source
