-- Question 5: District 9 had the fastest raw wait but is slower than typical after adjusting. Why?
-- Check what share of each district's requests are the two big types that usually close within hours.
SELECT
    district,
    round(100.0 * avg(CASE WHEN request_type IN (
        'APD - Non Emergency Noise/Alarm',
        'TPW - Parking Violation Enforcement'
    ) THEN 1 ELSE 0 END), 1) AS pct_noise_or_parking
FROM requests
GROUP BY district
ORDER BY pct_noise_or_parking DESC;
