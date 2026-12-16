import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- precimonious/1 original "arclength of a wiggly function"
def precimonious_1 : Expr :=
  (.letE (some "v1") (ieee64 4614256656552045848)
 (.letE (some "v2") (.binOp (.fp .div .binary64 .binary64 false false) (.var "v1") (integer (10)))
 (.letE (some "v3") (ieee64 0)
 (.varBind "v4" (ieee64 0)
 (.varBind "v5" (.binOp (.fp .cast .wide .wide false false) (ieee64 0) (integer (0)))
 (.varBind "v6" (.var "v3")
 (.varBind "v7" (integer (1))
 (loop "v18" "capped" 8 (.letE (some "v16") (.var "v7")
 (.letE (some "v17") (integer (10))
 (andThen (.binOp .le (.var "v16") (.var "v17")) (boolean true))))
 (.seq (.assign "v4" (.letE (some "v8") (.binOp (.fp .mul .binary64 .binary64 false false) (.var "v7") (.var "v2"))
 (.varBind "v9" (ieee32 1065353216)
 (.varBind "v10" (.var "v8")
 (.varBind "v11" (integer (1))
 (loop "v14" "capped" 8 (.letE (some "v12") (.var "v11")
 (.letE (some "v13") (ieee64 4617315517961601024)
 (andThen (.binOp (.fp .le .binary64 .binary64 false false) (.var "v12") (.var "v13")) (boolean true))))
 (.seq (.assign "v9" (.binOp .mul (.var "v9") (ieee32 1073741824)))
 (.seq (.assign "v10" (.binOp .plus (.var "v10") (.binOp (.fp .div .binary64 .binary64 false false) (.binOp (.fp .sin .binary64 .binary64 false false) (.binOp (.fp .mul .binary64 .binary64 false false) (.var "v9") (.var "v8")) (integer (0))) (.var "v9"))))
 (.seq (.assign "v11" (.binOp .plus (.var "v11") (integer (1))))
 (.val (.lit .unit)))))
 (.var "v10")))))))
 (.seq (.assign "v5" (.letE (some "v15") (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .mul (.var "v2") (.var "v2")) (.binOp .mul (.binOp .minus (.var "v4") (.var "v6")) (.binOp .minus (.var "v4") (.var "v6")))) (integer (0)))
 (.binOp (.fp .plus .wide .wide true false) (.var "v5") (.var "v15"))))
 (.seq (.assign "v6" (.var "v4"))
 (.seq (.assign "v7" (.binOp .plus (.var "v7") (integer (1))))
 (.val (.lit .unit))))))
 (.var "v5")))))))))
def precimonious_1_expected : Val := .struct [.lit (.int (151123144903434659654400)), .lit (.bool true), .lit (.bool false)]
theorem precimonious_1_checked : checkSnapshot precimonious_1 precimonious_1_expected = true := by
  decide +kernel
theorem precimonious_1_evaluates : ∃ actual final,
    Evaluates (snapshot precimonious_1) stateInit actual final ∧
      sameObservation actual precimonious_1_expected = true :=
  evaluates_of_check precimonious_1_checked

-- precimonious/2 original "arclength of a wiggly function (old version)"
def precimonious_2 : Expr :=
  (.letE (some "v1") (.binOp (.fp .acos .binary64 .binary64 false false) (ieee64 13830554455654793216) (integer (0)))
 (.letE (some "v2") (.binOp .div (.var "v1") (ieee64 4621819117588971520))
 (.varBind "v3" (.binOp (.fp .cast .wide .wide false false) (ieee64 0) (integer (0)))
 (.varBind "v4" (ieee64 0)
 (.varBind "v5" (ieee64 4607182418800017408)
 (loop "v34" "capped" 8 (.letE (some "v32") (.var "v5")
 (.letE (some "v33") (ieee64 4621819117588971520)
 (andThen (.binOp .le (.var "v32") (.var "v33")) (boolean true))))
 (.letE (some "v18") (.letE (some "v16") (.letE (some "v6") (.binOp .mul (.var "v5") (.var "v2"))
 (.varBind "v7" (ieee32 1073741824)
 (.varBind "v8" (.var "v6")
 (.varBind "v9" (ieee64 4607182418800017408)
 (loop "v15" "capped" 8 (.letE (some "v13") (.var "v9")
 (.letE (some "v14") (ieee64 4617315517961601024)
 (andThen (.binOp .le (.var "v13") (.var "v14")) (boolean true))))
 (.letE (some "v10") (.binOp .mul (ieee32 1073741824) (.var "v7"))
 (.letE (some "v11") (.binOp .plus (.var "v8") (.binOp (.fp .div .binary64 .binary64 false false) (.binOp (.fp .sin .binary64 .binary64 false false) (.binOp (.fp .mul .binary64 .binary64 false false) (.var "v7") (.var "v6")) (integer (0))) (.var "v7")))
 (.letE (some "v12") (.binOp .plus (.var "v9") (ieee64 4607182418800017408))
 (.seq (.assign "v7" (.var "v10"))
 (.seq (.assign "v8" (.var "v11"))
 (.seq (.assign "v9" (.var "v12"))
 (.val (.lit .unit))))))))
 (.var "v8"))))))
 (.letE (some "v17") (.binOp (.fp .sqrt .binary64 .binary64 false false) (.binOp .plus (.binOp .mul (.var "v2") (.var "v2")) (.binOp .mul (.binOp .minus (.var "v16") (.var "v4")) (.binOp .minus (.var "v16") (.var "v4")))) (integer (0)))
 (.binOp (.fp .plus .wide .wide true false) (.var "v3") (.var "v17"))))
 (.letE (some "v30") (.letE (some "v29") (.letE (some "v19") (.binOp .mul (.var "v5") (.var "v2"))
 (.varBind "v20" (ieee32 1073741824)
 (.varBind "v21" (.var "v19")
 (.varBind "v22" (ieee64 4607182418800017408)
 (loop "v28" "capped" 8 (.letE (some "v26") (.var "v22")
 (.letE (some "v27") (ieee64 4617315517961601024)
 (andThen (.binOp .le (.var "v26") (.var "v27")) (boolean true))))
 (.letE (some "v23") (.binOp .mul (ieee32 1073741824) (.var "v20"))
 (.letE (some "v24") (.binOp .plus (.var "v21") (.binOp (.fp .div .binary64 .binary64 false false) (.binOp (.fp .sin .binary64 .binary64 false false) (.binOp (.fp .mul .binary64 .binary64 false false) (.var "v20") (.var "v19")) (integer (0))) (.var "v20")))
 (.letE (some "v25") (.binOp .plus (.var "v22") (ieee64 4607182418800017408))
 (.seq (.assign "v20" (.var "v23"))
 (.seq (.assign "v21" (.var "v24"))
 (.seq (.assign "v22" (.var "v25"))
 (.val (.lit .unit))))))))
 (.var "v21"))))))
 (.var "v29"))
 (.letE (some "v31") (.binOp .plus (.var "v5") (ieee64 4607182418800017408))
 (.seq (.assign "v3" (.var "v18"))
 (.seq (.assign "v4" (.var "v30"))
 (.seq (.assign "v5" (.var "v31"))
 (.val (.lit .unit))))))))
 (.var "v3")))))))
def precimonious_2_expected : Val := .struct [.lit (.int (151123144903434659654400)), .lit (.bool true), .lit (.bool false)]
theorem precimonious_2_checked : checkSnapshot precimonious_2 precimonious_2_expected = true := by
  decide +kernel
theorem precimonious_2_evaluates : ∃ actual final,
    Evaluates (snapshot precimonious_2) stateInit actual final ∧
      sameObservation actual precimonious_2_expected = true :=
  evaluates_of_check precimonious_2_checked

end Cjr.Benchmarks.FPBench.Suite
