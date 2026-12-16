-- Question 3: Compare like with like. For every request, ask:
-- "Did this take longer than the typical Austin request OF THE SAME TYPE?"
-- A district with average service should answer yes about 50% of the time.
WITH citywide AS (
    SELECT request_type, median(days_to_close) AS typical_days
    FROM requests
    WHERE status = 'Closed'
    GROUP BY request_type
    HAVING count(*) >= 500          -- need enough requests to know what "typical" is
),
compared AS (
    SELECT
        r.district,
        CASE WHEN r.days_to_close > c.typical_days THEN 1 ELSE 0 END AS was_slower
    FROM requests r
    JOIN citywide c ON r.request_type = c.request_type
    WHERE r.status = 'Closed'
)
SELECT
    district,
    count(*)                                        AS requests,
    round(100.0 * avg(was_slower), 1)               AS pct_slower_than_typical,
    rank() OVER (ORDER BY avg(was_slower) DESC)     AS slowness_rank
FROM compared
GROUP BY district
ORDER BY slowness_rank;
