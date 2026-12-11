import Cjr.Cangjie.ByteArtifact

namespace MtebLeaderboard
open Cjr Cjr.Cangjie.ByteArtifact

/-- The public MTEB results revision is 71f6b6257025bbe06232352b86b09ab7bd7c904e.
The 1.38.49 leaderboard revision 9586697f82b6c80a8abd6eea8607495810df3e9e
supplies the 28 tasks, the language filtering, and the model revision selection.
This table records every eligible complete row, scaled downwards to 10⁻¹². -/
def rows : List (String × List Nat) :=
  ((include_str "scores.csv").splitOn "\n").drop 1 |>.filterMap fun line =>
    match line.splitOn "," with
    | "" :: _ => none
    | name :: values => some (name, values.filterMap String.toNat?)
    | [] => none

def taskTotal (row : String × List Nat) : Nat := row.2.sum

def scoresAreValid := rows.all fun row =>
  row.2.length == 28 && row.2.all (fun score => score ≤ 1000000000000)

theorem complete_rows : rows.length = 11 ∧ scoresAreValid = true := by native_decide

def winner : String × List Nat :=
  rows.foldl (fun top row => if taskTotal top < taskTotal row then row else top) ("", [])

theorem largest_mean_separated :
    rows.contains winner = true ∧
    (rows.filter (fun row => !(row.1 == winner.1))).all
      (fun row => taskTotal row + 28 < taskTotal winner) = true := by native_decide

theorem finite_winner : winner.1 = "GritLM/GritLM-7B" := by native_decide

theorem rounding_cannot_change_order {a b aError bError : Nat}
    (separation : a + 28 < b) (bound : aError ≤ 28) :
    a + aError < b + bError := by omega

def bytes := (winner.1 ++ "\n").toUTF8.data.toList
theorem emitted_rank (pos : Nat) (state : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) state
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) state :=
  byteFunction_correct bytes pos state

end MtebLeaderboard
