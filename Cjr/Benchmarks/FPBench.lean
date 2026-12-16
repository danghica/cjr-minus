import Cjr.Cangjie.Emit
import Cjr.Execution
import FloatLib.Floats.Formats.BinaryInterchange.Dyadic.Rational
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! FPBench's test05_nonlin1 and test06_sums4 from benchmarks/fptaylor-tests.fpcore. -/
namespace Cjr.Benchmarks.FPBench
open FloatLib.Floats.Formats.BinaryInterchange

inductive Width where
  | binary16 | binary32 | binary64
  deriving Repr

def Width.format : Width → FloatFormat
  | .binary16 => .binary16
  | .binary32 => .binary32
  | .binary64 => .binary64

def Width.literal : Width → Nat → Lit
  | .binary16, n => .float16 (BitVec.ofNat 16 n)
  | .binary32, n => .float32 (BitVec.ofNat 32 n)
  | .binary64, n => .float64 (BitVec.ofNat 64 n)

def Width.word? : Width → Lit → Option Nat
  | .binary16, .float16 bits => some bits.toNat
  | .binary32, .float32 bits => some bits.toNat
  | .binary64, .float64 bits => some bits.toNat
  | _, _ => none

def Width.round (w : Width) (q : Rat) : Nat :=
  (Model.roundRat w.format (q.num < 0) q.num.natAbs q.den).toNatBits

def Width.exact? (w : Width) (word : Nat) : Option Rat :=
  (Model.ofNatBits (fmt := w.format) word).toRat?

inductive Problem where
  | nonlin1 | sums4
  deriving BEq

inductive Variant where
  | original | alternative

private def Problem.params : Problem → List String
  | .nonlin1 => ["x"]
  | .sums4 => ["x0", "x1", "x2", "x3"]

private def kernelName : Problem → Variant → String
  | .nonlin1, .original => "nonlinR4"
  | .nonlin1, .alternative => "nonlinTest2"
  | .sums4, .original => "sumsLeft"
  | .sums4, .alternative => "sumsPairwise"

private def kernelBody (w : Width) (p : Problem) (v : Variant) : Expr :=
  let one := Expr.val (.lit (w.literal (w.round 1)))
  let x := Expr.var "x"
  let x0 := Expr.var "x0"
  let x1 := Expr.var "x1"
  let x2 := Expr.var "x2"
  let x3 := Expr.var "x3"
  let add := Expr.binOp .plus
  match p, v with
  | .nonlin1, .original =>
      .letE (some "r1") (.binOp .minus x one)
        (.letE (some "r2") (.binOp .mul x x)
          (.binOp .div (.var "r1") (.binOp .minus (.var "r2") one)))
  | .nonlin1, .alternative => .binOp .div one (add x one)
  | .sums4, .original => add (add (add x0 x1) x2) x3
  | .sums4, .alternative => add (add x0 x1) (add x2 x3)

/-- Argument projections are the same ones the checked Cangjie printer peels. -/
def kernel (w : Width) (p : Problem) (v : Variant) : Cangjie.Fn :=
  let bits := toString w.format.bitWidth
  let ty := "Float" ++ bits
  { name := kernelName p v ++ "_" ++ bits
    arg := some "args"
    tys := p.params.map (fun _ => ty)
    ret := ty
    body := p.params.zipIdx.foldr
      (fun (name, i) body => .letE (some name) (.structLoad (.var "args") i) body)
      (kernelBody w p v) }

inductive Input where
  | nonlin1 (x : Rat)
  | sums4 (x0 x1 x2 x3 : Rat)

def Input.problem : Input → Problem
  | .nonlin1 _ => .nonlin1
  | .sums4 .. => .sums4

def Input.args : Input → List Rat
  | .nonlin1 x => [x]
  | .sums4 a b c d => [a, b, c, d]

def Input.inDomain : Input → Bool
  | .nonlin1 x => decide ((100001 : Rat) / 100000 < x ∧ x < 2)
  | .sums4 a b c d =>
      decide (-(1 : Rat) / 100000 < a ∧ a < 100001 / 100000 ∧
        0 < b ∧ b < 1 ∧ 0 < c ∧ c < 1 ∧ 0 < d ∧ d < 1)

/-- Evaluate over the exact input rationals, with no rounding of intermediates. -/
def Input.reference : Input → Rat
  | .nonlin1 x => 1 / (x + 1)
  | .sums4 a b c d => a + b + c + d

theorem nonlin_exact_equivalence (x : Rat) (hx : 1 < x) :
    (x - 1) / (x * x - 1) = 1 / (x + 1) := by
  have hsub : x - 1 ≠ 0 := sub_ne_zero.mpr (ne_of_gt hx)
  have hadd : x + 1 ≠ 0 := ne_of_gt (add_pos (lt_trans zero_lt_one hx) zero_lt_one)
  rw [show x * x - 1 = (x - 1) * (x + 1) by ring]
  field_simp [hsub, hadd]

theorem sums_exact_equivalence (a b c d : Rat) :
    ((a + b) + c) + d = (a + b) + (c + d) := add_assoc _ _ _

structure Sample where
  name : String
  input : Input

def cancellation : Sample := ⟨"cancellation", .nonlin1 (65 / 64)⟩

def halfUlps (w : Width) : Sample :=
  let h := (1 : Rat) / ((2 ^ (w.format.fracWidth + 1) : Nat) : Rat)
  ⟨"half_ulps", .sums4 1 h h h⟩

def samples (w : Width) : List Sample :=
  let scale := 2 ^ w.format.fracWidth
  let nearLower := 1 + ((scale / 100000 + 1 : Nat) : Rat) / (scale : Rat)
  [⟨"near_lower", .nonlin1 nearLower⟩,
   cancellation,
   ⟨"midpoint", .nonlin1 (3 / 2)⟩,
   ⟨"near_upper", .nonlin1 (2 - 1 / (scale : Rat))⟩,
   halfUlps w,
   ⟨"different_scales", .sums4 (1 / 4) (1 / 8) (1 / 16) (1 / 32)⟩,
   ⟨"negative_first", .sums4 (-1 / 262144) (1 / 2) (1 / 4) (1 / 8)⟩,
   ⟨"near_one", .sums4 1 (1023 / 1024) (1023 / 1024) (1023 / 1024)⟩]

def call (w : Width) (s : Sample) (v : Variant) : Expr :=
  let args := s.input.args.map fun x => Val.lit (w.literal (w.round x))
  let fn := kernel w s.input.problem v
  .app (.val (.recE none fn.arg fn.body)) (.val (.struct args))

structure Measurement where
  actual : Nat
  roundedReference : Nat
  absoluteError : Rat
  deriving DecidableEq, Repr

/-- Distance in representable values for this suite's positive, finite results. -/
def Measurement.ulpDistance (m : Measurement) : Nat :=
  max m.actual m.roundedReference - min m.actual m.roundedReference

def measure (w : Width) (s : Sample) (v : Variant) : Option Measurement := do
  guard s.input.inDomain
  guard (s.input.args.all fun q => w.exact? (w.round q) == some q)
  let .done (.lit result) _ := run 32 (call w s v) stateInit | none
  let bits ← w.word? result
  let actual ← w.exact? bits
  let reference := s.input.reference
  let rounded := w.round reference
  let roundedValue ← w.exact? rounded
  guard (0 < actual && 0 < roundedValue)
  return ⟨bits, rounded, (actual - reference).abs⟩

/-- Each sampled call has an operational derivation for its measured result. -/
theorem measurement_evaluates (h : measure w s v = some m) :
    ∃ t, Evaluates (call w s v) stateInit (.lit (w.literal m.actual)) t := by
  unfold measure at h
  obtain ⟨_, _, h⟩ := Option.bind_eq_some_iff.mp h
  obtain ⟨_, _, h⟩ := Option.bind_eq_some_iff.mp h
  split at h <;> try contradiction
  rename_i result t finished
  obtain ⟨bits, word, h⟩ := Option.bind_eq_some_iff.mp h
  obtain ⟨_, _, h⟩ := Option.bind_eq_some_iff.mp h
  obtain ⟨_, _, h⟩ := Option.bind_eq_some_iff.mp h
  obtain ⟨_, _, h⟩ := Option.bind_eq_some_iff.mp h
  cases h
  have roundtrip : w.literal bits = result := by
    cases w <;> cases result <;> simp [Width.word?] at word
    all_goals subst bits; simp [Width.literal, BitVec.ofNat_toNat]
  change ∃ t, Evaluates (call w s v) stateInit (.lit (w.literal bits)) t
  rw [roundtrip]
  exact ⟨t, run_done_steps finished⟩

def suiteChecked (w : Width) : Bool :=
  (samples w).all fun s =>
    (measure w s .original).isSome && (measure w s .alternative).isSome

set_option maxHeartbeats 2000000 in
theorem suite_checked (w : Width) : suiteChecked w = true := by
  cases w <;> decide +kernel

theorem suite_evaluates (hs : s ∈ samples w) (v : Variant) :
    ∃ m t, measure w s v = some m ∧
      Evaluates (call w s v) stateInit (.lit (w.literal m.actual)) t := by
  have checked := suite_checked w
  unfold suiteChecked at checked
  have variants := Bool.and_eq_true_iff.mp (List.all_eq_true.mp checked s hs)
  have defined : (measure w s v).isSome = true := by
    cases v
    · exact variants.1
    · exact variants.2
  cases h : measure w s v with
  | none => simp [h] at defined
  | some m =>
    obtain ⟨t, done⟩ := measurement_evaluates h
    exact ⟨m, t, rfl, done⟩

def observedDistances (w : Width) (s : Sample) : Option (Nat × Nat) := do
  let first ← measure w s .original
  let second ← measure w s .alternative
  return (first.ulpDistance, second.ulpDistance)

def worstDistances (w : Width) (p : Problem) : Option (Nat × Nat) := do
  let inputs := (samples w).filter (fun s => s.input.problem == p)
  let distances ← inputs.mapM (observedDistances w)
  return distances.foldl (fun (a, b) (c, d) => (max a c, max b d)) (0, 0)

theorem binary16_cancellation :
    measure .binary16 cancellation .original = some ⟨0x3800, 0x37f0, 1 / 258⟩ ∧
    measure .binary16 cancellation .alternative = some ⟨0x37f0, 0x37f0, 1 / 33024⟩ := by
  decide +kernel

theorem half_ulp_summation (w : Width) : observedDistances w (halfUlps w) = some (2, 1) := by
  cases w <;> decide +kernel

set_option maxHeartbeats 2000000 in
theorem nonlin1_sample_maxima :
    worstDistances .binary16 .nonlin1 = some (16, 1) ∧
    worstDistances .binary32 .nonlin1 = some (84, 0) ∧
    worstDistances .binary64 .nonlin1 = some (3726, 1) := by
  decide +kernel

set_option maxHeartbeats 2000000 in
theorem sums4_sample_maxima (w : Width) : worstDistances w .sums4 = some (2, 1) := by
  cases w <;> decide +kernel

private def widths : List Width := [.binary16, .binary32, .binary64]
private def problems : List Problem := [.nonlin1, .sums4]
private def variants : List Variant := [.original, .alternative]

def program : Cangjie.Prog :=
  {fns := widths.flatMap fun w => problems.flatMap fun p => variants.map (kernel w p)}

private def nativeReport : String :=
  "\nfunc report(label: String, actual: UInt64, leanBits: UInt64, reference: UInt64, absoluteError: String): Bool {\n" ++
  "    if (actual != leanBits) {\n" ++
  "        println(label + \",mismatch,expected=\" + leanBits.toString() + \",actual=\" + actual.toString())\n" ++
  "        return false\n" ++
  "    }\n" ++
  "    let ulps = if (actual >= reference) { actual - reference } else { reference - actual }\n" ++
  "    println(label + \",\" + actual.toString() + \",\" + reference.toString() + \",\" + ulps.toString() + \",\" + absoluteError)\n" ++
  "    true\n}\n"

/-- Emit the checked CJR kernels and a native driver that verifies their result bits. -/
def emit : Except (List String) String := do
  let source ← Cangjie.emit program
  let defaultMain := "\nmain(): Unit {\n    ()\n}\n"
  unless source.endsWith defaultMain do throw ["unexpected FPBench main from the Cangjie printer"]
  let mut main := "\nmain(): Int64 {\n    var ok = true\n" ++
    "    println(\"kernel,sample,result_bits,reference_bits,ulp_distance,absolute_error\")\n"
  for w in widths do
    for s in samples w do
      let args := Cangjie.comma (s.input.args.map fun q => Cangjie.lit (w.literal (w.round q)))
      for v in variants do
        let fn := (kernel w s.input.problem v).name
        let some m := measure w s v | throw [s!"no CJR result for {fn} on {s.name}"]
        main := main ++ s!"    ok = report(\"{fn},{s.name}\", UInt64({fn}({args}).toBits()), " ++
          s!"{m.actual}u64, {m.roundedReference}u64, \"{m.absoluteError}\") && ok\n"
  return (source.dropEnd defaultMain.length).toString ++ nativeReport ++ main ++
    "    if (ok) { 0 } else { 1 }\n}\n"

end Cjr.Benchmarks.FPBench
