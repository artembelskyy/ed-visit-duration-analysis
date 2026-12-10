/*
Here we display averages of median ED visit durations and show the number of reporting hospitals for each state and ED volume category. 
*/
SELECT -- selecting our result columns, top-to-bottom = left-to-right.
    state, -- home state for each hospital 
    ed_volume, -- ed patient volume category for each hospital
    COUNT(median_ed_time_all) AS hospitals_reporting, -- counting all hospitals with a reported median ED visit duration in each state and volume group.
    ROUND(AVG(median_ed_time_all)::NUMERIC, 1) AS avg_ed_minutes -- averaging median ed wait times for hospitals
FROM 
    ed_merged_hospital_metrics
WHERE 
    state IN ('CA', 'TX', 'FL', 'NY') -- only selecting hospitals from these states
    AND ed_volume IS NOT NULL -- and exclude hospitals with missing ED volume.
GROUP BY 
    state, 
    ed_volume -- here we group hospital rows into one result row for each distinct state and volume category pair, then we run calculations specified in SELECT for each group.
ORDER BY 
    state,
    CASE ed_volume
        WHEN 'very high' THEN 1
        WHEN 'high'      THEN 2
        WHEN 'medium'    THEN 3
        WHEN 'low'       THEN 4
        ELSE 5
    END; -- here we first sort results by state A-Z (meaning ASC by default), then by ED wait time categories in a conditionally-set order. 