import Cjr.Benchmarks.FPBenchExecution

/-! Generated from the pinned FPBench corpus by benchmarks/fpbench/run.py. -/
namespace Cjr.Benchmarks.FPBench.Suite

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

-- rump/1 original "Rump's example, with pow"
def rump_1 : Expr :=
  (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4644579008283934720) (.binOp (.fp .pow .binary64 .binary64 false false) (ieee64 4674781493187313664) (ieee64 4618441417868443648))) (.binOp .mul (.binOp (.fp .pow .binary64 .binary64 false false) (ieee64 4680070212836392960) (ieee64 4611686018427387904)) (.binOp .minus (.binOp .minus (.binOp .minus (.binOp .mul (.binOp .mul (ieee64 4622382067542392832) (.binOp (.fp .pow .binary64 .binary64 false false) (ieee64 4680070212836392960) (ieee64 4611686018427387904))) (.binOp (.fp .pow .binary64 .binary64 false false) (ieee64 4674781493187313664) (ieee64 4611686018427387904))) (.binOp (.fp .pow .binary64 .binary64 false false) (ieee64 4674781493187313664) (ieee64 4618441417868443648))) (.binOp .mul (ieee64 4638215034982367232) (.binOp (.fp .pow .binary64 .binary64 false false) (ieee64 4674781493187313664) (ieee64 4616189618054758400)))) (ieee64 4611686018427387904)))) (.binOp .mul (ieee64 4617878467915022336) (.binOp (.fp .pow .binary64 .binary64 false false) (ieee64 4674781493187313664) (ieee64 4620693217682128896)))) (.binOp .div (ieee64 4680070212836392960) (.binOp .mul (ieee64 4611686018427387904) (ieee64 4674781493187313664))))
def rump_1_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 14145806429570727936)), .lit (.bool false), .lit (.bool false)]
theorem rump_1_checked : checkSnapshot rump_1 rump_1_expected = true := by
  decide +kernel
theorem rump_1_evaluates : ∃ actual final,
    Evaluates (snapshot rump_1) stateInit actual final ∧
      sameObservation actual rump_1_expected = true :=
  evaluates_of_check rump_1_checked

-- rump/2 original "Rump's example, from C program"
def rump_2 : Expr :=
  (.letE (some "v1") (.binOp .mul (ieee64 4674781493187313664) (ieee64 4674781493187313664))
 (.letE (some "v2") (.binOp .mul (.var "v1") (.var "v1"))
 (.letE (some "v3") (.binOp .mul (.var "v2") (.var "v1"))
 (.letE (some "v4") (.binOp .mul (.var "v2") (.var "v2"))
 (.letE (some "v5") (.binOp .mul (ieee64 4680070212836392960) (ieee64 4680070212836392960))
 (.letE (some "v6") (.binOp .minus (.binOp .minus (.binOp .minus (.binOp .mul (.binOp .mul (ieee64 4622382067542392832) (.var "v5")) (.var "v1")) (.var "v3")) (.binOp .mul (ieee64 4638215034982367232) (.var "v2"))) (ieee64 4611686018427387904))
 (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (ieee64 4644579008283934720) (.var "v3")) (.binOp .mul (.var "v5") (.var "v6"))) (.binOp .mul (ieee64 4617878467915022336) (.var "v4"))) (.binOp .div (ieee64 4680070212836392960) (.binOp .mul (ieee64 4611686018427387904) (ieee64 4674781493187313664))))))))))
def rump_2_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 14145806429570727936)), .lit (.bool false), .lit (.bool false)]
theorem rump_2_checked : checkSnapshot rump_2 rump_2_expected = true := by
  decide +kernel
theorem rump_2_evaluates : ∃ actual final,
    Evaluates (snapshot rump_2) stateInit actual final ∧
      sameObservation actual rump_2_expected = true :=
  evaluates_of_check rump_2_checked

-- rump/3 original "Rump's example revisited for floating point"
def rump_3 : Expr :=
  (.letE (some "v1") (.binOp .mul (ieee64 4674781493187313664) (ieee64 4674781493187313664))
 (.letE (some "v2") (.binOp .mul (.var "v1") (.var "v1"))
 (.letE (some "v3") (.binOp .mul (.var "v2") (.var "v1"))
 (.letE (some "v4") (.binOp .mul (.var "v2") (.var "v2"))
 (.letE (some "v5") (.binOp .mul (ieee64 4680070212836392960) (ieee64 4680070212836392960))
 (.letE (some "v6") (.binOp .minus (.binOp .minus (.binOp .mul (.binOp .mul (ieee64 4622382067542392832) (.var "v5")) (.var "v1")) (.binOp .mul (ieee64 4638215034982367232) (.var "v2"))) (ieee64 4611686018427387904))
 (.binOp .plus (.binOp .plus (.binOp .plus (.binOp .mul (.binOp .minus (ieee64 4644579008283934720) (.var "v5")) (.var "v3")) (.binOp .mul (.var "v5") (.var "v6"))) (.binOp .mul (ieee64 4617878467915022336) (.var "v4"))) (.binOp .div (ieee64 4680070212836392960) (.binOp .mul (ieee64 4611686018427387904) (ieee64 4674781493187313664))))))))))
def rump_3_expected : Val := .struct [.lit (.float64 (BitVec.ofNat 64 4607959757840123583)), .lit (.bool false), .lit (.bool false)]
theorem rump_3_checked : checkSnapshot rump_3 rump_3_expected = true := by
  decide +kernel
theorem rump_3_evaluates : ∃ actual final,
    Evaluates (snapshot rump_3) stateInit actual final ∧
      sameObservation actual rump_3_expected = true :=
  evaluates_of_check rump_3_checked

end Cjr.Benchmarks.FPBench.Suite
