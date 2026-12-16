import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- fptaylor-extra/1 original "intro-example-mixed"
def fptaylor_extra_1 : Expr :=
  (.binOp (.fp .cast .binary64 .binary32 false false) (.binOp (.fp .div .binary64 .binary64 false false) (ieee32 1140457472) (.binOp .plus (ieee32 1140457472) (ieee32 1065353216))) (integer (0)))
def fptaylor_extra_1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1065319729)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_1_checked : checkSnapshot fptaylor_extra_1 fptaylor_extra_1_expected = true := by
  decide +kernel
theorem fptaylor_extra_1_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_1) stateInit actual final ∧
      sameObservation actual fptaylor_extra_1_expected = true :=
  evaluates_of_check fptaylor_extra_1_checked

-- fptaylor-extra/2 original "delta4"
def fptaylor_extra_2 : Expr :=
  (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .plus (.binOp .minus (.binOp .mul (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617512775625279852) (integer (0))) (ieee64 4617512775625279852)) (.binOp .mul (ieee64 4617512775625279852) (ieee64 4617512775625279852))) (.binOp .mul (ieee64 4617512775625279852) (ieee64 4617512775625279852))) (.binOp .mul (ieee64 4617512775625279852) (ieee64 4617512775625279852))) (.binOp .mul (ieee64 4617512775625279852) (ieee64 4617512775625279852))) (.binOp .mul (ieee64 4617512775625279852) (.binOp .plus (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617512775625279852) (integer (0))) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852))))
def fptaylor_extra_2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4628231876144761499)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_2_checked : checkSnapshot fptaylor_extra_2 fptaylor_extra_2_expected = true := by
  decide +kernel
theorem fptaylor_extra_2_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_2) stateInit actual final ∧
      sameObservation actual fptaylor_extra_2_expected = true :=
  evaluates_of_check fptaylor_extra_2_checked

-- fptaylor-extra/3 original "delta"
def fptaylor_extra_3 : Expr :=
  (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (.binOp .mul (ieee64 4617512775625279852) (ieee64 4617512775625279852)) (.binOp .plus (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617512775625279852) (integer (0))) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852))) (.binOp .mul (.binOp .mul (ieee64 4617512775625279852) (ieee64 4617512775625279852)) (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .plus (.binOp .minus (ieee64 4617512775625279852) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)))) (.binOp .mul (.binOp .mul (ieee64 4617512775625279852) (ieee64 4617512775625279852)) (.binOp .minus (.binOp .plus (.binOp .plus (.binOp .minus (.binOp .plus (ieee64 4617512775625279852) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)))) (.binOp .mul (.binOp .mul (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617512775625279852) (integer (0))) (ieee64 4617512775625279852)) (ieee64 4617512775625279852))) (.binOp .mul (.binOp .mul (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617512775625279852) (integer (0))) (ieee64 4617512775625279852)) (ieee64 4617512775625279852))) (.binOp .mul (.binOp .mul (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617512775625279852) (integer (0))) (ieee64 4617512775625279852)) (ieee64 4617512775625279852))) (.binOp .mul (.binOp .mul (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617512775625279852) (integer (0))) (ieee64 4617512775625279852)) (ieee64 4617512775625279852)))
def fptaylor_extra_3_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4643584374351087908)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_3_checked : checkSnapshot fptaylor_extra_3 fptaylor_extra_3_expected = true := by
  decide +kernel
theorem fptaylor_extra_3_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_3) stateInit actual final ∧
      sameObservation actual fptaylor_extra_3_expected = true :=
  evaluates_of_check fptaylor_extra_3_checked

-- fptaylor-extra/4 original "sqrt_add"
def fptaylor_extra_4 : Expr :=
  (.binOp .div (ieee64 4607182418800017408) (.binOp .plus (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (ieee64 4647512505306841088) (ieee64 4607182418800017408)) (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (ieee64 4647512505306841088) (integer (0)))))
def fptaylor_extra_4_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4582095813976907946)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_4_checked : checkSnapshot fptaylor_extra_4 fptaylor_extra_4_expected = true := by
  decide +kernel
theorem fptaylor_extra_4_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_4) stateInit actual final ∧
      sameObservation actual fptaylor_extra_4_expected = true :=
  evaluates_of_check fptaylor_extra_4_checked

-- fptaylor-extra/5 original "exp1x"
def fptaylor_extra_5 : Expr :=
  (.binOp .div (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4598265291537823826) (integer (0))) (ieee64 4607182418800017408)) (ieee64 4598265291537823826))
def fptaylor_extra_5_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4607808712692366822)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_5_checked : checkSnapshot fptaylor_extra_5 fptaylor_extra_5_expected = true := by
  decide +kernel
theorem fptaylor_extra_5_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_5) stateInit actual final ∧
      sameObservation actual fptaylor_extra_5_expected = true :=
  evaluates_of_check fptaylor_extra_5_checked

-- fptaylor-extra/6 original "exp1x_32"
def fptaylor_extra_6 : Expr :=
  (.binOp .div (.binOp .minus (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 1048743772) (integer (0))) (ieee32 1065353216)) (ieee32 1048743772))
def fptaylor_extra_6_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1066519781)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_6_checked : checkSnapshot fptaylor_extra_6 fptaylor_extra_6_expected = true := by
  decide +kernel
theorem fptaylor_extra_6_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_6) stateInit actual final ∧
      sameObservation actual fptaylor_extra_6_expected = true :=
  evaluates_of_check fptaylor_extra_6_checked

-- fptaylor-extra/7 original "floudas"
def fptaylor_extra_7 : Expr :=
  (.binOp .plus (ieee64 4610445769311256576) (ieee64 4590364288941555712))
def fptaylor_extra_7_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4610802011078656000)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_7_checked : checkSnapshot fptaylor_extra_7 fptaylor_extra_7_expected = true := by
  decide +kernel
theorem fptaylor_extra_7_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_7) stateInit actual final ∧
      sameObservation actual fptaylor_extra_7_expected = true :=
  evaluates_of_check fptaylor_extra_7_checked

-- fptaylor-extra/8 original "exp1x_log"
def fptaylor_extra_8 : Expr :=
  (.binOp .div (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4598265291537823826) (integer (0))) (ieee64 4607182418800017408)) (.binOp (.fp .log .binary64 .binary64 false false) (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4598265291537823826) (integer (0))) (integer (0))))
def fptaylor_extra_8_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4607808712692366823)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_8_checked : checkSnapshot fptaylor_extra_8 fptaylor_extra_8_expected = true := by
  decide +kernel
theorem fptaylor_extra_8_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_8) stateInit actual final ∧
      sameObservation actual fptaylor_extra_8_expected = true :=
  evaluates_of_check fptaylor_extra_8_checked

-- fptaylor-extra/9 original "x_by_xy"
def fptaylor_extra_9 : Expr :=
  (.binOp .div (ieee32 1075838976) (.binOp .plus (ieee32 1075838976) (ieee32 1075838976)))
def fptaylor_extra_9_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1056964608)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_9_checked : checkSnapshot fptaylor_extra_9 fptaylor_extra_9_expected = true := by
  decide +kernel
theorem fptaylor_extra_9_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_9) stateInit actual final ∧
      sameObservation actual fptaylor_extra_9_expected = true :=
  evaluates_of_check fptaylor_extra_9_checked

-- fptaylor-extra/10 original "hypot"
def fptaylor_extra_10 : Expr :=
  (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .mul (ieee64 4632304060471443456) (ieee64 4632304060471443456)) (.binOp .mul (ieee64 4632304060471443456) (ieee64 4632304060471443456))) (integer (0)))
def fptaylor_extra_10_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4634725996772222255)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_10_checked : checkSnapshot fptaylor_extra_10 fptaylor_extra_10_expected = true := by
  decide +kernel
theorem fptaylor_extra_10_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_10) stateInit actual final ∧
      sameObservation actual fptaylor_extra_10_expected = true :=
  evaluates_of_check fptaylor_extra_10_checked

-- fptaylor-extra/11 original "hypot32"
def fptaylor_extra_11 : Expr :=
  (.binOp (.fp .sqrt .binary32 .binary32 false false) (.binOp .plus (.binOp .mul (ieee32 1112145920) (ieee32 1112145920)) (.binOp .mul (ieee32 1112145920) (ieee32 1112145920))) (integer (0)))
def fptaylor_extra_11_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1116657128)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_11_checked : checkSnapshot fptaylor_extra_11 fptaylor_extra_11_expected = true := by
  decide +kernel
theorem fptaylor_extra_11_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_11) stateInit actual final ∧
      sameObservation actual fptaylor_extra_11_expected = true :=
  evaluates_of_check fptaylor_extra_11_checked

-- fptaylor-extra/12 original "logexp"
def fptaylor_extra_12 : Expr :=
  (.binOp (.fp .log .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 0) (integer (0)))) (integer (0)))
def fptaylor_extra_12_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4604418534313441775)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_12_checked : checkSnapshot fptaylor_extra_12 fptaylor_extra_12_expected = true := by
  decide +kernel
theorem fptaylor_extra_12_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_12) stateInit actual final ∧
      sameObservation actual fptaylor_extra_12_expected = true :=
  evaluates_of_check fptaylor_extra_12_checked

-- fptaylor-extra/13 original "sum"
def fptaylor_extra_13 : Expr :=
  (.letE (some "v1") (.binOp .minus (.binOp .plus (ieee64 4609434218613702656) (ieee64 4609434218613702656)) (ieee64 4609434218613702656))
 (.letE (some "v2") (.binOp .minus (.binOp .plus (ieee64 4609434218613702656) (ieee64 4609434218613702656)) (ieee64 4609434218613702656))
 (.letE (some "v3") (.binOp .minus (.binOp .plus (ieee64 4609434218613702656) (ieee64 4609434218613702656)) (ieee64 4609434218613702656))
 (.binOp .plus (.binOp .plus (.var "v1") (.var "v2")) (.var "v3")))))
def fptaylor_extra_13_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4616752568008179712)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_13_checked : checkSnapshot fptaylor_extra_13 fptaylor_extra_13_expected = true := by
  decide +kernel
theorem fptaylor_extra_13_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_13) stateInit actual final ∧
      sameObservation actual fptaylor_extra_13_expected = true :=
  evaluates_of_check fptaylor_extra_13_checked

-- fptaylor-extra/14 original "nonlin1"
def fptaylor_extra_14 : Expr :=
  (.binOp .div (ieee64 4647494913120796672) (.binOp .plus (ieee64 4647494913120796672) (ieee64 4607182418800017408)))
def fptaylor_extra_14_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4607164422397910033)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_14_checked : checkSnapshot fptaylor_extra_14 fptaylor_extra_14_expected = true := by
  decide +kernel
theorem fptaylor_extra_14_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_14) stateInit actual final ∧
      sameObservation actual fptaylor_extra_14_expected = true :=
  evaluates_of_check fptaylor_extra_14_checked

-- fptaylor-extra/15 original "nonlin2"
def fptaylor_extra_15 : Expr :=
  (.letE (some "v1") (.binOp .mul (ieee64 4609436470413516341) (ieee64 4609436470413516341))
 (.binOp .div (.binOp .minus (.var "v1") (ieee64 4607182418800017408)) (.binOp .minus (.binOp .mul (.var "v1") (.var "v1")) (ieee64 4607182418800017408))))
def fptaylor_extra_15_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4599211954263407503)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_15_checked : checkSnapshot fptaylor_extra_15 fptaylor_extra_15_expected = true := by
  decide +kernel
theorem fptaylor_extra_15_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_15) stateInit actual final ∧
      sameObservation actual fptaylor_extra_15_expected = true :=
  evaluates_of_check fptaylor_extra_15_checked

-- fptaylor-extra/16 original "i4"
def fptaylor_extra_16 : Expr :=
  (.binOp (.fp .sqrt .binary32 .binary32 false false) (.binOp .plus (ieee32 1084332442) (.binOp .mul (ieee32 0) (ieee32 0))) (integer (0)))
def fptaylor_extra_16_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1074778742)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_16_checked : checkSnapshot fptaylor_extra_16 fptaylor_extra_16_expected = true := by
  decide +kernel
theorem fptaylor_extra_16_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_16) stateInit actual final ∧
      sameObservation actual fptaylor_extra_16_expected = true :=
  evaluates_of_check fptaylor_extra_16_checked

-- fptaylor-extra/17 original "i6"
def fptaylor_extra_17 : Expr :=
  (.binOp (.fp .sin .binary32 .binary32 false false) (.binOp .mul (ieee32 1084332442) (ieee32 0)) (integer (0)))
def fptaylor_extra_17_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_17_checked : checkSnapshot fptaylor_extra_17 fptaylor_extra_17_expected = true := by
  decide +kernel
theorem fptaylor_extra_17_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_17) stateInit actual final ∧
      sameObservation actual fptaylor_extra_17_expected = true :=
  evaluates_of_check fptaylor_extra_17_checked

-- fptaylor-extra/18 original "himmilbeau"
def fptaylor_extra_18 : Expr :=
  (.letE (some "v1") (.binOp .minus (.binOp .plus (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0)) (ieee64 4622382067542392832))
 (.letE (some "v2") (.binOp .minus (.binOp .plus (ieee64 0) (.binOp .mul (ieee64 0) (ieee64 0))) (ieee64 4619567317775286272))
 (.binOp .plus (.binOp .mul (.var "v1") (.var "v1")) (.binOp .mul (.var "v2") (.var "v2")))))
def fptaylor_extra_18_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4640185359819341824)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_extra_18_checked : checkSnapshot fptaylor_extra_18 fptaylor_extra_18_expected = true := by
  decide +kernel
theorem fptaylor_extra_18_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_extra_18) stateInit actual final ∧
      sameObservation actual fptaylor_extra_18_expected = true :=
  evaluates_of_check fptaylor_extra_18_checked

end Cjr.Benchmarks.FPBench.Suite
