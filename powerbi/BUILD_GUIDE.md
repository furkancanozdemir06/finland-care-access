# Building the report

## Connect
1. Databricks: SQL Warehouses > your warehouse > Connection details. Copy the server hostname and HTTP path.
2. Power BI Desktop: Get data > Databricks (the Azure Databricks connector is for Azure workspaces). Paste both, choose **Import**, sign in.
3. Select `fact_observation`, `dim_county`, `dim_year`, `dim_indicator` from `workspace.care_access`.

## Model
Create three one-to-many, single-direction relationships from each dimension to `fact_observation`:
`county_code`, `year`, `indicator_id`. Set `dim_year[year]` to "Don't summarize".
Hide the key columns and the raw value columns in the fact table. Add the measures in `measures.dax`.

## Page 1: Access to care
- Page filter: `comparable_between_counties` = True, and exclude the old March series
- Single-select slicers: indicator, year
- Cards: National value, Counties above national
- Bar chart: county by County value, sorted high to low, coloured by the Bar colour measure, titled by Chart title
- Tooltip: quality_status, gap_reason

## Page 2: One county over time
- Single-select slicers: county, indicator (without the old March series)
- Line chart: year by County value and Comparable national, titled by Trend title
- Comparable national is blank for emergency visits, because counties are not comparable
- Card: Years to check

## Page 3: Can I trust this number?
- Single-select slicer: indicator (without the old March series)
- Matrix: county by year with the Status measure, background from Status colour, no subtotals
- Table: county and gap_reason, where gap_reason is not blank
- Card: Rows OK %

## Check before publishing
North Ostrobothnia, GP wait over 7 days, 2025 must show 63.3, against 54.7 nationally
(data downloaded 7 December 2026; the source can be revised).

## Theme
View > Themes > Browse for themes > `theme.json`.
