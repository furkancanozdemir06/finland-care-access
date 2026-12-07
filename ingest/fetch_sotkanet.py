"""Download the raw Sotkanet data and save it unchanged in meaning as CSV.

Standard library only. No cleaning happens here: that is done in SQL.
Usage: python ingest/fetch_sotkanet.py
"""
import csv
import json
import time
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

BASE = "https://sotkanet.fi/rest/1.1"
INDICATORS = [6411, 2676, 3336, 5081]
YEARS = range(2015, datetime.now().year + 1)
OUT = Path(__file__).resolve().parents[1] / "data" / "raw"


def get(path, attempts=3):
    request = urllib.request.Request(
        f"{BASE}/{path}", headers={"User-Agent": "finland-care-access/1.0"})
    for attempt in range(1, attempts + 1):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                return json.loads(response.read().decode("utf-8"))
        except (OSError, ValueError):
            if attempt == attempts:
                raise
            time.sleep(2 * attempt)


def write(name, header, rows):
    with open(OUT / name, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(header)
        writer.writerows(rows)
    print(f"{name}: {len(rows)} rows")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    loaded_at = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    write("regions.csv", ["region_id", "region_code", "category", "name_en"],
          [[r["id"], r["code"], r["category"], r["title"].get("en")] for r in get("regions")])

    years = "".join(f"&years={y}" for y in YEARS)
    indicators, observations = [], []
    for i in INDICATORS:
        meta = get(f"indicators/{i}")
        indicators.append([i, meta["title"].get("en"), meta["organization"]["title"].get("en"),
                           meta["range"]["start"], meta["range"]["end"], meta.get("data-updated")])
        data = get(f"json?indicator={i}{years}&genders=total")
        if not data:
            raise RuntimeError(f"Indicator {i} returned no data")
        observations += [[o["indicator"], o["region"], o["year"], o["gender"], o.get("value"),
                          o.get("absValue"), loaded_at] for o in data]
        time.sleep(1)
    write("indicators.csv", ["indicator_id", "title_en", "producer", "first_year", "last_year",
                             "source_updated"], indicators)
    write("observations.csv", ["indicator_id", "region_id", "year", "gender", "value", "abs_value",
                               "loaded_at"], observations)


if __name__ == "__main__":
    main()
