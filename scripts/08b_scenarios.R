# 08b_scenarios.R
# Prompt 8.4: predictions from both models for three cases the beach-program manager would ask about
# (chosen by Tyler, 2026-12-09: "use these"; case 3 changed from 30 to 112 days, the median for South Bay July samples). Refits the same two models as scripts/08_models.R
# on all rows; predictions are not adjusted. Saves output/tables/scenario_predictions.csv
# and a report in scratch/08b_scenarios_report.txt.
# Run from the project folder:  source("scripts/08b_scenarios.R")

suppressPackageStartupMessages({ library(readr); library(dplyr) })
options(readr.show_progress = FALSE)
dir.create("scratch", showWarnings = FALSE)
sink("scratch/08b_scenarios_report.txt", split = TRUE)

d <- read_csv("data/processed/beach_samples_clean.csv",
              col_types = cols(sample_datetime = col_character(), .default = col_guess()),
              show_col_types = FALSE, progress = FALSE) |>
  mutate(month = factor(month, levels = month.abb))
RHS <- "south_bay + outlet_nearby + days_since_rain + rain_prev_3d_in + month"
m1 <- lm(as.formula(paste("log10_bacteria ~", RHS)), data = d)
m2 <- lm(as.formula(paste("exceeds_1413 ~", RHS)), data = d)

cases <- tibble(
  case = c("1. Spring storm, regular beach", "2. Dry fall day, regular beach", "3. Summer day in the South Bay"),
  south_bay = c(0, 0, 1), outlet_nearby = c(0, 0, 0),
  days_since_rain = c(2, 30, 112), rain_prev_3d_in = c(0.5, 0, 0),
  month = factor(c("Apr", "Oct", "Jul"), levels = month.abb))

# ---------- range check: is each value inside what the data contain? ----------
num <- c("days_since_rain", "rain_prev_3d_in")
rng <- sapply(num, function(v) range(d[[v]]))
cat("Range in the data (14,643 rows):\n"); print(rng)
flag <- sapply(seq_len(nrow(cases)), function(i) {
  out <- num[cases[i, num] < rng[1, num] | cases[i, num] > rng[2, num]]
  if (length(out)) paste("OUTSIDE DATA RANGE:", paste(out, collapse = ", ")) else "all values inside the data range"
})
# how many real samples resemble each case (same area, outlet and month; days and rain bands)
similar <- sapply(seq_len(nrow(cases)), function(i) {
  c0 <- cases[i, ]
  sum(d$south_bay == c0$south_bay & d$outlet_nearby == c0$outlet_nearby & d$month == c0$month &
      abs(d$days_since_rain - c0$days_since_rain) <= ifelse(c0$days_since_rain <= 3, 1, 10) &
      abs(d$rain_prev_3d_in - c0$rain_prev_3d_in) <= ifelse(c0$rain_prev_3d_in > 0, 0.25, 0))
})

pred_log <- predict(m1, newdata = cases)
pred_prob <- predict(m2, newdata = cases)
out <- cases |> mutate(
  month = as.character(month),
  predicted_log10_bacteria = round(pred_log, 3),
  predicted_copies_per_100ml = round(10^pred_log - 1),
  predicted_probability_above_1413 = round(pred_prob, 3),
  range_check = flag,
  similar_samples_in_data = similar)
write_csv(out, "output/tables/scenario_predictions.csv")
cat("\n==========  Prompt 8.4  Scenario predictions  ==========\n")
print(as.data.frame(out), row.names = FALSE)
cat("\nsimilar_samples_in_data: same area, outlet and month; days since rain within 1 day (cases with <= 3 days)",
    "\nor within 10 days; rain in previous 3 days within 0.25 in when the case has rain, exactly 0 otherwise.\n")
cat("predicted_copies_per_100ml = 10^(predicted log10) - 1, undoing the log10(copies + 1) transformation.\n")

# ---------- Verify: arithmetic for case 1 ----------
show <- function(m, label) {
  b <- coef(m); X <- model.matrix(delete.response(terms(m)), cases)[1, ]
  parts <- b * X; parts <- parts[X != 0]
  cat("\n", label, " for case 1:\n", sep = "")
  for (k in names(parts)) cat(sprintf("  %-18s %9.5f x %-5s = %9.5f\n", k, b[k], format(X[k]), parts[k]))
  cat(sprintf("  Sum = %.4f\n", sum(parts)))
}
cat("\n==========  Verify: case 1 worked out from the fitted equations  ==========")
show(m1, "Model 1, predicted log10 bacteria")
cat(sprintf("  10^%.4f - 1 = %.0f copies per 100 mL\n", pred_log[1], 10^pred_log[1] - 1))
show(m2, "Model 2, predicted probability above 1,413")
sink()
cat("\nDone. Table: output/tables/scenario_predictions.csv\n")
