import Cjr.Execution

namespace Cjr.Benchmarks.Fibonacci

def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)

def pair (a b : Nat) : Nat → Nat × Nat
  | 0 => (a, b)
  | n + 1 => let p := pair a b n; (p.2, p.1 + p.2)

theorem pair_at (shift n : Nat) : pair (fib shift) (fib (shift + 1)) n =
    (fib (shift + n), fib (shift + n + 1)) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [pair, ih]
    rfl

def value (p : Nat × Nat) : Val := .struct [.lit (.int p.1), .lit (.int p.2)]
def nextBody (p : Expr) : Expr :=
  .struct [] [.structLoad p 1, .binOp .plus (.structLoad p 0) (.structLoad p 1)]
def nextFn : Val := .recE none (some "pair") (nextBody (.var "pair"))

theorem next_correct {e s a b} (h : Evaluates e s (value (a,b)) s) :
    Evaluates (.app (.val nextFn) e) s (value (b,a+b)) s := by
  apply Evaluates.app (.value _ _) h
  change Evaluates (nextBody (.val (value (a,b)))) _ _ _
  let fields := [Val.lit (.int a), Val.lit (.int b)]
  have ha := Evaluates.struct_field fields (i := 0) rfl s
  have hb := Evaluates.struct_field fields (i := 1) rfl s
  exact .struct_cons hb (.struct_cons (.binop ha hb (by simp [binOpEval])) (.struct_nil _ _))

def repeatNext (a b : Nat) : Nat → Expr
  | 0 => .val (value (a,b))
  | n+1 => .app (.val nextFn) (repeatNext a b n)

theorem repeat_correct (a b n : Nat) (s : State) :
    Evaluates (repeatNext a b n) s (value (pair a b n)) s := by
  induction n with
  | zero => exact .value _ _
  | succ n ih =>
    cases p : pair a b n with
    | mk x y =>
      rw [p] at ih
      simpa only [repeatNext, pair, p] using next_correct ih

theorem decimal_column (a b carry : Nat) (ha : a < 10) (hb : b < 10) (hc : carry ≤ 1) :
    let sum := a + b + carry
    sum = sum % 10 + 10 * (sum / 10) ∧ sum % 10 < 10 ∧ sum / 10 ≤ 1 := by
  dsimp only
  omega

theorem fib_fits_decimal (n : Nat) : fib n < 10 ^ (n + 1) := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    match n with
    | 0 | 1 => decide
    | k+2 =>
      have ha := ih k (by omega)
      have hb := ih (k+1) (by omega)
      simp only [fib, Nat.pow_succ] at *
      omega

end Cjr.Benchmarks.Fibonacci
