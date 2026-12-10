"""Choose jointly aligned shapes and group requests with similar decode lengths."""
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path


def aligned(length):
    return (length + 63) // 64 * 64


def choose_shapes(buckets):
    freq = Counter(aligned(r["prompt_len"]) for bucket in buckets for r in bucket)
    sizes = sorted(freq)
    # Each segment is assigned its largest length. Minimise excess aligned tokens.
    previous = {0: (0, [])}
    for _ in range(min(8, len(sizes))):
        current = {}
        for end, largest in enumerate(sizes, 1):
            padding = 0
            for start in reversed(range(end)):
                padding += (largest - sizes[start]) * freq[sizes[start]]
                if start in previous:
                    cost, prefix = previous[start]
                    candidate = cost + padding, prefix + [largest]
                    if end not in current or candidate < current[end]:
                        current[end] = candidate
        previous = current
    return previous[len(sizes)][1] if sizes else []


def pack(requests, shapes):
    groups = defaultdict(list)
    for r in requests:
        size = aligned(r["prompt_len"])
        shape = next(s for s in shapes if s >= size)
        groups[shape, size].append(r)
    plan = []
    for (shape, size), group in sorted(groups.items()):
        # A shortest-path partition trades the cost of starting another batch
        # against the extra decode tokens imposed on smaller requests. The
        # 40M penalty also prices serial batch latency beyond the 10M setup cost.
        group.sort(key=lambda r: (r["gen_len"], r["request_id"]))
        n = len(group)
        best, pred = [0] + [float("inf")] * n, [0] * (n + 1)
        for end in range(1, n + 1):
            g = group[end-1]["gen_len"]
            linear = g * size + g*(g-1)//2
            squared = g*size*size + size*g*(g-1) + g*(g-1)*(2*g-1)//6
            decode = squared + 2048*linear
            for start in reversed(range(end)):
                cost = best[start] + 40_000_000 + (end-start)*decode
                if cost < best[end]:
                    best[end], pred[end] = cost, start
        end = n
        while end:
            start = pred[end]
            batch = f"b-{shape}-{size}-{start}"
            for r in group[start:end]:
                plan.append(dict(request_id=r["request_id"], batch_id=batch,
                                 shape=dict(seq_align=shape, heads_align=32, hidden_align=4096)))
            end = start
    return plan


def main(root):
    buckets = [[json.loads(line) for line in (root/"input_data"/f"requests_bucket_{i}.jsonl").read_text().splitlines()] for i in (1, 2)]
    shapes = choose_shapes(buckets)
    out = root/"output_data"
    out.mkdir(exist_ok=True)
    for i, bucket in enumerate(buckets, 1):
        plan = pack(bucket, shapes)
        (out/f"plan_b{i}.jsonl").write_text("".join(json.dumps(row)+"\n" for row in plan))


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else Path("task_file"))
