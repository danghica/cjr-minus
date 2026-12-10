"""Summarize recorded results, verify archived files, and recompute batching metrics."""
import argparse
import ast
import hashlib
import importlib.util
import json
from pathlib import Path
import zipfile

root = Path(__file__).resolve().parent
args = argparse.ArgumentParser(description=__doc__)
args.add_argument("archive", type=Path)
archive = args.parse_args().archive
out = root/"results"
tasks = sorted(p.parent.name for p in root.glob("*/task.toml"))
with zipfile.ZipFile(archive) as z:
    prefix=z.namelist()[0].split("/")[0]+"/"
    matches=0
    for member in z.infolist():
        rel=member.filename.removeprefix(prefix)
        if member.is_dir() or (rel.split("/")[0] not in tasks and rel!="LICENSE"): continue
        if z.read(member) != (root/rel).read_bytes():
            raise ValueError(f"archive mismatch: {rel}")
        matches+=1
    provenance={"commit":z.comment.decode(),"sha256":hashlib.sha256(archive.read_bytes()).hexdigest(),
                "upstream_files_compared":matches,"all_matched":True}
lean=json.loads((out/"lean/summary.json").read_text())
rows={}
for task in tasks:
    count = 0
    verifier = ast.parse((root/task/"tests/test_outputs.py").read_text())
    for entry in verifier.body:
        if not isinstance(entry,ast.FunctionDef) or not entry.name.startswith("test_"):
            continue
        cases = 1
        for mark in entry.decorator_list:
            if isinstance(mark,ast.Call) and getattr(mark.func,"attr",None)=="parametrize":
                cases *= len(ast.literal_eval(mark.args[1]))
        count += cases
    native=json.loads((out/"native"/task/"result.json").read_text())
    part=out/"static"/(task+".json")
    static=0
    # Once the full module has test results, its static cases are already counted.
    if part.exists() and not native.get("summary", {}).get("tests"):
        static=json.loads(part.read_text())["results"]["summary"]["passed"]
    rows[task]={"upstream_pytest_cases":count,"native_full_suite":native["status"],"upstream_pytest_cases_passed":native.get("summary",{}).get("passed",0),
                "separately_executed_static_cases_passed":static,"lean_theorems":len(lean["tasks"][task]["theorems"]),
                "lean_checked":lean["tasks"][task]["passed"]}
    if "reason" in native: rows[task]["native_preflight"]=native["reason"]
    linux=out/"linux"/task
    runs=sorted(linux.glob("run.*/reward.txt"),key=lambda f:f.stat().st_mtime) if linux.exists() else []
    rows[task]["linux_verifier_reward"]=int(runs[-1].read_text().strip()) if runs else None
bench=root/"llm-inference-batching-scheduler"
spec=importlib.util.spec_from_file_location("bench_cost_model",bench/"tests/cost_model_for_tests.py")
import sys
sys.dont_write_bytecode=True
module=importlib.util.module_from_spec(spec)
sys.modules[spec.name]=module
spec.loader.exec_module(module)
metrics={}
for i in (1,2):
    def read(path): return [json.loads(s) for s in path.read_text().splitlines()]
    req=read(bench/"environment/task_file/input_data"/f"requests_bucket_{i}.jsonl")
    plan=read(bench/"submission"/f"plan_b{i}.jsonl")
    m=module.CostModel(granularity=64).plan_metrics({r["request_id"]:r for r in req},plan)
    metrics[str(i)]={k:m[k] for k in ("cost","pad_ratio","p95_latency_ms","sequential_timecost")}
    metrics[str(i)].update(requests=len(req),batches=len({r["batch_id"] for r in plan}),
                           seq_align=sorted({r["shape"]["seq_align"] for r in plan}))
totals={"tasks":len(rows),
        "linux_rewards_recorded":sum(r["linux_verifier_reward"] is not None for r in rows.values()),
        "complete_upstream_suites_passed_on_host":sum(r["native_full_suite"]=="passed" for r in rows.values()),
        "passed_in_complete_suites":sum(r["upstream_pytest_cases_passed"] for r in rows.values()),
        "passed_in_static_subsets":sum(r["separately_executed_static_cases_passed"] for r in rows.values()),
        "upstream_pytest_cases":sum(r["upstream_pytest_cases"] for r in rows.values()),
        "checked_theorems":sum(r["lean_theorems"] for r in rows.values() if r["lean_checked"])}
summary={"totals":totals,"archive":provenance,"lean_version":lean["toolchain"],"tasks":rows,"benchmark_batching_metrics":metrics}
(out/"summary.json").write_text(json.dumps(summary,indent=2)+"\n")
print(json.dumps(provenance,indent=2))
print(json.dumps(metrics,indent=2))
