# Prompt 8.5: check of Tyler's reading of the models

Estimates from output/tables/m1_log10_bacteria_estimates.csv, output/tables/m2_exceeds_1413_estimates.csv
and output/tables/model_fit_summary.md (14,643 rows). Problems only; Tyler's sentences are not rewritten.

## Tyler's sentences (verbatim, 2026-12-09; blanks from the prompt shown in brackets)

1. [South Bay beaches are ___ likely to be above 1,413] "more"
2. [Each inch of rain ___] "has the chance to add 26.7 points"
3. [Each extra dry day ___] "removes this amount of bacteria"
4. [The model ___] "is 80% close"

## Problems found

| # | Estimate it depends on | Problem |
|---|---|---|
| 1 | south_bay, Model 2: +0.6063 (60.6 percentage points) | No size and no unit: does not say by how much (60.6 percentage points). Missing "holding the other predictors fixed". |
| 2 | rain_prev_3d_in, Model 2: +0.2672 per inch (26.7 percentage points) | Unit is right (points), but "per inch of rain in the previous 3 days" and "of probability of being above 1,413" are missing. "Add" reads as a cause; the slope is an association. Missing "holding the other predictors fixed". |
| 3 | days_since_rain, Model 1: -0.00082 per day, in log10 units of copies per 100 mL | Wrong unit: the slope is in log10 units, not an amount of bacteria. "This amount" gives no number. "Removes" reads as a cause. Missing "holding the other predictors fixed". |
| 4 | Model 2 at the 0.5 cutoff: 80.2% classified correctly (11,741 of 14,643) vs 57.4% by always guessing "above"; R-squared 0.37 (Model 2), 0.38 (Model 1) | 80.2% is the share of samples put in the right yes/no group, not how "close" predictions are. No comparison with the 57.4% baseline. Says nothing about Model 1. Measured on the same rows the models were fitted on (no split), so it does not show how well the models would do on new days. |

## Revision 1 (verbatim, 2026-12-09)

1. "60.6 percentage points"
2. "holding the other predictors fixed when theres more inches of rain the bacteria goes up 26.7 percentage points"
3. "holding the other predictors fixed (i need more clairfication on 3)"
4. "same with 4"

| # | Estimate | Problem |
|---|---|---|
| 1 | south_bay, Model 2: +0.6063 | Unit now right. Read with the first version ("more"), it still lacks "holding the other predictors fixed" and what the points are of (chance of being above 1,413). |
| 2 | rain_prev_3d_in, Model 2: +0.2672 per inch | Units and "holding fixed" now right. The 26.7 points are a change in the probability of being above 1,413, not in "the bacteria". The slope is per one inch of rain in the previous 3 days, not for "more inches". |
| 3, 4 | (as above) | Tyler asked for an explanation before writing; explained in chat, sentences pending. |

## Revision 2 (verbatim, 2026-12-09): final

1. "Holding the other predictors fixed, South Bay beaches are 60.6 percentage points more likely to exceed the safety standard of 1,413 DNA copies per 100 mL than beaches outside the South Bay."
2. "Holding the other predictors fixed, each additional inch of rain in the previous three days is associated with a 26.7 percentage point increase in the probability of exceeding the safety standard."
3. "Holding the other predictors fixed, each additional day since rainfall is associated with a decrease of 0.0008 log10 units in predicted bacteria levels, which is approximately a 0.2% decrease in bacteria levels per day."
4. "Overall, Model 2 correctly classified 80.2% of samples compared to 57.4% by always predicting above the safety standard, while the R² values of 0.38 and 0.37 show that much of the variation remains unexplained. However, both models were evaluated using the same data they were trained on, so they may not perform as well on new samples."

| # | Estimate | Problems |
|---|---|---|
| 1 | south_bay, Model 2: +0.6063 | None. |
| 2 | rain_prev_3d_in, Model 2: +0.2672 per inch | None. (Rain in the previous 3 days ranges only 0 to 1.11 in, so one inch spans almost the whole range seen.) |
| 3 | days_since_rain, Model 1: -0.00082 per day; 10^-0.00082 = 0.998 | None. (Strictly the target is log10 of copies + 1; the difference is negligible at these levels.) |
| 4 | 80.2% (11,741 of 14,643) at the 0.5 cutoff; 57.4%; R-squared 0.3819 (Model 1), 0.3681 (Model 2) | None. Optional precision: say 0.38 is Model 1 and 0.37 Model 2, and that 80.2% uses the 0.5 cutoff. |
