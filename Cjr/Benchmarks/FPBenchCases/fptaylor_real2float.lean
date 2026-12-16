import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- fptaylor-real2float/1 original "logexp"
def fptaylor_real2float_1 : Expr :=
  (.letE (some "v1") (.binOp (.fp .exp .binary64 .binary64 false false) (ieee64 0) (integer (0)))
 (.binOp (.fp .log .binary64 .binary64 false false) (.binOp .plus (ieee64 4607182418800017408) (.var "v1")) (integer (0))))
def fptaylor_real2float_1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4604418534313441775)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_1_checked : checkSnapshot fptaylor_real2float_1 fptaylor_real2float_1_expected = true := by
  decide +kernel
theorem fptaylor_real2float_1_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_1) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_1_expected = true :=
  evaluates_of_check fptaylor_real2float_1_checked

-- fptaylor-real2float/2 original "sphere"
def fptaylor_real2float_2 : Expr :=
  (.letE (some "v1") (.binOp (.fp .sin .binary64 .binary64 false false) (ieee64 0) (integer (0)))
 (.letE (some "v2") (.binOp (.fp .cos .binary64 .binary64 false false) (ieee64 0) (integer (0)))
 (.binOp .plus (ieee64 0) (.binOp .mul (.binOp .mul (ieee64 4617315517961601024) (.var "v1")) (.var "v2")))))
def fptaylor_real2float_2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 0)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_2_checked : checkSnapshot fptaylor_real2float_2 fptaylor_real2float_2_expected = true := by
  decide +kernel
theorem fptaylor_real2float_2_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_2) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_2_expected = true :=
  evaluates_of_check fptaylor_real2float_2_checked

-- fptaylor-real2float/3 original "azimuth"
def fptaylor_real2float_3 : Expr :=
  (.letE (some "v1") (.binOp .minus (ieee64 13834250993678210289) (ieee64 4609753056916591857))
 (.letE (some "v2") (.binOp (.fp .sin .binary64 .binary64 false false) (ieee64 4596373779694328218) (integer (0)))
 (.letE (some "v3") (.binOp (.fp .cos .binary64 .binary64 false false) (ieee64 4596373779694328218) (integer (0)))
 (.letE (some "v4") (.binOp (.fp .sin .binary64 .binary64 false false) (ieee64 4604930618986332160) (integer (0)))
 (.letE (some "v5") (.binOp (.fp .cos .binary64 .binary64 false false) (ieee64 4604930618986332160) (integer (0)))
 (.letE (some "v6") (.binOp (.fp .sin .binary64 .binary64 false false) (.var "v1") (integer (0)))
 (.letE (some "v7") (.binOp (.fp .cos .binary64 .binary64 false false) (.var "v1") (integer (0)))
 (.binOp (.fp .atan .binary64 .binary64 false false) (.binOp .div (.binOp .mul (.var "v5") (.var "v6")) (.binOp .minus (.binOp .mul (.var "v3") (.var "v4")) (.binOp .mul (.binOp .mul (.var "v2") (.var "v5")) (.var "v7")))) (integer (0))))))))))
def fptaylor_real2float_3_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4597100198971643478)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_3_checked : checkSnapshot fptaylor_real2float_3 fptaylor_real2float_3_expected = true := by
  decide +kernel
theorem fptaylor_real2float_3_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_3) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_3_expected = true :=
  evaluates_of_check fptaylor_real2float_3_checked

-- fptaylor-real2float/4 original "floudas1"
def fptaylor_real2float_4 : Expr :=
  (.binOp .minus (.binOp .minus (.binOp .minus (.binOp .minus (.binOp .minus (.binOp .mul (ieee64 13851102128954671104) (.binOp .mul (.binOp .minus (ieee64 4611043903636766720) (ieee64 4611686018427387904)) (.binOp .minus (ieee64 4611043903636766720) (ieee64 4611686018427387904)))) (.binOp .mul (.binOp .minus (ieee64 4607375932846505984) (ieee64 4611686018427387904)) (.binOp .minus (ieee64 4607375932846505984) (ieee64 4611686018427387904)))) (.binOp .mul (.binOp .minus (ieee64 4607534262520905728) (ieee64 4607182418800017408)) (.binOp .minus (ieee64 4607534262520905728) (ieee64 4607182418800017408)))) (.binOp .mul (.binOp .minus (ieee64 4608167581218504704) (ieee64 4616189618054758400)) (.binOp .minus (ieee64 4608167581218504704) (ieee64 4616189618054758400)))) (.binOp .mul (.binOp .minus (ieee64 4600321466242695168) (ieee64 4607182418800017408)) (.binOp .minus (ieee64 4600321466242695168) (ieee64 4607182418800017408)))) (.binOp .mul (.binOp .minus (ieee64 4620592062612373504) (ieee64 4616189618054758400)) (.binOp .minus (ieee64 4620592062612373504) (ieee64 4616189618054758400))))
def fptaylor_real2float_4_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13851060719027486720)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_4_checked : checkSnapshot fptaylor_real2float_4 fptaylor_real2float_4_expected = true := by
  decide +kernel
theorem fptaylor_real2float_4_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_4) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_4_expected = true :=
  evaluates_of_check fptaylor_real2float_4_checked

-- fptaylor-real2float/5 original "floudas2"
def fptaylor_real2float_5 : Expr :=
  (.binOp .minus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4608827288195170304) (integer (0))) (ieee64 4598245588289454080))
def fptaylor_real2float_5_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13833342817142833152)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_5_checked : checkSnapshot fptaylor_real2float_5 fptaylor_real2float_5_expected = true := by
  decide +kernel
theorem fptaylor_real2float_5_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_5) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_5_expected = true :=
  evaluates_of_check fptaylor_real2float_5_checked

-- fptaylor-real2float/6 original "floudas3"
def fptaylor_real2float_6 : Expr :=
  (.binOp .plus (.binOp .minus (.binOp .mul (ieee64 13846317054350589952) (ieee64 4603276953498157056)) (.binOp .mul (ieee64 4619567317775286272) (ieee64 4610423779078701056))) (.binOp .mul (ieee64 4610423779078701056) (ieee64 4610423779078701056)))
def fptaylor_real2float_6_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13848499893632499712)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_6_checked : checkSnapshot fptaylor_real2float_6 fptaylor_real2float_6_expected = true := by
  decide +kernel
theorem fptaylor_real2float_6_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_6) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_6_expected = true :=
  evaluates_of_check fptaylor_real2float_6_checked

-- fptaylor-real2float/7 original "hartman3"
def fptaylor_real2float_7 : Expr :=
  (.letE (some "v1") (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4613937818241073152) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4600317131528053824)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4600317131528053824)))) (.binOp .mul (ieee64 4621819117588971520) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4593095159165602497)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4593095159165602497))))) (.binOp .mul (ieee64 4629137466983448576) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4598486868639490454)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4598486868639490454)))))
 (.letE (some "v2") (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4591870180066957722) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4602136585777511504)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4602136585777511504)))) (.binOp .mul (ieee64 4621819117588971520) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4601574536544015666)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4601574536544015666))))) (.binOp .mul (ieee64 4630122629401935872) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4604903597388567937)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4604903597388567937)))))
 (.letE (some "v3") (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4613937818241073152) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4592525904172702866)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4592525904172702866)))) (.binOp .mul (ieee64 4621819117588971520) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4606040305934516250)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4606040305934516250))))) (.binOp .mul (ieee64 4629137466983448576) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603171512971881244)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603171512971881244)))))
 (.letE (some "v4") (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4591870180066957722) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4585658815460888334)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4585658815460888334)))) (.binOp .mul (ieee64 4621819117588971520) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603348054077274168)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603348054077274168))))) (.binOp .mul (ieee64 4630122629401935872) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4606126775047361764)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4606126775047361764)))))
 (.letE (some "v5") (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v1") (integer (0))) (integer (0)))
 (.letE (some "v6") (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v2") (integer (0))) (integer (0)))
 (.letE (some "v7") (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v3") (integer (0))) (integer (0)))
 (.letE (some "v8") (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v4") (integer (0))) (integer (0)))
 (.binOp (.fp .neg .binary64 .binary64 false false) (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4607182418800017408) (.var "v5")) (.binOp .mul (ieee64 4608083138725491507) (.var "v6"))) (.binOp .mul (ieee64 4613937818241073152) (.var "v7"))) (.binOp .mul (ieee64 4614388178203810202) (.var "v8"))) (integer (0)))))))))))
def fptaylor_real2float_7_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13827203976556681114)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_7_checked : checkSnapshot fptaylor_real2float_7 fptaylor_real2float_7_expected = true := by
  decide +kernel
theorem fptaylor_real2float_7_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_7) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_7_expected = true :=
  evaluates_of_check fptaylor_real2float_7_checked

-- fptaylor-real2float/8 original "hartman6"
def fptaylor_real2float_8 : Expr :=
  (.letE (some "v1") (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4621819117588971520) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4593894998459423497)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4593894998459423497)))) (.binOp .mul (ieee64 4613937818241073152) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4595278504264951713)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4595278504264951713))))) (.binOp .mul (ieee64 4625478292286210048) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603191328810241674)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603191328810241674))))) (.binOp .mul (ieee64 4615063718147915776) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4578301735109615891)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4578301735109615891))))) (.binOp .mul (ieee64 4610334938539176755) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4605635882687978380)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4605635882687978380))))) (.binOp .mul (ieee64 4620693217682128896) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603476857026616964)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603476857026616964)))))
 (.letE (some "v2") (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4587366580439587226) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4597559127116252132)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4597559127116252132)))) (.binOp .mul (ieee64 4621819117588971520) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4601120573701576720)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4601120573701576720))))) (.binOp .mul (ieee64 4625478292286210048) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4605657499966189758)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4605657499966189758))))) (.binOp .mul (ieee64 4591870180066957722) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4600401799201048389)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4600401799201048389))))) (.binOp .mul (ieee64 4620693217682128896) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4591899003104572893)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4591899003104572893))))) (.binOp .mul (ieee64 4624070917402656768) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4607174312320688141)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4607174312320688141)))))
 (.letE (some "v3") (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4613937818241073152) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4597627581830588164)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4597627581830588164)))) (.binOp .mul (ieee64 4615063718147915776) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4594395798737987096)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4594395798737987096))))) (.binOp .mul (ieee64 4610334938539176755) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4600016291072945475)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4600016291072945475))))) (.binOp .mul (ieee64 4621819117588971520) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4598865171008189576)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4598865171008189576))))) (.binOp .mul (ieee64 4625478292286210048) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4599160607143745081)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4599160607143745081))))) (.binOp .mul (ieee64 4620693217682128896) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4604165007049679176)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4604165007049679176)))))
 (.letE (some "v4") (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4625478292286210048) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4600962046994693279)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4600962046994693279)))) (.binOp .mul (ieee64 4620693217682128896) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4606126775047361764)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4606126775047361764))))) (.binOp .mul (ieee64 4587366580439587226) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4606040305934516250)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4606040305934516250))))) (.binOp .mul (ieee64 4621819117588971520) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603348054077274168)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4603348054077274168))))) (.binOp .mul (ieee64 4591870180066957722) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4592525904172702866)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4592525904172702866))))) (.binOp .mul (ieee64 4624070917402656768) (.binOp .mul (.binOp .minus (ieee64 4602678819172646912) (ieee64 4585651609701484541)) (.binOp .minus (ieee64 4602678819172646912) (ieee64 4585651609701484541)))))
 (.letE (some "v5") (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v1") (integer (0))) (integer (0)))
 (.letE (some "v6") (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v2") (integer (0))) (integer (0)))
 (.letE (some "v7") (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v3") (integer (0))) (integer (0)))
 (.letE (some "v8") (.binOp (.fp .exp .binary64 .binary64 false false) (.binOp (.fp .neg .binary64 .binary64 false false) (.var "v4") (integer (0))) (integer (0)))
 (.binOp (.fp .neg .binary64 .binary64 false false) (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4607182418800017408) (.var "v5")) (.binOp .mul (ieee64 4608083138725491507) (.var "v6"))) (.binOp .mul (ieee64 4613937818241073152) (.var "v7"))) (.binOp .mul (ieee64 4614388178203810202) (.var "v8"))) (integer (0)))))))))))
def fptaylor_real2float_8_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13826098729216722030)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_8_checked : checkSnapshot fptaylor_real2float_8 fptaylor_real2float_8_expected = true := by
  decide +kernel
theorem fptaylor_real2float_8_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_8) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_8_expected = true :=
  evaluates_of_check fptaylor_real2float_8_checked

-- fptaylor-real2float/9 original "kepler0"
def fptaylor_real2float_9 : Expr :=
  (.binOp .plus (.binOp .minus (.binOp .minus (.binOp .plus (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696))) (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696))) (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696))) (.binOp .mul (ieee64 4617518179944832696) (.binOp .plus (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617518179944832696) (integer (0))) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696))))
def fptaylor_real2float_9_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4632749466474590397)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_9_checked : checkSnapshot fptaylor_real2float_9 fptaylor_real2float_9_expected = true := by
  decide +kernel
theorem fptaylor_real2float_9_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_9) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_9_expected = true :=
  evaluates_of_check fptaylor_real2float_9_checked

-- fptaylor-real2float/10 original "kepler1"
def fptaylor_real2float_10 : Expr :=
  (.binOp .minus (.binOp .minus (.binOp .minus (.binOp .minus (.binOp .plus (.binOp .plus (.binOp .mul (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (.binOp .minus (.binOp .plus (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617518179944832696) (integer (0))) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696))) (.binOp .mul (ieee64 4617518179944832696) (.binOp .plus (.binOp .plus (.binOp .minus (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)))) (.binOp .mul (ieee64 4617518179944832696) (.binOp .plus (.binOp .minus (.binOp .plus (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)))) (.binOp .mul (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (ieee64 4617518179944832696))) (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696))) (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696))) (ieee64 4617518179944832696))
def fptaylor_real2float_10_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13859441319972733342)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_10_checked : checkSnapshot fptaylor_real2float_10 fptaylor_real2float_10_expected = true := by
  decide +kernel
theorem fptaylor_real2float_10_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_10) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_10_expected = true :=
  evaluates_of_check fptaylor_real2float_10_checked

-- fptaylor-real2float/11 original "kepler2"
def fptaylor_real2float_11 : Expr :=
  (.binOp .minus (.binOp .minus (.binOp .minus (.binOp .minus (.binOp .plus (.binOp .plus (.binOp .mul (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (.binOp .plus (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .plus (.binOp (.fp .neg .binary64 .binary64 false false) (ieee64 4617518179944832696) (integer (0))) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696))) (.binOp .mul (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .plus (.binOp .minus (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)))) (.binOp .mul (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (.binOp .minus (.binOp .plus (.binOp .plus (.binOp .minus (.binOp .plus (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)))) (.binOp .mul (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (ieee64 4617518179944832696))) (.binOp .mul (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (ieee64 4617518179944832696))) (.binOp .mul (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (ieee64 4617518179944832696))) (.binOp .mul (.binOp .mul (ieee64 4617518179944832696) (ieee64 4617518179944832696)) (ieee64 4617518179944832696)))
def fptaylor_real2float_11_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4643597956526007308)), .lit (.bool false), .lit (.bool false)]
theorem fptaylor_real2float_11_checked : checkSnapshot fptaylor_real2float_11 fptaylor_real2float_11_expected = true := by
  decide +kernel
theorem fptaylor_real2float_11_evaluates : ∃ actual final,
    Evaluates (snapshot fptaylor_real2float_11) stateInit actual final ∧
      sameObservation actual fptaylor_real2float_11_expected = true :=
  evaluates_of_check fptaylor_real2float_11_checked

end Cjr.Benchmarks.FPBench.Suite
