/*
 Here we compare individual hospital median ED vist durations with their state average medians. We only selected CA state for this comparison.
*/
/*
 The WITH clause creates it's own euqary and forms a common table expression (CTE) whose columns we can work into our main query result. Our CTE displays one average per state, calculated from individual hospital medians.
*/
WITH state_average AS ( 
    SELECT --  we select a state column from the main table and calculate average median ED visit durations for the states.
        state,
        AVG(median_ed_time_all) AS avg_minutes
    FROM ed_merged_hospital_metrics -- we pull data from our main table
    WHERE median_ed_time_all IS NOT NULL -- any rows with missing median ED visit duration data are excluded.
    GROUP BY state -- we generate separate averages per state code.
)
/*
 Here we select or create columns via functions to display in our main result in a specific order. Columns are pulled both from our main table and our CTE.
*/
SELECT 
    h.facility_name, -- facility name column from the main table
    h.state, -- state column from the main table 
    h.median_ed_time_all AS hospital_minutes, --median ED visit duration column from the main table
    ROUND(s.avg_minutes::NUMERIC, 1) AS state_avg_minutes, -- state average median ED visit durations from our CTE rounded to 1 decimal place.
    ROUND((h.median_ed_time_all - s.avg_minutes)::NUMERIC, 1) 
        AS difference_minutes -- a difference of individual hospital median ED visit durations minus state averages, converted to numeric, rounded to one decimal place.
FROM ed_merged_hospital_metrics AS h -- we set our main table to an 'h' variable
/*
In this join we match individual hospitals' ED visit durations with their state averages, using state code as the key, and a default inner join. Only rows with matching key values survive the inner join (in our case, all of them). We are adding a join to our query becuase our CTE doesn't have a specified state code. The JOIN will run every state code against our main query and match the correct rows.
*/
JOIN state_average AS s -- our CTE us set to an 's' variable
    ON h.state = s.state

WHERE h.state = 'CA' -- only the rows with the CA state code are selected.
    AND h.median_ed_time_all IS NOT NULL -- drop any rows with missing median ED visit duration data.
ORDER BY difference_minutes DESC -- sort the results by calculated differences from largest to smallest.
LIMIT 10; -- limit results by the first 10 hospital rows.
