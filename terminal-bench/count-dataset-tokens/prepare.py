"""Tokenize the two DeepSeek fields for the proved Cangjie aggregator."""
from pathlib import Path
import shutil
import sys
import tempfile
from urllib.request import urlopen

import pyarrow.parquet as pq
from tokenizers import Tokenizer

TASK = Path(__file__).resolve().parent
sys.path.insert(0, str(TASK.parent))
from prepare_cangjie import compile_and_run

DATA = ("https://huggingface.co/datasets/ryanmarten/OpenThoughts-1k-sample/resolve/"
        "a82400884621626d41bef89b7604f8054e7e00e0/metadata/train-00000-of-00001.parquet")
VOCAB = ("https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct/resolve/"
         "989aa7980e4cf806f80c7fef2b1adb7bc71aa306/tokenizer.json")


def download(url, path):
    with urlopen(url, timeout=90) as response, path.open("wb") as dest:
        shutil.copyfileobj(response, dest)


def prepare(out):
    with tempfile.TemporaryDirectory(prefix="cjr-count-tokens-") as tmp:
        work = Path(tmp)
        download(DATA, work / "metadata.parquet")
        download(VOCAB, work / "tokenizer.json")
        tokenizer = Tokenizer.from_file(str(work / "tokenizer.json"))
        rows = pq.read_table(work / "metadata.parquet",
                             columns=["domain", "deepseek_reasoning", "deepseek_solution"]).to_pylist()
        domain_codes = {name: index for index, name in enumerate((TASK / "domain-order.txt").read_text().splitlines())}
        with (work / "rows.csv").open("w", encoding="ascii") as dest:
            for row in rows:
                domain = domain_codes[row["domain"]]
                encoded = tokenizer.encode_batch([row["deepseek_reasoning"] or "", row["deepseek_solution"] or ""],
                                                 add_special_tokens=False)
                dest.write(f"{domain},{len(encoded[0].ids)},{len(encoded[1].ids)}\n")
        artifact, answer = compile_and_run(TASK, work, "count_tokens", ["Cjr.Execution", "Cjr.Cangjie.Emit"])
        if not answer.isascii() or not answer.isdecimal():
            raise ValueError("The compiled program did not emit one decimal integer")
        out.mkdir(parents=True, exist_ok=True)
        (out / "answer.txt").write_text(answer, encoding="ascii")
        (out / "proof.cj").write_bytes(artifact.read_bytes())


if __name__ == "__main__":
    prepare(Path(sys.argv[1]).resolve())
