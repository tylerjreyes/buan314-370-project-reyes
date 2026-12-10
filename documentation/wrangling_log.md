# Wrangling log

_Rewritten by scripts/03_clean_data.R on 2026-12-10 13:33 PST. Steps follow documentation/cleaning_plan.md (all option (a), approved 2026-12-02)._

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 1 | Kept San Diego County (ParentProject contains 'San Diego') enterococcus results tested by ddPCR, 2022-05-05 to 2025-12-31 | Project scope in all three problem statements; one method and one unit | 631,235 | 14,643 | 03_clean_data.R |
| 2 | Kept 8 of 81 columns: StationCode, StationName, SampleDate, SampleDateTime, Result, ResultQualCode, TargetLatitude, TargetLongitude | Only these are used; the rest stay in the raw file | 14,643 | 14,643 | 03_clean_data.R |
| 3 | Renamed to station_code, station_name, sample_date, sample_datetime, result_copies_100ml, result_qualifier, latitude, longitude | Plain names for code and figures; originals recorded in the codebook | 14,643 | 14,643 | 03_clean_data.R |
| 4 | Converted result, latitude and longitude to numbers and sample_date to a date (no values changed; 0 failed conversions) | Stored as text in the file | 14,643 | 14,643 | 03_clean_data.R |
| 5 | Added below_limit (1 = result recorded as '375 or less'): 1639 flagged; values kept as recorded | Publisher's value kept; flag lets the analysis treat them separately | 14,643 | 14,643 | 03_clean_data.R |
| 6 | Added above_limit (1 = result capped at the test's upper limit): 21 flagged; values kept | True value is at least this high | 14,643 | 14,643 | 03_clean_data.R |
| 7 | Kept results equal to 0 unchanged (1 row) | Plausible; log10(result + 1) handles 0 | 14,643 | 14,643 | 03_clean_data.R |
| 8 | Kept results above 100,000 unchanged (1528 rows) | Real sewage events, not errors | 14,643 | 14,643 | 03_clean_data.R |
| 9 | Kept all samples taken at the same beach on the same day (85 rows in 33 beach-days) | Each is a real water sample; one row is one sample | 14,643 | 14,643 | 03_clean_data.R |
| 10 | Added log10_bacteria = log10(result_copies_100ml + 1) | Numeric target on a log scale; results are very skewed | 14,643 | 14,643 | 03_clean_data.R |
| 11 | Added exceeds_1413 = 1 if result_copies_100ml > 1,413, else 0 (8406 of 14643 = 1) | Yes-or-no target: above the state safety standard | 14,643 | 14,643 | 03_clean_data.R |
| 12 | Joined airport rainfall by sample date (many samples to one day); added rain_same_day_in, rain_prev_1d_in, rain_prev_3d_in, days_since_rain, within_72h_of_rain; 0 samples without a rainfall match | Rain is a driver in all three problem statements | 14,643 | 14,643 | 03_clean_data.R |
| 13 | Added month (Jan to Dec, ordered) and wet_season (1 = October to April) | Season as a driver | 14,643 | 14,643 | 03_clean_data.R |
| 14 | Added south_bay = 1 for all IB- stations plus EH-010, EH-030, EH-050, EH-060 (14 stations, 9318 rows) | South Bay shoreline, Mexico border to Coronado, as defined in the problem statements | 14,643 | 14,643 | 03_clean_data.R |
| 15 | Added beach_name from data/lookup/station_lookup.csv (3297 rows got a supplied place name) | Readable beach names; 13 stations had only a code | 14,643 | 14,643 | 03_clean_data.R |
| 16 | Added outlet_nearby (1 = near a river, lagoon or storm-drain mouth) from the lookup: 1989 rows yes, 12654 no, 0 not yet assigned | Named in all three problem statements; assigned by Tyler from County records | 14,643 | 14,643 | 03_clean_data.R |
| 17 | Kept all rows although DataQuality is 'Unknown data quality' for every row (column not carried forward) | Not reviewed by the state, not failed; stated as a limitation | 14,643 | 14,643 | 03_clean_data.R |
| 18 | Kept the largest rain day unchanged (2.73 in on 2024-01-22) | Matches a known storm; plausible | 14,643 | 14,643 | 03_clean_data.R |

## Page data (scripts/11_page_data.R, for docs/index.html)

No rows are dropped or changed. The page receives summaries of the 14,643 processed rows:
- Shares above 1,413 are rounded to 0.1 percentage point; correlations to 0.01; model estimates to 4 significant digits.
- Figure 4 lists only beaches with 30 or more samples (55 of 78), as in the static report.
- Figures 7 and 8 (Model 1) are drawn from counts of samples in 0.1 x 0.1 log10-unit cells instead of 14,643 single points.
- Figure 9 (Model 2) is drawn from counts in predicted-probability bins 0.025 wide, as in the static figure.
- Sampling per day (Figure 5) uses every calendar day from 2022-05-05 to 2025-12-31 from the raw NOAA file, as in scripts/05_explore.R.
