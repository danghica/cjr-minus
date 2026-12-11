import Cjr.Cangjie.ByteArtifact

namespace ModernizeScientificStack
open Cjr Cjr.Cangjie.ByteArtifact

def stations := [101, 102]
abbrev Reading := Nat × Int
def temperatures (station : Nat) (records : List Reading) :=
  (records.filter (fun row => row.1 == station)).map Prod.snd

theorem group_membership (station : Nat) (records : List Reading) (temperature : Int) :
    temperature ∈ temperatures station records ↔ (station, temperature) ∈ records := by
  simp only [temperatures, List.mem_map, List.mem_filter]
  constructor
  · rintro ⟨⟨id,temp⟩, ⟨hm,h⟩,rfl⟩
    have hid : id = station := beq_iff_eq.mp h
    simpa [hid] using hm
  · intro h
    exact ⟨(station,temperature), ⟨h, by simp⟩, rfl⟩

def sumCode (acc : Expr) : List Int → Expr
  | [] => acc
  | n :: rest => sumCode (.binOp .plus acc (int n)) rest

theorem evaluated_sum (values : List Int) (acc : Expr) (sum : Int) (s : State)
    (h : Evaluates acc s (.lit (.int sum)) s) :
    Evaluates (sumCode acc values) s (.lit (.int (values.foldl Int.add sum))) s := by
  induction values generalizing acc sum with
  | nil => exact h
  | cons n values ih => exact ih _ _ (.binop h (.value _ _) rfl)

def requirements := "numpy>=2.3\npandas>=2.3\nscipy>=1.16\n"

/-- Pandas supplies CSV decoding and numeric means for the filtered groups.
The CLI uses the requested one-decimal Celsius format. -/
def script := "#!/bin/sh\nset -eu\ncd /app\ncat > analyze_climate_modern.py <<'CJR_CLIMATE'\n" ++
  ((include_str "analysis.py.inc").replace "STATION_IDS" (reprStr stations)) ++
  "CJR_CLIMATE\ncat > requirements.txt <<'CJR_REQUIREMENTS'\n" ++ requirements ++ "CJR_REQUIREMENTS\n"

def bytes := script.toUTF8.data.toList
theorem emitted_analysis (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end ModernizeScientificStack
