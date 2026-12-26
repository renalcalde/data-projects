
# 🚴 Fremont Bridge Bike & Scooter Traffic

## Project Background
The Seattle Department of Transportation's (SDOT) Fremont Bridge Bicycle Counter began operations in October 2012 and records the number of bikes and scooters that cross the bridge using the pathways. 

This project analyzes the data collected by the counter to identify usage patterns and trends. These findings were then turned into a PowerPoint Presentation that recommends the SDOT when to schedule maintenance and whether demand supports further investment in bike and pedestrian infrastructure.

Insights and recommendations are provided based on the following questions:

1. When is the bridge busiest and quietest?
2. How has usage changed since 2012, and what does the recent trend suggest for next year?
3. How do the east and west sidewalks differ?

Link to the data source can be found [here](https://data.seattle.gov/Transportation/Fremont-Bridge-Combined-Bicycle-and-Scooter-Counte/65db-xm6k/about_data).

The SQL queries that clean & analyzed the dataset can be found [here](fremont-bridge-traffic.sql).

The PDF of the PowerPoint presentation can be found [here](docs/Fremont-Bridge-Traffic.pdf).

Download the PowerPoint presentation [here](docs/Fremont-Bridge-Traffic.pptx).

## Data Overview & Tools
The data comes from the Seattle Department of Transportation's [Fremont Bridge - Combined Bicycle and Scooter Counter](https://data.seattle.gov/Transportation/Fremont-Bridge-Combined-Bicycle-and-Scooter-Counte/65db-xm6k/about_data), which contains 124K records. This analysis uses the version last updated on December 11, 2026; because the dataset is updated monthly, newer versions may produce different results.

**Tools:** PostgreSQL, Python (pandas, Matplotlib)

## Executive Summary

### Overview of Findings

On a daily average, 2,628 bikes and scooters cross the Fremont Bridge from 2012 to 2026. Weekday traffic peaks around the "morning rush" at 5am to 10am and the "evening rush" at 3pm to 7pm. The weekend rush is typically around 11am to 4pm. July averages about 3,658 daily crossings compared with 1,366 in December. After falling 34.77% in 2020 and declining further in 2021, crossings has risen every year since 2022, including a 20.51% increase in 2026. The data also shows a recent shift from the west sidewalk to the east, which should be further investigated.

### Busiest & Quietest Times:
- During the weekdays, 8am (366.48 avg crossings) & 5pm (434.64 avg crossings) are reported as the busiest times. On the weekend, 2pm (163.49 avg crossings) is reported as the busiest time. Across both categories, **1am to 4 am is the quietest time (< 10 avg crossings)**.

- **Weekdays tend to be more busier than the weekends**, with Tuesday as the busiest (3,160.96 avg crossings) and Sunday as the quietest (1,604.38 avg crossings).

- Summer appears to be the busiest season for the bridge, with July being the busiest month reported of 3,658.21 daily average crossings (11.83 %). Compared to the fall/ winter, with  December being the quietest month of 1,366.33 daily average crossings (4.42%). An investigation should be conducted to determine if seasonal weather & holidays impacts crossing traffic.

<br>

<p align="center">
  <img src="img/hour-of-day.png" alt="Hour of Day: Weekday vs Weekend" width="900">
  <br>
  <em>Note: Results were filtered for complete years, 2013-2025.</em>
</p>

### Change over Time:
- From 2012 to 2025, there is an **increase** in crossing with a 21.81 point percentage difference.

- In early years, there was a small decline during 2015 to 2017 (-1.58% to -2.49% YoY), then a gradual rise in 2018 (+9.56% YoY), followed by 2019 (+12.02% YoY).

- During the pandemic, there is a large decline in 2020 (-34.77% YoY) which continued to decline in 2021 (-6.28% YoY) with the lowest of 2,060.39 avg crossings per day.

- Recovery started in 2022 (+11.97% YoY), and traffic rose every year from 2022 to 2025.

- 2026 shows a significant increase (+20.51% YoY) from 2025, suggesting that **traffic on Fremont Bridge is likely to continue to increase in 2027** based on this trend.

<br>

<p align="center">
  <img src="img/yearly-trend-recent.png" alt="Yearly Trend: January to November, 2013-2026" width="900">
  <br>
  <em>Note: Results were filtered for 2013-2025, using January to November.</em>
</p>

### West vs East:
- From 2013 to 2025, the west sidewalk has an average daily crossing of 1,455.01 (56.36%) than the east sidewalk of 1,126.58 (43.64%).
  
- **West is busier in nearly every hour, on both weekdays and weekends.** During 5pm, there is a large gap between west (64.03%) and east (35.97%), a 28.06 percentage point difference.

- However in recent years, east sidewalk overtook west sidewalk by a 6.10 point percentage difference in 2025, and 14.34 in 2026. This recent change should be further investigated.

<br>

<p align="center">
  <img src="img/yearly-trend-west-east.png" alt="Yearly Trend: West vs East" width="900">
  <br>
  <em>Note: Results were filtered for 2013-2025, using January to November.</em>
</p>

## Recommendation
- **Schedule maintenance** on a weeknight between 1am through 4am. The best months to do so, would be around December to February to minimize traffic disruptions.
  
- From 2013 to 2026, there has been an **increase** in usage of the Fremont Bridge. Recent years show a upward trend, with 2026 showing a sharp increase (+20.51% YoY, Jan to Nov) from 2025. With this recent trend, it shows a possible increase in the upcoming year, 2027. Thus, **supporting an investment in the bridge’s infrastructure and maintenance**. If so, the west sidewalk was more frequently used than the east sidewalk overall, but east has been busier since 2025. Efforts should be focused on maintaining both sidewalks until this change is investigated.

## Limitations
- 2012 & 2026 are incomplete data. 2013 only contains 3 months (October to December). 2025 only contains 11 months (January to November).
  
- As shown earlier, east sidewalk overtook west sidewalk in recent years. It’s unsure if this trend will continue to follow in 2027. Therefore, an investigation should be launched to figure out the explanation behind the recent change. During mid-2025, the counter was changed. This is one possible explanation behind +20.51% YoY shift, but not a sure guarantee.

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
