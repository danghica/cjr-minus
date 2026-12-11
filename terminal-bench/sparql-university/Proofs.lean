import Cjr.Cangjie.ByteArtifact

namespace SparqlUniversity
open Cjr Cjr.Cangjie.ByteArtifact

def countries : List String :=
  ["AT","BE","BG","HR","CY","CZ","DK","EE","FI","FR","DE","GR","HU","IE",
   "IT","LV","LT","LU","MT","NL","PL","PT","RO","SK","SI","ES","SE"]
def minimum := 10
def reference := 20250816

def active (startDay : Nat) (endDay : Option Nat) : Prop :=
  startDay ≤ reference ∧ endDay.elim True (reference < ·)

theorem current_iff (enrolled : Nat) (graduated : Option Nat) :
    active enrolled graduated ↔
      enrolled ≤ 20250816 ∧ (∀ endDay, graduated = some endDay → 20250816 < endDay) := by
  cases graduated <;> simp [active, reference]

theorem member_states : countries.length = 27 ∧ countries.Nodup ∧
    "GB" ∉ countries ∧ "CH" ∉ countries := by decide

/-- Membership in an EU department and a large department are separate
existential conditions. Country projection covers every work department. -/
def qualifies (full : Prop) (departments : List (String × Nat)) : Prop :=
  full ∧ (∃ d ∈ departments, d.1 ∈ countries) ∧
         (∃ d ∈ departments, minimum < d.2)

theorem sufficient_across_departments (es us : Nat) (h : 10 < us) :
    qualifies True [("ES",es),("US",us)] := by
  exact ⟨trivial, ⟨("ES",es),by simp,by change "ES" ∈ countries; decide⟩, ⟨("US",us),by simp,h⟩⟩

/-- The RDF engine supplies joins, distinct grouping and XML date order.
The query counts distinct active students per department before projection. -/
def script := (include_str "query.sparql.inc")
  |>.replace "EU_COUNTRIES" (String.intercalate " " (countries.map fun c => "\"" ++ c ++ "\""))
  |>.replace "MINIMUM" (toString minimum)
  |>.replace "AS_OF" (String.intercalate "-" [toString (reference / 10000),
    "0" ++ toString (reference / 100 % 100), toString (reference % 100)])

def bytes := script.toUTF8.data.toList

theorem emitted_query (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end SparqlUniversity
