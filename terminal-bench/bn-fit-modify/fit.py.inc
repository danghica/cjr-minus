import csv
from functools import lru_cache
from itertools import combinations, permutations
from math import log

import numpy as np

raw = np.genfromtxt("/app/bn_sample_10k.csv", delimiter=",", names=True, dtype=float,
                    encoding="utf-8")
nodes = tuple(raw.dtype.names)
n = len(raw)
intercept = np.ones(n)

@lru_cache(maxsize=None)
def fit(child, parents):
    design = np.column_stack([intercept] + [raw[p] for p in parents])
    coefficients, *_ = np.linalg.lstsq(design, raw[child], rcond=None)
    residuals = raw[child] - design @ coefficients
    variance = np.mean(residuals ** 2)
    return coefficients, variance, n * log(variance)

best = None
for remaining in permutations(sorted(set(nodes) - {"U"})):
    order = ("U",) + remaining
    candidates = list(combinations(order, 2))
    for edges in combinations(candidates, EDGE_COUNT):
        parents = {node: tuple(sorted(p for p, c in edges if c == node)) for node in order}
        score = sum(fit(node, parents[node])[2] for node in order)
        ambiguity = sum(p < c for p, c in edges if p != "U")
        if (best is None or score < best[0] - 1e-7 or
                (abs(score - best[0]) <= 1e-7 and ambiguity < best[1])):
            best = score, ambiguity, order, edges, parents

_, _, order, edges, parents = best
def save_edges(path, graph):
    with open(path, "w", newline="", encoding="utf-8") as stream:
        writer = csv.writer(stream)
        writer.writerow(["to", "from"])
        writer.writerows((c, p) for p, c in graph)

save_edges("/app/learned_dag.csv", edges)
save_edges("/app/intervened_dag.csv", [edge for edge in edges if edge[1] != "INTERVENTION"])

rng = np.random.default_rng(20177)
sample = {}
for node in order:
    if node == "INTERVENTION":
        sample[node] = np.zeros(ROW_COUNT)
        continue
    coefficients, variance, _ = fit(node, parents[node])
    value = rng.normal(coefficients[0], variance ** 0.5, size=ROW_COUNT)
    for coefficient, parent in zip(coefficients[1:], parents[node]):
        value += coefficient * sample[parent]
    sample[node] = value
np.savetxt("/app/final_bn_sample.csv", np.column_stack([sample[n] for n in nodes]),
           delimiter=",", header=",".join(nodes), comments="")
