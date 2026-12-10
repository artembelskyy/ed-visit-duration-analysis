/*
Here we display the number of reporting hospitals and their average median ED visit duration grouped by hospital ownership and ed volume categories in a set order. Only the hospitals under 'Voluntary non-profit - Private' and 'Proprietary' owndership are selected.
*/
SELECT
    hospital_ownership,
    ed_volume,
    COUNT(median_ed_time_all) AS hospitals_reporting,
    ROUND(AVG(median_ed_time_all)::NUMERIC, 1) AS avg_ed_minutes
FROM ed_merged_hospital_metrics
WHERE hospital_ownership IN ( -- selecting only the rows with specified values
    'Voluntary non-profit - Private',
    'Proprietary'
    )
    AND ed_volume IS NOT NULL -- excluding rows with missing ED volume category data
GROUP BY -- one result row per distinct ownership and volume category pair
    hospital_ownership, 
    ed_volume 
ORDER BY -- ordered first by ownership Z-A (for the larger datasets to be on top), then by ed volume categories in a set order.
    hospital_ownership DESC, 
    CASE ed_volume
        WHEN 'very high' THEN 1
        WHEN 'high'      THEN 2
        WHEN 'medium'    THEN 3
        WHEN 'low'       THEN 4
        ELSE 5
    END; 