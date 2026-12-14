from pathlib import Path
import argparse
import pandas as pd

DEFAULT_DATA = Path(__file__).resolve().parent / "climate_analyzer" / "sample_data" / "climate_data.csv"

def main():
    parser = argparse.ArgumentParser(description="Report mean temperatures by station.")
    parser.add_argument("csv", type=Path, nargs="?", default=DEFAULT_DATA)
    options = parser.parse_args()

    records = pd.read_csv(options.csv, encoding="utf-8")
    records["temperature"] = pd.to_numeric(records["temperature"], errors="raise")
    selected = records[records["station_id"].isin(STATION_IDS)]
    means = selected.groupby("station_id")["temperature"].mean()
    for station in STATION_IDS:
        print(f"Station {station} mean temperature: {means.loc[station]:.1f}°C")

if __name__ == "__main__":
    main()
