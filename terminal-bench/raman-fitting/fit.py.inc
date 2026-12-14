import json
from pathlib import Path

import numpy as np
from scipy.optimize import curve_fit

def lorentzian(x, x0, width, amplitude, offset):
    width_squared = width ** 2
    return offset + amplitude * width_squared / ((x - x0) ** 2 + width_squared)

source = Path("/app/graphene.dat").read_text(encoding="ascii").replace(",", ".")
spectrum = np.fromstring(source, sep=" ").reshape(-1, 2)
spectrum[:, 0] = SPECTRUM_SCALE / spectrum[:, 0]
output = {}
for line, low, high in WINDOWS:
    select = (low <= spectrum[:, 0]) & (spectrum[:, 0] <= high)
    x, y = spectrum[select].T
    baseline = float(np.percentile(y, 10))
    starting_point = (float(x[y.argmax()]), 12.0, float(y.max()) - baseline, baseline)
    params, _ = curve_fit(lorentzian, x, y, p0=starting_point,
                          bounds=([low, 0.01, 0.0, -np.inf], [high, high-low, np.inf, np.inf]))
    output[line] = dict(zip(("x0", "gamma", "amplitude", "offset"), map(float, params)))
Path("/app/results.json").write_text(json.dumps(output, indent=2, allow_nan=False) + "\n")
