
/*
Here we display our all-familiar average ED visit durations along with number of reporting hospitals but this time separated by CMS hospital ratings (4-5 stars) and by ED volume categories in each rating group. 
*/
SELECT -- output column selection
    hospital_overall_rating, -- CMS quality rating 1-5 stars
    ed_volume, -- 4 volume categories
    COUNT(median_ed_time_all) AS hospitals_reporting,
    ROUND(AVG(median_ed_time_all)::NUMERIC, 1) AS avg_ed_minutes
FROM ed_merged_hospital_metrics
WHERE hospital_overall_rating IN (4, 5) -- selecting only the rows with a 4 or 5-star rating
    AND ed_volume IS NOT NULL -- excluding any rows with missing volume categories
GROUP BY -- grouped by distinct rating and ED volume category pair. 
    hospital_overall_rating, 
    ed_volume
ORDER BY -- sorted first by ratings, 5-star on top, then by volume categories in set order.
    hospital_overall_rating DESC,
    CASE ed_volume
        WHEN 'very high' THEN 1
        WHEN 'high'      THEN 2
        WHEN 'medium'    THEN 3
        WHEN 'low'       THEN 4
        ELSE 5
    END; 