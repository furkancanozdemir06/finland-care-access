-- Every row must show failures = 0.
SELECT 'duplicate fact rows' AS check_name, count(*) AS failures FROM (
  SELECT 1 AS x FROM care_access.fact_observation
  GROUP BY indicator_id, county_code, year HAVING count(*) > 1) d
UNION ALL
SELECT 'county count is not 23', CASE WHEN count(*) = 23 THEN 0 ELSE 1 END FROM care_access.dim_county
UNION ALL
SELECT 'indicator count is not 4', CASE WHEN count(*) = 4 THEN 0 ELSE 1 END FROM care_access.dim_indicator
UNION ALL
SELECT 'percentage outside 0-100', count(*)
FROM care_access.fact_observation f JOIN care_access.dim_indicator i ON f.indicator_id = i.indicator_id
WHERE i.unit = '% of appointments' AND (f.value < 0 OR f.value > 100)
UNION ALL
SELECT 'negative value', count(*) FROM care_access.fact_observation WHERE value < 0
UNION ALL
SELECT 'national value missing', count(*) FROM care_access.fact_observation WHERE national_value IS NULL
UNION ALL
SELECT 'county values lost between silver and gold',
       abs((SELECT count(*) FROM care_access.silver_observations WHERE category = 'HYVINVOINTIALUE')
         - (SELECT count(value) FROM care_access.fact_observation));
