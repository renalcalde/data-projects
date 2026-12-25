
'''
FREMONT BRIDGE BIKE & SCOOTER TRAFFIC
'''

# import necessary libraries
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

# read CSV
df = pd.read_csv("data/fremont_bridge_clean.csv")   # use the path that works

# Hour of day: weekday vs weekend
df = df[pd.to_datetime(df["date"]).dt.year.between(2013, 2025)].copy()
df["hour"] = df["time"].astype(str).str[:2].astype(int)
df["day_type"] = (pd.to_datetime(df["date"]).dt.dayofweek < 5).map(
    {True: "Weekday", False: "Weekend"})
hourly = df.groupby(["hour", "day_type"])["total_num"].mean().unstack()
print(hourly)

hourly.plot(marker="o", figsize=(16, 8))
labels = [f"{h % 12 or 12} {'AM' if h < 12 else 'PM'}" for h in hourly.index]
plt.xticks(hourly.index, labels)
plt.title("Hour of Day: Weekday vs Weekend")
plt.ylabel("Average Crossings per Hour")
plt.xlabel("")
plt.legend(title="Day Type")
plt.show()

# Yearly trend: average daily crossings with year-over-year change
df["year"] = pd.to_datetime(df["date"]).dt.year
daily = (df[df["year"].between(2013, 2025)]
         .groupby(["year", "date"])["total_num"].sum())
yearly = daily.groupby("year").mean().to_frame("avg_total")
yearly["yoy_pct"] = yearly["avg_total"].pct_change() * 100
print(yearly.round(2))

ax = yearly["avg_total"].plot(marker="o", figsize=(14, 7))
for year, row in yearly.dropna().iterrows():
    color = "#4C8C5A" if row["yoy_pct"] >= 0 else "#B85450"  # muted green / red
    ax.annotate(f"{row['yoy_pct']:+.1f}%", (year, row["avg_total"]),
                textcoords="offset points", xytext=(0, 14), ha="center",
                color=color, fontweight="bold",
                bbox=dict(boxstyle="round,pad=0.2", fc="white", ec="none"))

plt.xticks(yearly.index)
plt.margins(y=0.15)
plt.title("Yearly Trend: 2013–2025")
plt.ylabel("Average Crossings per Day")
plt.xlabel("")
plt.show()

# Recent trend: Jan-Nov average daily crossings with year-over-year change
df["year"] = pd.to_datetime(df["date"]).dt.year
daily = (df[df["year"].between(2013, 2026)
            & (pd.to_datetime(df["date"]).dt.month <= 11)]
         .groupby(["year", "date"])["total_num"].sum())
yearly = daily.groupby("year").mean().to_frame("avg_total")
yearly["yoy_pct"] = yearly["avg_total"].pct_change() * 100
print(yearly.round(2))

ax = yearly["avg_total"].plot(marker="o", figsize=(14, 7))
for year, row in yearly.dropna().iterrows():
    color = "#4C8C5A" if row["yoy_pct"] >= 0 else "#B85450"  # muted green / red
    ax.annotate(f"{row['yoy_pct']:+.1f}%", (year, row["avg_total"]),
                textcoords="offset points", xytext=(0, 14), ha="center",
                color=color, fontweight="bold",
                bbox=dict(boxstyle="round,pad=0.2", fc="white", ec="none"))

plt.xticks(yearly.index)
plt.margins(y=0.15)
plt.title("Yearly Trend: January–November, 2013–2026")
plt.ylabel("Average Crossings per Day")
plt.xlabel("")
plt.show()

# Commuter patterns: average bikes per hour by sidewalk, 2013-2025
data = df[pd.to_datetime(df["date"]).dt.year.between(2013, 2025)].copy()
data["hour"] = data["time"].astype(str).str[:2].astype(int)
data["weekend"] = pd.to_datetime(data["date"]).dt.dayofweek >= 5
hourly = data.groupby(["weekend", "hour"])[["west_num", "east_num"]].mean()
print(hourly.round(2))

fig, axes = plt.subplots(1, 2, figsize=(18, 7), sharey=True)
for ax, weekend, title in zip(axes, [False, True], ["Weekday", "Weekend"]):
    h = hourly.loc[weekend]
    ax.plot(h.index, h["west_num"], marker="o", label="West")
    ax.plot(h.index, h["east_num"], marker="o", label="East")
    ax.set_title(title)
    ax.set_xticks(range(0, 24, 2))
    ax.set_xticklabels([f"{i % 12 or 12} {'AM' if i < 12 else 'PM'}"
                        for i in range(0, 24, 2)])

axes[0].set_ylabel("Average Crossings per Hour")
axes[1].legend(title="Sidewalk")
fig.suptitle("Hour of Day: West vs East")
plt.tight_layout()
plt.show()

# Yearly trend: average daily crossings by sidewalk, 2013-2025
data = df.copy()
data["year"] = pd.to_datetime(data["date"]).dt.year
data = data[data["year"].between(2013, 2025)]
daily = data.groupby(["year", "date"])[["west_num", "east_num"]].sum()
yearly = daily.groupby("year").mean()
print(yearly.round(2))

ax = yearly.rename(columns={"west_num": "West", "east_num": "East"}).plot(
    marker="o", figsize=(14, 7))
plt.xticks(yearly.index)
plt.ylim(bottom=0)
plt.title("Yearly Trend: West vs East ")
plt.ylabel("Average Crossings per Day")
plt.xlabel("")
plt.legend(title="Sidewalk")
plt.show()

# Recent trend: Jan-Nov average daily crossings by sidewalk, 2013-2026
data = df.copy()
data["year"] = pd.to_datetime(data["date"]).dt.year
data = data[data["year"].between(2013, 2026)
            & (pd.to_datetime(data["date"]).dt.month <= 11)]
daily = data.groupby(["year", "date"])[["west_num", "east_num"]].sum()
yearly = daily.groupby("year").mean()
print(yearly.round(2))

ax = yearly.rename(columns={"west_num": "West", "east_num": "East"}).plot(
    marker="o", figsize=(14, 7))
plt.xticks(yearly.index)
plt.ylim(bottom=0)
plt.title("Yearly Trend: West vs East")
plt.ylabel("Average Crossings per Day")
plt.xlabel("")
plt.legend(title="Sidewalk")
plt.show()

# Average daily crossings by day of week, 2013-2025
data = df[pd.to_datetime(df["date"]).dt.year.between(2013, 2025)]
daily = data.groupby("date")["total_num"].sum()
daily.index = pd.to_datetime(daily.index)
day_avg = daily.groupby(daily.index.dayofweek).mean()
day_avg.index = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
print(day_avg.round(2))

ax = day_avg.plot(kind="bar", figsize=(12, 6), rot=0)
ax.bar_label(ax.containers[0], fmt="{:,.0f}", padding=3)
plt.margins(y=0.1)
plt.title("Day of Week: 2013–2025")
plt.ylabel("Average Crossings per Day")
plt.xlabel("")
plt.show()

# Average daily crossings by month with month-over-month change, 2013-2025
data = df[pd.to_datetime(df["date"]).dt.year.between(2013, 2025)]
daily = data.groupby("date")["total_num"].sum()
daily.index = pd.to_datetime(daily.index)
monthly = daily.groupby(daily.index.month).mean().to_frame("avg_total")
monthly["mom_pct"] = monthly["avg_total"].pct_change() * 100
print(monthly.round(2))

ax = monthly["avg_total"].plot(marker="o", figsize=(14, 7))
for month, row in monthly.dropna().iterrows():
    color = "#4C8C5A" if row["mom_pct"] >= 0 else "#B85450"
    ax.annotate(f"{row['mom_pct']:+.1f}%", (month, row["avg_total"]),
                textcoords="offset points", xytext=(0, 14), ha="center",
                color=color, fontweight="bold",
                bbox=dict(boxstyle="round,pad=0.2", fc="white", ec="none"))

plt.xticks(range(1, 13), ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                          "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"])
plt.margins(y=0.15)
plt.title("Monthly Trend: 2013–2025")
plt.ylabel("Average Crossings per Day")
plt.xlabel("")
plt.show()