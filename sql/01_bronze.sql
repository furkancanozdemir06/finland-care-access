-- BRONZE: load the CSV files as text, exactly as downloaded. Databricks only.
-- First run the two CREATE statements, then upload the five CSV files to the volume.
CREATE SCHEMA IF NOT EXISTS care_access;
CREATE VOLUME IF NOT EXISTS care_access.raw;

CREATE OR REPLACE TABLE care_access.bronze_observations AS
SELECT indicator_id, region_id, year, gender, value, abs_value, loaded_at
FROM read_files('/Volumes/workspace/care_access/raw/observations.csv',
                format => 'csv', header => true, inferColumnTypes => false);

CREATE OR REPLACE TABLE care_access.bronze_regions AS
SELECT region_id, region_code, category, name_en
FROM read_files('/Volumes/workspace/care_access/raw/regions.csv',
                format => 'csv', header => true, inferColumnTypes => false);

CREATE OR REPLACE TABLE care_access.bronze_indicators AS
SELECT indicator_id, title_en, producer, first_year, last_year, source_updated
FROM read_files('/Volumes/workspace/care_access/raw/indicators.csv',
                format => 'csv', header => true, inferColumnTypes => false);

CREATE OR REPLACE TABLE care_access.bronze_known_gaps AS
SELECT indicator_id, region_code, from_year, to_year, reason
FROM read_files('/Volumes/workspace/care_access/raw/known_gaps.csv',
                format => 'csv', header => true, inferColumnTypes => false);

CREATE OR REPLACE TABLE care_access.bronze_indicator_labels AS
SELECT indicator_id, short_name, unit, comparable_between_counties, note
FROM read_files('/Volumes/workspace/care_access/raw/indicator_labels.csv',
                format => 'csv', header => true, inferColumnTypes => false);
