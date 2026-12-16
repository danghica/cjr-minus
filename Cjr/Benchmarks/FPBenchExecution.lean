import Cjr.Execution

namespace Cjr.Benchmarks.FPBench

def ieee16 (bits : Nat) : Expr := .val (.lit (.float16 (BitVec.ofNat 16 bits)))
def ieee32 (bits : Nat) : Expr := .val (.lit (.float32 (BitVec.ofNat 32 bits)))
def ieee64 (bits : Nat) : Expr := .val (.lit (.float64 (BitVec.ofNat 64 bits)))
def integer (n : Int) : Expr := .val (.lit (.int n))
def boolean (b : Bool) : Expr := .val (.lit (.bool b))

/-- Negating conditionals supplies short-circuit Boolean operators in CJR−. -/
def andThen (left right : Expr) : Expr := .ifE left right (boolean false)
def orElse (left right : Expr) : Expr := .ifE left (boolean true) right

/-- Execute at most `limit` iterations and mark whether the original condition
still holds. The bindings and the order of updates come from the FPCore loop. -/
def loop (counter status : String) (limit : Nat) (cond body result : Expr) : Expr :=
  let remaining := .binOp .le (.var counter) (integer (Int.ofNat limit - 1))
  let increment := .assign counter (.binOp .plus (.var counter) (integer 1))
  .varBind counter (integer 0)
    (.seq (.whileE (andThen remaining cond) (.seq body increment))
      (.seq (.ifE cond (.assign status (boolean true)) (.val (.lit .unit))) result))

def snapshot (body : Expr) : Expr :=
  .varBind "capped" (boolean false) (.varBind "unbounded" (boolean false)
    (.letE (some "result") body (.struct [] [.var "result", .var "capped", .var "unbounded"])))

private def nanWord (fraction : Nat) (word : Nat) : Bool :=
  let exponent := if fraction == 10 then 5 else if fraction == 23 then 8 else 11
  word / (2 ^ fraction) % (2 ^ exponent) == 2 ^ exponent - 1 && word % (2 ^ fraction) != 0

private def sameLit (actual expected : Lit) : Bool :=
  actual == expected || match actual, expected with
  | .float16 a, .float16 b => nanWord 10 a.toNat && nanWord 10 b.toNat
  | .float32 a, .float32 b => nanWord 23 a.toNat && nanWord 23 b.toNat
  | .float64 a, .float64 b => nanWord 52 a.toNat && nanWord 52 b.toNat
  | _, _ => false

mutual
/-- IEEE values agree in every bit except that NaN payloads may vary. -/
def sameObservation : Val → Val → Bool
  | .lit a, .lit b => sameLit a b
  | .struct a, .struct b => sameObservations a b
  | _, _ => false

def sameObservations : List Val → List Val → Bool
  | [], [] => true
  | a :: as, b :: bs => sameObservation a b && sameObservations as bs
  | _, _ => false
end

def checkSnapshot (body : Expr) (expected : Val) : Bool :=
  match run 18000 (snapshot body) stateInit with
  | .done actual _ => sameObservation actual expected
  | _ => false

theorem evaluates_of_check {body expected} (checked : checkSnapshot body expected = true) :
    ∃ actual final, Evaluates (snapshot body) stateInit actual final ∧
      sameObservation actual expected = true := by
  unfold checkSnapshot at checked
  split at checked
  · rename_i actual final done
    exact ⟨actual, final, run_done_steps done, checked⟩
  · contradiction

end Cjr.Benchmarks.FPBench
