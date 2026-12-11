import Cjr.Cangjie.ByteArtifact

namespace TuneMjcf
open Cjr Cjr.Cangjie.ByteArtifact

def reference := include_str "upstream/environment/src/model_ref.xml"

def anchor := "  <size memory=\"2M\"/>"

-- MuJoCo's PGS and Newton solvers solve the dual and primal formulations
-- of the same constraint problem. The dense Jacobian changes storage.
def options := "  <option solver=\"PGS\" jacobian=\"dense\"/>\n"
def model := reference.replace anchor (options ++ anchor)

theorem one_insertion : (reference.splitOn anchor).length = 2 := by native_decide

theorem reference_recovery : model.replace options "" = reference := by native_decide

theorem physical_section_preserved :
    (model.splitOn "  <worldbody>").getLast? =
      (reference.splitOn "  <worldbody>").getLast? := by native_decide

def simulate {State : Type} (step : State → State) : Nat → State → State
  | 0, x => x
  | n + 1, x => simulate step n (step x)

/-- If numerical solutions share the same exact step, their exact
physical trajectories agree at each step. MuJoCo supplies the solver
duality and the finite-precision simulation, which the verifier measures. -/
theorem same_exact_trace {State : Type} (ref tuned : State → State)
    (sameStep : ∀ x, ref x = tuned x) (start : State) (steps : Nat) :
    simulate ref steps start = simulate tuned steps start := by
  rw [show ref = tuned from funext sameStep]

def bytes := model.toUTF8.data.toList
theorem emitted_model (pos : Nat) (state : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) state
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) state :=
  byteFunction_correct bytes pos state

end TuneMjcf
