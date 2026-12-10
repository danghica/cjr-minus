"""Build the theorem reference via the cjrminus lean-readable exporter and HTML renderer."""
from concurrent.futures import ThreadPoolExecutor
from html import escape
import json
import os
from pathlib import Path
import sys
import tempfile

root = Path(__file__).resolve().parent
project = root.parent
sys.path.insert(0,str(project))
from tools.lean_readable import __main__ as reader, explanations

notes = {
"circuit-fibsqrt": {
"restoring_step":"Suppose the current remainder is at most twice the root and the next base-four digit is below four. One circuit stage appends that digit to the number, chooses the next root bit, and leaves a remainder between zero and twice the new root.",
"root_correct":"For any list of base-four digits, the completed stages return q with q² ≤ n < (q+1)². The initial root and remainder must already describe the initial radicand. Starting at zero gives the floor square root of the full input.",
"fibonacci_join":"The two consecutive Fibonacci entries at index a+1+b can be assembled from entries near a and b by multiplications and additions. This is the identity behind splitting the root into two table indices.",
"gate_budget":"Counting newline-terminated gate records in the submitted gates.txt gives fewer than 32,000. The independent benchmark simulator also reads this file.",
"square_edges_certified":"For every k from 0 through 65,535, Lean evaluates the submitted gates at k² and (k+1)²−1. Both outputs equal F(k) modulo 2³². This covers both ends of every floor-square-root interval across the entire 32-bit domain. Values strictly inside long intervals are only partly covered by the concrete checks.",
"netlist_probes":"Lean reads the submitted gates in wire order and evaluates their Boolean instructions on 45 input entries in parallel. The last 32 wires encode Fibonacci of the floor square root modulo 2³² for every entry, including 2³²−1 and values adjacent to squares. Some entries repeat. This checks the generator’s wiring on these probes."},
"schemelike-metacircular-eval":{
"sound":"Every derivation in the numeric lexical-address fragment gives a successful run of its functional evaluator with the same value. The fragment includes literals, variables, addition and a local binding.",
"complete":"If the fragment evaluator returns a value, there is a derivation of that result in the inductive evaluation rules. The environment of a let body includes the value just computed for its binding.",
"evaluation_iff":"For every environment, expression and value in the fragment, successful evaluation and derivability coincide. Self-interpretation, mutable pairs and I/O are exercised separately by the upstream programs.",
"scan_append":"A first-match search on two concatenated binding lists first searches the entire first list. It uses the second answer only if the first list has no matching name.",
"lexical_lookup":"Searching nested frames from inner to outer finds the same value as searching their concatenated bindings from left to right. An inner binding therefore shadows any outer binding of the same name. The Scheme implementation scans paired name and value lists and returns the selected mutable cell."},
"regex-chess":{
"attacked_iff":"An abstract ray test reports an attack exactly when at least one ray has the required attacker and all its intervening squares are clear. Encoding an actual chess position as these Boolean guards is a separate step.",
"retained_iff":"A candidate survives the king-safety filter precisely when it belongs to the input candidates and there is no matching, unobstructed attack against it.",
"serialized_budget":"Lean parses the submitted re.json, checks that every entry consists of two strings and verifies both size caps. The move count and legality of concrete positions are exercised separately."},
"fix-ocaml-gc":{
"next_boundary":"For a live slot or an encoded free run, the new pointer equals the old pointer plus the pool stride times the number of represented slots. A run with n extra slots represents n+1 slots.",
"sweep_extent":"For any sequence of compressed blocks, the sweep finishes at the same address as advancing once per expanded slot. This models the pointer increment repaired in the OCaml runtime.",
"live_projection":"Expanding the blocks and discarding free slots returns exactly the live identifiers in their original order. Free-run compression therefore preserves this view of the heap."},
"make-mips-interpreter":{
"immediate_correct":"For all 32-bit instruction words, masking the low half and filling the upper bits from its sign bit gives precisely the MIPS 16-to-32-bit sign extension. This models the operations used in the JavaScript helper.",
"addiu_correct":"For every source register and instruction, adding the helper’s result modulo 2³² agrees with ADDIU using a signed 16-bit immediate. Overflow wraps as specified for this instruction.",
"branch_target":"For every PC and instruction, shifting the extended displacement left by two and adding it to PC+4 gives the same 32-bit target as multiplying the signed word offset by four. The hypothesis implicit in the formula is that the branch is taken."},
"llm-inference-batching-scheduler":{
"alignment":"Rounding a sequence length up to a multiple of 64 preserves enough capacity and adds fewer than 64 positions. The result is divisible by 64 for every natural-number input.",
"both_plans_certified":"Lean reads all rows of both original request files and both submitted plans. Each request occurs exactly once in its bucket, with a feasible shape consistent throughout its batch. Across the plans there are at most eight sequence widths. Both buckets meet their padding, cost, p95 and sequential-time limits in the integer cost model. The theorem establishes feasibility at these thresholds."},
"write-compressor":{
"subinterval":"If the current fraction is inside its arithmetic-coding interval and the split is within its width, either branch leaves the updated fraction inside the selected interval. This holds even for a split at an endpoint.",
"artifact_roundtrip":"The Lean decoder consumes the actual data.comp and produces the original UTF-8 bytes in order followed by a single NUL. Its overlapping LZ copies and adaptive range decoding are checked together on this artifact.",
"artifact_size":"The submitted compressed payload contains exactly 2,249 bytes, within the task’s 2,500-byte ceiling."},
"torch-pipeline-parallelism":{
"contiguous":"Rank r’s end equals rank r+1’s start under the quotient-and-remainder partition. Adjacent ranks therefore have neither a gap nor an overlap, including when a stage receives no layers.",
"last_boundary":"With at least one rank, the boundary after the last stage equals the total number of layers. Combined with contiguity and the zero start, the partition covers the model.",
"forward_stages":"Applying a list of layer functions in order gives the same value as applying the first stage and then the remaining stage. It assumes ordinary functions with a common input and output type.",
"backward_stages":"Composing supplied pullback functions from the end gives the same result when the later stage processes the gradient before the earlier stage. The statement concerns composition order and assumes the pullbacks themselves."},
"adaptive-rejection-sampler":{
"chord_upper":"For three knot heights with nonincreasing adjacent slopes, the left chord, extrapolated right, bounds the third height. Lean proves the cross-multiplied inequality over integers, which also represents scaled rational data with positive spacings.",
"left_chord_upper":"Under the same slope-order assumption, extrapolating the right chord to the left bounds the first height. Together the inequalities explain the envelope used by the R sampler.",
"finite_horizon_mass":"Draw up to n independent tickets from a fixed envelope with a accepting tickets and r rejecting tickets. If f of the accepting tickets belong to one cell, the exact count of paths first accepted in that cell satisfies a·wins + f·rⁿ = f·(a+r)ⁿ. When acceptance is possible, conditioning on acceptance by the horizon therefore gives the cell its target share f/a. Continuous densities and adaptive envelope updates require additional arguments.",
"accepted_mass":"If a cell has g equally weighted proposal tickets and target mass f ≤ g, retaining tickets numbered below f accepts exactly f outcomes. This is a finite exact analogue of rejection sampling."},
"cobol-modernization":{
"reject_unchanged":"When the buyer, seller or required book ownership fails validation, the abstract account, book and log state is returned unchanged.",
"valid_log":"A valid sale appends precisely one record to the model log, leaving the previous entries in order.",
"ownership":"After a valid sale every matching book lists the buyer as its owner. The other owners and the ordering of book records are preserved.",
"balance_conserved":"A sale between distinct, correctly identified accounts conserves their combined balance if the buyer has sufficient funds and the decimal fields fit. Unsigned COBOL fields make the funding and overflow hypotheses significant."}}
def collect(task):
    source = root/task/"Proofs.lean"
    module = reader.export(source)
    decl = [d for d in module["declarations"] if d["kind"] == "theorem"]
    assert {d["name"].rsplit(".",1)[1] for d in decl} == set(notes[task]), task
    return task, decl

os.chdir(project)
with ThreadPoolExecutor(2) as pool:
    modules = dict(pool.map(collect,notes))
with tempfile.TemporaryDirectory() as tmp:
    cache=Path(tmp)
    for task, decl in modules.items():
        for d in decl:
            item=explanations.payload(d)
            f=explanations.cache_file(cache,item,None)
            f.write_text(json.dumps({"id":item["id"],"model":"Codex in this conversation",
                                      "text":notes[task][d["name"].rsplit(".",1)[1]]}))
        explanations.explain(decl,cache,"offline")
        assert all(d.get("explanation") for d in decl)
links = {d["identity"]:(d["name"],reader.anchor(d["name"])) for ds in modules.values() for d in ds}
body = ["<h1>Terminal-Bench 2.0 theorem reference</h1><p>Each entry includes the elaborated lean-readable statement, an LLM explanation, the Lean source signature and the inferred type. The audit records the axioms for every theorem.</p>",
        '<p><a href="../REPORT.md">Benchmark results and proof scope</a> · <a href="../results/lean/summary.json">Proof audit</a></p><ol>']
body[-1] = body[-1].removesuffix("<ol>")
summary = json.loads((root/"results/summary.json").read_text())
totals = summary["totals"]
body.append(f'<h2>Verifier results</h2><p><strong>{totals["checked_theorems"]} checked theorems. '
            f'{totals["complete_upstream_suites_passed_on_host"]} of {totals["tasks"]} complete upstream suites passed on the host.</strong> '
            f'{totals["passed_in_complete_suites"]} pytest cases passed within complete suites and '
            f'{totals["passed_in_static_subsets"]} passed separately. The suite contains {totals["upstream_pytest_cases"]} cases. '
            f'Official Linux rewards recorded: {totals["linux_rewards_recorded"]}.</p>')
body.append('<table><thead><tr><th scope="col">Task</th><th scope="col">Upstream cases passed on host</th><th scope="col">Lean theorems</th></tr></thead><tbody>')
for task in modules:
    r = summary["tasks"][task]
    count = r["upstream_pytest_cases_passed"] + r["separately_executed_static_cases_passed"]
    qualifier = "complete suite" if r["native_full_suite"]=="passed" else ("separate static tests" if count else "blocked")
    body.append(f'<tr><td><a href="#{task}">{escape(task)}</a></td><td>{count}/{r["upstream_pytest_cases"]} ({qualifier})</td><td>{r["lean_theorems"]}</td></tr>')
body.append('</tbody></table><p>The native runner relocates container paths in temporary copies. Supplemental chess, instruction and tensor checks are described in the benchmark report. '
            '<a href="../REPORT.md">Detailed findings and run instructions</a> · <a href="../results/summary.json">Measurements</a></p>')
for task, ds in modules.items():
    body.append(f'<section id="{task}"><h2>{escape(task)}</h2><p><a href="../{task}/Proofs.lean">Proofs.lean</a> · <a href="../results/lean/{task}.log">Axiom audit</a></p>')
    body.extend(reader.declaration(d,links) for d in ds)
    body.append("</section>")
reader.write_html(root/"report"/"lemmas.html",reader.page("Terminal-Bench theorem reference","\n".join(body)))
print("Rendered",sum(map(len,modules.values())),"theorems in",len(modules),"modules")
