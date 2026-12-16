-- Question 4: Is the pattern real or a fluke of a few months?
-- Run the same comparison separately on each half of the year. A real pattern should show up twice.
WITH halves AS (
    SELECT *, CASE WHEN month(created) <= 6 THEN 'Jan-Jun' ELSE 'Jul-Dec' END AS half
    FROM requests
    WHERE status = 'Closed'
),
citywide AS (
    SELECT half, request_type, median(days_to_close) AS typical_days
    FROM halves
    GROUP BY half, request_type
    HAVING count(*) >= 250
),
scored AS (
    SELECT
        h.district,
        h.half,
        100.0 * avg(CASE WHEN h.days_to_close > c.typical_days THEN 1 ELSE 0 END) AS pct_slower
    FROM halves h
    JOIN citywide c ON h.half = c.half AND h.request_type = c.request_type
    GROUP BY h.district, h.half
)
SELECT
    district,
    round(max(pct_slower) FILTER (WHERE half = 'Jan-Jun'), 1) AS jan_jun,
    round(max(pct_slower) FILTER (WHERE half = 'Jul-Dec'), 1) AS jul_dec
FROM scored
GROUP BY district
ORDER BY district;
