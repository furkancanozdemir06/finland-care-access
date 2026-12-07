-- GOLD: star schema for Power BI.
CREATE OR REPLACE TABLE care_access.dim_county AS
SELECT region_code AS county_code,
       replace(name_en, ' wellbeing services county', '') AS county
FROM care_access.bronze_regions
WHERE category = 'HYVINVOINTIALUE';

CREATE OR REPLACE TABLE care_access.dim_year AS
SELECT DISTINCT year FROM care_access.silver_observations;

CREATE OR REPLACE TABLE care_access.dim_indicator AS
SELECT CAST(i.indicator_id AS INT) AS indicator_id, l.short_name, l.unit,
       CAST(l.comparable_between_counties AS BOOLEAN) AS comparable_between_counties,
       l.note, i.title_en, i.producer,
       CAST(i.first_year AS INT) AS first_year, CAST(i.last_year AS INT) AS last_year,
       i.source_updated
FROM care_access.bronze_indicators i
JOIN care_access.bronze_indicator_labels l ON i.indicator_id = l.indicator_id;

-- One row per indicator, county and year, INCLUDING missing values, so gaps stay visible.
-- The national figure is a column, not a row, so it can never be added to the counties.
CREATE OR REPLACE TABLE care_access.fact_observation AS
WITH grid AS (
  SELECT i.indicator_id, c.county_code, y.year
  FROM care_access.dim_indicator i
  CROSS JOIN care_access.dim_county c
  JOIN care_access.dim_year y ON y.year BETWEEN i.first_year AND i.last_year
),
joined AS (
  SELECT g.indicator_id, g.county_code, g.year, s.value, n.value AS national_value,
         k.reason AS gap_reason,
         lag(s.value) OVER (PARTITION BY g.indicator_id, g.county_code ORDER BY g.year) AS previous_value
  FROM grid g
  LEFT JOIN care_access.silver_observations s
    ON s.indicator_id = g.indicator_id AND s.region_code = g.county_code AND s.year = g.year
   AND s.category = 'HYVINVOINTIALUE'
  LEFT JOIN care_access.silver_observations n
    ON n.indicator_id = g.indicator_id AND n.year = g.year AND n.category = 'MAA'
  LEFT JOIN care_access.bronze_known_gaps k
    ON CAST(k.indicator_id AS INT) = g.indicator_id AND k.region_code = g.county_code
   AND g.year BETWEEN CAST(k.from_year AS INT) AND CAST(k.to_year AS INT)
)
SELECT indicator_id, county_code, year, value, national_value, previous_value,
       value - national_value AS gap_to_national,
       CASE WHEN value IS NULL THEN 'Missing'
            WHEN gap_reason IS NOT NULL THEN 'Known gap'
            -- More than doubled or halved in a year: may be real, or a change in recording.
            WHEN previous_value >= 10 AND (value > 2 * previous_value OR value < 0.5 * previous_value)
              THEN 'Review'
            ELSE 'OK' END AS quality_status,
       gap_reason
FROM joined;
