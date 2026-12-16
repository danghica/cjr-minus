import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- apron/1 original "Arrow-Hurwicz"
def apron_1 : Expr :=
  (.letE (some "v1") (ieee64 4607182418800017408)
 (.letE (some "v2") (ieee64 13830554455654793216)
 (.letE (some "v3") (ieee64 13830554455654793216)
 (.letE (some "v4") (ieee64 4602678819172646912)
 (.varBind "v5" (ieee64 4602678819172646912)
 (.varBind "v6" (ieee64 4602678819172646912)
 (.varBind "v7" (ieee64 4604930618986332160)
 (.varBind "v8" (ieee64 4606056518893174784)
 (loop "v11" "capped" 8 (.letE (some "v9") (.binOp (.fp .max .binary64 .binary64 false false) (.binOp (.fp .abs .binary64 .binary64 false false) (.binOp .minus (.var "v7") (.var "v5")) (integer (0))) (.binOp (.fp .abs .binary64 .binary64 false false) (.binOp .minus (.var "v8") (.var "v6")) (integer (0))))
 (.letE (some "v10") (ieee64 4472406533629990549)
 (andThen (.binOp (.fp .gt .binary64 .binary64 false false) (.var "v9") (.var "v10")) (boolean true))))
 (.seq (.assign "v5" (.var "v7"))
 (.seq (.assign "v6" (.var "v8"))
 (.seq (.assign "v7" (.binOp .minus (.var "v5") (.binOp .mul (.var "v4") (.binOp .plus (.binOp .mul (.var "v1") (.var "v5")) (.binOp .mul (.var "v2") (.var "v6"))))))
 (.seq (.assign "v8" (.binOp (.fp .max .binary64 .binary64 false false) (.binOp .plus (.var "v6") (.binOp .mul (.binOp .div (.var "v4") (ieee64 4611686018427387904)) (.binOp .minus (.binOp .mul (.var "v2") (.var "v5")) (.var "v3")))) (ieee64 0)))
 (.val (.lit .unit))))))
 (.struct [] [(.var "v7"), (.var "v8")]))))))))))
def apron_1_expected : Val := .struct [.struct [.lit (.float64 (BitVec.ofNat 64 4607327279456976896)), .lit (.float64 (BitVec.ofNat 64 4607301028616863744))], .lit (.bool true), .lit (.bool false)]
theorem apron_1_checked : checkSnapshot apron_1 apron_1_expected = true := by
  decide +kernel
theorem apron_1_evaluates : ∃ actual final,
    Evaluates (snapshot apron_1) stateInit actual final ∧
      sameObservation actual apron_1_expected = true :=
  evaluates_of_check apron_1_checked

-- apron/2 original "Euler Oscillator"
def apron_2 : Expr :=
  (.letE (some "v1") (ieee64 4576918229304087675)
 (.varBind "v2" (ieee64 4602678819172646912)
 (.varBind "v3" (ieee64 4602678819172646912)
 (loop "v6" "unbounded" 8 (boolean true)
 (.letE (some "v4") (.binOp .minus (.binOp .mul (.var "v2") (.binOp .minus (ieee64 4607182418800017408) (.var "v1"))) (.binOp .mul (.var "v1") (.var "v3")))
 (.letE (some "v5") (.binOp .plus (.var "v3") (.binOp .mul (.var "v1") (.var "v2")))
 (.seq (.assign "v2" (.var "v4"))
 (.seq (.assign "v3" (.var "v5"))
 (.val (.lit .unit))))))
 (.struct [] [(.var "v3"), (.var "v2")])))))
def apron_2_expected : Val := .struct [.struct [.lit (.float64 (BitVec.ofNat 64 4603014142288708293)), .lit (.float64 (BitVec.ofNat 64 4601263379293572014))], .lit (.bool false), .lit (.bool true)]
theorem apron_2_checked : checkSnapshot apron_2 apron_2_expected = true := by
  decide +kernel
theorem apron_2_evaluates : ∃ actual final,
    Evaluates (snapshot apron_2) stateInit actual final ∧
      sameObservation actual apron_2_expected = true :=
  evaluates_of_check apron_2_checked

-- apron/3 original "Filter"
def apron_3 : Expr :=
  (.varBind "v1" (ieee64 4602678819172646912)
 (.varBind "v2" (ieee64 4602678819172646912)
 (loop "v3" "unbounded" 8 (boolean true)
 (.seq (.assign "v1" (.binOp .minus (.binOp .mul (ieee64 4604930618986332160) (.var "v1")) (.binOp .mul (ieee64 4593671619917905920) (.var "v2"))))
 (.seq (.assign "v2" (.var "v1"))
 (.val (.lit .unit))))
 (.var "v2"))))
def apron_3_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4577864508181053440)), .lit (.bool false), .lit (.bool true)]
theorem apron_3_checked : checkSnapshot apron_3 apron_3_expected = true := by
  decide +kernel
theorem apron_3_evaluates : ∃ actual final,
    Evaluates (snapshot apron_3) stateInit actual final ∧
      sameObservation actual apron_3_expected = true :=
  evaluates_of_check apron_3_checked

-- apron/4 original "Symplectic Oscillator"
def apron_4 : Expr :=
  (.letE (some "v1") (ieee64 4591870180066957722)
 (.varBind "v2" (ieee64 4602678819172646912)
 (.varBind "v3" (ieee64 13830554455654793216)
 (loop "v6" "capped" 8 (.letE (some "v4") (.var "v3")
 (.letE (some "v5") (ieee64 4602678819172646912)
 (andThen (.binOp (.fp .ge .binary64 .binary64 false false) (.var "v4") (.var "v5")) (boolean true))))
 (.seq (.assign "v2" (.binOp .plus (.binOp .mul (.binOp .minus (ieee64 4607182418800017408) (.binOp .div (.var "v1") (ieee64 4611686018427387904))) (.var "v2")) (.binOp .mul (.binOp .minus (.var "v1") (.binOp .div (.binOp (.fp .pow .binary64 .binary64 false false) (.var "v1") (ieee64 4613937818241073152)) (ieee64 4616189618054758400))) (.var "v3"))))
 (.seq (.assign "v3" (.binOp .plus (.binOp .mul (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v1") (integer (0))) (.var "v2")) (.binOp .mul (.binOp .minus (ieee64 4607182418800017408) (.binOp .div (.var "v1") (ieee64 4611686018427387904))) (.var "v3"))))
 (.val (.lit .unit))))
 (.struct [] [(.var "v2"), (.var "v3")])))))
def apron_4_expected : Val := .struct [.struct [.lit (.float64 (BitVec.ofNat 64 4602678819172646912)), .lit (.float64 (BitVec.ofNat 64 13830554455654793216))], .lit (.bool false), .lit (.bool false)]
theorem apron_4_checked : checkSnapshot apron_4 apron_4_expected = true := by
  decide +kernel
theorem apron_4_evaluates : ∃ actual final,
    Evaluates (snapshot apron_4) stateInit actual final ∧
      sameObservation actual apron_4_expected = true :=
  evaluates_of_check apron_4_checked

-- apron/5 original "Circle"
def apron_5 : Expr :=
  (.varBind "v1" (ieee64 0)
 (.varBind "v2" (ieee64 0)
 (.varBind "v3" (ieee64 0)
 (loop "v4" "unbounded" 8 (boolean true)
 (.seq (.assign "v1" (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4591870180066957722) (.binOp .mul (.var "v2") (.var "v2"))) (.binOp .mul (.var "v3") (.var "v3"))) (ieee64 4611686018427387904)))
 (.seq (.assign "v2" (.binOp .mul (.var "v2") (.var "v1")))
 (.seq (.assign "v3" (.binOp .mul (.var "v3") (.var "v1")))
 (.val (.lit .unit)))))
 (.struct [] [(.var "v2"), (.var "v3")])))))
def apron_5_expected : Val := .struct [.struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.float64 (BitVec.ofNat 64 0))], .lit (.bool false), .lit (.bool true)]
theorem apron_5_checked : checkSnapshot apron_5 apron_5_expected = true := by
  decide +kernel
theorem apron_5_evaluates : ∃ actual final,
    Evaluates (snapshot apron_5) stateInit actual final ∧
      sameObservation actual apron_5_expected = true :=
  evaluates_of_check apron_5_checked

-- apron/6 original "Flower"
def apron_6 : Expr :=
  (.varBind "v1" (ieee64 0)
 (.varBind "v2" (ieee64 0)
 (loop "v7" "capped" 8 (.letE (some "v5") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4594572339843380019) (.binOp .mul (.var "v1") (.var "v1"))) (.binOp .mul (.var "v2") (.var "v2"))) (ieee64 4611686018427387904))
 (.letE (some "v6") (ieee64 4591870180066957722)
 (andThen (.binOp (.fp .gt .binary64 .binary64 false false) (.var "v5") (.var "v6")) (boolean true))))
 (.letE (some "v3") (.binOp .div (.var "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4594572339843380019) (.binOp .mul (.var "v1") (.var "v1"))) (.binOp .mul (.var "v2") (.var "v2"))) (ieee64 4611686018427387904)))
 (.letE (some "v4") (.binOp .mul (.var "v2") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4594572339843380019) (.binOp .mul (.var "v1") (.var "v1"))) (.binOp .mul (.var "v2") (.var "v2"))) (ieee64 4611686018427387904)))
 (.seq (.assign "v1" (.var "v3"))
 (.seq (.assign "v2" (.var "v4"))
 (.val (.lit .unit))))))
 (.struct [] [(.var "v1"), (.var "v2")]))))
def apron_6_expected : Val := .struct [.struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.float64 (BitVec.ofNat 64 0))], .lit (.bool false), .lit (.bool false)]
theorem apron_6_checked : checkSnapshot apron_6 apron_6_expected = true := by
  decide +kernel
theorem apron_6_evaluates : ∃ actual final,
    Evaluates (snapshot apron_6) stateInit actual final ∧
      sameObservation actual apron_6_expected = true :=
  evaluates_of_check apron_6_checked

end Cjr.Benchmarks.FPBench.Suite
