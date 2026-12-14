import Scheduling.NativeIR
import Lean.Data.Json

open Scheduling

def main (args : List String) : IO Unit := do
  let [template, output] := args
    | throw (IO.userError "usage: Export.lean RUNTIME.cj OUTPUT.cj")
  let graph ← IO.ofExcept NativeIR.program
  let runtime ← IO.FS.readFile template
  let data := (Lean.Json.str graph).compress
  IO.FS.writeFile output (runtime ++ "\nfunc provedScheduleGraph(): String { " ++ data ++ " }\n")
