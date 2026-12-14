import Scheduling
import Lean.Elab.Command
import Lean.Util.CollectAxioms

open Lean in
run_cmd do
  let env ← getEnv
  let mut roots := #[]
  for (name, info) in env.constants.toList do
    if let some i := env.getModuleIdxFor? name then
      if `Scheduling |>.isPrefixOf env.header.moduleNames[i.toNat]! then
        match info with
        | .axiomInfo _ => throwError "Unexpected scheduler axiom {name}"
        | .thmInfo _ => roots := roots.push name
        | _ => pure ()
  unless roots.contains ``Scheduling.technical_requirements do throwError "Missing end-to-end theorem"
  unless roots.contains ``Scheduling.standaloneSchedule_matches do
    throwError "Missing standalone runtime equivalence theorem"
  let (_, audit) := ((roots.forM CollectAxioms.collect).run env).run {}
  let extra := audit.axioms.filter fun a => !#[``propext, ``Classical.choice, ``Quot.sound].contains a
  unless extra.isEmpty do throwError "Unexpected proof dependencies {extra}"
  logInfo m!"Audited {roots.size} scheduler theorems"

open Scheduling in
example (q : Request) (files : List ByteArray) (env : Envelope) (initial : Cjr.State) :
    ∃ output,
      Cjr.Evaluates (standaloneSchedule (.val (requestValue q))
        (.val (ICS.lineStream (files.map unpackBytes))) (.val (envelopeValue env)))
        initial output initial ∧ decodeResult output = some (scheduleBytes q files env) :=
  ⟨_, standaloneSchedule_matches q files env initial⟩
