import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- rosa/1 original "doppler1"
def rosa_1 : Expr :=
  (.letE (some "v1") (.binOp .plus (ieee64 4644537666646730342) (.binOp .mul (ieee64 4603579539098121011) (ieee64 4621819117588971520)))
 (.binOp .div (.binOp .mul (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v1") (integer (0))) (ieee64 4666728670025482240)) (.binOp .mul (.binOp .plus (.var "v1") (ieee64 0)) (.binOp .plus (.var "v1") (ieee64 0)))))
def rosa_1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13852416068161307985)), .lit (.bool false), .lit (.bool false)]
theorem rosa_1_checked : checkSnapshot rosa_1 rosa_1_expected = true := by
  decide +kernel
theorem rosa_1_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_1) stateInit actual final ∧
      sameObservation actual rosa_1_expected = true :=
  evaluates_of_check rosa_1_checked

-- rosa/2 original "doppler2"
def rosa_2 : Expr :=
  (.letE (some "v1") (.binOp .plus (ieee64 4644537666646730342) (.binOp .mul (ieee64 4603579539098121011) (ieee64 4621819117588971520)))
 (.binOp .div (.binOp .mul (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v1") (integer (0))) (ieee64 4668101685170667520)) (.binOp .mul (.binOp .plus (.var "v1") (ieee64 0)) (.binOp .plus (.var "v1") (ieee64 0)))))
def rosa_2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13853786027061738938)), .lit (.bool false), .lit (.bool false)]
theorem rosa_2_checked : checkSnapshot rosa_2 rosa_2_expected = true := by
  decide +kernel
theorem rosa_2_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_2) stateInit actual final ∧
      sameObservation actual rosa_2_expected = true :=
  evaluates_of_check rosa_2_checked

-- rosa/3 original "doppler3"
def rosa_3 : Expr :=
  (.letE (some "v1") (.binOp .plus (ieee64 4644537666646730342) (.binOp .mul (ieee64 4603579539098121011) (ieee64 13845191154443747328)))
 (.binOp .div (.binOp .mul (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v1") (integer (0))) (ieee64 4666893596769648640)) (.binOp .mul (.binOp .plus (.var "v1") (ieee64 4631530004285489152)) (.binOp .plus (.var "v1") (ieee64 4631530004285489152)))))
def rosa_3_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13850948195582901803)), .lit (.bool false), .lit (.bool false)]
theorem rosa_3_checked : checkSnapshot rosa_3 rosa_3_expected = true := by
  decide +kernel
theorem rosa_3_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_3) stateInit actual final ∧
      sameObservation actual rosa_3_expected = true :=
  evaluates_of_check rosa_3_checked

-- rosa/4 original "rigidBody1"
def rosa_4 : Expr :=
  (.binOp .minus (.binOp .minus (.binOp .minus (.binOp (.fp .neg .binary64 .binary64 false false) (.binOp .mul (ieee64 0) (ieee64 0)) (integer (0))) (.binOp .mul (.binOp .mul (ieee64 4611686018427387904) (ieee64 0)) (ieee64 0))) (ieee64 0)) (ieee64 0))
def rosa_4_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 9223372036854775808)), .lit (.bool false), .lit (.bool false)]
theorem rosa_4_checked : checkSnapshot rosa_4 rosa_4_expected = true := by
  decide +kernel
theorem rosa_4_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_4) stateInit actual final ∧
      sameObservation actual rosa_4_expected = true :=
  evaluates_of_check rosa_4_checked

-- rosa/5 original "rigidBody2"
def rosa_5 : Expr :=
  (.binOp .minus (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4611686018427387904) (ieee64 0)) (ieee64 0)) (ieee64 0)) (.binOp .mul (.binOp .mul (ieee64 4613937818241073152) (ieee64 0)) (ieee64 0))) (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0)) (ieee64 0))) (.binOp .mul (.binOp .mul (ieee64 4613937818241073152) (ieee64 0)) (ieee64 0))) (ieee64 0))
def rosa_5_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem rosa_5_checked : checkSnapshot rosa_5 rosa_5_expected = true := by
  decide +kernel
theorem rosa_5_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_5) stateInit actual final ∧
      sameObservation actual rosa_5_expected = true :=
  evaluates_of_check rosa_5_checked

-- rosa/6 original "jetEngine"
def rosa_6 : Expr :=
  (.letE (some "v1") (.binOp .minus (.binOp .plus (.binOp .mul (.binOp .mul (ieee64 4613937818241073152) (ieee64 0)) (ieee64 0)) (.binOp .mul (ieee64 4611686018427387904) (ieee64 13843502304583483392))) (ieee64 0))
 (.letE (some "v2") (.binOp .minus (.binOp .minus (.binOp .mul (.binOp .mul (ieee64 4613937818241073152) (ieee64 0)) (ieee64 0)) (.binOp .mul (ieee64 4611686018427387904) (ieee64 13843502304583483392))) (ieee64 0))
 (.letE (some "v3") (.binOp .plus (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 4607182418800017408))
 (.letE (some "v4") (.binOp .div (.var "v1") (.var "v3"))
 (.letE (some "v5") (.binOp .div (.var "v2") (.var "v3"))
 (.binOp .plus (ieee64 0) (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (.binOp .plus (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4611686018427387904) (ieee64 0)) (.var "v4")) (.binOp .minus (.var "v4") (ieee64 4613937818241073152))) (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (.binOp .minus (.binOp .mul (ieee64 4616189618054758400) (.var "v4")) (ieee64 4618441417868443648)))) (.var "v3")) (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4613937818241073152) (ieee64 0)) (ieee64 0)) (.var "v4"))) (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0))) (ieee64 0)) (.binOp .mul (ieee64 4613937818241073152) (.var "v5")))))))))
def rosa_6_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4631530004285489152)), .lit (.bool false), .lit (.bool false)]
theorem rosa_6_checked : checkSnapshot rosa_6 rosa_6_expected = true := by
  decide +kernel
theorem rosa_6_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_6) stateInit actual final ∧
      sameObservation actual rosa_6_expected = true :=
  evaluates_of_check rosa_6_checked

-- rosa/7 original "turbine1"
def rosa_7 : Expr :=
  (.binOp .minus (.binOp .minus (.binOp .plus (ieee64 4613937818241073152) (.binOp .div (ieee64 4611686018427387904) (.binOp .mul (ieee64 4618216237887075123) (ieee64 4618216237887075123)))) (.binOp .div (.binOp .mul (.binOp .mul (ieee64 4593671619917905920) (.binOp .minus (ieee64 4613937818241073152) (.binOp .mul (ieee64 4611686018427387904) (ieee64 13835958775207637811)))) (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4604029899060858061) (ieee64 4604029899060858061)) (ieee64 4618216237887075123)) (ieee64 4618216237887075123))) (.binOp .minus (ieee64 4607182418800017408) (ieee64 13835958775207637811)))) (ieee64 4616752568008179712))
def rosa_7_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13841268862630976716)), .lit (.bool false), .lit (.bool false)]
theorem rosa_7_checked : checkSnapshot rosa_7 rosa_7_expected = true := by
  decide +kernel
theorem rosa_7_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_7) stateInit actual final ∧
      sameObservation actual rosa_7_expected = true :=
  evaluates_of_check rosa_7_checked

-- rosa/8 original "turbine2"
def rosa_8 : Expr :=
  (.binOp .minus (.binOp .minus (.binOp .mul (ieee64 4618441417868443648) (ieee64 13835958775207637811)) (.binOp .div (.binOp .mul (.binOp .mul (ieee64 4602678819172646912) (ieee64 13835958775207637811)) (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4604029899060858061) (ieee64 4604029899060858061)) (ieee64 4618216237887075123)) (ieee64 4618216237887075123))) (.binOp .minus (ieee64 4607182418800017408) (ieee64 13835958775207637811)))) (ieee64 4612811918334230528))
def rosa_8_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13846251573336596110)), .lit (.bool false), .lit (.bool false)]
theorem rosa_8_checked : checkSnapshot rosa_8 rosa_8_expected = true := by
  decide +kernel
theorem rosa_8_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_8) stateInit actual final ∧
      sameObservation actual rosa_8_expected = true :=
  evaluates_of_check rosa_8_checked

-- rosa/9 original "turbine3"
def rosa_9 : Expr :=
  (.binOp .minus (.binOp .minus (.binOp .minus (ieee64 4613937818241073152) (.binOp .div (ieee64 4611686018427387904) (.binOp .mul (ieee64 4618216237887075123) (ieee64 4618216237887075123)))) (.binOp .div (.binOp .mul (.binOp .mul (ieee64 4593671619917905920) (.binOp .plus (ieee64 4607182418800017408) (.binOp .mul (ieee64 4611686018427387904) (ieee64 13835958775207637811)))) (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4604029899060858061) (ieee64 4604029899060858061)) (ieee64 4618216237887075123)) (ieee64 4618216237887075123))) (.binOp .minus (ieee64 4607182418800017408) (ieee64 13835958775207637811)))) (ieee64 4602678819172646912))
def rosa_9_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4616669445861578306)), .lit (.bool false), .lit (.bool false)]
theorem rosa_9_checked : checkSnapshot rosa_9 rosa_9_expected = true := by
  decide +kernel
theorem rosa_9_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_9) stateInit actual final ∧
      sameObservation actual rosa_9_expected = true :=
  evaluates_of_check rosa_9_checked

-- rosa/10 original "verhulst"
def rosa_10 : Expr :=
  (.letE (some "v1") (ieee64 4616189618054758400)
 (.letE (some "v2") (ieee64 4607677814759028163)
 (.binOp .div (.binOp .mul (.var "v1") (ieee64 4596373779694328218)) (.binOp .plus (ieee64 4607182418800017408) (.binOp .div (ieee64 4596373779694328218) (.var "v2"))))))
def rosa_10_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4604280863009558860)), .lit (.bool false), .lit (.bool false)]
theorem rosa_10_checked : checkSnapshot rosa_10 rosa_10_expected = true := by
  decide +kernel
theorem rosa_10_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_10) stateInit actual final ∧
      sameObservation actual rosa_10_expected = true :=
  evaluates_of_check rosa_10_checked

-- rosa/11 original "predatorPrey"
def rosa_11 : Expr :=
  (.letE (some "v1") (ieee64 4616189618054758400)
 (.letE (some "v2") (ieee64 4607677814759028163)
 (.binOp .div (.binOp .mul (.binOp .mul (.var "v1") (ieee64 4596373779694328218)) (ieee64 4596373779694328218)) (.binOp .plus (ieee64 4607182418800017408) (.binOp .mul (.binOp .div (ieee64 4596373779694328218) (.var "v2")) (.binOp .div (ieee64 4596373779694328218) (.var "v2")))))))
def rosa_11_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4594751365097650024)), .lit (.bool false), .lit (.bool false)]
theorem rosa_11_checked : checkSnapshot rosa_11 rosa_11_expected = true := by
  decide +kernel
theorem rosa_11_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_11) stateInit actual final ∧
      sameObservation actual rosa_11_expected = true :=
  evaluates_of_check rosa_11_checked

-- rosa/12 original "carbonGas"
def rosa_12 : Expr :=
  (.letE (some "v1") (ieee64 4719966430336909312)
 (.letE (some "v2") (ieee64 4600895393720208196)
 (.letE (some "v3") (ieee64 4541426232537668655)
 (.letE (some "v4") (ieee64 4643985272004935680)
 (.letE (some "v5") (ieee64 4652007308841189376)
 (.letE (some "v6") (ieee64 4265103357012230254)
 (.binOp .minus (.binOp .mul (.binOp .plus (.var "v1") (.binOp .mul (.binOp .mul (.var "v2") (.binOp .div (.var "v5") (ieee64 4599075939470750515))) (.binOp .div (.var "v5") (ieee64 4599075939470750515)))) (.binOp .minus (ieee64 4599075939470750515) (.binOp .mul (.var "v5") (.var "v3")))) (.binOp .mul (.binOp .mul (.var "v6") (.var "v5")) (.var "v4")))))))))
def rosa_12_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4711711878168503181)), .lit (.bool false), .lit (.bool false)]
theorem rosa_12_checked : checkSnapshot rosa_12 rosa_12_expected = true := by
  decide +kernel
theorem rosa_12_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_12) stateInit actual final ∧
      sameObservation actual rosa_12_expected = true :=
  evaluates_of_check rosa_12_checked

-- rosa/13 original "sine"
def rosa_13 : Expr :=
  (.binOp .minus (.binOp .plus (.binOp .minus (ieee64 0) (.binOp .div (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0)) (ieee64 4618441417868443648))) (.binOp .div (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0)) (ieee64 0)) (ieee64 0)) (ieee64 4638144666238189568))) (.binOp .div (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0)) (ieee64 0)) (ieee64 0)) (ieee64 0)) (ieee64 0)) (ieee64 4662263553305083904)))
def rosa_13_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem rosa_13_checked : checkSnapshot rosa_13 rosa_13_expected = true := by
  decide +kernel
theorem rosa_13_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_13) stateInit actual final ∧
      sameObservation actual rosa_13_expected = true :=
  evaluates_of_check rosa_13_checked

-- rosa/14 original "sqroot"
def rosa_14 : Expr :=
  (.binOp .minus (.binOp .plus (.binOp .minus (.binOp .plus (ieee64 4607182418800017408) (.binOp .mul (ieee64 4602678819172646912) (ieee64 4602678819172646912))) (.binOp .mul (.binOp .mul (ieee64 4593671619917905920) (ieee64 4602678819172646912)) (ieee64 4602678819172646912))) (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4589168020290535424) (ieee64 4602678819172646912)) (ieee64 4602678819172646912)) (ieee64 4602678819172646912))) (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4585790320570007552) (ieee64 4602678819172646912)) (ieee64 4602678819172646912)) (ieee64 4602678819172646912)) (ieee64 4602678819172646912)))
def rosa_14_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4608191770474315776)), .lit (.bool false), .lit (.bool false)]
theorem rosa_14_checked : checkSnapshot rosa_14 rosa_14_expected = true := by
  decide +kernel
theorem rosa_14_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_14) stateInit actual final ∧
      sameObservation actual rosa_14_expected = true :=
  evaluates_of_check rosa_14_checked

-- rosa/15 original "sineOrder3"
def rosa_15 : Expr :=
  (.binOp .minus (.binOp .mul (ieee64 4606776461254110404) (ieee64 0)) (.binOp .mul (ieee64 4593815956241110911) (.binOp .mul (.binOp .mul (ieee64 0) (ieee64 0)) (ieee64 0))))
def rosa_15_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem rosa_15_checked : checkSnapshot rosa_15 rosa_15_expected = true := by
  decide +kernel
theorem rosa_15_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_15) stateInit actual final ∧
      sameObservation actual rosa_15_expected = true :=
  evaluates_of_check rosa_15_checked

-- rosa/16 original "smartRoot"
def rosa_16 : Expr :=
  (.letE (some "v1") (ieee64 4613937818241073152)
 (.letE (some "v2") (ieee64 4615063718147915776)
 (.letE (some "v3") (.binOp .minus (.binOp .mul (.var "v2") (.var "v2")) (.binOp .mul (.binOp .mul (.var "v1") (ieee64 4607182418800017408)) (ieee64 4616189618054758400)))
 (.ifE (.letE (some "v4") (.binOp .minus (.binOp .mul (.var "v2") (.var "v2")) (.binOp .mul (.var "v1") (ieee64 4607182418800017408)))
 (.letE (some "v5") (ieee64 4621819117588971520)
 (andThen (.binOp (.fp .gt .binary64 .binary64 false false) (.var "v4") (.var "v5")) (boolean true))))
 (.ifE (.letE (some "v6") (.var "v2")
 (.letE (some "v7") (ieee64 0)
 (andThen (.binOp (.fp .gt .binary64 .binary64 false false) (.var "v6") (.var "v7")) (boolean true))))
 (.binOp .div (.binOp .mul (ieee64 4607182418800017408) (ieee64 4611686018427387904)) (.binOp .minus (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v2") (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.var "v3") (integer (0)))))
 (.ifE (.letE (some "v8") (.var "v2")
 (.letE (some "v9") (ieee64 0)
 (andThen (.binOp (.fp .lt .binary64 .binary64 false false) (.var "v8") (.var "v9")) (boolean true))))
 (.binOp .div (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v2") (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.var "v3") (integer (0)))) (.binOp .mul (.var "v1") (ieee64 4611686018427387904)))
 (.binOp .div (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v2") (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.var "v3") (integer (0)))) (.binOp .mul (.var "v1") (ieee64 4611686018427387904)))))
 (.binOp .div (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v2") (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.var "v3") (integer (0)))) (.binOp .mul (.var "v1") (ieee64 4611686018427387904)))))))
def rosa_16_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13826050856027422720)), .lit (.bool false), .lit (.bool false)]
theorem rosa_16_checked : checkSnapshot rosa_16 rosa_16_expected = true := by
  decide +kernel
theorem rosa_16_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_16) stateInit actual final ∧
      sameObservation actual rosa_16_expected = true :=
  evaluates_of_check rosa_16_checked

-- rosa/17 original "cav10"
def rosa_17 : Expr :=
  (.ifE (.letE (some "v1") (.binOp .minus (.binOp .mul (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024))
 (.letE (some "v2") (ieee64 0)
 (andThen (.binOp (.fp .ge .binary64 .binary64 false false) (.var "v1") (.var "v2")) (boolean true))))
 (.binOp .div (ieee64 4617315517961601024) (ieee64 4621819117588971520))
 (.binOp .plus (.binOp .mul (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4611686018427387904)))
def rosa_17_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4602678819172646912)), .lit (.bool false), .lit (.bool false)]
theorem rosa_17_checked : checkSnapshot rosa_17 rosa_17_expected = true := by
  decide +kernel
theorem rosa_17_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_17) stateInit actual final ∧
      sameObservation actual rosa_17_expected = true :=
  evaluates_of_check rosa_17_checked

-- rosa/18 original "squareRoot3"
def rosa_18 : Expr :=
  (.ifE (.letE (some "v1") (ieee64 4617315517961601024)
 (.letE (some "v2") (ieee64 4532020583610935537)
 (andThen (.binOp (.fp .lt .binary64 .binary64 false false) (.var "v1") (.var "v2")) (boolean true))))
 (.binOp .plus (ieee64 4607182418800017408) (.binOp .mul (ieee64 4602678819172646912) (ieee64 4617315517961601024)))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4617315517961601024)) (integer (0))))
def rosa_18_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4612698179346440494)), .lit (.bool false), .lit (.bool false)]
theorem rosa_18_checked : checkSnapshot rosa_18 rosa_18_expected = true := by
  decide +kernel
theorem rosa_18_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_18) stateInit actual final ∧
      sameObservation actual rosa_18_expected = true :=
  evaluates_of_check rosa_18_checked

-- rosa/19 original "squareRoot3Invalid"
def rosa_19 : Expr :=
  (.ifE (.letE (some "v1") (ieee64 4617315517961601024)
 (.letE (some "v2") (ieee64 4547007122018943789)
 (andThen (.binOp (.fp .lt .binary64 .binary64 false false) (.var "v1") (.var "v2")) (boolean true))))
 (.binOp .plus (ieee64 4607182418800017408) (.binOp .mul (ieee64 4602678819172646912) (ieee64 4617315517961601024)))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4617315517961601024)) (integer (0))))
def rosa_19_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4612698179346440494)), .lit (.bool false), .lit (.bool false)]
theorem rosa_19_checked : checkSnapshot rosa_19 rosa_19_expected = true := by
  decide +kernel
theorem rosa_19_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_19) stateInit actual final ∧
      sameObservation actual rosa_19_expected = true :=
  evaluates_of_check rosa_19_checked

-- rosa/20 original "triangle"
def rosa_20 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4621256167635550208) (ieee64 4617090337980232499)) (ieee64 4617090337980232499)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4621256167635550208))) (.binOp .minus (.var "v1") (ieee64 4617090337980232499))) (.binOp .minus (.var "v1") (ieee64 4617090337980232499))) (integer (0))))
def rosa_20_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4620148824686921121)), .lit (.bool false), .lit (.bool false)]
theorem rosa_20_checked : checkSnapshot rosa_20 rosa_20_expected = true := by
  decide +kernel
theorem rosa_20_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_20) stateInit actual final ∧
      sameObservation actual rosa_20_expected = true :=
  evaluates_of_check rosa_20_checked

-- rosa/21 original "triangle1"
def rosa_21 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_21_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_21_checked : checkSnapshot rosa_21 rosa_21_expected = true := by
  decide +kernel
theorem rosa_21_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_21) stateInit actual final ∧
      sameObservation actual rosa_21_expected = true :=
  evaluates_of_check rosa_21_checked

-- rosa/22 original "triangle2"
def rosa_22 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_22_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_22_checked : checkSnapshot rosa_22 rosa_22_expected = true := by
  decide +kernel
theorem rosa_22_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_22) stateInit actual final ∧
      sameObservation actual rosa_22_expected = true :=
  evaluates_of_check rosa_22_checked

-- rosa/23 original "triangle3"
def rosa_23 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_23_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_23_checked : checkSnapshot rosa_23 rosa_23_expected = true := by
  decide +kernel
theorem rosa_23_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_23) stateInit actual final ∧
      sameObservation actual rosa_23_expected = true :=
  evaluates_of_check rosa_23_checked

-- rosa/24 original "triangle4"
def rosa_24 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_24_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_24_checked : checkSnapshot rosa_24 rosa_24_expected = true := by
  decide +kernel
theorem rosa_24_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_24) stateInit actual final ∧
      sameObservation actual rosa_24_expected = true :=
  evaluates_of_check rosa_24_checked

-- rosa/25 original "triangle5"
def rosa_25 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_25_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_25_checked : checkSnapshot rosa_25 rosa_25_expected = true := by
  decide +kernel
theorem rosa_25_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_25) stateInit actual final ∧
      sameObservation actual rosa_25_expected = true :=
  evaluates_of_check rosa_25_checked

-- rosa/26 original "triangle6"
def rosa_26 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_26_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_26_checked : checkSnapshot rosa_26 rosa_26_expected = true := by
  decide +kernel
theorem rosa_26_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_26) stateInit actual final ∧
      sameObservation actual rosa_26_expected = true :=
  evaluates_of_check rosa_26_checked

-- rosa/27 original "triangle7"
def rosa_27 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_27_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_27_checked : checkSnapshot rosa_27 rosa_27_expected = true := by
  decide +kernel
theorem rosa_27_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_27) stateInit actual final ∧
      sameObservation actual rosa_27_expected = true :=
  evaluates_of_check rosa_27_checked

-- rosa/28 original "triangle8"
def rosa_28 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_28_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_28_checked : checkSnapshot rosa_28 rosa_28_expected = true := by
  decide +kernel
theorem rosa_28_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_28) stateInit actual final ∧
      sameObservation actual rosa_28_expected = true :=
  evaluates_of_check rosa_28_checked

-- rosa/29 original "triangle9"
def rosa_29 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_29_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_29_checked : checkSnapshot rosa_29 rosa_29_expected = true := by
  decide +kernel
theorem rosa_29_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_29) stateInit actual final ∧
      sameObservation actual rosa_29_expected = true :=
  evaluates_of_check rosa_29_checked

-- rosa/30 original "triangle10"
def rosa_30 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_30_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_30_checked : checkSnapshot rosa_30 rosa_30_expected = true := by
  decide +kernel
theorem rosa_30_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_30) stateInit actual final ∧
      sameObservation actual rosa_30_expected = true :=
  evaluates_of_check rosa_30_checked

-- rosa/31 original "triangle11"
def rosa_31 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_31_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_31_checked : checkSnapshot rosa_31 rosa_31_expected = true := by
  decide +kernel
theorem rosa_31_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_31) stateInit actual final ∧
      sameObservation actual rosa_31_expected = true :=
  evaluates_of_check rosa_31_checked

-- rosa/32 original "triangle12"
def rosa_32 : Expr :=
  (.letE (some "v1") (.binOp .div (.binOp .plus (.binOp .plus (ieee64 4617315517961601024) (ieee64 4617315517961601024)) (ieee64 4617315517961601024)) (ieee64 4611686018427387904))
 (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.var "v1") (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (.binOp .minus (.var "v1") (ieee64 4617315517961601024))) (integer (0))))
def rosa_32_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4622283730063784933)), .lit (.bool false), .lit (.bool false)]
theorem rosa_32_checked : checkSnapshot rosa_32 rosa_32_expected = true := by
  decide +kernel
theorem rosa_32_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_32) stateInit actual final ∧
      sameObservation actual rosa_32_expected = true :=
  evaluates_of_check rosa_32_checked

-- rosa/33 original "bspline3"
def rosa_33 : Expr :=
  (.binOp .div (.binOp (.fp .neg .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (ieee64 4602678819172646912) (ieee64 4602678819172646912)) (ieee64 4602678819172646912)) (integer (0))) (ieee64 4618441417868443648))
def rosa_33_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13805034057766360405)), .lit (.bool false), .lit (.bool false)]
theorem rosa_33_checked : checkSnapshot rosa_33 rosa_33_expected = true := by
  decide +kernel
theorem rosa_33_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_33) stateInit actual final ∧
      sameObservation actual rosa_33_expected = true :=
  evaluates_of_check rosa_33_checked

-- rosa/34 original "triangleSorted"
def rosa_34 : Expr :=
  (.ifE (.letE (some "v1") (ieee64 4617315517961601024)
 (.letE (some "v2") (ieee64 4616189618054758400)
 (andThen (.binOp (.fp .lt .binary64 .binary64 false false) (.var "v1") (.var "v2")) (boolean true))))
 (.binOp .div (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .plus (ieee64 4620974692658839552) (.binOp .plus (ieee64 4616189618054758400) (ieee64 4617315517961601024))) (.binOp .minus (ieee64 4617315517961601024) (.binOp .minus (ieee64 4620974692658839552) (ieee64 4616189618054758400)))) (.binOp .plus (ieee64 4617315517961601024) (.binOp .minus (ieee64 4620974692658839552) (ieee64 4616189618054758400)))) (.binOp .plus (ieee64 4620974692658839552) (.binOp .minus (ieee64 4616189618054758400) (ieee64 4617315517961601024)))) (integer (0))) (ieee64 4616189618054758400))
 (.binOp .div (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .plus (ieee64 4620974692658839552) (.binOp .plus (ieee64 4617315517961601024) (ieee64 4616189618054758400))) (.binOp .minus (ieee64 4616189618054758400) (.binOp .minus (ieee64 4620974692658839552) (ieee64 4617315517961601024)))) (.binOp .plus (ieee64 4616189618054758400) (.binOp .minus (ieee64 4620974692658839552) (ieee64 4617315517961601024)))) (.binOp .plus (ieee64 4620974692658839552) (.binOp .minus (ieee64 4617315517961601024) (ieee64 4616189618054758400)))) (integer (0))) (ieee64 4616189618054758400)))
def rosa_34_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4618714091247691253)), .lit (.bool false), .lit (.bool false)]
theorem rosa_34_checked : checkSnapshot rosa_34 rosa_34_expected = true := by
  decide +kernel
theorem rosa_34_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_34) stateInit actual final ∧
      sameObservation actual rosa_34_expected = true :=
  evaluates_of_check rosa_34_checked

-- rosa/35 original "N Body Simulation"
def rosa_35 : Expr :=
  (.letE (some "v1") (ieee64 4591870180066957722)
 (.letE (some "v2") (ieee64 4630752910647379422)
 (.varBind "v3" (ieee64 13818873244121300992)
 (.varBind "v4" (ieee64 4617808099170844672)
 (.varBind "v5" (ieee64 13812680794633666560)
 (.varBind "v6" (ieee64 4599899253777629184)
 (.varBind "v7" (ieee64 4609381442055569408)
 (.varBind "v8" (ieee64 13809162357424783360)
 (.varBind "v9" (ieee64 0)
 (loop "v34" "capped" 8 (.letE (some "v32") (.var "v9")
 (.letE (some "v33") (ieee64 4636737291354636288)
 (andThen (.binOp (.fp .lt .binary64 .binary64 false false) (.var "v32") (.var "v33")) (boolean true))))
 (.letE (some "v13") (.letE (some "v10") (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .plus (.binOp .mul (.var "v3") (.var "v3")) (.binOp .mul (.var "v4") (.var "v4"))) (.binOp .mul (.var "v5") (.var "v5"))) (integer (0)))
 (.letE (some "v11") (.binOp .div (.var "v1") (.binOp .mul (.binOp .mul (.var "v10") (.var "v10")) (.var "v10")))
 (.letE (some "v12") (.binOp .minus (.var "v6") (.binOp .mul (.binOp .mul (.var "v3") (.var "v2")) (.var "v11")))
 (.binOp .plus (.var "v3") (.binOp .mul (.var "v1") (.var "v12"))))))
 (.letE (some "v17") (.letE (some "v14") (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .plus (.binOp .mul (.var "v3") (.var "v3")) (.binOp .mul (.var "v4") (.var "v4"))) (.binOp .mul (.var "v5") (.var "v5"))) (integer (0)))
 (.letE (some "v15") (.binOp .div (.var "v1") (.binOp .mul (.binOp .mul (.var "v14") (.var "v14")) (.var "v14")))
 (.letE (some "v16") (.binOp .minus (.var "v7") (.binOp .mul (.binOp .mul (.var "v4") (.var "v2")) (.var "v15")))
 (.binOp .plus (.var "v4") (.binOp .mul (.var "v1") (.var "v16"))))))
 (.letE (some "v21") (.letE (some "v18") (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .plus (.binOp .mul (.var "v3") (.var "v3")) (.binOp .mul (.var "v4") (.var "v4"))) (.binOp .mul (.var "v5") (.var "v5"))) (integer (0)))
 (.letE (some "v19") (.binOp .div (.var "v1") (.binOp .mul (.binOp .mul (.var "v18") (.var "v18")) (.var "v18")))
 (.letE (some "v20") (.binOp .minus (.var "v8") (.binOp .mul (.binOp .mul (.var "v5") (.var "v2")) (.var "v19")))
 (.binOp .plus (.var "v5") (.binOp .mul (.var "v1") (.var "v20"))))))
 (.letE (some "v24") (.letE (some "v22") (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .plus (.binOp .mul (.var "v3") (.var "v3")) (.binOp .mul (.var "v4") (.var "v4"))) (.binOp .mul (.var "v5") (.var "v5"))) (integer (0)))
 (.letE (some "v23") (.binOp .div (.var "v1") (.binOp .mul (.binOp .mul (.var "v22") (.var "v22")) (.var "v22")))
 (.binOp .minus (.var "v6") (.binOp .mul (.binOp .mul (.var "v3") (.var "v2")) (.var "v23")))))
 (.letE (some "v27") (.letE (some "v25") (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .plus (.binOp .mul (.var "v3") (.var "v3")) (.binOp .mul (.var "v4") (.var "v4"))) (.binOp .mul (.var "v5") (.var "v5"))) (integer (0)))
 (.letE (some "v26") (.binOp .div (.var "v1") (.binOp .mul (.binOp .mul (.var "v25") (.var "v25")) (.var "v25")))
 (.binOp .minus (.var "v7") (.binOp .mul (.binOp .mul (.var "v4") (.var "v2")) (.var "v26")))))
 (.letE (some "v30") (.letE (some "v28") (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .plus (.binOp .mul (.var "v3") (.var "v3")) (.binOp .mul (.var "v4") (.var "v4"))) (.binOp .mul (.var "v5") (.var "v5"))) (integer (0)))
 (.letE (some "v29") (.binOp .div (.var "v1") (.binOp .mul (.binOp .mul (.var "v28") (.var "v28")) (.var "v28")))
 (.binOp .minus (.var "v8") (.binOp .mul (.binOp .mul (.var "v5") (.var "v2")) (.var "v29")))))
 (.letE (some "v31") (.binOp .plus (.var "v9") (ieee64 4607182418800017408))
 (.seq (.assign "v3" (.var "v13"))
 (.seq (.assign "v4" (.var "v17"))
 (.seq (.assign "v5" (.var "v21"))
 (.seq (.assign "v6" (.var "v24"))
 (.seq (.assign "v7" (.var "v27"))
 (.seq (.assign "v8" (.var "v30"))
 (.seq (.assign "v9" (.var "v31"))
 (.val (.lit .unit))))))))))))))))
 (.var "v3")))))))))))
def rosa_35_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4592484575388085922)), .lit (.bool true), .lit (.bool false)]
theorem rosa_35_checked : checkSnapshot rosa_35 rosa_35_expected = true := by
  decide +kernel
theorem rosa_35_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_35) stateInit actual final ∧
      sameObservation actual rosa_35_expected = true :=
  evaluates_of_check rosa_35_checked

-- rosa/36 original "Pendulum"
def rosa_36 : Expr :=
  (.letE (some "v1") (ieee64 4576918229304087675)
 (.letE (some "v2") (ieee64 4611686018427387904)
 (.letE (some "v3") (ieee64 4609434218613702656)
 (.letE (some "v4") (ieee64 4621710271215477509)
 (.varBind "v5" (ieee64 0)
 (.varBind "v6" (ieee64 0)
 (.varBind "v7" (ieee64 0)
 (loop "v16" "capped" 8 (.letE (some "v14") (.var "v7")
 (.letE (some "v15") (ieee64 4652007308841189376)
 (andThen (.binOp (.fp .lt .binary64 .binary64 false false) (.var "v14") (.var "v15")) (boolean true))))
 (.letE (some "v10") (.letE (some "v8") (.binOp .mul (.binOp .div (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v4") (integer (0))) (.var "v2")) (.binOp (.fp .sin .binary64 .binary64 false false) (.var "v5") (integer (0))))
 (.letE (some "v9") (.binOp .plus (.var "v6") (.binOp .mul (.binOp .div (.var "v1") (ieee64 4611686018427387904)) (.var "v8")))
 (.binOp .plus (.var "v5") (.binOp .mul (.var "v1") (.var "v9")))))
 (.letE (some "v12") (.letE (some "v11") (.binOp .mul (.binOp .div (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v4") (integer (0))) (.var "v2")) (.binOp (.fp .sin .binary64 .binary64 false false) (.binOp .plus (.var "v5") (.binOp .mul (.binOp .div (.var "v1") (ieee64 4611686018427387904)) (.var "v6"))) (integer (0))))
 (.binOp .plus (.var "v6") (.binOp .mul (.var "v1") (.var "v11"))))
 (.letE (some "v13") (.binOp .plus (.var "v7") (ieee64 4607182418800017408))
 (.seq (.assign "v5" (.var "v10"))
 (.seq (.assign "v6" (.var "v12"))
 (.seq (.assign "v7" (.var "v13"))
 (.val (.lit .unit))))))))
 (.var "v5")))))))))
def rosa_36_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool true), .lit (.bool false)]
theorem rosa_36_checked : checkSnapshot rosa_36 rosa_36_expected = true := by
  decide +kernel
theorem rosa_36_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_36) stateInit actual final ∧
      sameObservation actual rosa_36_expected = true :=
  evaluates_of_check rosa_36_checked

-- rosa/37 original "Sine Newton"
def rosa_37 : Expr :=
  (.varBind "v1" (ieee64 0)
 (.varBind "v2" (ieee64 0)
 (loop "v7" "capped" 8 (.letE (some "v5") (.var "v2")
 (.letE (some "v6") (ieee64 4621819117588971520)
 (andThen (.binOp (.fp .lt .binary64 .binary64 false false) (.var "v5") (.var "v6")) (boolean true))))
 (.letE (some "v3") (.binOp .minus (.var "v1") (.binOp .div (.binOp .plus (.binOp .plus (.binOp .minus (.var "v1") (.binOp .div (.binOp (.fp .pow .binary64 .binary64 false false) (.var "v1") (ieee64 4613937818241073152)) (ieee64 4618441417868443648))) (.binOp .div (.binOp (.fp .pow .binary64 .binary64 false false) (.var "v1") (ieee64 4617315517961601024)) (ieee64 4638144666238189568))) (.binOp .div (.binOp (.fp .pow .binary64 .binary64 false false) (.var "v1") (ieee64 4619567317775286272)) (ieee64 4662263553305083904))) (.binOp .plus (.binOp .plus (.binOp .minus (ieee64 4607182418800017408) (.binOp .div (.binOp .mul (.var "v1") (.var "v1")) (ieee64 4611686018427387904))) (.binOp .div (.binOp (.fp .pow .binary64 .binary64 false false) (.var "v1") (ieee64 4616189618054758400)) (ieee64 4627448617123184640))) (.binOp .div (.binOp (.fp .pow .binary64 .binary64 false false) (.var "v1") (ieee64 4618441417868443648)) (ieee64 4649544402794971136)))))
 (.letE (some "v4") (.binOp .plus (.var "v2") (ieee64 4607182418800017408))
 (.seq (.assign "v1" (.var "v3"))
 (.seq (.assign "v2" (.var "v4"))
 (.val (.lit .unit))))))
 (.var "v1"))))
def rosa_37_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool true), .lit (.bool false)]
theorem rosa_37_checked : checkSnapshot rosa_37 rosa_37_expected = true := by
  decide +kernel
theorem rosa_37_evaluates : ∃ actual final,
    Evaluates (snapshot rosa_37) stateInit actual final ∧
      sameObservation actual rosa_37_expected = true :=
  evaluates_of_check rosa_37_checked

end Cjr.Benchmarks.FPBench.Suite
