import Std
namespace SchemeScope

inductive Expr where
  | lit (n : Nat) | var (i : Nat) | add (a b : Expr) | «let» (a body : Expr)
  deriving Repr

/-- A lexical-address model of numeric literals, variables, addition and a single binding. -/
def eval (env : List Nat) : Expr → Option Nat
  | .lit n => some n
  | .var i => env[i]?
  | .add a b => do return (← eval env a) + (← eval env b)
  | .let a body => do let x ← eval env a; eval (x::env) body

inductive Evaluates : List Nat → Expr → Nat → Prop where
  | lit : Evaluates ρ (.lit n) n
  | var : ρ[i]? = some n → Evaluates ρ (.var i) n
  | add : Evaluates ρ a n → Evaluates ρ b m → Evaluates ρ (.add a b) (n+m)
  | bind : Evaluates ρ a n → Evaluates (n::ρ) b m → Evaluates ρ (.let a b) m

theorem sound (h : Evaluates ρ e v) : eval ρ e = some v := by
  induction h with
  | lit => rfl
  | var h => exact h
  | add _ _ ia ib => simp [eval, ia, ib]
  | bind _ _ ia ib => simp [eval, ia, ib]

/-- Every successful evaluation has a derivation under the independent lexical rules. -/
theorem complete (e : Expr) (ρ : List Nat) (v : Nat) (h : eval ρ e = some v) : Evaluates ρ e v := by
  induction e generalizing ρ v with
  | lit n => simp [eval] at h; subst v; exact .lit
  | var i => exact .var h
  | add a b ia ib =>
    cases ha : eval ρ a with
    | none => simp [eval, ha] at h
    | some x =>
      cases hb : eval ρ b with
      | none => simp [eval, ha, hb] at h
      | some y => simp [eval, ha, hb] at h; subst v; exact .add (ia _ _ ha) (ib _ _ hb)
  | «let» a b ia ib =>
    cases ha : eval ρ a with
    | none => simp [eval, ha] at h
    | some x => exact .bind (ia _ _ ha) (ib _ _ (by simpa [eval, ha] using h))

theorem evaluation_iff : eval ρ e = some v ↔ Evaluates ρ e v := ⟨complete e ρ v, sound⟩
/-- Scan a frame for a name, returning the first matching cell's value. -/
def inFrame (key : String) : List (String × Nat) → Option Nat
  | [] => none
  | (k,v)::tail => if k = key then some v else inFrame key tail

def lookup (key : String) : List (List (String × Nat)) → Option Nat
  | [] => none
  | frame::outer => (inFrame key frame).orElse (fun _ => lookup key outer)

theorem scan_append (key : String) (a b : List (String × Nat)) :
    inFrame key (a ++ b) = (inFrame key a).orElse (fun _ => inFrame key b) := by
  induction a with
  | nil => rfl
  | cons p tail ih =>
    obtain ⟨k,v⟩ := p
    by_cases h : k = key <;> simp [inFrame, h, ih]

/-- The nested frame traversal agrees with first-match lookup in lexical order, even for shadowed names. -/
theorem lexical_lookup (key : String) (env : List (List (String × Nat))) :
    lookup key env = inFrame key env.flatten := by
  induction env with
  | nil => rfl
  | cons frame outer ih => simp [lookup, List.flatten_cons, scan_append, ih]
end SchemeScope
