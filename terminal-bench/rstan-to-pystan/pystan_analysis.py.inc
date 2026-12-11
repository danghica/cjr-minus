import json
from pathlib import Path
import re

import numpy as np
import stan

app = Path("/app")

def compact_stan():
    source = (app / "gp_rstan.R").read_text(encoding="utf-8")
    match = re.search(r'^stan_code <- "(.*?)^"\s*$', source, re.MULTILINE | re.DOTALL)
    if not match:
        raise ValueError("Missing source Stan program")
    code = match[1]
    intermediates = re.search(r"transformed parameters\s*\{([^{}]*)\}", code)
    if not intermediates:
        raise ValueError("Missing covariance definitions")
    local = intermediates[1]
    # Keep the exact likelihood and predictions while avoiding storage of two
    # dense covariance matrices for every posterior draw.
    code = code[:intermediates.start()] + code[intermediates.end():]
    code = code.replace("model {", "model {" + local, 1)
    return code.replace("if (N_new > 0) {", "if (N_new > 0) {" + local, 1)

def matrix(filename):
    return np.loadtxt(app / filename, delimiter=",", skiprows=1, ndmin=2)

def design(matrix):
    return np.column_stack([np.ones(matrix.shape[0]), matrix[:, :2]])

def sample():
    x = matrix("train_X.csv")
    xl = matrix("test_X.csv")
    y = matrix("train_y.csv").ravel()
    config = json.loads((app / "meta_public.json").read_text(encoding="utf-8"))
    data = {
        "N": x.shape[0], "D": x.shape[1], "X": x.tolist(), "P": config["P"],
        "H": design(x).tolist(), "y": y.tolist(), "jitter": config["jitter"],
        "N_new": xl.shape[0], "X_new": xl.tolist(), "H_new": design(xl).tolist(),
    }
    posterior = stan.build(compact_stan(), data=data, random_seed=RANDOM_SEED)
    fit = posterior.sample(
        num_chains=CHAIN_COUNT, num_samples=POSTERIOR_DRAWS, num_warmup=WARMUP_DRAWS,
        num_thin=THINNING, delta=0.93, max_depth=14, gamma=0.05, kappa=0.75, t0=10,
        init_buffer=100, term_buffer=50, window=25, init_radius=0.1,
        save_warmup=False, refresh=200,
    )
    for parameter in ("alpha", "sigma", "rho", "beta"):
        average = np.atleast_1d(fit[parameter].mean(axis=-1))
        np.savetxt(app / f"{parameter}_est.csv", average, fmt="%.12g")

if __name__ == "__main__":
    sample()
