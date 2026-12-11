import Cjr.Cangjie.ByteArtifact

namespace MultiSourceDataMerger
open Cjr Cjr.Cangjie.ByteArtifact

def priority : List String := ["source_a", "source_b", "source_c"]
def aliases : List (String × List String) := [
  ("user_id", ["user_id","id","userId"]), ("email", ["email","email_address"]),
  ("name", ["full_name","name","userName"]), ("created_date", ["registration_date","created_at","joined"]),
  ("status", ["status"])]

def values (look : String → Option String) := priority.filterMap look
def selected (look : String → Option String) := (values look).head?

theorem selection_order (lookup : String → Option String) :
    selected lookup = (lookup "source_a").or ((lookup "source_b").or (lookup "source_c")) := by
  cases ha : lookup "source_a" <;> cases hb : lookup "source_b" <;>
    cases hc : lookup "source_c" <;> simp [selected, values, priority, ha, hb, hc]

def isConflict (entries : List String) : Bool :=
  match entries with
  | [] => false
  | first :: rest => rest.any (· != first)

theorem conflict_iff_disagree (entries : List String) :
    isConflict entries = true ↔ ∃ x ∈ entries, ∃ y ∈ entries, x ≠ y := by
  cases entries with
  | nil => simp [isConflict]
  | cons a tail =>
    simp only [isConflict, List.any_eq_true, bne_iff_ne]
    constructor
    · rintro ⟨x,hx,hd⟩
      exact ⟨x, .tail _ hx, a, .head _, hd⟩
    · rintro ⟨x,hx,y,hy,hd⟩
      by_cases he : x = a
      · subst x
        exact ⟨y, (List.mem_cons.mp hy).resolve_left (Ne.symm hd), Ne.symm hd⟩
      · exact ⟨x, (List.mem_cons.mp hx).resolve_left he, he⟩

theorem user_key_mapping : aliases.head? = some ("user_id", ["user_id","id","userId"]) := by decide

private def quote (s : String) := "\"" ++ s ++ "\""
private def strings (ss : List String) := "[" ++ String.intercalate ", " (ss.map quote) ++ "]"

def script : String := "#!/bin/sh\nset -eu\npython - <<'CJR_MERGE'\n" ++
  ((include_str "merge.py.inc")
    |>.replace "FIELD_MAP" ("{" ++ String.intercalate ", " (aliases.map fun (field, names) =>
      quote field ++ ": " ++ strings names) ++ "}")
    |>.replace "SOURCE_ORDER" (strings priority)) ++ "CJR_MERGE\n"

def bytes := script.toUTF8.data.toList

/-- CSV, JSON and Parquet supply records in their respective formats.
Python preserves insertion order in the per-field priority map and Arrow
enforces the output data types. -/
theorem emitted_merger (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end MultiSourceDataMerger
