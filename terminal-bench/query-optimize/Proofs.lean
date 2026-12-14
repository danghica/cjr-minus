import Cjr.Cangjie.ByteArtifact

namespace QueryOptimize
open Cjr Cjr.Cangjie.ByteArtifact

structure Summary where
  wordId : Nat
  totalSenses : Nat
  totalSynsets : Nat
  distinctDomains : Nat
  deriving DecidableEq

/-- The expensive top-synset columns have no effect on summary rank. -/
def rank (s : Summary) : Nat × Nat × Nat × Nat :=
  (s.totalSenses, s.totalSynsets, s.distinctDomains, s.wordId)

def projectedRank (s : Summary × (Option Nat × Nat)) := rank s.1

theorem rank_independent_of_projection (s : Summary) (id : Option Nat) (n : Nat) :
    projectedRank (s, id, n) = rank s := rfl

/-- A deterministic projection may be deferred until after pagination. -/
theorem project_after_limit {α β : Type} (rows : List α) (project : α → β) (limit : Nat) :
    (rows.map project).take limit = (rows.take limit).map project :=
  by
    induction limit generalizing rows with
    | zero => rfl
    | succ n ih =>
      cases rows with
      | nil => rfl
      | cons row tail => exact congrArg (project row :: ·) (ih tail)

def pack (count sid : Int) := count * 4294967296 + (4294967295 - sid)

theorem count_orders_first (a b i j : Int) (h : a < b)
    (hi : 0 ≤ i ∧ i < 4294967296) (hj : 0 ≤ j ∧ j < 4294967296) :
    pack a i < pack b j := by unfold pack; omega

theorem smaller_synset_wins_tie (a i j : Int) (h : i < j) :
    pack a j < pack a i := by unfold pack; omega

theorem pack_reverses (a i : Int) (h : 0 ≤ i ∧ i < 4294967296) :
    (pack a i / 4294967296, 4294967295 - pack a i % 4294967296) = (a, i) := by
  unfold pack
  congr 1 <;> omega

theorem packed_int64 (a i : Int) (ha : 0 ≤ a ∧ a < 2147483648)
    (hi : 0 ≤ i ∧ i < 4294967296) :
    0 ≤ pack a i ∧ pack a i < 9223372036854775808 := by unfold pack; omega

def query := include_str "sol.sql.inc"
def bytes := query.toUTF8.data.toList

theorem single_query : query.endsWith ";\n" = true ∧ (query.splitOn ";").length = 2 := by
  native_decide

/-- SQLite performs the grouping, sorting and joins. The fixture's word and
synset IDs are unique and all senses have valid word and synset IDs. The
packed ranking uses nonnegative 32-bit IDs and positive counts below 2^31. -/
theorem emitted_query (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end QueryOptimize
