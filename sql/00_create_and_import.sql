-- Run from the repository root against a newly created database.
-- The transaction keeps table creation and CSV loading together.
-- An existing table causes an error before any data is changed.
\set ON_ERROR_STOP on
BEGIN;

CREATE TABLE public.ed_merged_hospital_metrics (
    facility_id text PRIMARY KEY,
    facility_name text,
    address text,
    citytown text,
    state text,
    zip_code text,
    countyparish text,
    ed_volume text,
    median_ed_time_all double precision,
    median_ed_time_discharged double precision,
    median_ed_time_psych double precision,
    median_ed_time_transferred double precision,
    left_without_being_seen double precision,
    hospital_type text,
    hospital_ownership text,
    emergency_services text,
    hospital_overall_rating double precision
);

-- CSV fields follow the table's column order; empty CSV fields become NULL.
-- Keep IDs and ZIP codes as text to preserve leading zeros.
\copy public.ed_merged_hospital_metrics FROM 'data/processed/ed_merged_hospital_metrics.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

COMMIT;

-- Inspect the imported snapshot.
SELECT
    COUNT(*) AS hospitals,
    COUNT(DISTINCT facility_id) AS distinct_hospital_ids,
    COUNT(median_ed_time_all) AS hospitals_reporting,
    ROUND(AVG(median_ed_time_all)::numeric, 1) AS avg_ed_minutes
FROM public.ed_merged_hospital_metrics;
