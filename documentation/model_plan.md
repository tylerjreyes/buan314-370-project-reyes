# Model plan (Prompt 8.1)

Nothing has been fitted. The choice of predictors is Tyler's.

**Predictive statement:** Each morning before lab results come back, the San Diego County beach-program manager wants to predict bacteria levels in DNA copies per 100 mL and whether they will exceed 1,413 DNA copies per 100 mL. Using individual water samples from May 2022 through December 2025, the predictions would consider rainfall totals from the previous 1-3 days, days since rain, month, beach location, nearby outlets identified in county records, and whether the beach is along the South Bay shoreline (yes/no) to help decide whether to post or lift warnings.

- **Moment of prediction:** the morning of the sample day, before the lab result.
- **Numeric target:** log10_bacteria = log10(enterococcus copies per 100 mL + 1).
- **Yes-or-no target:** exceeds_1413, 1 = above 1,413 copies per 100 mL, 0 = at or below (coding recorded in the codebook).
- Evidence: output/tables/q13_correlation_matrix.csv and the q01-q12 tables; all 14,643 samples, no missing values.

## Candidate predictors (the same six for both targets)

| # | Candidate | Type | Correlation with log10 bacteria | Correlation with above 1,413 | Difference in group averages (samples) | Known that morning? |
|---|---|---|---|---|---|---|
| 1 | south_bay (South Bay shoreline, 1 = yes) | Categorical (2) | 0.60 | 0.59 | Above 1,413: 79.5% South Bay (9,318) vs 18.7% rest of county (5,325); median 7,173 vs 449 copies | Yes (fixed for each beach) |
| 2 | outlet_nearby (at an outlet, 1 = yes) | Categorical (2) | -0.28 | -0.28 | Above 1,413: 22.4% at an outlet (1,989) vs 62.9% not (12,654); rest of county only 17.4% (1,864) vs 19.4% (3,461) | Yes (fixed for each beach) |
| 3 | latitude (degrees north) | Numeric | -0.56 | -0.54 | Correlation only (14,643 rows) | Yes (fixed for each beach) |
| 4 | days_since_rain (days since 0.2 in of rain) | Numeric | -0.09 | -0.08 | Above 1,413: 68.1% on rain days (273), 73.1% at day 3 (119), 54.7% after 31+ days (9,700) | **Mostly.** 0 means 0.2 in fell on the sample day itself; that day's total is not complete in the morning (273 samples have 0) |
| 5 | rain_prev_3d_in (rain in the previous 3 days, inches) | Numeric | 0.04 | 0.04 | Above 1,413: 56.5% with none (12,495) vs 73.5% after 0.11-0.5 in (407) | Yes (previous days only) |
| 6 | month (Jan to Dec) | Categorical (12) | not in the matrix | not in the matrix | Rest of county above 1,413: 28.6% in April (521) vs 12.0% in October (574); South Bay 95.5% in March (401) vs 68.0% in October (917) | Yes |

**Other candidates considered and not in the six:**
- within_72h_of_rain (1 = yes): correlations 0.05 and 0.05; above 1,413 70.9% within (433) vs 57.0% outside (14,210). Overlaps days_since_rain (correlation -0.19) and is built from it.
- wet_season (1 = Oct-Apr): correlations -0.01 and 0.04; rest of county 20.6% wet (2,511) vs 17.1% dry (2,814). Month carries the same information in more detail.
- rain_prev_1d_in: correlations 0.03 and 0.03; included in rain_prev_3d_in.
- Beach (station_code, 78 categories): the largest group differences of all (0% to 98.2% above 1,413), but it fixes south_bay, outlet_nearby and latitude exactly, so it cannot be used together with any of them.

## Flags

| Flag | Variables | Detail |
|---|---|---|
| **Not known at the moment of prediction** | rain_same_day_in | The sample day's rain total is not complete in the morning. Not a candidate. |
| Partly not known | days_since_rain | Uses the sample day's rain when it reaches 0.2 in (273 samples). A version counting only previous days would need a new variable, which Tyler would have to approve. |
| **Another version of the target** | result_copies_100ml, below_limit, above_limit; and each target for the other | Built from the bacteria result itself. Not candidates. |
| **Two candidates correlated above 0.8** | latitude and longitude: -0.97 | Only latitude is listed; never use both. |
| Close to the limit | south_bay and latitude: -0.76 | Under 0.8, but they carry much of the same information; using both will make each slope hard to read. |
| Cannot be combined | station_code with south_bay, outlet_nearby or latitude | Exactly determined; R would report missing (NA) slopes. |

## Tyler's choices (to fill in before any model is fitted)

| Model | Predictors chosen | For each: why I expect it to matter, and in which direction |
|---|---|---|
| Numeric target (log10 bacteria) | south_bay, outlet_nearby, days_since_rain, rain_prev_3d_in, month | See the sentences below (the same for both models) |
| Yes-or-no target (above 1,413) | south_bay, outlet_nearby, days_since_rain, rain_prev_3d_in, month | See the sentences below (the same for both models) |

Tyler's choice, 2026-12-07: "use the set" (the five predictors in both models; latitude left out).

**Expected direction for each predictor, in Tyler's words (written before any model was fitted):**

| | Predictor | Expected direction | Tyler's words (verbatim) | Recorded |
|---|---|---|---|---|
| a | south_bay = yes | higher | "higher becaue te tijuana sewage runs off there" | 2026-12-09 |
| b | outlet_nearby = yes | higher | "yes the outlet runs more ewege and bacteria into the ocean" | 2026-12-09 |
| c | days_since_rain (more days) | lower | "lower, water clears over time" | 2026-12-07 |
| d | rain_prev_3d_in (more rain) | higher | "higher, rain washes stuff in" | 2026-12-07 |
| e | month | higher in spring | "higher in spring, more rain then" | 2026-12-07 |

Note on c: days_since_rain is partly not known in the morning (273 samples with 0, see Flags). Tyler kept it in the set.

## Expected vs. estimated direction (after fitting, scripts/08_models.R)

| | Predictor | Expected | Model 1 slope (log10 units) | Model 2 slope (probability) | Same direction? |
|---|---|---|---|---|---|
| a | south_bay | higher | +1.248 (95% CI 1.218 to 1.278) | +0.606 (0.591 to 0.621) | Yes |
| b | outlet_nearby | higher | +0.023 (-0.019 to 0.065) | -0.009 (-0.030 to 0.012) | No: both ranges include 0 |
| c | days_since_rain | lower | -0.00082 per day (-0.00100 to -0.00064) | -0.00034 per day (-0.00043 to -0.00025) | Yes |
| d | rain_prev_3d_in | higher | +0.562 per inch (0.343 to 0.780) | +0.267 per inch (0.157 to 0.378) | Yes |
| e | month | higher in spring | Feb-May +0.06 to +0.11 vs Jan (only May's range excludes 0); Sep-Dec -0.14 to -0.28 | Feb-Apr +0.04 to +0.08 vs Jan; Sep-Nov -0.06 to -0.12 | Mostly |

Slopes hold the other four predictors fixed. 14,643 rows in both models.

**Tyler's first explanation for b, in his words (2026-12-09):** "the south bay effect from the tijuana sewege was too big thst the small runoff from outlets had no effect"

**Tyler's revised explanation for b, in his words (2026-12-09):** "theres not enough outlet data directly after it rains for their to be a significant descreoency. most days teh outlets are not in effect because it wasnt raining": only 84 of 1,989 outlet samples (4.2%) were taken within 3 days of 0.2 in of rain. Outside the South Bay, within 3 days of rain, 25 of 81 outlet samples (30.9%) and 27 of 70 other samples (38.6%) were above 1,413; both groups are small.
