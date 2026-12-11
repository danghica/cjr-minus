import Proofs
import Lean.Elab.Command
import Lean.Util.CollectAxioms

open Lean in
run_cmd do
  let env ← getEnv
  let mut roots := #[]
  for (name, info) in env.constants.toList do
    if let some i := env.getModuleIdxFor? name then
      if env.header.moduleNames[i.toNat]! == `Proofs then
        match info with
        | .axiomInfo _ => throwError "Unexpected task axiom {name}"
        | .thmInfo _ => roots := roots.push name
        | _ => pure ()
  if roots.isEmpty then throwError "No benchmark theorems found"
  let (_, audit) := ((roots.forM CollectAxioms.collect).run env).run {}
  let ordinary := #[``propext, ``Classical.choice, ``Quot.sound]
  let native := #[``Lean.ofReduceBool, ``Lean.trustCompiler]
  let extra := audit.axioms.filter fun a => !(ordinary.contains a || native.contains a)
  unless extra.isEmpty do throwError "Unexpected proof dependencies {extra}"
  let compilerUsed := audit.axioms.any fun a => native.contains a
  logInfo m!"Audited {roots.size} benchmark theorems (native certificate: {compilerUsed})"
