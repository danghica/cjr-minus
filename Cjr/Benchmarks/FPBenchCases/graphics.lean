import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- graphics/1 original "An eigenvalue calculation from TNG"
def graphics_1 : Expr :=
  (.binOp .minus (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (ieee64 4611686018427387904)) (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .minus (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (ieee64 4611686018427387904))) (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .minus (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (ieee64 4611686018427387904)) (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (ieee64 4611686018427387904))) (integer (0))))
def graphics_1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem graphics_1_checked : checkSnapshot graphics_1 graphics_1_expected = true := by
  decide +kernel
theorem graphics_1_evaluates : ∃ actual final,
    Evaluates (snapshot graphics_1) stateInit actual final ∧
      sameObservation actual graphics_1_expected = true :=
  evaluates_of_check graphics_1_checked

-- graphics/1 alt1 "An eigenvalue calculation from TNG"
def graphics_1_alt1 : Expr :=
  (.letE (some "v1") (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408))) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408))) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)))
 (.letE (some "v2") (.binOp .minus (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)))
 (.binOp .minus (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.var "v1") (.binOp .mul (ieee64 4611686018427387904) (.var "v2"))) (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .minus (.var "v1") (.binOp .mul (ieee64 4611686018427387904) (.var "v2"))) (integer (0))))))
def graphics_1_alt1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem graphics_1_alt1_checked : checkSnapshot graphics_1_alt1 graphics_1_alt1_expected = true := by
  decide +kernel
theorem graphics_1_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot graphics_1_alt1) stateInit actual final ∧
      sameObservation actual graphics_1_alt1_expected = true :=
  evaluates_of_check graphics_1_alt1_checked

-- graphics/1 alt2 "An eigenvalue calculation from TNG"
def graphics_1_alt2 : Expr :=
  (.letE (some "v1") (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408))) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408))) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)))
 (.letE (some "v2") (.binOp .minus (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)))
 (.binOp .div (.binOp .mul (ieee64 4611686018427387904) (.var "v2")) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.var "v1") (integer (0))))))
def graphics_1_alt2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem graphics_1_alt2_checked : checkSnapshot graphics_1_alt2 graphics_1_alt2_expected = true := by
  decide +kernel
theorem graphics_1_alt2_evaluates : ∃ actual final,
    Evaluates (snapshot graphics_1_alt2) stateInit actual final ∧
      sameObservation actual graphics_1_alt2_expected = true :=
  evaluates_of_check graphics_1_alt2_checked

end Cjr.Benchmarks.FPBench.Suite
