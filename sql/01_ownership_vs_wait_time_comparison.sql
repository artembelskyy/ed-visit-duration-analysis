
/* 
This queary select the hospital_ownership column, calculates average of the median ed visit durations across all hospitals and displays them by ownership group in a hhmm format. The results populate in a descending order with the nulls at the bottom. The queary displays 'no data' for any group that has no values at all.
*/
SELECT  -- determines what appears in the queary result
    hospital_ownership, -- select hospital ownership column
    COUNT(median_ed_time_all) AS hospitals_reporting, -- counts any non null values in median_ed_time_all and reports as hospitals_reporting
    CASE 
        WHEN COUNT(median_ed_time_all) = 0 THEN 'No data' -- if zero occurances = no data
        ELSE CONCAT(
            FLOOR(ROUND(AVG(median_ed_time_all)::NUMERIC) / 60), 'h ', -- getting the avg median_ed_time duration in minutes, rounding it to nearest whole minute and dividing it by 60 to convert ot hours, round the hours down to the nearest integer.
            MOD(ROUND(AVG(median_ed_time_all)::NUMERIC), 60), 'm' -- same operation as in prev line only now we get the remainder after div by 60, giving us remaining minutes.
        )
    END AS avg_ed_time --calculated result appears here
FROM ed_merged_hospital_metrics
GROUP BY hospital_ownership -- prints separate avg of median_ed_time_all results for each ownership group instead of entire column
ORDER BY AVG(median_ed_time_all) DESC NULLS LAST; -- orders by descending results with nulls at the bottom
