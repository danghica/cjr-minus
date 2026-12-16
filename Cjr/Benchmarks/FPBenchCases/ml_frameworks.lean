import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- ml-frameworks/1 original "PyTorch i0, large-x branch"
def ml_frameworks_1 : Expr :=
  (.letE (some "v1") (.binOp .mul (ieee64 4600858325139338833) (.binOp .plus (.binOp .plus (ieee64 4607182418800017408) (.binOp .div (ieee64 4593671619917905920) (ieee64 4649472978519630807))) (.binOp .div (ieee64 4589730970243956736) (.binOp .mul (ieee64 4649472978519630807) (ieee64 4649472978519630807)))))
 (.binOp .div (.binOp .mul (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4649472978519630807) (integer (0))) (.var "v1")) (.binOp (.fp .sqrt .binary64 .binary64 false false) (ieee64 4649472978519630807) (integer (0)))))
def ml_frameworks_1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 9218868437227405312)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_1_checked : checkSnapshot ml_frameworks_1 ml_frameworks_1_expected = true := by
  decide +kernel
theorem ml_frameworks_1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_1) stateInit actual final ∧
      sameObservation actual ml_frameworks_1_expected = true :=
  evaluates_of_check ml_frameworks_1_checked

-- ml-frameworks/1 alt1 "PyTorch i0, large-x branch"
def ml_frameworks_1_alt1 : Expr :=
  (.letE (some "v1") (.binOp .mul (ieee64 4600858325139338833) (.binOp .plus (.binOp .plus (ieee64 4607182418800017408) (.binOp .div (ieee64 4593671619917905920) (ieee64 4649472978519630807))) (.binOp .div (ieee64 4589730970243956736) (.binOp .mul (ieee64 4649472978519630807) (ieee64 4649472978519630807)))))
 (.letE (some "v2") (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp .div (ieee64 4649472978519630807) (ieee64 4611686018427387904)) (integer (0)))
 (.binOp .mul (.binOp .mul (.var "v2") (.binOp .div (.var "v1") (.binOp (.fp .sqrt .binary64 .binary64 false false) (ieee64 4649472978519630807) (integer (0))))) (.var "v2"))))
def ml_frameworks_1_alt1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 9205126567244277767)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_1_alt1_checked : checkSnapshot ml_frameworks_1_alt1 ml_frameworks_1_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_1_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_1_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_1_alt1_expected = true :=
  evaluates_of_check ml_frameworks_1_alt1_checked

-- ml-frameworks/2 original "PyTorch sinh, vectorised CPU path"
def ml_frameworks_2 : Expr :=
  (.binOp .mul (.binOp .minus (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 1118970184) (integer (0))) (.binOp .div (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 1118970184) (integer (0))))) (ieee32 1056964608))
def ml_frameworks_2_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 2139095040)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_2_checked : checkSnapshot ml_frameworks_2 ml_frameworks_2_expected = true := by
  decide +kernel
theorem ml_frameworks_2_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_2) stateInit actual final ∧
      sameObservation actual ml_frameworks_2_expected = true :=
  evaluates_of_check ml_frameworks_2_checked

-- ml-frameworks/2 alt1 "PyTorch sinh, vectorised CPU path"
def ml_frameworks_2_alt1 : Expr :=
  (.letE (some "v1") (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .mul (ieee32 1118970184) (ieee32 1056964608)) (integer (0)))
 (.binOp .minus (.binOp .mul (.binOp .mul (ieee32 1056964608) (.var "v1")) (.var "v1")) (.binOp .div (ieee32 1056964608) (.binOp .mul (.var "v1") (.var "v1")))))
def ml_frameworks_2_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 2134128903)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_2_alt1_checked : checkSnapshot ml_frameworks_2_alt1 ml_frameworks_2_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_2_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_2_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_2_alt1_expected = true :=
  evaluates_of_check ml_frameworks_2_alt1_checked

-- ml-frameworks/3 original "JAX exp2 as exp(log(2) * x)"
def ml_frameworks_3 : Expr :=
  (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp .mul (.binOp (.fp .log .binary64 .binary64 false false) (ieee64 4611686018427387904) (integer (0))) (ieee64 4649966571279572009)) (integer (0)))
def ml_frameworks_3_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 8065915770078479934)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_3_checked : checkSnapshot ml_frameworks_3 ml_frameworks_3_expected = true := by
  decide +kernel
theorem ml_frameworks_3_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_3) stateInit actual final ∧
      sameObservation actual ml_frameworks_3_expected = true :=
  evaluates_of_check ml_frameworks_3_checked

-- ml-frameworks/3 alt1 "JAX exp2 as exp(log(2) * x)"
def ml_frameworks_3_alt1 : Expr :=
  (.binOp (.fp .exp2 .binary64 .binary64 false false) (ieee64 4649966571279572009) (integer (0)))
def ml_frameworks_3_alt1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 8065915770078479936)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_3_alt1_checked : checkSnapshot ml_frameworks_3_alt1 ml_frameworks_3_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_3_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_3_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_3_alt1_expected = true :=
  evaluates_of_check ml_frameworks_3_alt1_checked

-- ml-frameworks/4 original "Softmax collapse: cross-entropy gradient of the target logit"
def ml_frameworks_4 : Expr :=
  (.binOp .minus (.binOp .div (ieee32 1065353216) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110441984) (integer (0))) (integer (0))))) (ieee32 1065353216))
def ml_frameworks_4_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_4_checked : checkSnapshot ml_frameworks_4 ml_frameworks_4_expected = true := by
  decide +kernel
theorem ml_frameworks_4_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_4) stateInit actual final ∧
      sameObservation actual ml_frameworks_4_expected = true :=
  evaluates_of_check ml_frameworks_4_checked

-- ml-frameworks/4 alt1 "Softmax collapse: cross-entropy gradient of the target logit"
def ml_frameworks_4_alt1 : Expr :=
  (.binOp (.fp .neg .binary32 .binary32 false false) (.binOp .div (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110441984) (integer (0))) (integer (0))) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110441984) (integer (0))) (integer (0))))) (integer (0)))
def ml_frameworks_4_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 2679618063)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_4_alt1_checked : checkSnapshot ml_frameworks_4_alt1 ml_frameworks_4_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_4_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_4_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_4_alt1_expected = true :=
  evaluates_of_check ml_frameworks_4_alt1_checked

-- ml-frameworks/5 original "Softmax collapse: log-softmax of the target logit, 3 classes"
def ml_frameworks_5 : Expr :=
  (.letE (some "v1") (.binOp (.fp .max .binary32 .binary32 false false) (ieee32 0) (.binOp (.fp .max .binary32 .binary32 false false) (ieee32 0) (ieee32 0)))
 (.binOp .minus (.binOp .minus (ieee32 0) (.var "v1")) (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (.binOp .plus (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 0) (.var "v1")) (integer (0))) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 0) (.var "v1")) (integer (0)))) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 0) (.var "v1")) (integer (0)))) (integer (0)))))
def ml_frameworks_5_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3213664084)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_5_checked : checkSnapshot ml_frameworks_5 ml_frameworks_5_expected = true := by
  decide +kernel
theorem ml_frameworks_5_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_5) stateInit actual final ∧
      sameObservation actual ml_frameworks_5_expected = true :=
  evaluates_of_check ml_frameworks_5_checked

-- ml-frameworks/5 alt1 "Softmax collapse: log-softmax of the target logit, 3 classes"
def ml_frameworks_5_alt1 : Expr :=
  (.letE (some "v1") (.binOp .minus (ieee32 0) (ieee32 0))
 (.letE (some "v2") (.binOp .minus (ieee32 0) (ieee32 0))
 (.letE (some "v3") (.binOp .plus (.binOp (.fp .max .binary32 .binary32 false false) (.var "v1") (.var "v2")) (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (.binOp (.fp .abs .binary32 .binary32 false false) (.binOp .minus (.var "v1") (.var "v2")) (integer (0))) (integer (0))) (integer (0))) (integer (0))))
 (.binOp (.fp .neg .binary32 .binary32 false false) (.binOp .plus (.binOp (.fp .max .binary32 .binary32 false false) (.var "v3") (ieee32 0)) (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (.binOp (.fp .abs .binary32 .binary32 false false) (.var "v3") (integer (0))) (integer (0))) (integer (0))) (integer (0)))) (integer (0))))))
def ml_frameworks_5_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3213664084)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_5_alt1_checked : checkSnapshot ml_frameworks_5_alt1 ml_frameworks_5_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_5_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_5_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_5_alt1_expected = true :=
  evaluates_of_check ml_frameworks_5_alt1_checked

-- ml-frameworks/6 original "Softmax cancellation: distillation gradient, 2 classes"
def ml_frameworks_6 : Expr :=
  (.binOp .minus (.binOp .div (ieee32 1065353216) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 0) (integer (0))) (integer (0))))) (.binOp .div (ieee32 1065353216) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 0) (integer (0))) (integer (0))))))
def ml_frameworks_6_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_6_checked : checkSnapshot ml_frameworks_6 ml_frameworks_6_expected = true := by
  decide +kernel
theorem ml_frameworks_6_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_6) stateInit actual final ∧
      sameObservation actual ml_frameworks_6_expected = true :=
  evaluates_of_check ml_frameworks_6_checked

-- ml-frameworks/6 alt1 "Softmax cancellation: distillation gradient, 2 classes"
def ml_frameworks_6_alt1 : Expr :=
  (.letE (some "v1") (.binOp .div (ieee32 1065353216) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 0) (integer (0))) (integer (0)))))
 (.letE (some "v2") (.binOp .div (ieee32 1065353216) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 0) (integer (0)))))
 (.letE (some "v3") (.binOp .minus (ieee32 0) (ieee32 0))
 (.letE (some "v4") (.binOp .mul (.var "v2") (.var "v3"))
 (.letE (some "v5") (.binOp (.fp .neg .binary32 .binary32 false false) (.binOp .mul (.var "v1") (.var "v3")) (integer (0)))
 (.letE (some "v6") (.binOp .minus (.var "v4") (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp .plus (.binOp .mul (.var "v1") (.binOp (.fp .expm1 .binary32 .binary32 false false) (.var "v4") (integer (0)))) (.binOp .mul (.var "v2") (.binOp (.fp .expm1 .binary32 .binary32 false false) (.var "v5") (integer (0))))) (integer (0))))
 (.ifE (.letE (some "v7") (.binOp (.fp .abs .binary32 .binary32 false false) (.var "v6") (integer (0)))
 (.letE (some "v8") (ieee32 1065353216)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v7") (.var "v8")) (boolean true))))
 (.binOp .mul (.var "v1") (.binOp (.fp .expm1 .binary32 .binary32 false false) (.var "v6") (integer (0))))
 (.binOp .minus (.binOp .div (ieee32 1065353216) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 0) (integer (0))) (integer (0))))) (.var "v1")))))))))
def ml_frameworks_6_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_6_alt1_checked : checkSnapshot ml_frameworks_6_alt1 ml_frameworks_6_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_6_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_6_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_6_alt1_expected = true :=
  evaluates_of_check ml_frameworks_6_alt1_checked

-- ml-frameworks/7 original "PyTorch CPU log_softmax, x - (max + log(sum))"
def ml_frameworks_7 : Expr :=
  (.letE (some "v1") (.binOp (.fp .max .binary32 .binary32 false false) (ieee32 1174237904) (ieee32 1174227904))
 (.letE (some "v2") (.binOp .plus (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 1174237904) (.var "v1")) (integer (0))) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 1174227904) (.var "v1")) (integer (0))))
 (.binOp .minus (ieee32 1174237904) (.binOp .plus (.var "v1") (.binOp (.fp .log .binary32 .binary32 false false) (.var "v2") (integer (0)))))))
def ml_frameworks_7_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3153068032)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_7_checked : checkSnapshot ml_frameworks_7 ml_frameworks_7_expected = true := by
  decide +kernel
theorem ml_frameworks_7_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_7) stateInit actual final ∧
      sameObservation actual ml_frameworks_7_expected = true :=
  evaluates_of_check ml_frameworks_7_checked

-- ml-frameworks/7 alt1 "PyTorch CPU log_softmax, x - (max + log(sum))"
def ml_frameworks_7_alt1 : Expr :=
  (.letE (some "v1") (.binOp (.fp .max .binary32 .binary32 false false) (ieee32 1174237904) (ieee32 1174227904))
 (.letE (some "v2") (.binOp .plus (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 1174237904) (.var "v1")) (integer (0))) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 1174227904) (.var "v1")) (integer (0))))
 (.binOp .minus (.binOp .minus (ieee32 1174237904) (.var "v1")) (.binOp (.fp .log .binary32 .binary32 false false) (.var "v2") (integer (0))))))
def ml_frameworks_7_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3153546623)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_7_alt1_checked : checkSnapshot ml_frameworks_7_alt1 ml_frameworks_7_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_7_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_7_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_7_alt1_expected = true :=
  evaluates_of_check ml_frameworks_7_alt1_checked

-- ml-frameworks/8 original "TensorFlow XLA softplus"
def ml_frameworks_8 : Expr :=
  (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 3265839104) (integer (0))) (ieee32 1065353216)) (integer (0)))
def ml_frameworks_8_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_8_checked : checkSnapshot ml_frameworks_8 ml_frameworks_8_expected = true := by
  decide +kernel
theorem ml_frameworks_8_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_8) stateInit actual final ∧
      sameObservation actual ml_frameworks_8_expected = true :=
  evaluates_of_check ml_frameworks_8_checked

-- ml-frameworks/8 alt1 "TensorFlow XLA softplus"
def ml_frameworks_8_alt1 : Expr :=
  (.ifE (.letE (some "v1") (ieee32 3265839104)
 (.letE (some "v2") (ieee32 1096750082)
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v1") (.var "v2")) (boolean true))))
 (ieee32 3265839104)
 (.ifE (.letE (some "v3") (ieee32 3265839104)
 (.letE (some "v4") (ieee32 3244233730)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v3") (.var "v4")) (boolean true))))
 (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 3265839104) (integer (0)))
 (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 3265839104) (integer (0))) (ieee32 1065353216)) (integer (0)))))
def ml_frameworks_8_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 43687768)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_8_alt1_checked : checkSnapshot ml_frameworks_8_alt1 ml_frameworks_8_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_8_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_8_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_8_alt1_expected = true :=
  evaluates_of_check ml_frameworks_8_alt1_checked

-- ml-frameworks/8 alt2 "TensorFlow XLA softplus"
def ml_frameworks_8_alt2 : Expr :=
  (.ifE (.letE (some "v1") (ieee32 3265839104)
 (.letE (some "v2") (ieee32 1096750082)
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v1") (.var "v2")) (boolean true))))
 (ieee32 3265839104)
 (.ifE (.letE (some "v3") (ieee32 3265839104)
 (.letE (some "v4") (ieee32 3244233730)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v3") (.var "v4")) (boolean true))))
 (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 3265839104) (integer (0)))
 (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 3265839104) (integer (0))) (integer (0)))))
def ml_frameworks_8_alt2_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 43687768)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_8_alt2_checked : checkSnapshot ml_frameworks_8_alt2 ml_frameworks_8_alt2_expected = true := by
  decide +kernel
theorem ml_frameworks_8_alt2_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_8_alt2) stateInit actual final ∧
      sameObservation actual ml_frameworks_8_alt2_expected = true :=
  evaluates_of_check ml_frameworks_8_alt2_checked

-- ml-frameworks/9 original "PyTorch Binomial log-normalizer"
def ml_frameworks_9 : Expr :=
  (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 1119617024) (integer (0))) (integer (0)))
def ml_frameworks_9_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 2139095040)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_9_checked : checkSnapshot ml_frameworks_9 ml_frameworks_9_expected = true := by
  decide +kernel
theorem ml_frameworks_9_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_9) stateInit actual final ∧
      sameObservation actual ml_frameworks_9_expected = true :=
  evaluates_of_check ml_frameworks_9_checked

-- ml-frameworks/9 alt1 "PyTorch Binomial log-normalizer"
def ml_frameworks_9_alt1 : Expr :=
  (.binOp .plus (.binOp .div (.binOp .plus (.binOp (.fp .max .binary32 .binary32 false false) (ieee32 1119617024) (ieee32 0)) (.binOp .minus (ieee32 1119617024) (.binOp (.fp .min .binary32 .binary32 false false) (ieee32 1119617024) (ieee32 0)))) (ieee32 1073741824)) (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (.binOp (.fp .abs .binary32 .binary32 false false) (ieee32 1119617024) (integer (0))) (integer (0))) (integer (0))) (integer (0))))
def ml_frameworks_9_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1119617024)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_9_alt1_checked : checkSnapshot ml_frameworks_9_alt1 ml_frameworks_9_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_9_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_9_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_9_alt1_expected = true :=
  evaluates_of_check ml_frameworks_9_alt1_checked

-- ml-frameworks/10 original "PyTorch SigmoidTransform log-abs-det-Jacobian"
def ml_frameworks_10 : Expr :=
  (.letE (some "v1") (.binOp .div (ieee32 1065353216) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110018048) (integer (0))) (integer (0)))))
 (.binOp (.fp .neg .binary32 .binary32 false false) (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (.binOp .div (ieee32 1065353216) (.var "v1")) (.binOp .div (ieee32 1065353216) (.binOp .minus (ieee32 1065353216) (.var "v1")))) (integer (0))) (integer (0))))
def ml_frameworks_10_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 4286578688)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_10_checked : checkSnapshot ml_frameworks_10 ml_frameworks_10_expected = true := by
  decide +kernel
theorem ml_frameworks_10_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_10) stateInit actual final ∧
      sameObservation actual ml_frameworks_10_expected = true :=
  evaluates_of_check ml_frameworks_10_checked

-- ml-frameworks/10 alt1 "PyTorch SigmoidTransform log-abs-det-Jacobian"
def ml_frameworks_10_alt1 : Expr :=
  (.binOp .minus (.binOp (.fp .neg .binary32 .binary32 false false) (.ifE (.letE (some "v1") (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110018048) (integer (0)))
 (.letE (some "v2") (ieee32 1101004800)
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v1") (.var "v2")) (boolean true))))
 (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110018048) (integer (0)))
 (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110018048) (integer (0))) (integer (0))) (integer (0)))) (integer (0))) (.ifE (.letE (some "v3") (ieee32 1110018048)
 (.letE (some "v4") (ieee32 1101004800)
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v3") (.var "v4")) (boolean true))))
 (ieee32 1110018048)
 (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 1110018048) (integer (0))) (integer (0)))))
def ml_frameworks_10_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3257501696)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_10_alt1_checked : checkSnapshot ml_frameworks_10_alt1 ml_frameworks_10_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_10_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_10_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_10_alt1_expected = true :=
  evaluates_of_check ml_frameworks_10_alt1_checked

-- ml-frameworks/11 original "TensorFlow NegativeBinomial unnormalized log-probability"
def ml_frameworks_11 : Expr :=
  (.letE (some "v1") (.binOp .div (ieee32 1065353216) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110786048) (integer (0))) (integer (0)))))
 (.binOp .plus (.binOp .mul (ieee32 1099660288) (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (.var "v1") (integer (0))) (integer (0)))) (.binOp .mul (ieee32 1105827840) (.binOp (.fp .log .binary32 .binary32 false false) (.var "v1") (integer (0))))))
def ml_frameworks_11_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 4286578688)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_11_checked : checkSnapshot ml_frameworks_11 ml_frameworks_11_expected = true := by
  decide +kernel
theorem ml_frameworks_11_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_11) stateInit actual final ∧
      sameObservation actual ml_frameworks_11_expected = true :=
  evaluates_of_check ml_frameworks_11_checked

-- ml-frameworks/11 alt1 "TensorFlow NegativeBinomial unnormalized log-probability"
def ml_frameworks_11_alt1 : Expr :=
  (.letE (some "v5") (.ifE (.letE (some "v1") (ieee32 1110786048)
 (.letE (some "v2") (ieee32 1096750082)
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v1") (.var "v2")) (boolean true))))
 (ieee32 1110786048)
 (.ifE (.letE (some "v3") (ieee32 1110786048)
 (.letE (some "v4") (ieee32 3244233730)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v3") (.var "v4")) (boolean true))))
 (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 1110786048) (integer (0)))
 (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 1110786048) (integer (0))) (integer (0)))))
 (.letE (some "v10") (.ifE (.letE (some "v6") (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110786048) (integer (0)))
 (.letE (some "v7") (ieee32 1096750082)
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v6") (.var "v7")) (boolean true))))
 (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110786048) (integer (0)))
 (.ifE (.letE (some "v8") (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110786048) (integer (0)))
 (.letE (some "v9") (ieee32 3244233730)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v8") (.var "v9")) (boolean true))))
 (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110786048) (integer (0))) (integer (0)))
 (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 1110786048) (integer (0))) (integer (0))) (integer (0)))))
 (.binOp .plus (.binOp .mul (ieee32 1099660288) (.binOp (.fp .neg .binary32 .binary32 false false) (.var "v5") (integer (0)))) (.binOp .mul (ieee32 1105827840) (.binOp (.fp .neg .binary32 .binary32 false false) (.var "v10") (integer (0)))))))
def ml_frameworks_11_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3292889878)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_11_alt1_checked : checkSnapshot ml_frameworks_11_alt1 ml_frameworks_11_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_11_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_11_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_11_alt1_expected = true :=
  evaluates_of_check ml_frameworks_11_alt1_checked

-- ml-frameworks/12 original "TensorFlow XLA asinh"
def ml_frameworks_12 : Expr :=
  (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (ieee32 3190816768) (.binOp (.fp .sqrt .binary32 .binary32 false false) (.binOp .plus (.binOp .mul (ieee32 3190816768) (ieee32 3190816768)) (ieee32 1065353216)) (integer (0)))) (integer (0)))
def ml_frameworks_12_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3190760723)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_12_checked : checkSnapshot ml_frameworks_12 ml_frameworks_12_expected = true := by
  decide +kernel
theorem ml_frameworks_12_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_12) stateInit actual final ∧
      sameObservation actual ml_frameworks_12_expected = true :=
  evaluates_of_check ml_frameworks_12_checked

-- ml-frameworks/12 alt1 "TensorFlow XLA asinh"
def ml_frameworks_12_alt1 : Expr :=
  (.letE (some "v1") (.binOp (.fp .abs .binary32 .binary32 false false) (ieee32 3190816768) (integer (0)))
 (.letE (some "v4") (.ifE (.letE (some "v2") (.var "v1")
 (.letE (some "v3") (ieee32 1602224127)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v2") (.var "v3")) (boolean true))))
 (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (.var "v1") (.binOp (.fp .sqrt .binary32 .binary32 false false) (.binOp .plus (.binOp .mul (.var "v1") (.var "v1")) (ieee32 1065353216)) (integer (0)))) (integer (0)))
 (.binOp .plus (.binOp (.fp .log .binary32 .binary32 false false) (.var "v1") (integer (0))) (.binOp (.fp .log .binary32 .binary32 false false) (ieee32 1073741824) (integer (0)))))
 (.binOp (.fp .copySign .binary32 .binary32 false false) (.var "v4") (ieee32 3190816768))))
def ml_frameworks_12_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3190760719)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_12_alt1_checked : checkSnapshot ml_frameworks_12_alt1 ml_frameworks_12_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_12_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_12_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_12_alt1_expected = true :=
  evaluates_of_check ml_frameworks_12_alt1_checked

-- ml-frameworks/12 alt2 "TensorFlow XLA asinh"
def ml_frameworks_12_alt2 : Expr :=
  (.letE (some "v1") (.binOp (.fp .abs .binary32 .binary32 false false) (ieee32 3190816768) (integer (0)))
 (.letE (some "v6") (.ifE (.letE (some "v2") (.var "v1")
 (.letE (some "v3") (ieee32 1602224127)
 (andThen (.binOp (.fp .ge .binary32 .binary32 false false) (.var "v2") (.var "v3")) (boolean true))))
 (.binOp .plus (.binOp (.fp .log .binary32 .binary32 false false) (.var "v1") (integer (0))) (.binOp (.fp .log .binary32 .binary32 false false) (ieee32 1073741824) (integer (0))))
 (.ifE (.letE (some "v4") (.var "v1")
 (.letE (some "v5") (ieee32 1065353216)
 (andThen (.binOp .le (.var "v4") (.var "v5")) (boolean true))))
 (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp .plus (.var "v1") (.binOp .div (.binOp .mul (.var "v1") (.var "v1")) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .sqrt .binary32 .binary32 false false) (.binOp .plus (.binOp .mul (.var "v1") (.var "v1")) (ieee32 1065353216)) (integer (0)))))) (integer (0)))
 (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (.var "v1") (.binOp (.fp .sqrt .binary32 .binary32 false false) (.binOp .plus (.binOp .mul (.var "v1") (.var "v1")) (ieee32 1065353216)) (integer (0)))) (integer (0)))))
 (.binOp (.fp .copySign .binary32 .binary32 false false) (.var "v6") (ieee32 3190816768))))
def ml_frameworks_12_alt2_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3190760721)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_12_alt2_checked : checkSnapshot ml_frameworks_12_alt2 ml_frameworks_12_alt2_expected = true := by
  decide +kernel
theorem ml_frameworks_12_alt2_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_12_alt2) stateInit actual final ∧
      sameObservation actual ml_frameworks_12_alt2_expected = true :=
  evaluates_of_check ml_frameworks_12_alt2_checked

-- ml-frameworks/13 original "TensorFlow XLA logistic"
def ml_frameworks_13 : Expr :=
  (.binOp .plus (ieee32 1056964608) (.binOp .mul (ieee32 1056964608) (.binOp (.fp .tanh .binary32 .binary32 false false) (.binOp .mul (ieee32 1056964608) (ieee32 3260809216)) (integer (0)))))
def ml_frameworks_13_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_13_checked : checkSnapshot ml_frameworks_13 ml_frameworks_13_expected = true := by
  decide +kernel
theorem ml_frameworks_13_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_13) stateInit actual final ∧
      sameObservation actual ml_frameworks_13_expected = true :=
  evaluates_of_check ml_frameworks_13_checked

-- ml-frameworks/13 alt1 "TensorFlow XLA logistic"
def ml_frameworks_13_alt1 : Expr :=
  (.binOp .div (ieee32 1065353216) (.binOp .plus (ieee32 1065353216) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp (.fp .neg .binary32 .binary32 false false) (ieee32 3260809216) (integer (0))) (integer (0)))))
def ml_frameworks_13_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 399055289)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_13_alt1_checked : checkSnapshot ml_frameworks_13_alt1 ml_frameworks_13_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_13_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_13_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_13_alt1_expected = true :=
  evaluates_of_check ml_frameworks_13_alt1_checked

-- ml-frameworks/14 original "TensorFlow Lite MeanStddevNormalization variance, 4 elements"
def ml_frameworks_14 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (.binOp .plus (ieee32 1120403456) (ieee32 1120403456)) (ieee32 1120403456)) (ieee32 1120403456)) (ieee32 1082130432))
 (.binOp .minus (.binOp .div (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 1120403456) (ieee32 1120403456)) (.binOp .mul (ieee32 1120403456) (ieee32 1120403456))) (.binOp .mul (ieee32 1120403456) (ieee32 1120403456))) (.binOp .mul (ieee32 1120403456) (ieee32 1120403456))) (ieee32 1082130432)) (.binOp .mul (.var "v1") (.var "v1"))))
def ml_frameworks_14_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_14_checked : checkSnapshot ml_frameworks_14 ml_frameworks_14_expected = true := by
  decide +kernel
theorem ml_frameworks_14_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_14) stateInit actual final ∧
      sameObservation actual ml_frameworks_14_expected = true :=
  evaluates_of_check ml_frameworks_14_checked

-- ml-frameworks/14 alt1 "TensorFlow Lite MeanStddevNormalization variance, 4 elements"
def ml_frameworks_14_alt1 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (.binOp .plus (ieee32 1120403456) (ieee32 1120403456)) (ieee32 1120403456)) (ieee32 1120403456)) (ieee32 1082130432))
 (.binOp .div (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (.binOp .minus (ieee32 1120403456) (.var "v1")) (.binOp .minus (ieee32 1120403456) (.var "v1"))) (.binOp .mul (.binOp .minus (ieee32 1120403456) (.var "v1")) (.binOp .minus (ieee32 1120403456) (.var "v1")))) (.binOp .mul (.binOp .minus (ieee32 1120403456) (.var "v1")) (.binOp .minus (ieee32 1120403456) (.var "v1")))) (.binOp .mul (.binOp .minus (ieee32 1120403456) (.var "v1")) (.binOp .minus (ieee32 1120403456) (.var "v1")))) (ieee32 1082130432)))
def ml_frameworks_14_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_14_alt1_checked : checkSnapshot ml_frameworks_14_alt1 ml_frameworks_14_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_14_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_14_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_14_alt1_expected = true :=
  evaluates_of_check ml_frameworks_14_alt1_checked

-- ml-frameworks/15 original "TensorFlow StudentT log(1 + y^2/df)"
def ml_frameworks_15 : Expr :=
  (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (ieee32 1065353216) (.binOp .div (.binOp .mul (ieee32 0) (ieee32 0)) (ieee32 1140459110))) (integer (0)))
def ml_frameworks_15_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_15_checked : checkSnapshot ml_frameworks_15 ml_frameworks_15_expected = true := by
  decide +kernel
theorem ml_frameworks_15_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_15) stateInit actual final ∧
      sameObservation actual ml_frameworks_15_expected = true :=
  evaluates_of_check ml_frameworks_15_checked

-- ml-frameworks/15 alt1 "TensorFlow StudentT log(1 + y^2/df)"
def ml_frameworks_15_alt1 : Expr :=
  (.binOp (.fp .log1p .binary32 .binary32 false false) (.binOp .div (.binOp .mul (ieee32 0) (ieee32 0)) (ieee32 1140459110)) (integer (0)))
def ml_frameworks_15_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 0)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_15_alt1_checked : checkSnapshot ml_frameworks_15_alt1 ml_frameworks_15_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_15_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_15_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_15_alt1_expected = true :=
  evaluates_of_check ml_frameworks_15_alt1_checked

-- ml-frameworks/16 original "TensorFlow MVN log-determinant, 3x3"
def ml_frameworks_16 : Expr :=
  (.letE (some "v1") (.binOp .mul (.binOp .mul (ieee32 1073741824) (ieee32 1073741824)) (ieee32 1073741824))
 (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .mul (.var "v1") (.var "v1")) (integer (0))))
def ml_frameworks_16_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1082463634)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_16_checked : checkSnapshot ml_frameworks_16 ml_frameworks_16_expected = true := by
  decide +kernel
theorem ml_frameworks_16_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_16) stateInit actual final ∧
      sameObservation actual ml_frameworks_16_expected = true :=
  evaluates_of_check ml_frameworks_16_checked

-- ml-frameworks/16 alt1 "TensorFlow MVN log-determinant, 3x3"
def ml_frameworks_16_alt1 : Expr :=
  (.binOp .mul (ieee32 1073741824) (.binOp .plus (.binOp .plus (.binOp (.fp .log .binary32 .binary32 false false) (ieee32 1073741824) (integer (0))) (.binOp (.fp .log .binary32 .binary32 false false) (ieee32 1073741824) (integer (0)))) (.binOp (.fp .log .binary32 .binary32 false false) (ieee32 1073741824) (integer (0)))))
def ml_frameworks_16_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1082463634)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_16_alt1_checked : checkSnapshot ml_frameworks_16_alt1 ml_frameworks_16_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_16_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_16_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_16_alt1_expected = true :=
  evaluates_of_check ml_frameworks_16_alt1_checked

-- ml-frameworks/17 original "TensorFlow GMM log-sum-exp, 3 components"
def ml_frameworks_17 : Expr :=
  (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (.binOp .plus (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 3288858624) (integer (0))) (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 3288858624) (integer (0)))) (.binOp (.fp .exp .binary32 .binary32 false false) (ieee32 3288858624) (integer (0)))) (integer (0)))
def ml_frameworks_17_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 4286578688)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_17_checked : checkSnapshot ml_frameworks_17 ml_frameworks_17_expected = true := by
  decide +kernel
theorem ml_frameworks_17_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_17) stateInit actual final ∧
      sameObservation actual ml_frameworks_17_expected = true :=
  evaluates_of_check ml_frameworks_17_checked

-- ml-frameworks/17 alt1 "TensorFlow GMM log-sum-exp, 3 components"
def ml_frameworks_17_alt1 : Expr :=
  (.letE (some "v1") (.binOp (.fp .max .binary32 .binary32 false false) (ieee32 3288858624) (.binOp (.fp .max .binary32 .binary32 false false) (ieee32 3288858624) (ieee32 3288858624)))
 (.binOp .plus (.binOp (.fp .log .binary32 .binary32 false false) (.binOp .plus (.binOp .plus (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 3288858624) (.var "v1")) (integer (0))) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 3288858624) (.var "v1")) (integer (0)))) (.binOp (.fp .exp .binary32 .binary32 false false) (.binOp .minus (ieee32 3288858624) (.var "v1")) (integer (0)))) (integer (0))) (.var "v1")))
def ml_frameworks_17_alt1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3288840624)), .lit (.bool false), .lit (.bool false)]
theorem ml_frameworks_17_alt1_checked : checkSnapshot ml_frameworks_17_alt1 ml_frameworks_17_alt1_expected = true := by
  decide +kernel
theorem ml_frameworks_17_alt1_evaluates : ∃ actual final,
    Evaluates (snapshot ml_frameworks_17_alt1) stateInit actual final ∧
      sameObservation actual ml_frameworks_17_alt1_expected = true :=
  evaluates_of_check ml_frameworks_17_alt1_checked

end Cjr.Benchmarks.FPBench.Suite
