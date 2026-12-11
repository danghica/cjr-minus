import Cjr.Cangjie.ByteArtifact

namespace McmcSamplingStan
open Cjr Cjr.Cangjie.ByteArtifact

def rstanVersion := "2.32.7"
def iterations : Nat := 100000
def chains : Nat := 4
def seed : Nat := 1

theorem requested_draw_schedule :
    iterations = 100000 ∧ chains = 4 ∧ seed = 1 ∧ iterations * chains = 400000 := by decide

/-- The log of the prior is its exponent times the log of the sum. The
Stan kernel supplies real-valued logs and evaluation of each distribution. -/
def priorLogTwice (logSum : Int) := (-5 : Int) * logSum

theorem prior_expression (logSum : Int) (s : State) :
    Evaluates (.binOp .mul (int (-5)) (int logSum)) s (.lit (.int (priorLogTwice logSum))) s :=
  .binop (.value _ _) (.value _ _) rfl

def stan := include_str "model.stan.inc"
def analysis := (include_str "analysis.R.inc")
  |>.replace "CHAIN_COUNT" (toString chains)
  |>.replace "ITERATION_COUNT" (toString iterations)
  |>.replace "RANDOM_SEED" (toString seed)

/-- RStan supplies posterior sampling and the numeric draws as arrays. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "apt-get update\napt-get install -y --no-install-recommends clang r-base-dev libcurl4-openssl-dev libssl-dev\n" ++
  "Rscript -e 'install.packages(\"rstan\", repos=\"https://packagemanager.posit.co/cran/__linux__/noble/2025-08-01\", Ncpus=2)'\n" ++
  s!"Rscript -e 'stopifnot(as.character(packageVersion(\"rstan\")) == \"{rstanVersion}\")'\n" ++
  "mkdir -p /root/.R\nprintf '%s\\n' 'CXX17 = clang++' 'CXX17FLAGS = -O2 -g0' > /root/.R/Makevars\n" ++
  "cat > hierarchical_model.stan <<'CJR_STAN'\n" ++ stan ++ "CJR_STAN\n" ++
  "cat > analysis.R <<'CJR_R'\n" ++ analysis ++ "CJR_R\n" ++
  "OPENBLAS_NUM_THREADS=1 Rscript /app/analysis.R\n"

def bytes := script.toUTF8.data.toList
theorem emitted_sampling (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end McmcSamplingStan
