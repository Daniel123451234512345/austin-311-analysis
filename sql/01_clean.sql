-- Step 1: Turn the raw download into a clean table with one row per real request.
CREATE OR REPLACE TABLE raw AS
SELECT * FROM read_csv('data/austin311_2025.csv');

CREATE OR REPLACE TABLE requests AS
WITH valid AS (
    SELECT
        sr_number                      AS id,
        sr_type_desc                   AS request_type,
        sr_location_council_district   AS district,
        sr_status_desc                 AS status,
        sr_created_date                AS created,
        sr_closed_date                 AS closed,
        date_diff('minute', sr_created_date, sr_closed_date) / 1440.0 AS days_to_close
    FROM raw
    WHERE sr_status_desc IN ('Closed', 'Open', 'Work In Progress', 'Pending')  -- no duplicates or cancellations
      AND sr_location_council_district BETWEEN 1 AND 10                        -- inside a city council district
),
-- Some "requests" are just notifications that close themselves instantly.
-- If most of a type closes in under 5 minutes, nobody waited for anything.
auto_closed_types AS (
    SELECT request_type
    FROM valid
    WHERE status = 'Closed'
    GROUP BY request_type
    HAVING avg(CASE WHEN days_to_close < 5 / 1440.0 THEN 1 ELSE 0 END) > 0.5
)
SELECT *
FROM valid
WHERE request_type NOT IN (SELECT request_type FROM auto_closed_types);
