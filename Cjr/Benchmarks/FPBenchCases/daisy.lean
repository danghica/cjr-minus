import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- daisy/1 original "carthesianToPolar, radius"
def daisy_1 : Expr :=
  (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .mul (ieee64 4632304060471443456) (ieee64 4632304060471443456)) (.binOp .mul (ieee64 4632304060471443456) (ieee64 4632304060471443456))) (integer (0)))
def daisy_1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4634725996772222255)), .lit (.bool false), .lit (.bool false)]
theorem daisy_1_checked : checkSnapshot daisy_1 daisy_1_expected = true := by
  decide +kernel
theorem daisy_1_evaluates : ∃ actual final,
    Evaluates (snapshot daisy_1) stateInit actual final ∧
      sameObservation actual daisy_1_expected = true :=
  evaluates_of_check daisy_1_checked

-- daisy/2 original "carthesianToPolar, theta"
def daisy_2 : Expr :=
  (.letE (some "v1") (ieee64 4614256656552046314)
 (.letE (some "v2") (.binOp (.fp .atan .binary64 .binary64 false false) (.binOp .div (ieee64 4632304060471443456) (ieee64 4632304060471443456)) (integer (0)))
 (.binOp .mul (.var "v2") (.binOp .div (ieee64 4640537203540230144) (.var "v1")))))
def daisy_2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4631530004285488735)), .lit (.bool false), .lit (.bool false)]
theorem daisy_2_checked : checkSnapshot daisy_2 daisy_2_expected = true := by
  decide +kernel
theorem daisy_2_evaluates : ∃ actual final,
    Evaluates (snapshot daisy_2) stateInit actual final ∧
      sameObservation actual daisy_2_expected = true :=
  evaluates_of_check daisy_2_checked

-- daisy/3 original "polarToCarthesian, x"
def daisy_3 : Expr :=
  (.letE (some "v1") (ieee64 4614256656552046314)
 (.letE (some "v2") (.binOp .mul (ieee64 4640537203540230144) (.binOp .div (.var "v1") (ieee64 4640537203540230144)))
 (.binOp .mul (ieee64 4617878467915022336) (.binOp (.fp .cos .binary64 .binary64 false false) (.var "v2") (integer (0))))))
def daisy_3_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13841250504769798144)), .lit (.bool false), .lit (.bool false)]
theorem daisy_3_checked : checkSnapshot daisy_3 daisy_3_expected = true := by
  decide +kernel
theorem daisy_3_evaluates : ∃ actual final,
    Evaluates (snapshot daisy_3) stateInit actual final ∧
      sameObservation actual daisy_3_expected = true :=
  evaluates_of_check daisy_3_checked

-- daisy/4 original "polarToCarthesian, y"
def daisy_4 : Expr :=
  (.letE (some "v1") (ieee64 4614256656552046314)
 (.letE (some "v2") (.binOp .mul (ieee64 4640537203540230144) (.binOp .div (.var "v1") (ieee64 4640537203540230144)))
 (.binOp .mul (ieee64 4617878467915022336) (.binOp (.fp .sin .binary64 .binary64 false false) (.var "v2") (integer (0))))))
def daisy_4_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13651539632250108032)), .lit (.bool false), .lit (.bool false)]
theorem daisy_4_checked : checkSnapshot daisy_4 daisy_4_expected = true := by
  decide +kernel
theorem daisy_4_evaluates : ∃ actual final,
    Evaluates (snapshot daisy_4) stateInit actual final ∧
      sameObservation actual daisy_4_expected = true :=
  evaluates_of_check daisy_4_checked

-- daisy/5 original "instantaneousCurrent"
def daisy_5 : Expr :=
  (.letE (some "v1") (ieee64 4614256656552046314)
 (.letE (some "v2") (ieee64 4627870829588250624)
 (.letE (some "v3") (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4611686018427387904) (.var "v1")) (ieee64 4632304060471443456)) (ieee64 4567911030049346683))
 (.letE (some "v4") (.binOp .plus (.binOp .mul (.var "v2") (.var "v2")) (.binOp .mul (.var "v3") (.var "v3")))
 (.letE (some "v5") (.binOp .div (.binOp .mul (ieee64 4619004367821864960) (.var "v2")) (.var "v4"))
 (.letE (some "v6") (.binOp .div (.binOp (.fp .neg .binary64 .binary64 false false) (.binOp .mul (ieee64 4619004367821864960) (.var "v3")) (integer (0))) (.var "v4"))
 (.letE (some "v7") (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .mul (.var "v5") (.var "v5")) (.binOp .mul (.var "v6") (.var "v6"))) (integer (0)))
 (.letE (some "v8") (.binOp (.fp .atan .binary64 .binary64 false false) (.binOp .div (.var "v6") (.var "v5")) (integer (0)))
 (.binOp .mul (.var "v7") (.binOp (.fp .cos .binary64 .binary64 false false) (.binOp .plus (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4611686018427387904) (.var "v1")) (ieee64 4632304060471443456)) (ieee64 4639481672377565184)) (.var "v8")) (integer (0))))))))))))
def daisy_5_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4598259086115335287)), .lit (.bool false), .lit (.bool false)]
theorem daisy_5_checked : checkSnapshot daisy_5 daisy_5_expected = true := by
  decide +kernel
theorem daisy_5_evaluates : ∃ actual final,
    Evaluates (snapshot daisy_5) stateInit actual final ∧
      sameObservation actual daisy_5_expected = true :=
  evaluates_of_check daisy_5_checked

-- daisy/6 original "matrixDeterminant"
def daisy_6 : Expr :=
  (.binOp .minus (.binOp .plus (.binOp .plus (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0)) (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0))) (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0))) (.binOp .plus (.binOp .plus (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0)) (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0))) (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0))))
def daisy_6_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem daisy_6_checked : checkSnapshot daisy_6 daisy_6_expected = true := by
  decide +kernel
theorem daisy_6_evaluates : ∃ actual final,
    Evaluates (snapshot daisy_6) stateInit actual final ∧
      sameObservation actual daisy_6_expected = true :=
  evaluates_of_check daisy_6_checked

-- daisy/7 original "matrixDeterminant2"
def daisy_7 : Expr :=
  (.binOp .minus (.binOp .plus (.binOp .mul (ieee64 0) (.binOp .mul (ieee64 0) (ieee64 0))) (.binOp .plus (.binOp .mul (ieee64 0) (.binOp .mul (ieee64 0) (ieee64 0))) (.binOp .mul (ieee64 0) (.binOp .mul (ieee64 0) (ieee64 0))))) (.binOp .plus (.binOp .mul (ieee64 0) (.binOp .mul (ieee64 0) (ieee64 0))) (.binOp .plus (.binOp .mul (ieee64 0) (.binOp .mul (ieee64 0) (ieee64 0))) (.binOp .mul (ieee64 0) (.binOp .mul (ieee64 0) (ieee64 0))))))
def daisy_7_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem daisy_7_checked : checkSnapshot daisy_7 daisy_7_expected = true := by
  decide +kernel
theorem daisy_7_evaluates : ∃ actual final,
    Evaluates (snapshot daisy_7) stateInit actual final ∧
      sameObservation actual daisy_7_expected = true :=
  evaluates_of_check daisy_7_checked

end Cjr.Benchmarks.FPBench.Suite
