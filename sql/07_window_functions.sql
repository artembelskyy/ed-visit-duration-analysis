/*
 Here we display hospitals across different states, their median ED visit durations, their state averages, their deviations from the state averages, and their ranks within respective states descending from the longest, all ordered by the deviantion values. We use window functions to calculate the state averages, limit output by 10, thus ending up displaying 10 hospitals with largest deviations from average visit durations in their states.  
*/
SELECT -- building our output table
    facility_name,
    state,
    median_ed_time_all AS median_ed_visit_min,
/* 
 For each hospital row, PARTITION BY state uses each hospital's state code as a grouping key to group all hospital medians from that state for the AVG() calculation. AVG() OVER() gets the average of those hospital medians on each hospital row in that state. ROUND() rounds the averages to one decimal place.
*/
    ROUND(
        AVG(median_ed_time_all) OVER(PARTITION BY state)::NUMERIC,
        1
    ) AS state_avg_median_ed_visit_min,
/*
 In the select-list item below, the left side uses individual median, the right side looks at the row's state code and plugs in an appropriate state average of hospital medians to subtract from the individual one. The differences are displayed down the column.
*/
    ROUND(
        (
            median_ed_time_all
            - AVG(median_ed_time_all) OVER(PARTITION BY state)
        )::NUMERIC,
        1
    ) AS deviation_min,

/* 
 Here the rank functions look at each hospital's state code as the grouping key to pick the state partition group, then order that group by individual hospital median keeping the longest first as specified, and give the longest value the rank of 1. Ties share a rank. RANK() leaves gaps (1, 1, 3), while DENSE_RANK() keeps the ranks consecutive (1, 1, 2). 
*/
    RANK() OVER(
        PARTITION BY state
        ORDER BY median_ed_time_all DESC
    ) AS state_rank_longest_first,
    DENSE_RANK() OVER(
        PARTITION BY state
        ORDER BY median_ed_time_all DESC
    ) AS dense_state_rank_longest_first
/*
 Missing hospital medians are skipped, the table is ordered by deviations with the largest on top.
*/
FROM ed_merged_hospital_metrics
WHERE median_ed_time_all IS NOT NULL
ORDER BY deviation_min DESC
LIMIT 10;

-- PARTITION BY does what GROUP BY does while preserving the rows
-- OVER clause make window fnc a window fnc, tells it where to look

/*
ROW_NUMBER gives unique numbers, so ties are broken arbitrarily.
RANK() tells how many hospitals are ahead in the leader board.
DENSE_RANK tells how many distinct durations are ahead in the leader board.
*/