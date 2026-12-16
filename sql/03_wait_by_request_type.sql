-- Question 2: Is that naive comparison fair? How different are wait times across request types?
SELECT
    request_type,
    count(*)                                 AS requests,
    round(median(days_to_close), 2)          AS median_days,
    round(quantile_cont(days_to_close, 0.9), 1) AS p90_days
FROM requests
WHERE status = 'Closed'
GROUP BY request_type
HAVING count(*) >= 2500
ORDER BY median_days DESC;
