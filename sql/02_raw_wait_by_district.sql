-- Question 1: If we do the naive thing, which districts wait longest?
SELECT
    district,
    count(*)                                                          AS requests,
    round(median(days_to_close), 2)                                   AS median_days,
    round(100.0 * count(*) FILTER (WHERE status <> 'Closed') / count(*), 2) AS pct_still_open,
    rank() OVER (ORDER BY median(days_to_close) DESC)                 AS slowness_rank
FROM requests
GROUP BY district
ORDER BY slowness_rank;
