/*
Here we select ed_volume categories, and for each of the 4 categories we are displaying the number of hospitals with reported durations and the average of those durations per category. 
*/
SELECT -- what columns will be displayed in the result, how they will be ordered, and what they will be optionaly named. Each expression under SELECT produces an output column. The top-down expression order the SELECT clause sets the left-right result column order. We selected and named 3 following columns
    ed_volume, -- the volume category column
    COUNT(median_ed_time_all) AS hospitals_reporting, -- a column that counts all hospitals with reported median ed visit durations across categories. 
    ROUND(AVG(median_ed_time_all)::NUMERIC, 1) AS avg_ed_minutes -- a column with all median ed visit durations averaged and rounted to one decimal place, displayed as avg_ed_minutes.
FROM ed_merged_hospital_metrics -- from our main table 
WHERE ed_volume IS NOT NULL -- only display rows in the ed_volume column with present data, excluding rows with absent category.
GROUP BY ed_volume -- here we group the hospital rows by volume category. Then, count() and avg() are calculated separately for each category, creating one result row per each. Without this grouping, we would have one result row had we only selected count() and avg(). With ed_volume also selected, we get an error for mixing a regular wirth aggregate columns without grouping. 
ORDER BY avg_ed_minutes DESC NULLS LAST; --sets the top-to-bottom results row oroder. Largest averages on the top and lowest on the bottom followed by missing values. 