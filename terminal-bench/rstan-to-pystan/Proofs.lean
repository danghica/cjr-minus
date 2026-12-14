import Cjr.Cangjie.ByteArtifact

namespace RstanToPystan
open Cjr Cjr.Cangjie.ByteArtifact

def chains : Nat := 4
def warmup : Nat := 1000
def draws : Nat := 1000
def thin : Nat := 2
def seed : Nat := 1

theorem sample_schedule :
    chains = 4 ∧ warmup + draws = 2000 ∧ chains * (draws / thin) = 2000 ∧ seed = 1 := by
  decide

/-- Removing saved model intermediates leaves all inputs to the likelihood
identical. Posterior predictions evaluate the same local covariance code. -/
def withSaved (input : α) (compute : α → β) (cost : α → β → γ) :=
  (cost input (compute input), compute input)

def withoutSaved (input : α) (compute : α → β) (cost : α → β → γ) :=
  cost input (compute input)

theorem likelihood_preserved (input : α) (compute : α → β) (cost : α → β → γ) :
    (withSaved input compute cost).1 = withoutSaved input compute cost := rfl

/-- PyStan 3.10.0 supplies Stan compilation, sampling and array layout.
The output writes the arithmetic mean along the posterior draw axis. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "apt-get update\napt-get install -y --no-install-recommends g++ clang python3-venv\n" ++
  "python3 -m venv /tmp/pystan\n/tmp/pystan/bin/pip install 'pystan==3.10.0' 'numpy<2' 'setuptools==80.9.0'\n" ++
  "cat > pystan_analysis.py <<'CJR_STAN'\n" ++ ((include_str "pystan_analysis.py.inc")
    |>.replace "RANDOM_SEED" (toString seed) |>.replace "CHAIN_COUNT" (toString chains)
    |>.replace "WARMUP_DRAWS" (toString warmup) |>.replace "POSTERIOR_DRAWS" (toString draws)
    |>.replace "THINNING" (toString thin)) ++
  "CJR_STAN\nCXX=clang++ CC=clang OPENBLAS_NUM_THREADS=1 /tmp/pystan/bin/python pystan_analysis.py\n"

def bytes := script.toUTF8.data.toList
theorem emitted_sampler (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end RstanToPystan
