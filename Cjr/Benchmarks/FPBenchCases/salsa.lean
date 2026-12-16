import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- salsa/1 original "Odometry"
def salsa_1 : Expr :=
  (.letE (some "v1") (ieee32 1036831949)
 (.letE (some "v2") (ieee32 1095069860)
 (.varBind "v3" (ieee32 0)
 (.varBind "v4" (ieee32 0)
 (.varBind "v5" (ieee32 0)
 (.varBind "v6" (ieee32 0)
 (.varBind "v7" (ieee32 0)
 (.varBind "v8" (ieee32 0)
 (.varBind "v9" (ieee32 0)
 (.varBind "v10" (ieee32 0)
 (.varBind "v11" (ieee32 0)
 (.varBind "v12" (ieee32 3212585206)
 (.varBind "v13" (ieee32 0)
 (.varBind "v14" (ieee32 1029125118)
 (.varBind "v15" (ieee32 1029125118)
 (.varBind "v16" (ieee32 1033951612)
 (.varBind "v17" (ieee32 0)
 (loop "v26" "capped" 8 (.letE (some "v24") (.var "v13")
 (.letE (some "v25") (ieee32 1148846080)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v24") (.var "v25")) (boolean true))))
 (.seq (.assign "v3" (.binOp .mul (.var "v2") (.var "v15")))
 (.seq (.assign "v4" (.binOp .mul (.var "v2") (.var "v16")))
 (.seq (.assign "v5" (.binOp .mul (.binOp .plus (.var "v3") (.var "v4")) (ieee32 1056964608)))
 (.seq (.assign "v6" (.binOp .mul (.binOp .minus (.var "v4") (.var "v3")) (.var "v1")))
 (.seq (.assign "v7" (.binOp .plus (.var "v12") (.binOp .mul (.var "v6") (ieee32 1056964608))))
 (.seq (.assign "v8" (.binOp .plus (.binOp .minus (ieee32 1065353216) (.binOp .mul (.binOp .mul (.var "v7") (.var "v7")) (ieee32 1056964608))) (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .mul (.var "v7") (.var "v7")) (.var "v7")) (.var "v7")) (ieee32 1026206379))))
 (.seq (.assign "v9" (.binOp .plus (.var "v9") (.binOp .mul (.var "v5") (.var "v8"))))
 (.seq (.assign "v10" (.binOp .plus (.binOp .minus (.var "v7") (.binOp .mul (.binOp .mul (.binOp .mul (.var "v7") (.var "v7")) (.var "v7")) (ieee32 1042983595))) (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .mul (.binOp .mul (.var "v7") (.var "v7")) (.var "v7")) (.var "v7")) (.var "v7")) (ieee32 1007192200))))
 (.seq (.assign "v11" (.binOp .plus (.var "v11") (.binOp .mul (.var "v5") (.var "v10"))))
 (.seq (.assign "v12" (.binOp .plus (.var "v12") (.var "v6")))
 (.seq (.assign "v13" (.binOp .plus (.var "v13") (ieee32 1065353216)))
 (.seq (.assign "v14" (.var "v15"))
 (.seq (.assign "v15" (.ifE (.letE (some "v18") (.var "v17")
 (.letE (some "v19") (ieee32 1112014848)
 (andThen (.binOp .eq (.var "v18") (.var "v19")) (boolean true))))
 (.var "v16")
 (.var "v15")))
 (.seq (.assign "v16" (.ifE (.letE (some "v20") (.var "v17")
 (.letE (some "v21") (ieee32 1112014848)
 (andThen (.binOp .eq (.var "v20") (.var "v21")) (boolean true))))
 (.var "v14")
 (.var "v16")))
 (.seq (.assign "v17" (.ifE (.letE (some "v22") (.var "v17")
 (.letE (some "v23") (ieee32 1112014848)
 (andThen (.binOp .eq (.var "v22") (.var "v23")) (boolean true))))
 (ieee32 0)
 (.binOp .plus (.var "v17") (ieee32 1065353216))))
 (.val (.lit .unit)))))))))))))))))
 (.var "v9")))))))))))))))))))
def salsa_1_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1082613018)), .lit (.bool true), .lit (.bool false)]
theorem salsa_1_checked : checkSnapshot salsa_1 salsa_1_expected = true := by
  decide +kernel
theorem salsa_1_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_1) stateInit actual final ∧
      sameObservation actual salsa_1_expected = true :=
  evaluates_of_check salsa_1_checked

-- salsa/2 original "PID"
def salsa_2 : Expr :=
  (.letE (some "v1") (ieee64 4602678819172646912)
 (.letE (some "v2") (.binOp .div (ieee64 4607182418800017408) (.var "v1"))
 (.varBind "v3" (ieee64 0)
 (.varBind "v4" (ieee64 0)
 (.varBind "v5" (ieee64 0)
 (.varBind "v6" (ieee64 0)
 (.varBind "v7" (ieee64 0)
 (.varBind "v8" (ieee64 13840687554816376832)
 (.varBind "v9" (ieee64 0)
 (.varBind "v10" (ieee64 0)
 (loop "v13" "capped" 8 (.letE (some "v11") (.var "v10")
 (.letE (some "v12") (ieee64 4636737291354636288)
 (andThen (.binOp (.fp .lt .binary64 .binary64 false false) (.var "v11") (.var "v12")) (boolean true))))
 (.seq (.assign "v3" (.binOp .minus (ieee64 0) (.var "v8")))
 (.seq (.assign "v4" (.binOp .mul (ieee64 4621510283244524588) (.var "v3")))
 (.seq (.assign "v5" (.binOp .plus (.var "v5") (.binOp .mul (.binOp .mul (ieee64 4604390727463002985) (.var "v1")) (.var "v3"))))
 (.seq (.assign "v6" (.binOp .mul (.binOp .mul (ieee64 4613589689989877413) (.var "v2")) (.binOp .minus (.var "v3") (.var "v9"))))
 (.seq (.assign "v7" (.binOp .plus (.binOp .plus (.var "v4") (.var "v5")) (.var "v6")))
 (.seq (.assign "v8" (.binOp .plus (.var "v8") (.binOp .mul (ieee64 4576918229304087675) (.var "v7"))))
 (.seq (.assign "v9" (.var "v3"))
 (.seq (.assign "v10" (.binOp .plus (.var "v10") (.var "v1")))
 (.val (.lit .unit))))))))))
 (.var "v8"))))))))))))
def salsa_2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13834421504274390080)), .lit (.bool true), .lit (.bool false)]
theorem salsa_2_checked : checkSnapshot salsa_2 salsa_2_expected = true := by
  decide +kernel
theorem salsa_2_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_2) stateInit actual final ∧
      sameObservation actual salsa_2_expected = true :=
  evaluates_of_check salsa_2_checked

-- salsa/3 original "Runge-Kutta 4"
def salsa_3 : Expr :=
  (.letE (some "v1") (.binOp .div (ieee32 1065353216) (ieee32 1086324736))
 (.letE (some "v2") (ieee32 1000593162)
 (.letE (some "v3") (ieee32 1067030938)
 (.varBind "v4" (ieee32 1111752704)
 (.varBind "v5" (ieee32 0)
 (.varBind "v6" (ieee32 1065353216)
 (loop "v20" "capped" 8 (.letE (some "v18") (.var "v6")
 (.letE (some "v19") (.var "v2")
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v18") (.var "v19")) (boolean true))))
 (.letE (some "v15") (.letE (some "v8") (.letE (some "v7") (.binOp .minus (ieee32 1112276992) (.var "v4"))
 (.binOp .mul (.binOp .mul (.var "v3") (.var "v7")) (.var "v7")))
 (.letE (some "v10") (.letE (some "v9") (.binOp .minus (ieee32 1112276992) (.binOp .plus (.var "v4") (.binOp .mul (.binOp .mul (ieee32 1056964608) (ieee32 981668463)) (.var "v8"))))
 (.binOp .mul (.binOp .mul (.var "v3") (.var "v9")) (.var "v9")))
 (.letE (some "v12") (.letE (some "v11") (.binOp .minus (ieee32 1112276992) (.binOp .plus (.var "v4") (.binOp .mul (.binOp .mul (ieee32 1056964608) (ieee32 981668463)) (.var "v10"))))
 (.binOp .mul (.binOp .mul (.var "v3") (.var "v11")) (.var "v11")))
 (.letE (some "v14") (.letE (some "v13") (.binOp .minus (ieee32 1112276992) (.binOp .plus (.var "v4") (.binOp .mul (ieee32 981668463) (.var "v12"))))
 (.binOp .mul (.binOp .mul (.var "v3") (.var "v13")) (.var "v13")))
 (.binOp .plus (.var "v4") (.binOp .mul (.binOp .mul (.var "v1") (ieee32 981668463)) (.binOp .plus (.binOp .plus (.binOp .plus (.var "v8") (.binOp .mul (ieee32 1073741824) (.var "v10"))) (.binOp .mul (ieee32 1073741824) (.var "v12"))) (.var "v14"))))))))
 (.letE (some "v16") (.binOp .plus (.var "v5") (ieee32 1065353216))
 (.letE (some "v17") (.binOp .minus (.var "v6") (.var "v2"))
 (.seq (.assign "v4" (.var "v15"))
 (.seq (.assign "v5" (.var "v16"))
 (.seq (.assign "v6" (.var "v17"))
 (.val (.lit .unit))))))))
 (.binOp (.fp .abs .binary32 .binary32 false false) (.var "v6") (integer (0))))))))))
def salsa_3_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1064682128)), .lit (.bool true), .lit (.bool false)]
theorem salsa_3_checked : checkSnapshot salsa_3 salsa_3_expected = true := by
  decide +kernel
theorem salsa_3_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_3) stateInit actual final ∧
      sameObservation actual salsa_3_expected = true :=
  evaluates_of_check salsa_3_checked

-- salsa/4 original "Lead-lag System"
def salsa_4 : Expr :=
  (.letE (some "v1") (ieee32 1008981770)
 (.letE (some "v2") (ieee32 3298820096)
 (.letE (some "v3") (ieee32 1056931054)
 (.letE (some "v4") (ieee32 3175926989)
 (.letE (some "v5") (ieee32 1008981770)
 (.letE (some "v6") (ieee32 1065353216)
 (.letE (some "v7") (ieee32 1065353216)
 (.letE (some "v8") (ieee32 0)
 (.letE (some "v9") (ieee32 1141710520)
 (.letE (some "v10") (ieee32 0)
 (.varBind "v11" (ieee32 0)
 (.varBind "v12" (ieee32 0)
 (.varBind "v13" (ieee32 0)
 (.varBind "v14" (ieee32 0)
 (.varBind "v15" (ieee32 0)
 (.varBind "v16" (ieee32 1065353216)
 (loop "v24" "capped" 8 (.letE (some "v22") (.var "v16")
 (.letE (some "v23") (.var "v1")
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v22") (.var "v23")) (boolean true))))
 (.seq (.assign "v11" (.letE (some "v17") (.binOp .minus (ieee32 1075838976) (ieee32 1084227584))
 (.ifE (.letE (some "v18") (.var "v17")
 (.letE (some "v19") (ieee32 3212836864)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v18") (.var "v19")) (boolean true))))
 (ieee32 3212836864)
 (.ifE (.letE (some "v20") (ieee32 1065353216)
 (.letE (some "v21") (.var "v17")
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v20") (.var "v21")) (boolean true))))
 (ieee32 1065353216)
 (.var "v17")))))
 (.seq (.assign "v12" (.binOp .plus (.binOp .mul (.var "v9") (.var "v13")) (.binOp .plus (.binOp .mul (.var "v10") (.var "v14")) (.binOp .mul (.var "v2") (.var "v11")))))
 (.seq (.assign "v13" (.binOp .plus (.binOp .mul (.var "v3") (.var "v13")) (.binOp .plus (.binOp .mul (.var "v4") (.var "v14")) (.binOp .mul (.var "v7") (.var "v11")))))
 (.seq (.assign "v14" (.binOp .plus (.binOp .mul (.var "v5") (.var "v13")) (.binOp .plus (.binOp .mul (.var "v6") (.var "v14")) (.binOp .mul (.var "v8") (.var "v11")))))
 (.seq (.assign "v15" (.binOp .plus (.var "v15") (ieee32 1065353216)))
 (.seq (.assign "v16" (.binOp (.fp .abs .binary32 .binary32 false false) (.binOp .minus (.var "v11") (.var "v14")) (integer (0))))
 (.val (.lit .unit))))))))
 (.var "v14"))))))))))))))))))
def salsa_4_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3188646720)), .lit (.bool true), .lit (.bool false)]
theorem salsa_4_checked : checkSnapshot salsa_4 salsa_4_expected = true := by
  decide +kernel
theorem salsa_4_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_4) stateInit actual final ∧
      sameObservation actual salsa_4_expected = true :=
  evaluates_of_check salsa_4_checked

-- salsa/5 original "Trapeze"
def salsa_5 : Expr :=
  (.letE (some "v1") (ieee64 4598175219545276416)
 (.letE (some "v2") (ieee64 4662219572839972864)
 (.letE (some "v3") (ieee64 4627730092099895296)
 (.letE (some "v4") (.binOp .div (.binOp .minus (.var "v2") (.var "v1")) (.var "v3"))
 (.varBind "v5" (ieee64 0)
 (.varBind "v6" (ieee64 0)
 (.varBind "v7" (ieee64 4598175219545276416)
 (loop "v15" "capped" 8 (.letE (some "v13") (.var "v7")
 (.letE (some "v14") (ieee64 4662219572839972864)
 (andThen (.binOp (.fp .lt .binary64 .binary64 false false) (.var "v13") (.var "v14")) (boolean true))))
 (.seq (.assign "v5" (.letE (some "v8") (.binOp .plus (.var "v7") (.var "v4"))
 (.ifE (.letE (some "v9") (.var "v8")
 (.letE (some "v10") (ieee64 4662219572839972864)
 (andThen (.binOp (.fp .gt .binary64 .binary64 false false) (.var "v9") (.var "v10")) (boolean true))))
 (ieee64 4662219572839972864)
 (.var "v8"))))
 (.seq (.assign "v6" (.letE (some "v11") (.binOp .div (ieee64 4610177312552218788) (.binOp .minus (.binOp .plus (.binOp .minus (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4604480259023595110) (.var "v7")) (.var "v7")) (.var "v7")) (.binOp .mul (.binOp .mul (ieee64 4603579539098121011) (.var "v7")) (.var "v7"))) (.binOp .mul (ieee64 4606281698874543309) (.var "v7"))) (ieee64 4596373779694328218)))
 (.letE (some "v12") (.binOp .div (ieee64 4610177312552218788) (.binOp .minus (.binOp .plus (.binOp .minus (.binOp .mul (.binOp .mul (.binOp .mul (ieee64 4604480259023595110) (.var "v5")) (.var "v5")) (.var "v5")) (.binOp .mul (.binOp .mul (ieee64 4603579539098121011) (.var "v5")) (.var "v5"))) (.binOp .mul (ieee64 4606281698874543309) (.var "v5"))) (ieee64 4596373779694328218)))
 (.binOp .plus (.var "v6") (.binOp .mul (.binOp .mul (.binOp .plus (.var "v11") (.var "v12")) (ieee64 4602678819172646912)) (.var "v4"))))))
 (.seq (.assign "v7" (.binOp .plus (.var "v7") (.var "v4")))
 (.val (.lit .unit)))))
 (.var "v6")))))))))
def salsa_5_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 13905430831364084188)), .lit (.bool true), .lit (.bool false)]
theorem salsa_5_checked : checkSnapshot salsa_5 salsa_5_expected = true := by
  decide +kernel
theorem salsa_5_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_5) stateInit actual final ∧
      sameObservation actual salsa_5_expected = true :=
  evaluates_of_check salsa_5_checked

-- salsa/6 original "Rocket Trajectory"
def salsa_6 : Expr :=
  (.letE (some "v1") (ieee32 1254313984)
 (.letE (some "v2") (ieee32 781370587)
 (.letE (some "v3") (ieee32 1755193008)
 (.letE (some "v4") (ieee32 1036831949)
 (.letE (some "v5") (.binOp .mul (ieee32 1103101952) (ieee32 1163984896))
 (.letE (some "v6") (.binOp .div (.var "v5") (.var "v4"))
 (.letE (some "v7") (.binOp .plus (.binOp .mul (ieee32 1137180672) (ieee32 1176256512)) (.var "v1"))
 (.letE (some "v8") (ieee32 0)
 (.letE (some "v9") (ieee32 0)
 (.letE (some "v10") (.binOp (.fp .sqrt .binary32 .binary32 false false) (.binOp .div (.binOp .mul (.var "v2") (.var "v3")) (.var "v7")) (integer (0)))
 (.letE (some "v11") (.binOp .div (.var "v10") (.var "v7"))
 (.letE (some "v12") (.var "v1")
 (.letE (some "v13") (ieee32 0)
 (.letE (some "v14") (ieee32 0)
 (.letE (some "v15") (.binOp (.fp .sqrt .binary32 .binary32 false false) (.binOp .div (.binOp .mul (.var "v2") (.var "v3")) (.var "v1")) (integer (0)))
 (.letE (some "v16") (.binOp .div (.var "v15") (.var "v7"))
 (.letE (some "v17") (.binOp .mul (ieee32 1066192077) (.var "v16"))
 (.varBind "v18" (ieee32 0)
 (.varBind "v19" (ieee32 0)
 (.varBind "v20" (ieee32 0)
 (.varBind "v21" (ieee32 0)
 (.varBind "v22" (ieee32 0)
 (.varBind "v23" (ieee32 0)
 (.varBind "v24" (ieee32 0)
 (.varBind "v25" (ieee32 0)
 (.varBind "v26" (ieee32 0)
 (.varBind "v27" (ieee32 0)
 (.varBind "v28" (ieee32 0)
 (.varBind "v29" (ieee32 0)
 (.varBind "v30" (ieee32 1065353216)
 (.varBind "v31" (.var "v7")
 (.varBind "v32" (.var "v8")
 (.varBind "v33" (.var "v9")
 (.varBind "v34" (.var "v11")
 (.varBind "v35" (.var "v12")
 (.varBind "v36" (.var "v13")
 (.varBind "v37" (.var "v14")
 (.varBind "v38" (.var "v17")
 (.varBind "v39" (ieee32 0)
 (.varBind "v40" (ieee32 1209170944)
 (loop "v47" "capped" 8 (.letE (some "v45") (.var "v30")
 (.letE (some "v46") (ieee32 1240736768)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v45") (.var "v46")) (boolean true))))
 (.seq (.assign "v18" (.binOp .plus (.var "v39") (.var "v4")))
 (.seq (.assign "v19" (.binOp .minus (.var "v40") (.binOp .mul (ieee32 1124859904) (.var "v39"))))
 (.seq (.assign "v20" (.binOp .plus (.binOp .mul (.var "v32") (.var "v4")) (.var "v31")))
 (.seq (.assign "v21" (.binOp .plus (.binOp .mul (.var "v34") (.var "v4")) (.var "v33")))
 (.seq (.assign "v22" (.binOp .plus (.binOp .mul (.var "v36") (.var "v4")) (.var "v35")))
 (.seq (.assign "v23" (.binOp .plus (.binOp .mul (.var "v38") (.var "v4")) (.var "v37")))
 (.seq (.assign "v24" (.binOp .plus (.binOp .mul (.binOp .mul (.binOp (.fp .neg .binary32 .binary32 false false) (.var "v2") (integer (0))) (.binOp .div (.var "v3") (.binOp .mul (.var "v31") (.var "v31")))) (.var "v4")) (.binOp .mul (.binOp .mul (.var "v31") (.var "v34")) (.binOp .mul (.var "v34") (.var "v4")))))
 (.seq (.assign "v25" (.binOp .plus (.binOp .mul (.binOp .mul (ieee32 3221225472) (.binOp .mul (.var "v32") (.binOp .div (.var "v34") (.var "v31")))) (.var "v4")) (.var "v34")))
 (.seq (.assign "v26" (.binOp .plus (.binOp .plus (.binOp .mul (.binOp .mul (.binOp (.fp .neg .binary32 .binary32 false false) (.var "v2") (integer (0))) (.binOp .div (.var "v3") (.binOp .mul (.var "v35") (.var "v35")))) (.var "v4")) (.binOp .mul (.binOp .mul (.var "v35") (.var "v38")) (.binOp .mul (.var "v38") (.var "v4")))) (.binOp .plus (.ifE (.letE (some "v41") (.var "v40")
 (.letE (some "v42") (ieee32 0)
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v41") (.var "v42")) (boolean true))))
 (.binOp .mul (.binOp .div (.binOp .mul (ieee32 1124859904) (.var "v36")) (.binOp .minus (ieee32 1209170944) (.binOp .mul (ieee32 1124859904) (.var "v39")))) (.var "v4"))
 (ieee32 0)) (.var "v36"))))
 (.seq (.assign "v27" (.binOp .plus (.binOp .mul (.binOp .mul (ieee32 3221225472) (.binOp .mul (.var "v36") (.binOp .div (.var "v38") (.var "v35")))) (.var "v4")) (.binOp .plus (.ifE (.letE (some "v43") (.var "v40")
 (.letE (some "v44") (ieee32 0)
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v43") (.var "v44")) (boolean true))))
 (.binOp .mul (ieee32 1124859904) (.binOp .mul (.binOp .div (.var "v38") (.binOp .minus (ieee32 1209170944) (.binOp .mul (ieee32 1124859904) (.var "v39")))) (.var "v4")))
 (ieee32 0)) (.var "v38"))))
 (.seq (.assign "v28" (.binOp .mul (.var "v20") (.binOp (.fp .cos .binary32 .binary32 false false) (.var "v21") (integer (0)))))
 (.seq (.assign "v29" (.binOp .mul (.var "v20") (.binOp (.fp .sin .binary32 .binary32 false false) (.var "v21") (integer (0)))))
 (.seq (.assign "v30" (.binOp .plus (.var "v30") (ieee32 1065353216)))
 (.seq (.assign "v31" (.var "v20"))
 (.seq (.assign "v32" (.var "v24"))
 (.seq (.assign "v33" (.var "v21"))
 (.seq (.assign "v34" (.var "v25"))
 (.seq (.assign "v35" (.var "v22"))
 (.seq (.assign "v36" (.var "v26"))
 (.seq (.assign "v37" (.var "v23"))
 (.seq (.assign "v38" (.var "v27"))
 (.seq (.assign "v39" (.var "v18"))
 (.seq (.assign "v40" (.var "v19"))
 (.val (.lit .unit)))))))))))))))))))))))))
 (.var "v28"))))))))))))))))))))))))))))))))))))))))))
def salsa_6_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1260302591)), .lit (.bool true), .lit (.bool false)]
theorem salsa_6_checked : checkSnapshot salsa_6 salsa_6_expected = true := by
  decide +kernel
theorem salsa_6_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_6) stateInit actual final ∧
      sameObservation actual salsa_6_expected = true :=
  evaluates_of_check salsa_6_checked

-- salsa/7 original "Jacobi's Method"
def salsa_7 : Expr :=
  (.letE (some "v1") (ieee32 590903210)
 (.varBind "v2" (ieee32 0)
 (.varBind "v3" (ieee32 0)
 (.varBind "v4" (ieee32 0)
 (.varBind "v5" (ieee32 0)
 (.varBind "v6" (ieee32 0)
 (.varBind "v7" (ieee32 1065353216)
 (.varBind "v8" (ieee32 0)
 (.varBind "v9" (ieee32 0)
 (.varBind "v10" (ieee32 0)
 (.varBind "v11" (ieee32 0)
 (loop "v14" "capped" 8 (.letE (some "v12") (.var "v7")
 (.letE (some "v13") (.var "v1")
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v12") (.var "v13")) (boolean true))))
 (.seq (.assign "v2" (.binOp .plus (.binOp .minus (.binOp .minus (.binOp .div (ieee32 1056964608) (ieee32 1058810102)) (.binOp .mul (.binOp .div (ieee32 1036831949) (ieee32 1058810102)) (.var "v9"))) (.binOp .mul (.binOp .div (ieee32 1045220557) (ieee32 1058810102)) (.var "v10"))) (.binOp .mul (.binOp .div (ieee32 1050253722) (ieee32 1058810102)) (.var "v11"))))
 (.seq (.assign "v3" (.binOp .minus (.binOp .plus (.binOp .minus (.binOp .div (ieee32 1051372203) (ieee32 1058977874)) (.binOp .mul (.binOp .div (ieee32 1050253722) (ieee32 1058977874)) (.var "v8"))) (.binOp .mul (.binOp .div (ieee32 1036831949) (ieee32 1058977874)) (.var "v10"))) (.binOp .mul (.binOp .div (ieee32 1045220557) (ieee32 1058977874)) (.var "v11"))))
 (.seq (.assign "v4" (.binOp .minus (.binOp .plus (.binOp .minus (.binOp .div (ieee32 1048576000) (ieee32 1058652396)) (.binOp .mul (.binOp .div (ieee32 1045220557) (ieee32 1058652396)) (.var "v8"))) (.binOp .mul (.binOp .div (ieee32 1050253722) (ieee32 1058652396)) (.var "v9"))) (.binOp .mul (.binOp .div (ieee32 1036831949) (ieee32 1058652396)) (.var "v11"))))
 (.seq (.assign "v5" (.binOp .minus (.binOp .minus (.binOp .plus (.binOp .div (ieee32 1045220557) (ieee32 1058659107)) (.binOp .mul (.binOp .div (ieee32 1036831949) (ieee32 1058659107)) (.var "v8"))) (.binOp .mul (.binOp .div (ieee32 1045220557) (ieee32 1058659107)) (.var "v9"))) (.binOp .mul (.binOp .div (ieee32 1050253722) (ieee32 1058659107)) (.var "v10"))))
 (.seq (.assign "v6" (.binOp .plus (.var "v6") (ieee32 1065353216)))
 (.seq (.assign "v7" (.binOp (.fp .abs .binary32 .binary32 false false) (.binOp .minus (.var "v5") (.var "v11")) (integer (0))))
 (.seq (.assign "v8" (.var "v2"))
 (.seq (.assign "v9" (.var "v3"))
 (.seq (.assign "v10" (.var "v4"))
 (.seq (.assign "v11" (.var "v5"))
 (.val (.lit .unit))))))))))))
 (.var "v9")))))))))))))
def salsa_7_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 3174947882)), .lit (.bool true), .lit (.bool false)]
theorem salsa_7_checked : checkSnapshot salsa_7 salsa_7_expected = true := by
  decide +kernel
theorem salsa_7_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_7) stateInit actual final ∧
      sameObservation actual salsa_7_expected = true :=
  evaluates_of_check salsa_7_checked

-- salsa/8 original "Newton-Raphson's Method"
def salsa_8 : Expr :=
  (.letE (some "v1") (ieee32 973279855)
 (.varBind "v2" (ieee32 0)
 (.varBind "v3" (ieee32 1065353216)
 (.varBind "v4" (ieee32 1074495488)
 (.varBind "v5" (ieee32 0)
 (loop "v12" "capped" 8 (andThen (.letE (some "v8") (.var "v3")
 (.letE (some "v9") (.var "v1")
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v8") (.var "v9")) (boolean true)))) (andThen (.letE (some "v10") (.var "v5")
 (.letE (some "v11") (ieee32 1203982336)
 (andThen (.binOp (.fp .lt .binary32 .binary32 false false) (.var "v10") (.var "v11")) (boolean true)))) (boolean true)))
 (.seq (.assign "v2" (.letE (some "v6") (.binOp .minus (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .minus (.binOp .mul (.binOp .mul (.var "v4") (.var "v4")) (.binOp .mul (.binOp .mul (.var "v4") (.var "v4")) (.var "v4"))) (.binOp .mul (.binOp .mul (ieee32 1092616192) (.var "v4")) (.binOp .mul (.binOp .mul (.var "v4") (.var "v4")) (.var "v4")))) (.binOp .mul (.binOp .mul (ieee32 1109393408) (.var "v4")) (.binOp .mul (.var "v4") (.var "v4")))) (.binOp .mul (.binOp .mul (ieee32 1117782016) (.var "v4")) (.var "v4"))) (.binOp .mul (ieee32 1117782016) (.var "v4"))) (ieee32 1107296256))
 (.letE (some "v7") (.binOp .plus (.binOp .minus (.binOp .plus (.binOp .minus (.binOp .mul (.binOp .mul (ieee32 1084227584) (.var "v4")) (.binOp .mul (.binOp .mul (.var "v4") (.var "v4")) (.var "v4"))) (.binOp .mul (.binOp .mul (ieee32 1109393408) (.var "v4")) (.binOp .mul (.var "v4") (.var "v4")))) (.binOp .mul (.binOp .mul (ieee32 1123024896) (.var "v4")) (.var "v4"))) (.binOp .mul (ieee32 1126170624) (.var "v4"))) (ieee32 1117782016))
 (.binOp .minus (.var "v4") (.binOp .div (.var "v6") (.var "v7"))))))
 (.seq (.assign "v3" (.binOp (.fp .abs .binary32 .binary32 false false) (.binOp .minus (.var "v4") (.var "v2")) (integer (0))))
 (.seq (.assign "v4" (.var "v2"))
 (.seq (.assign "v5" (.binOp .plus (.var "v5") (ieee32 1065353216)))
 (.val (.lit .unit))))))
 (.var "v4")))))))
def salsa_8_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1074073456)), .lit (.bool false), .lit (.bool false)]
theorem salsa_8_checked : checkSnapshot salsa_8 salsa_8_expected = true := by
  decide +kernel
theorem salsa_8_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_8) stateInit actual final ∧
      sameObservation actual salsa_8_expected = true :=
  evaluates_of_check salsa_8_checked

-- salsa/9 original "Eigenvalue Computation"
def salsa_9 : Expr :=
  (.letE (some "v1") (ieee32 973279855)
 (.varBind "v2" (ieee32 0)
 (.varBind "v3" (ieee32 0)
 (.varBind "v4" (ieee32 0)
 (.varBind "v5" (ieee32 0)
 (.varBind "v6" (ieee32 0)
 (.varBind "v7" (ieee32 0)
 (.varBind "v8" (ieee32 0)
 (.varBind "v9" (ieee32 0)
 (.varBind "v10" (ieee32 1065353216)
 (.varBind "v11" (ieee32 1065353216)
 (loop "v14" "capped" 8 (.letE (some "v12") (.var "v11")
 (.letE (some "v13") (.var "v1")
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v12") (.var "v13")) (boolean true))))
 (.seq (.assign "v2" (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 1080557568) (.var "v7")) (.binOp .mul (ieee32 0) (.var "v8"))) (.binOp .plus (.binOp .mul (ieee32 0) (.var "v9")) (.binOp .mul (ieee32 1080557568) (.var "v10")))))
 (.seq (.assign "v3" (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 0) (.var "v7")) (.binOp .mul (ieee32 1080557568) (.var "v8"))) (.binOp .plus (.binOp .mul (ieee32 0) (.var "v9")) (.binOp .mul (ieee32 0) (.var "v10")))))
 (.seq (.assign "v4" (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 0) (.var "v7")) (.binOp .mul (ieee32 0) (.var "v8"))) (.binOp .plus (.binOp .mul (ieee32 1080557568) (.var "v9")) (.binOp .mul (ieee32 0) (.var "v10")))))
 (.seq (.assign "v5" (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 0) (.var "v7")) (.binOp .mul (ieee32 0) (.var "v8"))) (.binOp .plus (.binOp .mul (ieee32 0) (.var "v9")) (.binOp .mul (ieee32 1080557568) (.var "v10")))))
 (.seq (.assign "v6" (.binOp .plus (.var "v6") (ieee32 1065353216)))
 (.seq (.assign "v7" (.binOp .div (.var "v2") (.var "v5")))
 (.seq (.assign "v8" (.binOp .div (.var "v3") (.var "v5")))
 (.seq (.assign "v9" (.binOp .div (.var "v4") (.var "v5")))
 (.seq (.assign "v10" (ieee32 1065353216))
 (.seq (.assign "v11" (.binOp (.fp .abs .binary32 .binary32 false false) (.binOp .minus (ieee32 1065353216) (.var "v7")) (integer (0))))
 (.val (.lit .unit))))))))))))
 (.var "v7")))))))))))))
def salsa_9_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 1065353216)), .lit (.bool false), .lit (.bool false)]
theorem salsa_9_checked : checkSnapshot salsa_9 salsa_9_expected = true := by
  decide +kernel
theorem salsa_9_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_9) stateInit actual final ∧
      sameObservation actual salsa_9_expected = true :=
  evaluates_of_check salsa_9_checked

-- salsa/10 original "Iterative Gram-Schmidt Method"
def salsa_10 : Expr :=
  (.letE (some "v1") (ieee32 916964780)
 (.varBind "v2" (ieee32 0)
 (.varBind "v3" (ieee32 0)
 (.varBind "v4" (ieee32 0)
 (.varBind "v5" (ieee32 969557384)
 (.varBind "v6" (ieee32 969511515)
 (.varBind "v7" (ieee32 969603572)
 (.varBind "v8" (ieee32 0)
 (.varBind "v9" (ieee32 0)
 (.varBind "v10" (ieee32 0)
 (.varBind "v11" (.binOp .plus (.binOp .plus (.binOp .mul (.var "v5") (.var "v5")) (.binOp .mul (.var "v6") (.var "v6"))) (.binOp .mul (.var "v7") (.var "v7")))
 (.varBind "v12" (ieee32 0)
 (.varBind "v13" (ieee32 1092616192)
 (.varBind "v14" (ieee32 1065353216)
 (.varBind "v15" (.binOp (.fp .sqrt .binary32 .binary32 false false) (.var "v11") (integer (0)))
 (loop "v18" "capped" 8 (.letE (some "v16") (.var "v13")
 (.letE (some "v17") (.var "v1")
 (andThen (.binOp (.fp .gt .binary32 .binary32 false false) (.var "v16") (.var "v17")) (boolean true))))
 (.seq (.assign "v2" (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 1015154721) (.var "v5")) (.binOp .mul (ieee32 0) (.var "v6"))) (.binOp .mul (ieee32 969557384) (.var "v7"))))
 (.seq (.assign "v3" (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 0) (.var "v5")) (.binOp .mul (ieee32 999400116) (.var "v6"))) (.binOp .mul (ieee32 969511515) (.var "v7"))))
 (.seq (.assign "v4" (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 0) (.var "v5")) (.binOp .mul (ieee32 0) (.var "v6"))) (.binOp .mul (ieee32 969603572) (.var "v7"))))
 (.seq (.assign "v5" (.binOp .minus (.var "v5") (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 1015154721) (.var "v2")) (.binOp .mul (ieee32 0) (.var "v3"))) (.binOp .mul (ieee32 0) (.var "v4")))))
 (.seq (.assign "v6" (.binOp .minus (.var "v6") (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 0) (.var "v2")) (.binOp .mul (ieee32 999400116) (.var "v3"))) (.binOp .mul (ieee32 0) (.var "v4")))))
 (.seq (.assign "v7" (.binOp .minus (.var "v7") (.binOp .plus (.binOp .plus (.binOp .mul (ieee32 969557384) (.var "v2")) (.binOp .mul (ieee32 969511515) (.var "v3"))) (.binOp .mul (ieee32 969603572) (.var "v4")))))
 (.seq (.assign "v8" (.binOp .plus (.var "v8") (.var "v2")))
 (.seq (.assign "v9" (.binOp .plus (.var "v9") (.var "v3")))
 (.seq (.assign "v10" (.binOp .plus (.var "v10") (.var "v4")))
 (.seq (.assign "v11" (.binOp .plus (.binOp .plus (.binOp .mul (.var "v5") (.var "v5")) (.binOp .mul (.var "v6") (.var "v6"))) (.binOp .mul (.var "v7") (.var "v7"))))
 (.seq (.assign "v12" (.binOp (.fp .sqrt .binary32 .binary32 false false) (.var "v11") (integer (0))))
 (.seq (.assign "v13" (.binOp (.fp .abs .binary32 .binary32 false false) (.binOp .minus (ieee32 1065353216) (.binOp .div (.var "v12") (.var "v15"))) (integer (0))))
 (.seq (.assign "v14" (.binOp .plus (.var "v14") (ieee32 1065353216)))
 (.seq (.assign "v15" (.var "v12"))
 (.val (.lit .unit))))))))))))))))
 (.var "v5")))))))))))))))))
def salsa_10_expected : Val := .struct [.lit (.float32 (BitVec.ofNat 32 969530037)), .lit (.bool true), .lit (.bool false)]
theorem salsa_10_checked : checkSnapshot salsa_10 salsa_10_expected = true := by
  decide +kernel
theorem salsa_10_evaluates : ∃ actual final,
    Evaluates (snapshot salsa_10) stateInit actual final ∧
      sameObservation actual salsa_10_expected = true :=
  evaluates_of_check salsa_10_checked

end Cjr.Benchmarks.FPBench.Suite
