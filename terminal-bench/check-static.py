"""Run selected upstream static pytest functions when their optional runtimes are absent."""
import ast
import json
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parent
selected = {
    "adaptive-rejection-sampler": ["test_ars_function_exists", "test_has_test_function",
                                   "test_implementation_is_modular", "test_implementation_handles_errors"],
    "regex-chess": ["test_not_long"],
    "torch-pipeline-parallelism": ["test_pipeline_parallel_exists", "test_no_hooks_in_pipeline_parallel"],
}
results = root/"results"/"static"
results.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory() as tmp:
    for task, names in selected.items():
        source = (root/task/"tests/test_outputs.py").read_text()
        tests = [ast.get_source_segment(source, node) for node in ast.parse(source).body
                 if isinstance(node, ast.FunctionDef) and node.name in names]
        assert len(tests) == len(names)
        staged = Path(tmp)/"test_selected.py"
        staged.write_text("import re, json\nfrom pathlib import Path\n" +
                          "\n\n".join(tests).replace("/app", str(root/task/"submission")))
        path = results/(task+".json")
        subprocess.run([sys.executable,"-m","pytest","-q","-p","no:cacheprovider","--ctrf",str(path),
                        str(staged)], check=True)
        assert json.loads(path.read_text())["results"]["summary"]["passed"] == len(names)
