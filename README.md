# Access to care in Finland

How long do people wait for care in each Finnish wellbeing services county, and which of those numbers can be trusted?

A small data pipeline and Power BI report on open data from [Sotkanet](https://sotkanet.fi), the statistics service of the Finnish Institute for Health and Welfare (THL).

![Doctor's appointments with a wait of more than 7 days, by county, 2025](powerbi/accesstocare.png)

## Report
| One county over time | Can I trust this number? |
|---|---|
| ![Trend for one county](powerbi/onecountyovertime.png) | ![Data quality by county and year](powerbi/canitrustthisnumber.png) |

Measures, theme and build steps are in `powerbi/`. The `.pbix` file is not included.

## Pipeline
Sotkanet API → Python → CSV → Databricks (bronze, silver, gold) → Power BI

| Step | File |
|---|---|
| Download | `ingest/fetch_sotkanet.py` |
| Load as text | `sql/01_bronze.sql` |
| Types, filtering, duplicates | `sql/02_silver.sql` |
| Star schema | `sql/03_gold.sql` |
| Quality checks | `sql/04_quality_checks.sql` |
| Same SQL tested locally in DuckDB | `tests/run_local.py` |

## Data decisions
- **Missing values stay visible.** The fact table has a row for every county and year, even without a value.
- **Documented gaps are flagged** from THL's own notes (`reference/known_gaps.csv`).
- **Large changes are marked "Review".** A value that more than doubled or halved in a year may be real or a change in recording.
- **Two GP waiting-time series are kept apart.** The old one covers March only and ended in 2024; the new one covers whole years from 2021.
- **Emergency visits are not compared between counties**, because THL says producers record them differently.

## Run it
```
python ingest/fetch_sotkanet.py
pip install duckdb
python tests/run_local.py
```

## Data and licence
Data: Finnish Institute for Health and Welfare (THL), [Sotkanet.fi](https://sotkanet.fi), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Downloaded on 7 December 2026. Changes: filtered to wellbeing services counties and the whole country, remodelled, and given quality flags. THL has not reviewed this project.

Developed with Claude Code.
