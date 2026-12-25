
--==================================================================
-- FREMONT BRIDGE BIKE & SCOOTER TRAFFIC
--==================================================================

--==================================================================
-- 01. DATA PREPARATION  
-- Assess the raw data in `fremont_bridge`
--==================================================================

-- NULL count & total percentage for each column
SELECT 
    key AS column_name,
    COUNT(*) FILTER (WHERE value IS NULL) AS null_cnt,
    ROUND(100.0 * COUNT(*) FILTER (WHERE value IS NULL) / COUNT(*), 2) AS null_pct
FROM fremont_bridge f,
     jsonb_each_text(to_jsonb(f))
GROUP BY key
ORDER BY null_pct DESC;
/*
Result:
column_name     null_cnt      null_pct
east	        30	            0.02
total	        30	            0.02
west	        30	            0.02
date_time	    0	            0.00

- Since these columns make up less than 0.1% of the dataset, we can drop it (See Section 02: DATA CLEANING)
*/

-- Duplicate count
SELECT COUNT(*) - COUNT(DISTINCT (date_time, total, east, west)) AS duplicate_rows
FROM fremont_bridge;
-- Result: 0 duplicates

-- Whitespace (leading, trailing, internal) count
SELECT 
    (SELECT COUNT(*)
     FROM fremont_bridge f
     WHERE EXISTS (
         SELECT 1
         FROM jsonb_each_text(to_jsonb(f)) AS kv(key, value)
         WHERE value ~ '^\s|\s$'
     )) AS leading_trailing_cnt,

    (SELECT COUNT(*)
     FROM fremont_bridge f
     WHERE EXISTS (
         SELECT 1
         FROM jsonb_each_text(to_jsonb(f)) AS kv(key, value)
         WHERE value ~ '\S\s{2,}\S'
     )) AS internal_whitespace_cnt;
/*
Result:
- Leading & trailing whitespace: 0
- Internal whitespace: 0
*/

-- Empty string count
SELECT 
    COUNT(*) AS empty_str_cnt
FROM fremont_bridge f
WHERE EXISTS (
    SELECT 1
    FROM jsonb_each_text(to_jsonb(f)) AS kv(key, value)
    WHERE value = ''
);
-- Result: 0 empty strings

-- Non-numeric formats (commas, parentheses, etc.) count
SELECT 
    COUNT(*) FILTER (WHERE total ~ '[^0-9.]') AS total_cnt,
    COUNT(*) FILTER (WHERE west ~ '[^0-9.]') AS west_cnt,
    COUNT(*) FILTER (WHERE east ~ '[^0-9.]') AS east_cnt
FROM fremont_bridge;
/*
Result:
- total_cnt: 4
- west_cnt: 0
- east_cnt: 0

- There are 4 non-numeric values in the `total` column, these will be reformatted (See Section 02: DATA CLEANING)
*/

--==================================================================
-- 02. DATA CLEANING
-- Clean the data by standardizing values, handling nulls and duplicates, and setting data types
--==================================================================

-- Create a new table for the clean dataset
DROP TABLE IF EXISTS fremont_bridge_clean;

CREATE TABLE fremont_bridge_clean AS
SELECT 
    date_time::DATE AS date,
    date_time::TIME as time,
    NULLIF(REGEXP_REPLACE(total, '[^0-9.]', '', 'g'), '')::NUMERIC AS total_num,
    NULLIF(REGEXP_REPLACE(west, '[^0-9.]', '', 'g'), '')::NUMERIC AS west_num,
    NULLIF(REGEXP_REPLACE(east, '[^0-9.]', '', 'g'), '')::NUMERIC AS east_num
FROM fremont_bridge;

-- Drop NULLs
DELETE FROM fremont_bridge_clean
WHERE total_num IS NULL
    OR west_num IS NULL
    OR east_num IS NULL;

--==================================================================
-- 03. EXPLORATORY DATA ANALYSIS (EDA) 
-- Generate descriptive statistics and explore patterns in the new clean dataset `fremont_bridge_clean`
--==================================================================

-- Summary statistics
SELECT
    measure,
    COUNT(value) AS cnt,
    ROUND(AVG(value), 2) AS mean,
    MIN(value) AS min,
    MAX(value) AS max,
    ROUND(STDDEV_SAMP(value), 2) AS sd,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY value) AS q1,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY value) AS median,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY value) AS q3
FROM fremont_bridge_clean
CROSS JOIN LATERAL (VALUES
    ('total_num', total_num),
    ('west_num', west_num),
    ('east_num', east_num)
) AS v(measure, value)
GROUP BY measure
ORDER BY CASE measure
    WHEN 'total_num' THEN 1
    WHEN 'west_num' THEN 2
    WHEN 'east_num' THEN 3
END;
/*
Result:
measure     cnt         mean        min     max     sd          q1      median      q3
total_num   124109      109.54      0       1097    133.20	    15	    63	        152
west_num	124109	    60.38	    0	    850	    81.27	    7	    32	        80
east_num	124109	    49.16	    0	    722	    63.95	    6	    28	        67

- There is a total of 124,109 records
- Everything in the dataset looks within range, so we can continue with our analysis
*/

-- Average Daily Crossing
WITH day_avg AS(
    SELECT
        date,
        SUM(total_num) AS total
    FROM fremont_bridge_clean
    GROUP BY date
)
SELECT
   ROUND(AVG(total)) AS daily_totals
FROM day_avg;
-- Result: 2,628 bikes and scooters cross the Fremont Bridge sidewalk on a daily average 


-- Get the earliest and latest date from the dataset
SELECT 
    MIN(date) AS earliest_date,
    MAX(date) AS latest_date,
    EXTRACT(YEAR FROM AGE(MAX(date), MIN(date) )) AS years_pass
FROM fremont_bridge_clean;
/*
Result:
- earliest_date: 2012-10-02
- latest_date: 2026-11-30

- 14 years of data recorded
*/

-- Check if all months are present in each year
SELECT
    EXTRACT(YEAR FROM date) AS year,
    COUNT(DISTINCT EXTRACT (MONTH FROM date)) AS month_count
FROM fremont_bridge_clean
GROUP BY year;
/*
Result:
- 2012 only contains 3 months (Oct-Dec: since the earliest date is in October, we can assume any prior month is missing)
- 2026 only contains 11 months (Jan-Nov: since the latest date is in Novemeber, we can assume any following month is missing)
*/

-- Count & pct of days with 0 movement
SELECT 
    COUNT(DISTINCT date) AS no_movement_days,
    (SELECT COUNT(DISTINCT date) FROM fremont_bridge_clean) AS total_unique_days,
    ROUND(COUNT(DISTINCT date) * 100.0 / (SELECT COUNT(DISTINCT date) FROM fremont_bridge_clean), 2) AS no_movement_pct
FROM fremont_bridge_clean
WHERE total_num = 0;
/*
Result:
- At some point in time, 1366 days recorded 0 movements out of 5173 unique days 
- 26.4% of recorded data has 0 movement
*/

--==================================================================
-- 04. Deep-Dive Analysis 
-- Analyse the data to answer the following questions:
--    Q1. When is the bridge busiest and quietest? 
--    Q2. How has usage changed since 2012, and what does the recent trend suggest for next year?
--    Q3. How do the east and west sidewalks differ? 
--==================================================================

-- Q1. WHEN IS THE BRIDGE BUSIEST AND QUIETEST?
-- *Note: Results were filtered for complete years (2013-2025)*

-- Hour of Day
WITH hourly_avg AS(
    SELECT
        time,
        AVG(CASE WHEN EXTRACT(ISODOW FROM date) <= 5 THEN total_num END) AS weekday_avg,
        AVG(CASE WHEN EXTRACT(ISODOW FROM date) > 5 THEN total_num END) AS weekend_avg
    FROM fremont_bridge_clean
    WHERE EXTRACT(YEAR FROM date) BETWEEN 2013 AND 2025 
    GROUP BY time
)
SELECT 
    time,
    ROUND(weekday_avg, 2) AS weekday_avg,
    ROUND(100.0 * weekday_avg / SUM(weekday_avg) OVER(), 2) AS weekday_pct,
    ROUND(weekend_avg, 2) AS weekend_avg,
    ROUND(100.0 * weekend_avg / SUM(weekend_avg) OVER(), 2) AS weekend_pct
FROM hourly_avg 
ORDER BY time;
/*
Result:
time            weekday_avg     weekday_pct     weekend_avg     weekend_pct
00:00:00	    8.21	        0.28	        15.74	        0.94
01:00:00	    4.15	        0.14	        9.38	        0.56
02:00:00	    2.82	        0.10	        5.98	        0.36
03:00:00	    2.59	        0.09	        3.29	        0.20
04:00:00	    7.35	        0.25	        3.52	        0.21
05:00:00	    28.65	        0.97	        7.08	        0.42
06:00:00	    100.93	        3.43	        17.02	        1.02
07:00:00	    256.25	        8.70	        32.54	        1.95
08:00:00	    366.48	        12.44	        60.24	        3.61
09:00:00	    207.37	        7.04	        86.62	        5.19
10:00:00	    100.98	        3.43	        110.90	        6.64
11:00:00	    83.36	        2.83	        136.50	        8.17
12:00:00	    87.97	        2.99	        150.69	        9.02
13:00:00	    93.62	        3.18	        158.47	        9.49
14:00:00	    106.98	        3.63	        163.49	        9.79
15:00:00	    152.01	        5.16	        159.89	        9.57
16:00:00	    268.75	        9.12	        146.32	        8.76
17:00:00	    436.64	        14.82	        119.75	        7.17
18:00:00	    291.80	        9.90	        92.33	        5.53
19:00:00	    146.82	        4.98	        68.85	        4.12
20:00:00	    84.46	        2.87	        45.51	        2.72
21:00:00	    53.84	        1.83	        35.96	        2.15
22:00:00	    33.93	        1.15	        23.33	        1.40
23:00:00	    20.35	        0.69	        17.16	        1.03

Findings:
*Note: Hours refer to start times. Figures are average crossings per hour, bikes and scooters combined.*
- During the weekday, there appears to be two bursts of high volume traffic
    - The "morning rush" from 5am to 10am (100.93 to 366.48 avg crossings) & the "evening rush" from 3pm to 7pm (146.82 to 436.64 avg crossings)
    - 5pm has the highest recorded average of 436.64, followed by 8am with 366.48
- During the weekend, 11am to 4pm have high volume traffic, with the highest focus between 1pm to 3pm (158.47 to 163.49 avg crossings)
    - 2pm has the highest recorded average of 163.49

- The bridge tends to be at its quietest (less than 10 avg crossings) around: 
    - weekday: 12am to 4am 
    - weekend: 1am to 5am 
- 3am is the quietest hour for both weekday and weekend

- Scheduling maintenance should be avoided around: 
    - weekday: 6am to 9am & 4pm to 7pm
    - weekend: 10am to 5pm
- Data suggests maintenance on any day is best at 1am through 4am
*/

-- Day of the Week
WITH daily AS (
    SELECT
        date,
        SUM(total_num) AS day_total
    FROM fremont_bridge_clean
    WHERE EXTRACT(YEAR FROM date) BETWEEN 2013 AND 2025 
    GROUP BY date
),
day_avg AS (
    SELECT 
        TO_CHAR(date, 'FMDay') AS day_of_week,
        EXTRACT(ISODOW FROM date) AS day_num,
        AVG(day_total) AS avg_total
    FROM daily
    GROUP BY 1, 2
)
SELECT 
    day_of_week,
    ROUND(avg_total, 2) AS avg_total,
    ROUND(100.0 * avg_total / SUM(avg_total) OVER(), 2) AS pct_split
FROM day_avg
ORDER BY day_num;
/*
Result:
day_of_week     avg_total       pct_split
Monday	        2804.09	        15.52
Tuesday	        3160.96	        17.49
Wednesday	    3140.08	        17.38
Thursday	    2989.37	        16.54
Friday	        2633.88	        14.58
Saturday	    1736.70	        9.61
Sunday	        1604.38	        8.88

Findings:
- An average weekday is about 76.3% busier than an average weekend day
    - Tuesday is the busiest, with 3,160.96 average daily crossings (17.49%)
    - Sunday is the quietest, with 1,604.38 average daily crossings (8.88%)

- Maintenance should be scheduled during the weekend, ideally Sunday, followed by Saturday (1,736.70 avg daily crossings), to minimize traffic disruption
    - A weekend night, such as Sunday, between 1am through 4am would be ideal maintenance 
*/

-- Month
WITH monthly_cnt AS(
    SELECT
        date,
        SUM(total_num) AS total_bikes
    FROM fremont_bridge_clean
    WHERE EXTRACT(YEAR FROM date) BETWEEN 2013 AND 2025 
    GROUP BY date
),
monthly_avg AS(
    SELECT
        TO_CHAR(date, 'Mon') AS month,
        EXTRACT(MONTH FROM date) AS month_num,
        AVG(total_bikes) AS avg_cnt
    FROM monthly_cnt    
    GROUP BY 1, 2
)
SELECT 
    month,
    ROUND(avg_cnt, 2) AS avg_total,
    ROUND(100.0 * (avg_cnt - LAG(avg_cnt) OVER(ORDER BY month_num)) / NULLIF(LAG(avg_cnt) OVER(ORDER BY month_num), 0), 2) AS mom_pct
FROM monthly_avg
ORDER BY month_num;
/*
Result:
month       avg_total       mom_pct
Jan	        1680.80	        NULL
Feb	        1690.79	        0.59
Mar     	2114.58	        25.06
Apr	        2576.67	        21.85
May	        3338.86	        29.58
Jun	        3466.12	        3.81
Jul     	3658.21	        5.54
Aug     	3506.88	        -4.14
Sep     	3024.36	        -13.76
Oct     	2578.45	        -14.74
Nov     	1918.76	        -25.58
Dec     	1366.33	        -28.79

Findings:
*Note: Values are average daily crossings by month.*
- May to August is when the bridge is busiest 
    - July is the busiest month (3,658.21 avg daily crossings)
- December to February appear to be the quietest months 
    - December is the quietest month (1,366.33 average daily crossings)
- Month over month, the largest increase is in May (+29.58% MoM) and the largest decrease is in December (-28.79% MoM)

- It's possible that seasonal weather plays a large role in traffic volume
  - December to February may be rainier, while May to August may be sunnier, further investigation is needed to confirm this

- December to February are recommended for maintenance scheduling, though weather conditions and federal holidays should also be considered
*/

-- Q2. HOW HAS USAGE CHANGED SINCE 2012, AND WHAT DOES THE RECENT TREND SUGGEST FOR NEXT YEAR?

-- October-December (2012 vs 2025)
-- *Note: Only Oct to Dec were used to compare data from 2012 to 2025 since 2012 is incomplete*
WITH daily AS (
    SELECT
        date,
        SUM(total_num) AS day_total
    FROM fremont_bridge_clean
    WHERE EXTRACT(MONTH FROM date) BETWEEN 10 AND 12
    GROUP BY date
),
q4_avg AS (
    SELECT
        AVG(day_total) FILTER (WHERE EXTRACT(YEAR FROM date) = 2012) AS avg_2012,
        AVG(day_total) FILTER (WHERE EXTRACT(YEAR FROM date) = 2025) AS avg_2025
    FROM daily
)
SELECT
    ROUND(avg_2012, 2) AS avg_2012,
    ROUND(avg_2025, 2) AS avg_2025,
    ROUND(100.0 * (avg_2025 - avg_2012) / NULLIF(avg_2012, 0), 2) AS pp
FROM q4_avg;
/*
Result:
- avg_2012: 1699.44
- avg_2025: 2070.07
- pp (percentage point difference): 21.81

Findings:
- From 2012 to 2025, there is a 21.81 increase in traffic volume 
*/

-- Yearly trend (2013 to 2025)
-- *Note: Results were filtered for complete years, 2013 to 2025*
WITH daily AS(
    SELECT
        date,
        SUM(total_num) AS day_total
    FROM fremont_bridge_clean
    WHERE EXTRACT(YEAR FROM date) BETWEEN 2013 AND 2025
    GROUP BY date
),
yearly_avg AS(
    SELECT 
        EXTRACT(YEAR FROM date) AS year,
        AVG(day_total) AS current_avg
    FROM daily
    GROUP BY 1
),
yoy AS(
    SELECT  
        curr.year,
        curr.current_avg AS avg_total,
        prev.current_avg AS prior_year_avg,
        ((curr.current_avg - prev.current_avg) / NULLIF(prev.current_avg, 0))* 100 AS yoy_pct
    FROM yearly_avg curr
    LEFT JOIN yearly_avg prev
        ON curr.year = prev.year + 1
)
SELECT 
    year,
    ROUND(avg_total, 2) AS avg_total,
    ROUND(yoy_pct, 2) AS yoy_pct
FROM yoy
ORDER BY year;
/*
Result:
year        avg_total       yoy_pct
2013	    2543.23	        NULL
2014	    2756.70	        8.39
2015	    2702.75	        -1.96
2016	    2684.34	        -0.68
2017	    2638.73	        -1.70
2018	    2881.86	        9.21
2019	    3252.45	        12.86
2020	    2110.91	        -35.10
2021	    1960.63	        -7.12
2022	    2185.03	        11.45
2023	    2473.77	        13.21
2024	    2550.81	        3.11
2025	    2820.58	        10.58

Findings:
*Note: Values are average daily crossings by year.*
- The data suggests an inconsistent, up-and-down trend

- There is a rise in 2014 (+8.39% YoY), followed by a small decline during 2015 to 2017 (-1.96% to -1.70% YoY), then a rise in traffic in 2018 (+9.21% YoY), followed by 2019 (+12.86% YoY)
- However, during the pandemic, we can see a large decline in 2020 (-35.10% YoY) which continued to decline in 2021 (-7.12% YoY), with the lowest of 1,960.63 avg crossings per day recorded in 2021
- Recovery started in 2022 (+11.45% YoY), and traffic rose every year from 2022 to 2025
- 2025 (2,820.58 avg crossings per day) is still below 2019 (3,252.45 avg crossings per day)
*/

-- January-November (2013 to 2026)
-- *Note: Limited to Jan to Nov to compare values from 2013 to 2026 since 2026 is incomplete*
WITH daily AS(
    SELECT
        date,
        SUM(total_num) AS day_total
    FROM fremont_bridge_clean
    WHERE EXTRACT(YEAR FROM date) BETWEEN 2013 AND 2026
        AND EXTRACT(MONTH FROM date) BETWEEN 1 AND 11
    GROUP BY date
),
yearly_avg AS(
    SELECT 
        EXTRACT(YEAR FROM date) AS year,
        AVG(day_total) AS current_avg
    FROM daily
    GROUP BY 1
),
yoy AS(
    SELECT  
        curr.year,
        curr.current_avg AS avg_total,
        prev.current_avg AS prior_year_avg,
        ((curr.current_avg - prev.current_avg) / NULLIF(prev.current_avg, 0))* 100 AS yoy_pct
    FROM yearly_avg curr
    LEFT JOIN yearly_avg prev
        ON curr.year = prev.year + 1
)
SELECT 
    year,
    ROUND(avg_total, 2) AS avg_total,
    ROUND(yoy_pct, 2) AS yoy_pct
FROM yoy
ORDER BY year;
/*
year        avg_total       yoy_pct
2013	    2648.88	        NULL
2014	    2867.33	        8.25
2015	    2821.89	        -1.58
2016	    2816.52	        -0.19
2017	    2746.33	        -2.49
2018	    3008.80	        9.56
2019	    3370.57	        12.02
2020	    2198.56	        -34.77
2021	    2060.39	        -6.28
2022	    2307.03	        11.97
2023	    2585.70	        12.08
2024	    2656.66	        2.74
2025	    2938.60	        10.61
2026	    3541.19	        20.51

Findings:
- Averages rose every year from 2022 to 2026
- 2026 shows a significant increase (+20.51% YoY), suggesting that traffic on the Fremont bridge is likely to continue to increase in 2027

- The counter was replaced in mid-2025, so recent increases may not be fully comparable with earlier years
- 2026 includes 5 days with no recorded traffic (11/13 - 11/17), likely due to a counter outage, so its average is slightly understated
*/

-- Q3. HOW DO THE EAST AND WEST SIDEWALKS DIFFER?
/*
Note:
The data source labels the east sidewalk "Fremont Bridge NB" and the west sidewalk "Fremont Bridge SB". 
The counters record trips in both directions, so these labels only indicate that most traffic on the east is northbound and most on the west is southbound.
- East (NB) -> mostly toward Fremont and other north Seattle areas
- West (SB) -> mostly toward the north side of Queen Anne, then South Lake Union and downtown
*/

-- Overall volume
-- *Note: Results were filtered for complete years (2013-2025)*
WITH daily AS (
    SELECT
        date,
        SUM(west_num) AS west_num,
        SUM(east_num) AS east_num,
        SUM(total_num) AS total_num
    FROM fremont_bridge_clean
    WHERE EXTRACT(YEAR FROM date) BETWEEN 2013 AND 2025
    GROUP BY date
)
SELECT
    'west' AS pathway,
    ROUND(AVG(west_num), 2) AS avg_total,
    ROUND(AVG(west_num) * 100.0 / (AVG(total_num)), 2) AS pct_split
FROM daily

UNION ALL

SELECT
    'east' AS pathway,
    ROUND(AVG(east_num), 2) AS avg_total,
    ROUND(AVG(east_num) * 100.0 / (AVG(total_num)), 2) AS pct_split
FROM daily;
/*
Result:
pathway     avg_total       pct_split
east	    1126.58	        43.64
west	    1455.01	        56.36

Findings:
- West sidewalk is busier with an average crossing per hour of 1455.01 (56.36%) than the east sidewalk average of 1126.58 (43.64%)
*/

-- Hour of Day
-- *Note: Results were filtered for complete years (2013-2025)*
WITH hourly_avg AS (
    SELECT
        CASE WHEN EXTRACT(ISODOW FROM date) <= 5 THEN 'weekday' ELSE 'weekend' END AS day_type,
        time,
        AVG(west_num) AS west_avg,
        AVG(east_num) AS east_avg
    FROM fremont_bridge_clean
    WHERE EXTRACT(YEAR FROM date) BETWEEN 2013 AND 2025
    GROUP BY 1, 2
)
SELECT
    day_type,
    time,
    ROUND(west_avg, 2) AS west_avg,
    ROUND(east_avg, 2) AS east_avg,
    ROUND(100.0 * west_avg / NULLIF(west_avg + east_avg, 0), 2) AS west_pct,
    ROUND(100.0 * east_avg / NULLIF(west_avg + east_avg, 0), 2) AS east_pct,
    ROUND((100.0 * west_avg / NULLIF(west_avg + east_avg, 0)) - (100.0 * east_avg / NULLIF(west_avg + east_avg, 0)), 2) AS pp
FROM hourly_avg
ORDER BY day_type, time;
/*
day_type    time        west_avg    east_avg    west_pct    east_pct    pp
weekday     00:00:00    4.62        3.59        56.24       43.76       12.47
weekday     01:00:00    2.28        1.87        54.96       45.04       9.92
weekday     02:00:00    1.62        1.20        57.51       42.49       15.01
weekday     03:00:00    1.37        1.21        53.08       46.92       6.16
weekday     04:00:00    3.98        3.37        54.17       45.83       8.34
weekday     05:00:00    14.42       14.23       50.35       49.65       0.69
weekday     06:00:00    52.57       48.36       52.09       47.91       4.17
weekday     07:00:00    134.15      122.10      52.35       47.65       4.70
weekday     08:00:00    200.32      166.17      54.66       45.34       9.32
weekday     09:00:00    119.14      88.23       57.45       42.55       14.90
weekday     10:00:00    56.61       44.37       56.06       43.94       12.12
weekday     11:00:00    44.55       38.81       53.44       46.56       6.88
weekday     12:00:00    46.70       41.27       53.08       46.92       6.17
weekday     13:00:00    49.66       43.96       53.04       46.96       6.08
weekday     14:00:00    59.06       47.92       55.21       44.79       10.42
weekday     15:00:00    86.94       65.07       57.19       42.81       14.38
weekday     16:00:00    167.34      101.41      62.27       37.73       24.53
weekday     17:00:00    279.57      157.07      64.03       35.97       28.06
weekday     18:00:00    173.72      118.08      59.53       40.47       19.07
weekday     19:00:00    84.26       62.56       57.39       42.61       14.78
weekday     20:00:00    46.66       37.80       55.24       44.76       10.49
weekday     21:00:00    28.90       24.94       53.68       46.32       7.36
weekday     22:00:00    18.62       15.31       54.87       45.13       9.74
weekday     23:00:00    11.38       8.97        55.90       44.10       11.81
weekend     00:00:00    8.49        7.25        53.93       46.07       7.86
weekend     01:00:00    4.90        4.48        52.20       47.80       4.40
weekend     02:00:00    3.09        2.90        51.60       48.40       3.20
weekend     03:00:00    1.88        1.41        57.05       42.95       14.11
weekend     04:00:00    2.11        1.41        60.00       40.00       19.99
weekend     05:00:00    3.82        3.26        53.98       46.02       7.96
weekend     06:00:00    9.50        7.52        55.81       44.19       11.62
weekend     07:00:00    17.65       14.90       54.22       45.78       8.45
weekend     08:00:00    31.83       28.41       52.84       47.16       5.67
weekend     09:00:00    44.64       41.99       51.53       48.47       3.06
weekend     10:00:00    58.00       52.90       52.30       47.70       4.59
weekend     11:00:00    70.84       65.66       51.90       48.10       3.79
weekend     12:00:00    77.96       72.73       51.74       48.26       3.47
weekend     13:00:00    81.64       76.83       51.52       48.48       3.04
weekend     14:00:00    84.03       79.46       51.40       48.60       2.79
weekend     15:00:00    81.87       78.02       51.20       48.80       2.41
weekend     16:00:00    75.34       70.98       51.49       48.51       2.98
weekend     17:00:00    62.23       57.52       51.97       48.03       3.93
weekend     18:00:00    48.02       44.32       52.00       48.00       4.00
weekend     19:00:00    37.74       31.10       54.82       45.18       9.64
weekend     20:00:00    23.84       21.67       52.38       47.62       4.76
weekend     21:00:00    20.55       15.41       57.15       42.85       14.30
weekend     22:00:00    12.46       10.88       53.38       46.62       6.76
weekend     23:00:00    9.43        7.73        54.94       45.06       9.89

Findings:
- West is busier in every hour, on both weekdays and weekends
- During the weekday at 5pm, there is a large gap in share between west (64.03%) and east (35.97%), a 28.06 percentage point difference
- Weekends tend to be more balanced between the two sidewalks, especially from 9am to 5pm (west 51-52%, east 48-49%)
*/

-- Year
WITH daily AS (
    SELECT
        date,
        SUM(west_num) AS west_num,
        SUM(east_num) AS east_num
    FROM fremont_bridge_clean
    WHERE EXTRACT(YEAR FROM date) BETWEEN 2013 AND 2026
        AND EXTRACT(MONTH FROM date) BETWEEN 1 AND 11
    GROUP BY date
),
yearly_avg AS(
    SELECT
        EXTRACT(YEAR FROM date) AS year,
        AVG(west_num) AS west_avg,
        AVG(east_num) AS east_avg
    FROM daily
    GROUP BY 1
)
SELECT
    year,
    ROUND(west_avg, 2) AS west_avg,
    ROUND(100.0 * west_avg / (west_avg + east_avg), 2) AS west_pct,
    ROUND(east_avg, 2) AS east_avg,
    ROUND(100.0 * east_avg / (west_avg + east_avg), 2) AS east_pct,
    ROUND(((100.0 * west_avg / (west_avg + east_avg)) - (100.0 * east_avg / (west_avg + east_avg))), 2) AS pp
FROM yearly_avg
ORDER BY year;
/*
year   west_avg   west_pct   east_avg   east_pct      pp
2013    1366.51      51.59    1282.37      48.41     3.18
2014    1471.97      51.34    1395.37      48.66     2.67
2015    1444.76      51.20    1377.12      48.80     2.40
2016    1470.49      52.21    1346.03      47.79     4.42
2017    1568.01      57.09    1178.32      42.91    14.19
2018    1789.90      59.49    1218.90      40.51    18.98
2019    2087.67      61.94    1282.89      38.06    23.88
2020    1278.49      58.15     920.06      41.85    16.30
2021    1206.28      58.55     854.12      41.45    17.09
2022    1376.00      59.64     931.03      40.36    19.29
2023    1620.78      62.68     964.91      37.32    25.37
2024    1691.81      63.68     964.84      36.32    27.36
2025    1379.63      46.95    1558.97      53.05    -6.10
2026    1516.74      42.83    2024.45      57.17   -14.34

Findings:
- From 2013 to 2024, the gap increased from 3.18 to 27.36 percentage points with a significant gap widening after 2016
- From 2024 to 2025, west fell from 1,691.81 to 1,379.63 avg crossings per day while east rose from 964.84 to 1,558.97. Both rose in 2026, but east much more
- East led by 6.10 percentage points in 2025 and 14.34 in 2026

- A possible explanation for the drastic shift is when the counter was replaced in mid-2025, which may affect comparison, but confirmation would need to be further investigated
*/
