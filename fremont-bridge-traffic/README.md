
# 🚴 Fremont Bridge Bike & Scooter Traffic

## Project Background
The Seattle Department of Transportation's (SDOT) Fremont Bridge Bicycle Counter began operations in October 2012 and records the number of bikes/ scooters that cross the bridge using the pedestrian/bicycle pathways. 

This project analyzes the data collected by the counter to identify usage patterns and trends. These findings were then turned into a PowerPoint Presentation that recommends the SDOT when to schedule maintenance and whether demand supports further investment in bike and pedestrian infrastructure.

Insights and recommendations are provided based on the following questions:

1. When is the bridge busiest and quietest?
2. How has usage changed since 2012, and what does the recent trend suggest for next year?
3. How do the east and west sidewalks differ?

Link to the data source can be found [here]().

The SQL queries that clean & analyzed the dataset can be found [here]().

The PowerPoint presentation slides can be found [here]().

## Data Overview & Tools
The data comes from the Seattle Department of Transportation's [Fremont Bridge - Combined Bicycle and Scooter Counter](), which contains 124K records. 

**Tools:** PostgreSQL, Python (pandas, Matplotlib)

## Executive Summary
### Overview of Findings
On a daily average, 2,628 bikes and scooter cross the Fremont Bridge. 

### Busiest & Quietest Times
- During the weekdays, 8am (366.48 avg crossings) & 5pm (434.64 avg crossings) are reported as the busiest times. On the weekend, 2pm (163.49 avg crossings) is reported as the busiest time. Across both categories, 3am is the quietest time (< 4 avg crossings).
- Tuesday is the busiest (3,160.96 avg crossings) while Sunday is the quietest (1,604.38 avg crossings).
- July is the busiest month reported of 3,658.21 daily average crossings (11.83 %) while December is the quietest month of 1,366.33 daily average crossings (4.42%). An investigation should be conducted to determine if seasonal weather & holidays impacts crossing traffic.

### Change over Time
- From 2012 to 2025, there is a 21.81 percentage difference.
- In early years, there was a small decline during 2015 to 2017 (-1.96% to -1.70% YoY), then a gradual rise in 2018 (+9.21% YoY), followed by 2019 (+12.86% YoY).
- During the pandemic, there is a large decline in 2020 (-34.77% YoY) which continued to decline in 2021 (-6.28% YoY) with the lowest of 1960.63 avg crossings per day.
- Recovery started in 2022 (+11.97% YoY), and traffic rose every year from 2022 to 2025.
- 2026 shows a significant increase (+20.51% YoY) from 2025, suggesting that traffic on Fremont Bridge is likely to continue to increase in 2027 based on this trend.

### West vs East
- The west sidewalk has an average daily crossing of 1,455.01 (56.36%) than the east sidewalk of 1,126.58 (43.64%).
- West is busier in nearly every hour, on both weekdays and weekends. During 5pm, there is a large gap between west (64.03%) and east (35.97%), a 28.06 percentage point difference.
- However in recent years, east sidewalk overtook west sidewalk by a 6.10 point percentage difference in 2025, and 14.34 in 2026. This recent change should be further investigated.

## Recommendation
When to Maintain?
A weeknight between 1am through 4am would be ideal maintenance. The best months to do so, would be around December to February.

Whether to Invest?
From 2013 to 2026, there has been an increase in usage of the Fremont Bridge. 

Recent years show a upward trend, with 2026 showing a sharp increase (+20.51% YoY, Jan to Nov) from 2025. With this recent trend, it shows a possible increase in the upcoming year, 2027. Thus, supporting an investment in the bridge’s infrastructure and maintenance.

If so, the west sidewalk was more frequently used than the east sidewalk overall, but east has been busier since 2025. Efforts should be focused on maintaining both sidewalks until this change is investigated.

## Limitations
2012 & 2026 are incomplete data. 2013 only contains 3 months (October to December). 2025 only contains 11 months (January to November).

As shown earlier, East sidewalk overtook West sidewalk in recent years. It’s unsure if this trend will continue to follow in 2027. Therefore, an investigation should be launched to figure out the explanation behind the recent change. During mid-2025, the counter was changed. This is one possible explanation behind +20.51% YoY shift, but not a sure guarantee.

## Repository Structure
```
fremont-bridge-traffic/
│
├── data/                                 # Raw & clean CSV support files
│   ├── fremont_bridge.csv
│   └── fremont_bridge_clean.csv
│
├── docs/                                 # Presentation files
│   ├── Fremont-Bridge-Traffic.pptx
│   └── Fremont-Bridge-Traffic.pdf
│
├── img/                                  # PNG images of charts & visuals
│   ├── hour-of-day.png
│   ├── day-of-week.png
│   ├── monthly-trend.png
│   ├── yearly-trend.png
│   ├── yearly-trend-recent.png
│   ├── hour-of-day-west-east.png
│   └── yearly-trend-west-east.png
│
├── src/                                 # Python visualization scripts
│   └── fremont-bridge-traffic-viz.py
│
├── fremont-bridge-traffic.sql           # SQL queries for cleaning and analysis
│
└── README.md                            # Project overview
```
