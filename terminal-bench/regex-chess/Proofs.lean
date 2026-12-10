import Lean
namespace RegexMoves

/-- Each attack pattern requires the attacking piece and an unobstructed ray. -/
def attacked (rays : List (Bool × List Bool)) : Bool :=
  rays.any fun (piece, interior) => piece && interior.all id

theorem attacked_iff : attacked rays = true ↔
    ∃ r ∈ rays, r.1 = true ∧ ∀ s ∈ r.2, s = true := by
  simp [attacked]

/-- Candidates survive precisely when none of their attack patterns match. -/
theorem retained_iff {α : Type} (ms : List α) (rays : α → List (Bool × List Bool)) (m : α) :
    m ∈ ms.filter (fun x => !attacked (rays x)) ↔
    m ∈ ms ∧ ¬ ∃ r ∈ rays m, r.1 = true ∧ ∀ s ∈ r.2, s = true := by
  rw [← attacked_iff]
  simp only [List.mem_filter, Bool.not_eq_true', Bool.not_eq_true]

def ruleText := include_str "submission/re.json"
def fileBudget : Bool := ruleText.utf8ByteSize < 10000000
def ruleBudget : Bool := match Lean.Json.parse ruleText with
  | .ok (.arr a) => a.size < 100000 && a.all (fun p => match p with
    | .arr #[.str _, .str _] => true | _ => false)
  | _ => false

/-- The actual JSON payload is well-formed, consists of string pairs and meets both size limits. -/
theorem serialized_budget : fileBudget && ruleBudget = true := by native_decide
end RegexMoves
