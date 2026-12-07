-- SILVER: correct types, only wellbeing services counties and the whole country, no duplicates.
CREATE OR REPLACE TABLE care_access.silver_observations AS
WITH typed AS (
  SELECT try_cast(o.indicator_id AS INT) AS indicator_id,
         r.region_code,
         r.category,
         try_cast(o.year AS INT)         AS year,
         try_cast(o.value AS DOUBLE)     AS value,
         row_number() OVER (PARTITION BY o.indicator_id, o.region_id, o.year
                            ORDER BY o.loaded_at DESC) AS rn
  FROM care_access.bronze_observations o
  JOIN care_access.bronze_regions r ON o.region_id = r.region_id
  WHERE r.category IN ('HYVINVOINTIALUE', 'MAA') AND o.gender = 'total'
)
SELECT indicator_id, region_code, category, year, value
FROM typed
WHERE rn = 1 AND value IS NOT NULL;
