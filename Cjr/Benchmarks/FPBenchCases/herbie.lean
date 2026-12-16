import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- herbie/1 original "Complex square root"
def herbie_1 : Expr :=
  (.binOp .mul (ieee64 4602678819172646912) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (ieee64 4611686018427387904) (.binOp .plus (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408))) (integer (0))) (ieee64 4607182418800017408))) (integer (0))))
def herbie_1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4607626852536658425)), .lit (.bool false), .lit (.bool false)]
theorem herbie_1_checked : checkSnapshot herbie_1 herbie_1_expected = true := by
  decide +kernel
theorem herbie_1_evaluates : ∃ actual final,
    Evaluates (snapshot herbie_1) stateInit actual final ∧
      sameObservation actual herbie_1_expected = true :=
  evaluates_of_check herbie_1_checked

-- herbie/2 original "Complex sine and cosine"
def herbie_2 : Expr :=
  (.binOp .mul (.binOp .mul (ieee64 4602678819172646912) (.binOp (.fp .sin .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0)))) (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (integer (0))) (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0)))))
def herbie_2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13830454455078414579)), .lit (.bool false), .lit (.bool false)]
theorem herbie_2_checked : checkSnapshot herbie_2 herbie_2_expected = true := by
  decide +kernel
theorem herbie_2_evaluates : ∃ actual final,
    Evaluates (snapshot herbie_2) stateInit actual final ∧
      sameObservation actual herbie_2_expected = true :=
  evaluates_of_check herbie_2_checked

-- herbie/3 original "Probabilities in a clustering algorithm"
def herbie_3 : Expr :=
  (.binOp .div (.binOp .mul (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .div (ieee64 4607182418800017408) (.binOp .plus (ieee64 4607182418800017408) (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (integer (0))))) (ieee64 4611686018427387904)) (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .minus (ieee64 4607182418800017408) (.binOp .div (ieee64 4607182418800017408) (.binOp .plus (ieee64 4607182418800017408) (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (integer (0)))))) (ieee64 4611686018427387904))) (.binOp .mul (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .div (ieee64 4607182418800017408) (.binOp .plus (ieee64 4607182418800017408) (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (integer (0))))) (ieee64 4611686018427387904)) (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .minus (ieee64 4607182418800017408) (.binOp .div (ieee64 4607182418800017408) (.binOp .plus (ieee64 4607182418800017408) (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (integer (0)))))) (ieee64 4611686018427387904))))
def herbie_3_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4607182418800017408)), .lit (.bool false), .lit (.bool false)]
theorem herbie_3_checked : checkSnapshot herbie_3 herbie_3_expected = true := by
  decide +kernel
theorem herbie_3_evaluates : ∃ actual final,
    Evaluates (snapshot herbie_3) stateInit actual final ∧
      sameObservation actual herbie_3_expected = true :=
  evaluates_of_check herbie_3_checked

end Cjr.Benchmarks.FPBench.Suite
