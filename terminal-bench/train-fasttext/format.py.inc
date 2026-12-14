from pathlib import Path
import pyarrow.parquet as pq

directory = Path("/app/data")
for split in ("train", "test"):
    parquet = pq.ParquetFile(directory / f"{split}-00000-of-00001.parquet")
    with Path(f"/tmp/yelp-{split}.txt").open("w", encoding="utf-8") as output:
        for batch in parquet.iter_batches(columns=["text", "label"]):
            for row in batch.to_pylist():
                label = int(row["label"])
                if not 0 <= label <= 4:
                    raise ValueError(f"Invalid Yelp rating index {label}")
                words = [w for w in row["text"].split() if not w.startswith("__label__")]
                output.write(f"__label__{label} {' '.join(words)}\n")
