"""Run the silver, gold and quality SQL locally in DuckDB, before using Databricks.

Usage: python tests/run_local.py   (needs: pip install duckdb)
"""
import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]
con = duckdb.connect()
con.execute("CREATE SCHEMA care_access")
for folder, names in (("data/raw", ["observations", "regions", "indicators"]),
                      ("reference", ["known_gaps", "indicator_labels"])):
    for name in names:
        path = (ROOT / folder / f"{name}.csv").as_posix()
        con.execute(f"CREATE TABLE care_access.bronze_{name} AS "
                    f"SELECT * FROM read_csv('{path}', header=true, all_varchar=true)")
for name in ("02_silver", "03_gold"):
    con.execute((ROOT / "sql" / f"{name}.sql").read_text(encoding="utf-8"))

checks = con.execute((ROOT / "sql/04_quality_checks.sql").read_text(encoding="utf-8")).fetchall()
for name, failures in checks:
    print("PASS" if failures == 0 else "FAIL", name, failures)

# One value checked by hand against the Sotkanet API: North Ostrobothnia, GP wait, 2025.
value = con.execute("SELECT value FROM care_access.fact_observation WHERE indicator_id = 6411 "
                    "AND county_code = '19' AND year = 2025").fetchone()[0]
print("PASS" if value == 63.3 else "CHECK (source may have been revised)", "spot value", value)

print("\nRows by quality status:")
for row in con.execute("SELECT i.short_name, f.quality_status, count(*) FROM care_access.fact_observation f "
                       "JOIN care_access.dim_indicator i USING (indicator_id) GROUP BY ALL ORDER BY ALL").fetchall():
    print("  ", *row, sep=" | ")
print("\nGP wait over 7 days, 2025, highest first:")
for row in con.execute("SELECT c.county, f.value, f.national_value, f.quality_status, "
                       "round(f.value - b.value, 1) FROM care_access.fact_observation f "
                       "JOIN care_access.dim_county c USING (county_code) "
                       "LEFT JOIN care_access.fact_observation b ON b.indicator_id = f.indicator_id "
                       "AND b.county_code = f.county_code AND b.year = 2021 "
                       "WHERE f.indicator_id = 6411 AND f.year = 2025 ORDER BY f.value DESC NULLS LAST").fetchall():
    print("  ", *row, sep=" | ")
sys.exit(any(f for _, f in checks))
