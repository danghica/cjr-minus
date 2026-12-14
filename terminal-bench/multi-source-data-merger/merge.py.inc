import csv
import json
from datetime import date, datetime
from pathlib import Path

import pyarrow as pa
import pyarrow.parquet as pq

ALIASES = FIELD_MAP
PRIORITY = SOURCE_ORDER

def normalize_date(value):
    if isinstance(value, datetime):
        value = value.date()
    elif not isinstance(value, date):
        text = str(value)
        try:
            value = date.fromisoformat(text)
        except ValueError:
            value = datetime.fromisoformat(text.replace("Z", "+00:00")).date()
    return value.isoformat()

def normalize(raw):
    result = {}
    for field, names in ALIASES.items():
        for key in names:
            value = raw.get(key)
            if value is not None and value != "":
                result[field] = value
                break
    result["user_id"] = int(result["user_id"])
    if "created_date" in result:
        result["created_date"] = normalize_date(result["created_date"])
    if "status" not in result and "is_active" in raw:
        enabled = str(raw["is_active"]).lower()
        if enabled in {"true", "false"}:
            result["status"] = {"true": "active", "false": "inactive"}[enabled]
    return result

def inputs():
    root = Path("/data")
    with (root / "source_a/users.json").open(encoding="utf-8") as stream:
        yield "source_a", json.load(stream)
    with (root / "source_b/users.csv").open(encoding="utf-8", newline="") as stream:
        yield "source_b", list(csv.DictReader(stream))
    yield "source_c", pq.read_table(root / "source_c/users.parquet").to_pylist()

by_user = {}
for source, records in inputs():
    for raw in records:
        record = normalize(raw)
        by_user.setdefault(record["user_id"], {})[source] = record

merged = []
conflicts = []
for user_id, sources in sorted(by_user.items()):
    row = {"user_id": user_id}
    for field in ("name", "email", "created_date", "status"):
        values = {s: sources[s][field] for s in PRIORITY if s in sources and field in sources[s]}
        if values:
            selected = next(iter(values.values()))
            row[field] = selected
            if any(value != selected for value in values.values()):
                conflicts.append({"user_id": user_id, "field": field, "values": values,
                                  "selected": selected})
    merged.append(row)
schema = pa.schema([("user_id", pa.int64()), ("name", pa.string()), ("email", pa.string()),
                    ("created_date", pa.string()), ("status", pa.string())])
pq.write_table(pa.Table.from_pylist(merged, schema=schema), "/app/merged_users.parquet")
Path("/app/conflicts.json").write_text(
    json.dumps({"total_conflicts": len(conflicts), "conflicts": conflicts}, indent=2) + "\n",
    encoding="utf-8")
