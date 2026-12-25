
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

### Busiest & Quietest Times

### Change over Time

### West vs East

## Recommendation

## Limitations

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
