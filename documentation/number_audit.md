# Number audit (Prompt 10.2)

Every number in the report text (report/static/sections, Tyler's words), with the file and cell it comes from. Nothing in the report was changed. Checked 2026-12-09 against the files written by run_all.R that day. "Rounded" marks where the text rounds the source value.

| Section | Sentence | Number(s) | Source file and cell | Result |
|---|---|---|---|---|
| Exec | "...avoid the ocean for 72 hours following significant rainfall." | 72 hours | County DEHQ public summary (cited, sdc_dehq_summary): "72 hours after rainfall ends" | not a data number; cited source |
| Exec | "The analysis uses 14,643 water samples ... 78 sampling stations ... May 2022 and December 2025" | 14,643; 78; May 2022; Dec 2025 | output/tables/q01_bacteria_overall.csv "Samples (n)" = 14643; documentation/codebook.md station_code "78 distinct values", sample_date "2022-05-05 to 2025-12-31" | matches |
| Exec | "79.5% of South Bay samples ... compared to 18.7%" | 79.5%; 18.7% | output/tables/q06_south_bay_vs_rest.csv "Share above 1,413 (%)": South Bay 79.5, Rest of county 18.7 | matches |
| Exec | "approximately 27-29% ... between 4 and 14 days ... compared to 15.9%" | 27-29%; 4; 14; 15.9% | output/tables/q08_days_since_by_area.csv Rest of county: 4-7 = 27.1, 8-14 = 28.6, 31+ = 15.9 | rounded: 27.1 and 28.6 given as 27-29 |
| Exec | "only 3% of samples were collected within 72 hours" | 3%; 72 | output/tables/q02_drivers_distribution.csv "Within 72 h of rain" share = 3 (433 samples) | matches |
| Exec | "correctly classified 80.2% of historical samples" | 80.2% | output/tables/model_fit_measures.csv "Share classified correctly at 0.5 (%)" = 80.2 | matches |
| 1 | "...avoid entering the ocean for 72 hours following significant rainfall" | 72 hours | County DEHQ public summary (cited) | not a data number; cited source |
| 1 (statements) | Problem statements: 1,413 DNA copies per 100 mL; May 2022 through December 2025; 0.2 inches; 72-hour; previous 1-3 days | 1,413; 0.2; 72; 1-3; dates | documentation/codebook.md exceeds_1413 ("1 = above 1,413 copies per 100 mL"), days_since_rain ("at least 0.2 inch"), rain_prev_1d_in / rain_prev_3d_in, sample_date range | definitions, not results |
| 1 (statements) | Prescriptive statement: "under 5%" | 5% | Tyler's target in documentation/proposal.md | a goal, not a data number |
| 2 | "631,235 rows and 81 columns ... 14,643 water samples across 78 sampling stations ... May 5, 2022, and December 31, 2025" | 631,235; 81; 14,643; 78; dates | documentation/wrangling_log.md step 1 (631,235 -> 14,643); documentation/data_audit.md "631,235 rows x 81 columns"; codebook station_code 78, sample_date 2022-05-05 to 2025-12-31 | matches |
| 2 | "...measured in DNA copies per 100 mL ... safety standard of 1,413 copies" | 1,413 | codebook exceeds_1413 | definition |
| 2 | "Daily rainfall records covering 1,553 days" | 1,553 | documentation/data_audit.md "1553 rows x 4 columns" (rainfall file) | matches |
| 2 | "9,318 ... South Bay shoreline and 5,325 ... rest of the county" | 9,318; 5,325 | output/tables/q06_south_bay_vs_rest.csv "Samples (n)" | matches |
| 3 | "I chose to begin the analysis in May 2022 because ... transitioned to the new testing method" | May 2022 | County testing-method comparison (cited, sdc_ddpcr_comparison); codebook sample_date minimum 2022-05-05 | cited source |
| 3 | "This reduced the dataset from 631,235 rows to 14,643." | 631,235; 14,643 | wrangling_log.md step 1: Rows before 631,235, Rows after 14,643 | matches |
| 3 | "1,639 samples recorded as 375 or less and the 21 samples with capped bacteria levels" | 1,639; 375; 21 | wrangling_log.md steps 5 (1639 flagged) and 6 (21 flagged); codebook below_limit "recorded as 375" | matches |
| 3 | "bacteria levels ranged from 0 to 4 million" | 0; 4 million | output/tables/q01_bacteria_overall.csv Minimum 0, Maximum 4000000 | matches |
| 3 | "leaving 14,643 observations with no missing values" | 14,643; no missing | wrangling_log.md steps 2-18 rows after 14,643; codebook "Share missing" 0.0% for all 22 variables | matches |
| 4.1 | "Across all 14,643 water samples, 57.4% exceeded ... median bacteria level of 2,165" | 14,643; 57.4%; 2,165 | output/tables/q01_bacteria_overall.csv Samples 14643, Share above 57.4, Median 2165 | matches |
| 4.1 | "Approximately 79.5% of South Bay samples ... only 18.7%" | 79.5%; 18.7% | output/tables/q06_south_bay_vs_rest.csv | matches |
| 4.2 | "only 22.4% of samples near outlets ... compared to 62.9%" | 22.4%; 62.9% | output/tables/q07_outlet.csv All beaches: At an outlet 22.4, Not at an outlet 62.9 | matches |
| 4.2 | "only 125 of the 9,318 samples were classified as being near an outlet" | 125; 9,318 | output/tables/q07_outlet.csv South Bay only, At an outlet: Samples 125; q06 South Bay 9318 | matches |
| 4.2 | "17.4% of outlet samples ... compared to 19.4%" | 17.4%; 19.4% | output/tables/q07_outlet.csv Rest of county only: 17.4 and 19.4 | matches |
| 4.3 | "approximately 27-29% ... between 4 and 14 days ... compared to 15.9% after at least 31 days" | 27-29%; 4; 14; 15.9%; 31 | output/tables/q08_days_since_by_area.csv Rest of county 4-7: 27.1, 8-14: 28.6, 31+: 15.9 | rounded (27.1, 28.6) |
| 4.3 | "returned to within five percentage points ... after 15-30 days ... dry-weather exceedance rate of 77.3%" | five points; 15-30; 77.3% | output/tables/q08b_return_to_dry_weather.csv: both areas "15-30"; South Bay dry-weather share 77.3 | matches |
| 4.3 | "...beyond the current 72-hour advisory" | 72 | County advisory (Section 1 citation) | not a data number |
| 4.4 | "28.2% of samples in March and 28.6% in April ... only 12.0% in October" | 28.2%; 28.6%; 12.0% | output/tables/q10a_by_month.csv Rest of county: Mar 28.2, Apr 28.6, Oct 12 | matches |
| 4.4 | "South Bay ... approximately 79-80% during both the wet and dry seasons" | 79-80% | output/tables/q10b_by_season.csv South Bay: dry 79.1, wet 79.9 | rounded |
| 4.5 | "Border Field ... between 94.6% and 98.2%, ... Tijuana Slough at 96.0% and Imperial Beach between 89.8% and 94.4%" | 94.6%; 98.2%; 96.0%; 89.8%; 94.4% | output/tables/q11_by_beach.csv IB-010 94.6, IB-020 98.2; IB-030 96; IB-060 89.8, IB-050 94.4 | matches |
| 4.5 | "Swami's had an exceedance rate of only 4.6%, while Buccaneer, Oceanside Pier, and Carlsbad had rates between approximately 6% and 8%" | 4.6%; 6%; 8% | output/tables/q11_by_beach.csv EH-410 Swami's 4.6; OC-022 Buccaneer 7.4; OC-080 Oceanside Pier 6.2; EH-460 Carlsbad State Beach 6.1 | numbers match their cells, but see "Other problems" below |
| 4.6 | "averaged only 0.5 and 0.7 samples per day ... compared to 12.3" | 0.5; 0.7; 12.3 | output/tables/q12b_sampling_by_days_since_rain.csv "Average samples per day": day 1 0.5, day 2 0.7, 31+ 12.3 | 12.3 is the 31+ dry band, which the text calls "dry weather" |
| 4.6 | "no samples were collected for at least three days following each of the five largest rainfall days" | three days; five | output/tables/q12c_samples_after_5_biggest_storms.csv: Day 1-3 = 0 for all 5 storms | matches |
| 4.7 | "correlations of 0.60 and 0.59" | 0.60; 0.59 | output/tables/q13_correlation_matrix.csv South Bay row: log10 0.6, above 1,413 0.59 | matches |
| 4.7 | "all rainfall variables had correlations below 0.10 in magnitude" | 0.10 | output/tables/q13_correlation_matrix.csv rain rows: 0.03 to 0.05, days since rain -0.09/-0.08, within 72 h 0.05, wet season -0.01/0.04 | matches |
| 4.7 | "Latitude and longitude ... -0.97, ... South Bay location and latitude ... -0.76" | -0.97; -0.76 | output/tables/q13_correlation_matrix.csv | matches |
| 5.1 | "I chose five predictors" | five | output/tables/m1_log10_bacteria_estimates.csv terms (5 predictors, month as 11 terms) | matches |
| 5.2 | "increase of 1.25 log10 units, meaning ... approximately 18 times higher" | 1.25; 18 times | output/tables/m1_log10_bacteria_estimates.csv south_bay estimate 1.248; 10^1.248 = 17.7 | rounded (1.248; 17.7) |
| 5.2 | "increase of 0.56 log10 units, or approximately 3.6 times" | 0.56; 3.6 | output/tables/m1_log10_bacteria_estimates.csv rain_prev_3d_in 0.5617; 10^0.5617 = 3.65 | rounded |
| 5.2 | "decrease of 0.0008 log10 units ... approximately a 0.2% decrease ... per day" | 0.0008; 0.2% | output/tables/m1_log10_bacteria_estimates.csv days_since_rain -0.0008199; 1 - 10^-0.00082 = 0.19% | rounded |
| 5.2 | "R-squared of 0.38 ... approximately 38% of the variation" | 0.38; 38% | output/tables/model_fit_measures.csv Model 1 R-squared 0.3819 | rounded |
| 5.2 | "RMSE of 0.78 log10 units ... approximately a factor of six" | 0.78; six | output/tables/model_fit_measures.csv RMSE 0.779; 10^0.779 = 6.0 | rounded |
| 5.3 | "South Bay beaches are 60.6 percentage points more likely" | 60.6 | output/tables/m2_exceeds_1413_estimates.csv south_bay 0.6063 | rounded |
| 5.3 | "each additional inch ... 26.7 percentage point increase" | 26.7 | output/tables/m2_exceeds_1413_estimates.csv rain_prev_3d_in 0.2672 | rounded |
| 5.3 | "correctly classified 80.2% ... cutoff of 0.5, compared to 57.4%" | 80.2%; 0.5; 57.4% | output/tables/model_fit_measures.csv (80.2; 57.4); m2_confusion_table.csv (7,417 + 4,324 = 11,741 of 14,643) | matches |
| 5.3 | "R-squared values of 0.38 for Model 1 and 0.37 for Model 2" | 0.38; 0.37 | output/tables/model_fit_measures.csv 0.3819 and 0.3681 | rounded |
| 5.3 | "16 predictions, or approximately 0.1% ... exceeded one, while none fell below zero" | 16; 0.1%; none | output/tables/model_fit_measures.csv Predictions above 1 = 16, Share outside 0-1 = 0.1, Predictions below 0 = 0 | matches |
| 5.4 | "two days after half an inch ... in April ... 1,605 DNA copies ... 41.6% chance ... only five similar samples" | 2; 0.5; 1,605; 41.6%; five | output/tables/scenario_predictions.csv case 1: days 2, rain 0.5, Apr, 1605, 0.416, similar 5 | matches |
| 5.4 | "after 30 dry days in October ... 362 copies ... 11.0% chance" | 30; 362; 11.0% | output/tables/scenario_predictions.csv case 2: 30, Oct, 362, 0.11 | matches |
| 5.4 | "South Bay beach after 112 dry days in July ... 9,400 copies and a 77.8% chance" | 112; 9,400; 77.8% | output/tables/scenario_predictions.csv case 3: 112, Jul, 9400, 0.778 | matches |
| 6 | "remained elevated between 4 and 14 days after rainfall" | 4; 14 | output/tables/q08_days_since_by_area.csv Rest of county bands 4-7 and 8-14 | matches |
| 6 | "approximately 79.5% of all samples and 77.3% of samples during extended dry periods" | 79.5%; 77.3% | output/tables/q06 South Bay 79.5; q08 South Bay 31+ 77.3 | matches |
| 6 | "correctly identified approximately 80% of historical samples" | 80% | output/tables/model_fit_measures.csv 80.2 | rounded |
| 6 | "Only 3% of the samples ... within the current 72-hour advisory period" | 3%; 72 | output/tables/q02_drivers_distribution.csv Within 72 h share 3 (433) | matches |
| 7 | "between May 2022 and December 2025" | dates | codebook sample_date 2022-05-05 to 2025-12-31 | matches |
| 7 | "Only 433 samples were collected within 72 hours" | 433 | output/tables/q02_drivers_distribution.csv / q05_72h_window.csv Within 72 h: 433 | matches |
| 7 | "1,639 samples ... 375 copies or less, while 21 samples had capped" | 1,639; 375; 21 | output/tables/q01_bacteria_overall.csv (1639; 21); wrangling_log.md steps 5-6 | matches |
| 8 | "In BUAN 381 ... water samples collected in 2026" | 381; 2026 | course name; a future year | not a data number |
| 8 | "...below 5%" | 5% | documentation/proposal.md prescriptive statement | a goal, not a data number |

## Numbers that do not match their source

None.

## Numbers with no source

None. Five numbers are not data results and come from elsewhere: the 72-hour advisory (County page, cited), May 2022 as the start of ddPCR (County page, cited), the 5% goal (Tyler's prescriptive statement), the 0.2-inch rain threshold and 1,413 standard (definitions in the codebook), and "BUAN 381 ... 2026" (course and future year).

## Other problem found (numbers match, but the comparison may mislead)

Section 4.5: "In comparison, Swami's had an exceedance rate of only 4.6%, while Buccaneer, Oceanside Pier, and Carlsbad had rates between approximately 6% and 8%." Each number matches its cell, but these are not the lowest beaches. Among the 55 beaches with 30 or more samples (output/tables/q11_by_beach.csv), the lowest are Del Mar north of the San Dieguito River outlet (EH-395, 0 of 53 samples, 0%), Carlsbad City Beach (EH-475, 0 of 53, 0%) and Powerhouse Park (EH-360, 4.0% of 175); Swami's ties with Harbor Beach (OC-110) at 4.6%. Figure 4 shows these beaches, so the text and the figure disagree on which beaches are best. "Carlsbad" also covers several stations (6.1%, 8.6%, 9.7% and 0%). The error started in the numbers Claude attached to Tyler's "What I found" for sub-question 11 (documentation/eda_plan.md), which called Swami's the lowest; Tyler's report sentence followed it.

**Resolved 2026-12-09:** Tyler rewrote the Section 4.5 sentence: "In comparison, Del Mar, north of the San Dieguito River outlet, and Carlsbad City Beach had the lowest exceedance rates, with none of their 53 samples at each location exceeding the safety standard, followed by Powerhouse Park at 4.0% and Swami's and Harbor Beach at 4.6%." Checked against output/tables/q11_by_beach.csv: EH-395 0 of 53 (0%), EH-475 0 of 53 (0%), EH-360 4.0% (175), EH-410 and OC-110 4.6%. Matches.
