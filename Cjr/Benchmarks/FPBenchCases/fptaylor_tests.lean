import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- fptaylor-tests/1 original "intro-example"
def fptaylor_tests_1 : Expr :=
  (.binOp .div (ieee64 4647494913120796672) (.binOp .plus (ieee64 4647494913120796672) (ieee64 4607182418800017408)))
def fptaylor_tests_1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4607164422397910033)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_1_checked : checkSnapshot fptaylor_tests_1 fptaylor_tests_1_expected = true := by
  decide +kernel
theorem fptaylor_tests_1_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_1) stateInit actual final ∧
      sameObservation actual fptaylor_tests_1_expected = true :=
  evaluates_of_check fptaylor_tests_1_checked

-- fptaylor-tests/2 original "sec4-example"
def fptaylor_tests_2 : Expr :=
  (.letE (some "v1") (.binOp .mul (ieee64 4609436470413516341) (ieee64 4609436470413516341))
 (.binOp .div (.binOp .minus (.var "v1") (ieee64 4607182418800017408)) (.binOp .minus (.binOp .mul (.var "v1") (.var "v1")) (ieee64 4607182418800017408))))
def fptaylor_tests_2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4599211954263407503)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_2_checked : checkSnapshot fptaylor_tests_2 fptaylor_tests_2_expected = true := by
  decide +kernel
theorem fptaylor_tests_2_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_2) stateInit actual final ∧
      sameObservation actual fptaylor_tests_2_expected = true :=
  evaluates_of_check fptaylor_tests_2_checked

-- fptaylor-tests/3 original "test01_sum3"
def fptaylor_tests_3 : Expr :=
  (.letE (some "v1") (.binOp .minus (.binOp .plus (ieee32 1069547520) (ieee32 1069547520)) (ieee32 1069547520))
 (.letE (some "v2") (.binOp .minus (.binOp .plus (ieee32 1069547520) (ieee32 1069547520)) (ieee32 1069547520))
 (.letE (some "v3") (.binOp .minus (.binOp .plus (ieee32 1069547520) (ieee32 1069547520)) (ieee32 1069547520))
 (.binOp .plus (.binOp .plus (.var "v1") (.var "v2")) (.var "v3")))))
def fptaylor_tests_3_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1083179008)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_3_checked : checkSnapshot fptaylor_tests_3 fptaylor_tests_3_expected = true := by
  decide +kernel
theorem fptaylor_tests_3_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_3) stateInit actual final ∧
      sameObservation actual fptaylor_tests_3_expected = true :=
  evaluates_of_check fptaylor_tests_3_checked

-- fptaylor-tests/4 original "test02_sum8"
def fptaylor_tests_4 : Expr :=
  (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (ieee64 4609434218613702656) (ieee64 4609434218613702656)) (ieee64 4609434218613702656)) (ieee64 4609434218613702656)) (ieee64 4609434218613702656)) (ieee64 4609434218613702656)) (ieee64 4609434218613702656)) (ieee64 4609434218613702656))
def fptaylor_tests_4_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622945017495814144)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_4_checked : checkSnapshot fptaylor_tests_4 fptaylor_tests_4_expected = true := by
  decide +kernel
theorem fptaylor_tests_4_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_4) stateInit actual final ∧
      sameObservation actual fptaylor_tests_4_expected = true :=
  evaluates_of_check fptaylor_tests_4_checked

-- fptaylor-tests/5 original "test03_nonlin2"
def fptaylor_tests_5 : Expr :=
  (.binOp .div (.binOp .plus (ieee64 4602678819172646912) (ieee64 13826501215990159770)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 13826501215990159770)))
def fptaylor_tests_5_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13810395485894182430)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_5_checked : checkSnapshot fptaylor_tests_5 fptaylor_tests_5_expected = true := by
  decide +kernel
theorem fptaylor_tests_5_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_5) stateInit actual final ∧
      sameObservation actual fptaylor_tests_5_expected = true :=
  evaluates_of_check fptaylor_tests_5_checked

-- fptaylor-tests/6 original "test04_dqmom9"
def fptaylor_tests_6 : Expr :=
  (.letE (some "v1") (.binOp .mul (.binOp .mul (ieee64 4602678864208643186) (.binOp .minus (ieee64 0) (ieee64 0))) (.binOp .mul (ieee64 13837309855095848960) (.binOp .mul (.binOp .mul (ieee64 4607182418800017408) (.binOp .div (ieee64 4602678864208643186) (ieee64 4602678864208643186))) (.binOp .div (ieee64 4602678864208643186) (ieee64 4602678864208643186)))))
 (.letE (some "v2") (.binOp .mul (.binOp .mul (ieee64 4602678864208643186) (.binOp .minus (ieee64 0) (ieee64 0))) (.binOp .mul (ieee64 13837309855095848960) (.binOp .mul (.binOp .mul (ieee64 4607182418800017408) (.binOp .div (ieee64 4602678864208643186) (ieee64 4602678864208643186))) (.binOp .div (ieee64 4602678864208643186) (ieee64 4602678864208643186)))))
 (.letE (some "v3") (.binOp .mul (.binOp .mul (ieee64 4602678864208643186) (.binOp .minus (ieee64 0) (ieee64 0))) (.binOp .mul (ieee64 13837309855095848960) (.binOp .mul (.binOp .mul (ieee64 4607182418800017408) (.binOp .div (ieee64 4602678864208643186) (ieee64 4602678864208643186))) (.binOp .div (ieee64 4602678864208643186) (ieee64 4602678864208643186)))))
 (.binOp .plus (ieee64 0) (.binOp .plus (.binOp .mul (.var "v3") (ieee64 4607182418800017408)) (.binOp .plus (.binOp .mul (.var "v2") (ieee64 4607182418800017408)) (.binOp .plus (.binOp .mul (.var "v1") (ieee64 4607182418800017408)) (ieee64 0))))))))
def fptaylor_tests_6_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_6_checked : checkSnapshot fptaylor_tests_6 fptaylor_tests_6_expected = true := by
  decide +kernel
theorem fptaylor_tests_6_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_6) stateInit actual final ∧
      sameObservation actual fptaylor_tests_6_expected = true :=
  evaluates_of_check fptaylor_tests_6_checked

-- fptaylor-tests/7 original "test05_nonlin1, r4"
def fptaylor_tests_7 : Expr :=
  (.letE (some "v1") (.binOp .minus (ieee64 4609434241131700793) (ieee64 4607182418800017408))
 (.letE (some "v2") (.binOp .mul (ieee64 4609434241131700793) (ieee64 4609434241131700793))
 (.binOp .div (.var "v1") (.binOp .minus (.var "v2") (ieee64 4607182418800017408)))))
def fptaylor_tests_7_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4600877364910208730)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_7_checked : checkSnapshot fptaylor_tests_7 fptaylor_tests_7_expected = true := by
  decide +kernel
theorem fptaylor_tests_7_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_7) stateInit actual final ∧
      sameObservation actual fptaylor_tests_7_expected = true :=
  evaluates_of_check fptaylor_tests_7_checked

-- fptaylor-tests/8 original "test05_nonlin1, test2"
def fptaylor_tests_8 : Expr :=
  (.binOp .div (ieee64 4607182418800017408) (.binOp .plus (ieee64 4609434241131700793) (ieee64 4607182418800017408)))
def fptaylor_tests_8_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4600877364910208730)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_8_checked : checkSnapshot fptaylor_tests_8 fptaylor_tests_8_expected = true := by
  decide +kernel
theorem fptaylor_tests_8_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_8) stateInit actual final ∧
      sameObservation actual fptaylor_tests_8_expected = true :=
  evaluates_of_check fptaylor_tests_8_checked

-- fptaylor-tests/9 original "test06_sums4, sum1"
def fptaylor_tests_9 : Expr :=
  (.binOp .plus (.binOp .plus (.binOp .plus (ieee32 1056964608) (ieee32 1056964608)) (ieee32 1056964608)) (ieee32 1056964608))
def fptaylor_tests_9_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1073741824)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_9_checked : checkSnapshot fptaylor_tests_9 fptaylor_tests_9_expected = true := by
  decide +kernel
theorem fptaylor_tests_9_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_9) stateInit actual final ∧
      sameObservation actual fptaylor_tests_9_expected = true :=
  evaluates_of_check fptaylor_tests_9_checked

-- fptaylor-tests/10 original "test06_sums4, sum2"
def fptaylor_tests_10 : Expr :=
  (.binOp .plus (.binOp .plus (ieee32 1056964608) (ieee32 1056964608)) (.binOp .plus (ieee32 1056964608) (ieee32 1056964608)))
def fptaylor_tests_10_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1073741824)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_tests_10_checked : checkSnapshot fptaylor_tests_10 fptaylor_tests_10_expected = true := by
  decide +kernel
theorem fptaylor_tests_10_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_tests_10) stateInit actual final ∧
      sameObservation actual fptaylor_tests_10_expected = true :=
  evaluates_of_check fptaylor_tests_10_checked

end Cjr.Benchmarks.FPBench.Suite
