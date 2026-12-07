# Interactive HTML report plan (Prompt 7.5)

Plan only; nothing is built yet. Decision-maker: the San Diego County beach-program manager. The HTML report (docs/index.html) rebuilds every report figure in its own CSS and JavaScript (no images, no libraries from the web) and uses the colors in docs/palette.json. Approved by Tyler 2026-12-07.

Every view needs far fewer than 5,000 data points: all views use summary tables already saved by the scripts, so nothing is lost by summarizing.

| Figure | Sub-question | Static or interactive in the page | What the reader can do | What changes on screen | Data it needs |
|---|---|---|---|---|---|
| 11 Beaches ranked | 11 (which beaches fail most and least) | **Interactive** | See all 55 beaches (the static figure shows 20); hover or tap a beach; switch South Bay / rest of county on and off | A tooltip with beach name, station ID, share above 1,413, samples, area and outlet yes/no; hidden groups drop out and the ranking re-sorts | output/tables/fig11_all_beaches_30plus.csv (55 rows) plus outlet_nearby per station from data/lookup/station_lookup.csv |
| 8 Return to normal by area | 8 (rise after rain and return, by area) | **Interactive** | Switch each area on and off; hover a point | The hidden area's points and dashed line disappear; tooltip shows share above, samples and points above the dry level | output/tables/q08_days_since_by_area.csv (16 rows) |
| 10 By month | 10 (time of year) | **Interactive** | Hover a month | Tooltip with both areas' share above 1,413 and sample counts for that month | output/tables/q10a_by_month.csv (24 rows) |
| 7 Outlets | 7 (outlet vs not) | Static | Read the bars | Nothing | output/tables/q07_outlet.csv (6 rows) |
| 12 Sampling after rain | 12 (sampling gap after rain) | Static | Read the bars | Nothing | output/tables/q12b_sampling_by_days_since_rain.csv (8 rows) |
| 13 Correlation heat map | Correlation matrix (Prompt 6.4) | Static | Read the cells | Nothing | output/tables/q13_correlation_matrix.csv (12 variables used of 15) |
| **Explorer: "Can I go in?"** | 4, 6 and 8 together | **Interactive explorer** | Choose an **area** and the **days since 0.2 inch of rain** | A bar chart of share above 1,413 for every days-since band in the chosen area, with the chosen band highlighted; a summary line: "X% of N samples were above 1,413 (dry-weather level Y%)" with a warning when N is under 30 | output/tables/q08_days_since_by_area.csv (16 rows) plus output/tables/q04_by_days_since_rain.csv (8 rows, for "All beaches") |

## Explorer controls

| Control | Choices | Starting value |
|---|---|---|
| Area | All beaches, South Bay shoreline, Rest of county | Rest of county |
| Days since 0.2 inch of rain | 0, 1, 2, 3, 4-7, 8-14, 15-30, 31+ | 3 (the last day of the County's 72-hour window) |

Summary that updates: share above 1,413 and its sample count for the chosen area and band, next to that area's 31+ day (dry-weather) share.

## Why each interaction (one sentence each)

- **Figure 11:** the report shows only 20 beaches, so hovering over all 55 is the only way a reader can find their own beach and see how many samples its number rests on.
- **Figure 8:** switching an area off lets a reader study one area's rise and return without the other's points, and the tooltip shows which points rest on fewer than 30 samples.
- **Figure 10:** hovering gives exact monthly numbers and counts that the line chart does not print.
- **Explorer:** answers the surfer's and the manager's question directly, "at this beach type, this many days after rain, how often was the water unsafe?", which no single static figure does.

## Flags

- **Figure 10:** the same numbers could be printed as labels on the static chart; the hover mainly reduces clutter. It is the weakest of the three reasons.
- **Figure 8:** the two areas barely overlap, so turning one off adds less than the tooltip does.
- Figures 7, 12 and 13 stay static: each makes one comparison that interaction would not improve.

## Check

All six report figures are in the table (7, 8, 10, 11, 12, 13), three are interactive with a reason each (11, 8, 10), and the explorer has two controls, starting values and an updating summary.

Prompt 7.4 (quick throwaway trials of each interaction) has not been run; it can be done before building if Tyler wants to test an interaction first.
