# Airline Delay Analytics

**When, where and why are US flights late?** An end-to-end analysis of 5.8 million domestic flights from 2015, built with Python, SQL Server, Power BI and Figma.

![Control Tower](screenshots/01_control_tower.png)

## Key findings

- **Almost 1 in 5 completed flights arrives late** (18.61% are 15 or more minutes late).
- **Delays build up during the day.** The late rate rises every hour, from 7.27% at 5:00 to 26.32% at 20:00.
- **Late incoming aircraft are the biggest cause**, with 39.84% of all delay minutes. Their share grows from about 4% at 5:00 to about 50% at 20:00, which suggests a domino effect: one late flight delays the next.
- **Airlines differ a lot.** Hawaiian is on time for 88.67% of its flights, Spirit for 70.29%. American Eagle cancels the most (5.10%).
- **October is the best month** (12.44% late). June (23.48%) and February (23.35%) are the worst.

**Recommendation for travelers:** fly early in the morning. Thursday at 20:00 is the riskiest time, with about 30% of flights late.

## Dashboard

Each of the five pages has its own layout, designed in Figma and inspired by a real airport object.

| Page | Question | Design idea |
|---|---|---|
| Control Tower | How big is the problem, and where? | Radar-style map |
| Departure Board | Which airlines are most reliable? | Airport departure screen |
| Delay Anatomy | What causes the delays? | Flow from total delay to causes |
| Best Time to Fly | When should you avoid flying? | Heatmap above a runway |
| Boarding Pass | How does one airport perform? | Boarding pass that changes with the selected airport |

![Departure Board](screenshots/02_departure_board.png)
![Delay Anatomy](screenshots/03_delay_anatomy.png)
![Best Time to Fly](screenshots/04_best_time_to_fly.png)
![Boarding Pass](screenshots/05_boarding_pass.png)

## The main data problem

All **486,165 October flights** used 5-digit airport IDs (such as `14747`) instead of normal codes (such as `SEA`). Left like that, October, the best month of the year, would have had no airport names or map locations.

I rebuilt the missing codes using only the data itself:

1. **Matched** October flights with September and November flights by airline, flight number and distance.
2. **Voted:** the most frequent code won, and each code could be used only once.
3. **Tested** the result with route distances. 3,912 of 3,916 October routes also exist in other months, and none had a different distance.
4. **Solved the last cases by distance:** three airports needed a separate check.

## How it works

1. **Python (pandas):** explore the data, repair airport codes, create dates, hours and flight status
2. **SQL Server:** load to staging tables, build a star schema with a columnstore index, answer the main questions
3. **Power BI:** data model, DAX measures and five interactive pages
4. **Figma:** page backgrounds and layout

**Star schema:** `fact_flights` with `dim_airline`, `dim_airport` and `dim_date`. A second airport table in Power BI, `dim_destination`, is used for arrivals.

## Project structure

```
data/cleaned/   small cleaned tables and the airport ID map
design/         Figma backgrounds, map and icons
powerbi/        Power BI report
python/         01_explore.ipynb, 02_clean.ipynb
screenshots/    dashboard images
sql/            01_load.sql, 02_star_schema.sql, 03_analysis.sql
```

## How to run it

1. Download [2015 Flight Delays and Cancellations](https://www.kaggle.com/datasets/usdot/flight-delays) from Kaggle and put the three CSV files in `data/raw`.
2. Install the packages: `pip install -r requirements.txt`
3. Run `01_explore.ipynb`, then `02_clean.ipynb`.
4. In `01_load.sql`, change the file paths to your own, then run the three SQL files in order.
5. Open the Power BI file and change the data source to your SQL Server.

## Definitions and limits

- **Late** means arriving 15 or more minutes after schedule. Late % uses completed flights only, so cancelled and diverted flights are not included.
- **Weather** covers extreme weather only. Milder weather delays are counted under Air system.
- The data covers **one year**, so it can't show long-term trends.
- The domino effect is a likely explanation, not a proven cause. Proving it would need tracking each aircraft through the day.
- The map shows the 48 connected states. Alaska, Hawaii and the island territories are included in the totals but not drawn.

## Tools

Python, pandas, SQL Server, Power BI, DAX, Figma. Menu icons from [Tabler Icons](https://tabler.io/icons).

## Author

**Bekzod Abdimurodov** - [GitHub](https://github.com/Bekzod5506)
