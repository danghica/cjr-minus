import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- hamming-ch3/1 original "NMSE example 3.1"
def hamming_ch3_1 : Expr :=
  (.binOp .minus (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (ieee64 4611686018427387904) (ieee64 4607182418800017408)) (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (ieee64 4611686018427387904) (integer (0))))
def hamming_ch3_1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4599397266714018676)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_1_checked : checkSnapshot hamming_ch3_1 hamming_ch3_1_expected = true := by
  decide +kernel
theorem hamming_ch3_1_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_1) stateInit actual final ∧
      sameObservation actual hamming_ch3_1_expected = true :=
  evaluates_of_check hamming_ch3_1_checked

-- hamming-ch3/2 original "NMSE example 3.3"
def hamming_ch3_2 : Expr :=
  (.binOp .minus (.binOp (.fp .sin .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (integer (0))) (.binOp (.fp .sin .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))))
def hamming_ch3_2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4589551830887119552)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_2_checked : checkSnapshot hamming_ch3_2 hamming_ch3_2_expected = true := by
  decide +kernel
theorem hamming_ch3_2_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_2) stateInit actual final ∧
      sameObservation actual hamming_ch3_2_expected = true :=
  evaluates_of_check hamming_ch3_2_checked

-- hamming-ch3/3 original "NMSE example 3.4"
def hamming_ch3_3 : Expr :=
  (.binOp .div (.binOp .minus (ieee64 4607182418800017408) (.binOp (.fp .cos .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0)))) (.binOp (.fp .sin .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))))
def hamming_ch3_3_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4603095874924660554)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_3_checked : checkSnapshot hamming_ch3_3 hamming_ch3_3_expected = true := by
  decide +kernel
theorem hamming_ch3_3_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_3) stateInit actual final ∧
      sameObservation actual hamming_ch3_3_expected = true :=
  evaluates_of_check hamming_ch3_3_checked

-- hamming-ch3/4 original "NMSE example 3.5"
def hamming_ch3_4 : Expr :=
  (.binOp .minus (.binOp (.fp .atan .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (integer (0))) (.binOp (.fp .atan .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))))
def hamming_ch3_4_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4599467762625453792)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_4_checked : checkSnapshot hamming_ch3_4 hamming_ch3_4_expected = true := by
  decide +kernel
theorem hamming_ch3_4_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_4) stateInit actual final ∧
      sameObservation actual hamming_ch3_4_expected = true :=
  evaluates_of_check hamming_ch3_4_checked

-- hamming-ch3/5 original "NMSE example 3.6"
def hamming_ch3_5 : Expr :=
  (.binOp .minus (.binOp .div (ieee64 4607182418800017408) (.binOp (.fp .sqrt .binary64 .binary64 false false) (ieee64 4611686018427387904) (integer (0)))) (.binOp .div (ieee64 4607182418800017408) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (ieee64 4611686018427387904) (ieee64 4607182418800017408)) (integer (0)))))
def hamming_ch3_5_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4593842991323161276)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_5_checked : checkSnapshot hamming_ch3_5 hamming_ch3_5_expected = true := by
  decide +kernel
theorem hamming_ch3_5_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_5) stateInit actual final ∧
      sameObservation actual hamming_ch3_5_expected = true :=
  evaluates_of_check hamming_ch3_5_checked

-- hamming-ch3/6 original "NMSE problem 3.3.1"
def hamming_ch3_6 : Expr :=
  (.binOp .minus (.binOp .div (ieee64 4607182418800017408) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4607182418800017408))) (.binOp .div (ieee64 4607182418800017408) (ieee64 4607182418800017408)))
def hamming_ch3_6_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13826050856027422720)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_6_checked : checkSnapshot hamming_ch3_6 hamming_ch3_6_expected = true := by
  decide +kernel
theorem hamming_ch3_6_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_6) stateInit actual final ∧
      sameObservation actual hamming_ch3_6_expected = true :=
  evaluates_of_check hamming_ch3_6_checked

-- hamming-ch3/7 original "NMSE problem 3.3.2"
def hamming_ch3_7 : Expr :=
  (.binOp .minus (.binOp (.fp .tan .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (integer (0))) (.binOp (.fp .tan .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))))
def hamming_ch3_7_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13838981698435990219)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_7_checked : checkSnapshot hamming_ch3_7 hamming_ch3_7_expected = true := by
  decide +kernel
theorem hamming_ch3_7_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_7) stateInit actual final ∧
      sameObservation actual hamming_ch3_7_expected = true :=
  evaluates_of_check hamming_ch3_7_checked

-- hamming-ch3/8 original "NMSE problem 3.3.3"
def hamming_ch3_8 : Expr :=
  (.binOp .plus (.binOp .minus (.binOp .div (ieee64 4607182418800017408) (.binOp .plus (ieee64 4607076865683750912) (ieee64 4607182418800017408))) (.binOp .div (ieee64 4611686018427387904) (ieee64 4607076865683750912))) (.binOp .div (ieee64 4607182418800017408) (.binOp .minus (ieee64 4607076865683750912) (ieee64 4607182418800017408))))
def hamming_ch3_8_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13859184267861536081)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_8_checked : checkSnapshot hamming_ch3_8 hamming_ch3_8_expected = true := by
  decide +kernel
theorem hamming_ch3_8_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_8) stateInit actual final ∧
      sameObservation actual hamming_ch3_8_expected = true :=
  evaluates_of_check hamming_ch3_8_checked

-- hamming-ch3/9 original "NMSE problem 3.3.4"
def hamming_ch3_9 : Expr :=
  (.binOp .minus (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .plus (ieee64 4611686018427387904) (ieee64 4607182418800017408)) (.binOp .div (ieee64 4607182418800017408) (ieee64 4613937818241073152))) (.binOp (.fp .pow .binary64 .binary64 false false) (ieee64 4611686018427387904) (.binOp .div (ieee64 4607182418800017408) (ieee64 4613937818241073152))))
def hamming_ch3_9_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4595737097543246680)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_9_checked : checkSnapshot hamming_ch3_9 hamming_ch3_9_expected = true := by
  decide +kernel
theorem hamming_ch3_9_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_9) stateInit actual final ∧
      sameObservation actual hamming_ch3_9_expected = true :=
  evaluates_of_check hamming_ch3_9_checked

-- hamming-ch3/10 original "NMSE problem 3.3.5"
def hamming_ch3_10 : Expr :=
  (.binOp .minus (.binOp (.fp .cos .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (integer (0))) (.binOp (.fp .cos .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))))
def hamming_ch3_10_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13830162184402812814)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_10_checked : checkSnapshot hamming_ch3_10 hamming_ch3_10_expected = true := by
  decide +kernel
theorem hamming_ch3_10_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_10) stateInit actual final ∧
      sameObservation actual hamming_ch3_10_expected = true :=
  evaluates_of_check hamming_ch3_10_checked

-- hamming-ch3/11 original "NMSE problem 3.3.6"
def hamming_ch3_11 : Expr :=
  (.binOp .minus (.binOp (.fp .log .binary64 .binary64 false false) (.binOp .plus (ieee64 4611686018427387904) (ieee64 4607182418800017408)) (integer (0))) (.binOp (.fp .log .binary64 .binary64 false false) (ieee64 4611686018427387904) (integer (0))))
def hamming_ch3_11_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4600975829957056590)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_11_checked : checkSnapshot hamming_ch3_11 hamming_ch3_11_expected = true := by
  decide +kernel
theorem hamming_ch3_11_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_11) stateInit actual final ∧
      sameObservation actual hamming_ch3_11_expected = true :=
  evaluates_of_check hamming_ch3_11_checked

-- hamming-ch3/12 original "NMSE problem 3.3.7"
def hamming_ch3_12 : Expr :=
  (.binOp .plus (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (ieee64 4611686018427387904)) (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (integer (0))))
def hamming_ch3_12_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4607570454661819040)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_12_checked : checkSnapshot hamming_ch3_12 hamming_ch3_12_expected = true := by
  decide +kernel
theorem hamming_ch3_12_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_12) stateInit actual final ∧
      sameObservation actual hamming_ch3_12_expected = true :=
  evaluates_of_check hamming_ch3_12_checked

-- hamming-ch3/13 original "NMSE p42, positive"
def hamming_ch3_13 : Expr :=
  (.binOp .div (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4614909786520027136) (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .minus (.binOp .mul (ieee64 4614909786520027136) (ieee64 4614909786520027136)) (.binOp .mul (ieee64 4616189618054758400) (.binOp .mul (ieee64 4611980687543631872) (ieee64 4607631019544150016)))) (integer (0)))) (.binOp .mul (ieee64 4611686018427387904) (ieee64 4611980687543631872)))
def hamming_ch3_13_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13824995758048544637)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_13_checked : checkSnapshot hamming_ch3_13 hamming_ch3_13_expected = true := by
  decide +kernel
theorem hamming_ch3_13_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_13) stateInit actual final ∧
      sameObservation actual hamming_ch3_13_expected = true :=
  evaluates_of_check hamming_ch3_13_checked

-- hamming-ch3/14 original "NMSE p42, negative"
def hamming_ch3_14 : Expr :=
  (.binOp .div (.binOp .minus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 13831680355561635840) (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .minus (.binOp .mul (ieee64 13831680355561635840) (ieee64 13831680355561635840)) (.binOp .mul (ieee64 4616189618054758400) (.binOp .mul (ieee64 13820210250260676608) (ieee64 4613880643636428800)))) (integer (0)))) (.binOp .mul (ieee64 4611686018427387904) (ieee64 13820210250260676608)))
def hamming_ch3_14_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4610862979795988579)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_14_checked : checkSnapshot hamming_ch3_14 hamming_ch3_14_expected = true := by
  decide +kernel
theorem hamming_ch3_14_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_14) stateInit actual final ∧
      sameObservation actual hamming_ch3_14_expected = true :=
  evaluates_of_check hamming_ch3_14_checked

-- hamming-ch3/15 original "NMSE problem 3.2.1, positive"
def hamming_ch3_15 : Expr :=
  (.binOp .div (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .minus (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408))) (integer (0)))) (ieee64 4607182418800017408))
def hamming_ch3_15_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13830554455654793216)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_15_checked : checkSnapshot hamming_ch3_15 hamming_ch3_15_expected = true := by
  decide +kernel
theorem hamming_ch3_15_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_15) stateInit actual final ∧
      sameObservation actual hamming_ch3_15_expected = true :=
  evaluates_of_check hamming_ch3_15_checked

-- hamming-ch3/16 original "NMSE problem 3.2.1, negative"
def hamming_ch3_16 : Expr :=
  (.binOp .div (.binOp .minus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .minus (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408))) (integer (0)))) (ieee64 4607182418800017408))
def hamming_ch3_16_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13830554455654793216)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_16_checked : checkSnapshot hamming_ch3_16 hamming_ch3_16_expected = true := by
  decide +kernel
theorem hamming_ch3_16_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_16) stateInit actual final ∧
      sameObservation actual hamming_ch3_16_expected = true :=
  evaluates_of_check hamming_ch3_16_checked

-- hamming-ch3/17 original "NMSE example 3.7"
def hamming_ch3_17 : Expr :=
  (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (ieee64 4607182418800017408))
def hamming_ch3_17_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4610417272575012562)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_17_checked : checkSnapshot hamming_ch3_17 hamming_ch3_17_expected = true := by
  decide +kernel
theorem hamming_ch3_17_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_17) stateInit actual final ∧
      sameObservation actual hamming_ch3_17_expected = true :=
  evaluates_of_check hamming_ch3_17_checked

-- hamming-ch3/18 original "NMSE example 3.8"
def hamming_ch3_18 : Expr :=
  (.binOp .minus (.binOp .minus (.binOp .mul (.binOp .plus (ieee64 4611686018427387904) (ieee64 4607182418800017408)) (.binOp (.fp .log .binary64 .binary64 false false) (.binOp .plus (ieee64 4611686018427387904) (ieee64 4607182418800017408)) (integer (0)))) (.binOp .mul (ieee64 4611686018427387904) (.binOp (.fp .log .binary64 .binary64 false false) (ieee64 4611686018427387904) (integer (0))))) (ieee64 4607182418800017408))
def hamming_ch3_18_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4606367650117426786)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_18_checked : checkSnapshot hamming_ch3_18 hamming_ch3_18_expected = true := by
  decide +kernel
theorem hamming_ch3_18_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_18) stateInit actual final ∧
      sameObservation actual hamming_ch3_18_expected = true :=
  evaluates_of_check hamming_ch3_18_checked

-- hamming-ch3/19 original "NMSE example 3.9"
def hamming_ch3_19 : Expr :=
  (.binOp .minus (.binOp .div (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (.binOp .div (ieee64 4607182418800017408) (.binOp (.fp .tan .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0)))))
def hamming_ch3_19_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4600119106163951110)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_19_checked : checkSnapshot hamming_ch3_19 hamming_ch3_19_expected = true := by
  decide +kernel
theorem hamming_ch3_19_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_19) stateInit actual final ∧
      sameObservation actual hamming_ch3_19_expected = true :=
  evaluates_of_check hamming_ch3_19_checked

-- hamming-ch3/20 original "NMSE example 3.10"
def hamming_ch3_20 : Expr :=
  (.binOp .div (.binOp (.fp .log .binary64 .binary64 false false) (.binOp .minus (ieee64 4607182418800017408) (ieee64 4598878906987053056)) (integer (0))) (.binOp (.fp .log .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (ieee64 4598878906987053056)) (integer (0))))
def hamming_ch3_20_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13832102074841860840)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_20_checked : checkSnapshot hamming_ch3_20 hamming_ch3_20_expected = true := by
  decide +kernel
theorem hamming_ch3_20_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_20) stateInit actual final ∧
      sameObservation actual hamming_ch3_20_expected = true :=
  evaluates_of_check hamming_ch3_20_checked

-- hamming-ch3/21 original "NMSE problem 3.4.1"
def hamming_ch3_21 : Expr :=
  (.binOp .div (.binOp .minus (ieee64 4607182418800017408) (.binOp (.fp .cos .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0)))) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)))
def hamming_ch3_21_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4601952797373887208)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_21_checked : checkSnapshot hamming_ch3_21 hamming_ch3_21_expected = true := by
  decide +kernel
theorem hamming_ch3_21_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_21) stateInit actual final ∧
      sameObservation actual hamming_ch3_21_expected = true :=
  evaluates_of_check hamming_ch3_21_checked

-- hamming-ch3/22 original "NMSE problem 3.4.2"
def hamming_ch3_22 : Expr :=
  (.binOp .div (.binOp .mul (ieee64 4607182418800017408) (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp .mul (.binOp .plus (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (ieee64 4607182418800017408)) (integer (0))) (ieee64 4607182418800017408))) (.binOp .mul (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (integer (0))) (ieee64 4607182418800017408)) (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (integer (0))) (ieee64 4607182418800017408))))
def hamming_ch3_22_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4612055208693897664)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_22_checked : checkSnapshot hamming_ch3_22 hamming_ch3_22_expected = true := by
  decide +kernel
theorem hamming_ch3_22_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_22) stateInit actual final ∧
      sameObservation actual hamming_ch3_22_expected = true :=
  evaluates_of_check hamming_ch3_22_checked

-- hamming-ch3/23 original "NMSE problem 3.4.3"
def hamming_ch3_23 : Expr :=
  (.binOp (.fp .log .binary64 .binary64 false false) (.binOp .div (.binOp .minus (ieee64 4607182418800017408) (ieee64 0)) (.binOp .plus (ieee64 4607182418800017408) (ieee64 0))) (integer (0)))
def hamming_ch3_23_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_23_checked : checkSnapshot hamming_ch3_23 hamming_ch3_23_expected = true := by
  decide +kernel
theorem hamming_ch3_23_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_23) stateInit actual final ∧
      sameObservation actual hamming_ch3_23_expected = true :=
  evaluates_of_check hamming_ch3_23_checked

-- hamming-ch3/24 original "NMSE problem 3.4.4"
def hamming_ch3_24 : Expr :=
  (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .div (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp .mul (ieee64 4611686018427387904) (ieee64 4607182418800017408)) (integer (0))) (ieee64 4607182418800017408)) (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (ieee64 4607182418800017408))) (integer (0)))
def hamming_ch3_24_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4611363041363875165)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_24_checked : checkSnapshot hamming_ch3_24 hamming_ch3_24_expected = true := by
  decide +kernel
theorem hamming_ch3_24_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_24) stateInit actual final ∧
      sameObservation actual hamming_ch3_24_expected = true :=
  evaluates_of_check hamming_ch3_24_checked

-- hamming-ch3/25 original "NMSE problem 3.4.5"
def hamming_ch3_25 : Expr :=
  (.binOp .div (.binOp .minus (ieee64 4607182418800017408) (.binOp (.fp .sin .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0)))) (.binOp .minus (ieee64 4607182418800017408) (.binOp (.fp .tan .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0)))))
def hamming_ch3_25_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13822167024692913437)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_25_checked : checkSnapshot hamming_ch3_25 hamming_ch3_25_expected = true := by
  decide +kernel
theorem hamming_ch3_25_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_25) stateInit actual final ∧
      sameObservation actual hamming_ch3_25_expected = true :=
  evaluates_of_check hamming_ch3_25_checked

-- hamming-ch3/26 original "NMSE problem 3.4.6"
def hamming_ch3_26 : Expr :=
  (.binOp .minus (.binOp (.fp .pow .binary64 .binary64 false false) (.binOp .plus (ieee64 4611686018427387904) (ieee64 4607182418800017408)) (.binOp .div (ieee64 4607182418800017408) (ieee64 4607182418800017408))) (.binOp (.fp .pow .binary64 .binary64 false false) (ieee64 4611686018427387904) (.binOp .div (ieee64 4607182418800017408) (ieee64 4607182418800017408))))
def hamming_ch3_26_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4607182418800017408)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_26_checked : checkSnapshot hamming_ch3_26 hamming_ch3_26_expected = true := by
  decide +kernel
theorem hamming_ch3_26_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_26) stateInit actual final ∧
      sameObservation actual hamming_ch3_26_expected = true :=
  evaluates_of_check hamming_ch3_26_checked

-- hamming-ch3/27 original "NMSE section 3.5"
def hamming_ch3_27 : Expr :=
  (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp .mul (ieee64 4607182418800017408) (ieee64 4607182418800017408)) (integer (0))) (ieee64 4607182418800017408))
def hamming_ch3_27_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4610417272575012562)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_27_checked : checkSnapshot hamming_ch3_27 hamming_ch3_27_expected = true := by
  decide +kernel
theorem hamming_ch3_27_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_27) stateInit actual final ∧
      sameObservation actual hamming_ch3_27_expected = true :=
  evaluates_of_check hamming_ch3_27_checked

-- hamming-ch3/28 original "NMSE section 3.11"
def hamming_ch3_28 : Expr :=
  (.binOp .div (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (.binOp .minus (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 4607182418800017408) (integer (0))) (ieee64 4607182418800017408)))
def hamming_ch3_28_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4609803408880212415)), .lit (.bool false), .lit (.bool false)]
theorem hamming_ch3_28_checked : checkSnapshot hamming_ch3_28 hamming_ch3_28_expected = true := by
  decide +kernel
theorem hamming_ch3_28_evaluates : ∃ actual final,
    Evaluates (snapshot hamming_ch3_28) stateInit actual final ∧
      sameObservation actual hamming_ch3_28_expected = true :=
  evaluates_of_check hamming_ch3_28_checked

end Cjr.Benchmarks.FPBench.Suite
