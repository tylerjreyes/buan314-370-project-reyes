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
