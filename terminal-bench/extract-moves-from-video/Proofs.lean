import Cjr.Cangjie.ByteArtifact

namespace ExtractMoves
open Cjr Cjr.Cangjie.ByteArtifact

/-- Frame observations from the original player recording at 30 fps.
Glyph recognition supplies the text of each visible completed prompt. -/
def observations : List (Nat × String) :=
  ((include_str "observations.tsv").splitOn "\n").filterMap fun line => do
    let [frame, command] := line.splitOn "\t" | none
    let index ← frame.toNat?
    return (index, command)

def commands := observations.map Prod.snd

def strict (frames : List Nat) : Bool :=
  match frames with
  | [] | [_] => true
  | a :: b :: rest => decide (a < b) && strict (b :: rest)

theorem chronological : strict (observations.map Prod.fst) = true := by native_decide

theorem one_line_per_command :
    commands.all (fun command =>
      !command.isEmpty && !(command.contains '\n') && !(command.contains '\r')) = true := by
  native_decide

def transcript := String.join (commands.map (· ++ "\n"))

def bytes := transcript.toUTF8.data.toList

theorem emitted_transcript (pos : Nat) (state : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) state
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) state :=
  byteFunction_correct bytes pos state

end ExtractMoves
