# 08_models.R
# Prompts 8.2 and 8.3: the two linear regressions chosen in documentation/model_plan.md.
#   Model 1 (numeric target): log10_bacteria = log10(enterococcus copies per 100 mL + 1)
#   Model 2 (yes-or-no target, linear probability model): exceeds_1413, 1 = above 1,413 copies per 100 mL, 0 = not
# Predictors (Tyler's choice, the same for both): south_bay, outlet_nearby, days_since_rain, rain_prev_3d_in, month
# Ordinary linear regression (lm) on ALL rows of data/processed. No split, no added or dropped
# predictors, no transformations beyond those already in the processed data. Nothing is interpreted here.
# Saves estimates and fit summaries in output/tables, figures in output/figures,
# and a full report in scratch/08_models_report.txt.
# Run from the project folder:  source("scripts/08_models.R")

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(ggplot2)
})
source("scripts/06_figure_style.R")
options(readr.show_progress = FALSE)

dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
dir.create("scratch", showWarnings = FALSE)
sink("scratch/08_models_report.txt", split = TRUE)

d <- read_csv("data/processed/beach_samples_clean.csv",
              col_types = cols(sample_datetime = col_character(), .default = col_guess()),
              show_col_types = FALSE, progress = FALSE)

# month as a category; January is the category the other months are compared with
d <- d |> mutate(month = factor(month, levels = month.abb))
stopifnot(!any(is.na(d$month)))

PREDICTORS <- c("south_bay", "outlet_nearby", "days_since_rain", "rain_prev_3d_in", "month")
LABELS <- c(
  "(Intercept)"     = "Intercept (January, not South Bay, not at an outlet, 0 days since rain, 0 in of rain)",
  "south_bay"       = "South Bay shoreline (1 = yes)",
  "outlet_nearby"   = "At an outlet (1 = yes)",
  "days_since_rain" = "Days since 0.2 in of rain (days)",
  "rain_prev_3d_in" = "Rain in the previous 3 days (inches)",
  setNames(paste0("Month: ", month.abb[-1], " (compared with Jan)"), paste0("month", month.abb[-1])))

cat("==========  Rows and missing values  ==========\n")
cat("Rows in data/processed/beach_samples_clean.csv:", format(nrow(d), big.mark = ","), "\n")
miss <- sapply(d[c("log10_bacteria", "exceeds_1413", PREDICTORS)], function(x) sum(is.na(x)))
print(miss)
cat("Rows left out for missing values: ", sum(!complete.cases(d[c("log10_bacteria", "exceeds_1413", PREDICTORS)])),
    "\n(lm drops a row with any missing value; the count above shows which variable would cause it)\n")
cat("Category compared with for each categorical predictor:\n",
    "  south_bay: 0 = rest of county\n   outlet_nearby: 0 = not at an outlet\n   month: January\n")

# ---------- helpers ----------
estimates_table <- function(m) {
  s <- summary(m)$coefficients
  ci <- confint(m)
  tibble(term = rownames(s), label = unname(LABELS[rownames(s)]),
         estimate = s[, 1], std_error = s[, 2], t_value = s[, 3], p_value = s[, 4],
         ci95_low = ci[, 1], ci95_high = ci[, 2])
}
equation_text <- function(m, target) {
  b <- coef(m)
  terms <- names(b)[-1]
  rhs <- paste0(sprintf("%.4f", b[1]),
                paste0(ifelse(b[-1] < 0, " - ", " + "), sprintf("%.4f", abs(b[-1])), " x ", terms, collapse = ""))
  paste0(target, " = ", rhs,
         "\n  (month terms are 1 for that month and 0 otherwise; January has none of them)")
}
show_rows <- function(m, rows, target) {
  b <- coef(m)
  X <- model.matrix(m)[rows, , drop = FALSE]
  for (i in seq_along(rows)) {
    r <- rows[i]
    cat("\n--- Row", r, ":", d$station_code[r], format(d$sample_date[r]), "---\n")
    print(as.data.frame(d[r, PREDICTORS]), row.names = FALSE)
    used <- X[i, ] != 0
    parts <- b[used] * X[i, used]
    for (k in names(parts))
      cat(sprintf("  %-18s %9.4f x %-8s = %9.4f\n", k, b[k], format(X[i, k]), parts[k]))
    cat(sprintf("  Sum = predicted %s: %.4f   (fitted() gives %.4f)\n", target, sum(parts), fitted(m)[r]))
    cat(sprintf("  Actual %s: %s\n", target, format(d[[target]][r], digits = 6)))
  }
}
# three fixed, easy-to-find rows: first South Bay sample, first rest-of-county outlet sample,
# first rest-of-county sample with rain in the previous 3 days
CHECK_ROWS <- c(which(d$south_bay == 1)[1],
                which(d$south_bay == 0 & d$outlet_nearby == 1)[1],
                which(d$south_bay == 0 & d$rain_prev_3d_in > 0)[1])
FORMULA_RHS <- "south_bay + outlet_nearby + days_since_rain + rain_prev_3d_in + month"

# =====================================================================
# Prompt 8.2  Model 1: numeric target
# =====================================================================
m1 <- lm(as.formula(paste("log10_bacteria ~", FORMULA_RHS)), data = d)
e1 <- estimates_table(m1)
write_csv(e1, "output/tables/m1_log10_bacteria_estimates.csv")
n1 <- nobs(m1)
r2_1 <- summary(m1)$r.squared
rmse_1 <- sqrt(mean(residuals(m1)^2))
eq1 <- equation_text(m1, "predicted log10_bacteria")

cat("\n\n==========  Prompt 8.2  Model 1: log10_bacteria  ==========\n")
print(as.data.frame(e1 |> mutate(across(where(is.numeric), ~ signif(.x, 4)))), row.names = FALSE)
cat("\nFitted equation:\n", eq1, "\n", sep = "")
cat(sprintf("\nRows used: %s   R-squared: %.4f   RMSE: %.4f log10 units (log10 of copies per 100 mL + 1)\n",
            format(n1, big.mark = ","), r2_1, rmse_1))
cat("\nVerify: three rows worked out from the fitted equation\n")
show_rows(m1, CHECK_ROWS, "log10_bacteria")

p1 <- ggplot(tibble(pred = fitted(m1), actual = d$log10_bacteria), aes(pred, actual)) +
  geom_point(alpha = 0.12, size = 0.7, color = PAL$area[["Rest of county"]]) +
  geom_abline(slope = 1, intercept = 0, color = STANDARD_LINE, linetype = "dashed") +
  coord_cartesian(xlim = c(0, 7), ylim = c(0, 7)) +
  labs(title = "Model 1: predicted against actual bacteria level",
       subtitle = sprintf("log10 copies per 100 mL; dashed line = perfect prediction;\n%s samples, R-squared %.2f",
                          format(n1, big.mark = ","), r2_1),
       x = "Predicted (log10 copies per 100 mL)", y = "Actual (log10 copies per 100 mL)", caption = CAPTION_SOURCE)
save_fig(p1, "fig14_m1_predicted_vs_actual", height = 6)

p2 <- ggplot(tibble(pred = fitted(m1), err = residuals(m1)), aes(pred, err)) +
  geom_point(alpha = 0.12, size = 0.7, color = PAL$area[["Rest of county"]]) +
  geom_hline(yintercept = 0, color = STANDARD_LINE, linetype = "dashed") +
  labs(title = "Model 1: prediction errors against predicted values",
       subtitle = sprintf("Error = actual minus predicted (log10 units); RMSE %.2f; %s samples",
                          rmse_1, format(n1, big.mark = ",")),
       x = "Predicted (log10 copies per 100 mL)", y = "Prediction error (log10 units)", caption = CAPTION_SOURCE)
save_fig(p2, "fig15_m1_errors_vs_predicted", height = 4.5)

# =====================================================================
# Prompt 8.3  Model 2: linear probability model
# =====================================================================
# exceeds_1413 was created in scripts/03_clean_data.R (step 11) as 1 if result_copies_100ml > 1,413, else 0;
# its coding is recorded in documentation/codebook.md. Checked here, not recreated.
stopifnot(all(d$exceeds_1413 == as.integer(d$result_copies_100ml > 1413)))

m2 <- lm(as.formula(paste("exceeds_1413 ~", FORMULA_RHS)), data = d)
e2 <- estimates_table(m2)
write_csv(e2, "output/tables/m2_exceeds_1413_estimates.csv")
n2 <- nobs(m2)
r2_2 <- summary(m2)$r.squared
prob <- fitted(m2)                      # not trimmed, rounded or capped
eq2 <- equation_text(m2, "predicted probability above 1,413")
below0 <- sum(prob < 0); above1 <- sum(prob > 1)
pred_yes <- as.integer(prob >= 0.5)
conf <- table(Predicted = factor(ifelse(pred_yes == 1, "Above 1,413", "At or below"), levels = c("Above 1,413", "At or below")),
              Actual = factor(ifelse(d$exceeds_1413 == 1, "Above 1,413", "At or below"), levels = c("Above 1,413", "At or below")))
accuracy <- mean(pred_yes == d$exceeds_1413)
share_yes <- mean(d$exceeds_1413)
majority <- max(share_yes, 1 - share_yes)

cat("\n\n==========  Prompt 8.3  Model 2: exceeds_1413 (linear probability model)  ==========\n")
print(as.data.frame(e2 |> mutate(across(where(is.numeric), ~ signif(.x, 4)))), row.names = FALSE)
cat("\nFitted equation:\n", eq2, "\n", sep = "")
cat(sprintf("\nRows used: %s   R-squared: %.4f\n", format(n2, big.mark = ","), r2_2))
cat(sprintf("Smallest predicted probability: %.4f   Largest: %.4f\n", min(prob), max(prob)))
cat(sprintf("Below 0: %d (%.1f%%)   Above 1: %d (%.1f%%)   Outside 0-1 in total: %d (%.1f%%) of %s\n",
            below0, 100 * below0 / n2, above1, 100 * above1 / n2, below0 + above1,
            100 * (below0 + above1) / n2, format(n2, big.mark = ",")))
cat("\nPredicted (0.5 or more = above 1,413) against actual:\n"); print(addmargins(conf))
cat(sprintf("\nShare classified correctly: %.1f%% (%s of %s)\n", 100 * accuracy,
            format(sum(pred_yes == d$exceeds_1413), big.mark = ","), format(n2, big.mark = ",")))
cat(sprintf("Share correct by always guessing the more common category (%s): %.1f%%\n",
            ifelse(share_yes >= 0.5, "above 1,413", "at or below"), 100 * majority))
cat(sprintf("\nVerify: share of yes rows %.4f (%s of %s) vs average predicted probability %.4f\n",
            share_yes, format(sum(d$exceeds_1413), big.mark = ","), format(n2, big.mark = ","), mean(prob)))
stopifnot(abs(share_yes - mean(prob)) < 1e-8)
cat("\nThree rows worked out from the fitted equation\n")
show_rows(m2, CHECK_ROWS, "exceeds_1413")

p3 <- ggplot(tibble(prob = prob, actual = factor(ifelse(d$exceeds_1413 == 1, "Above 1,413", "At or below 1,413"),
                                                 levels = names(PAL$exceeds))),
             aes(prob, fill = actual)) +
  geom_histogram(binwidth = 0.025, boundary = 0, color = "white", linewidth = 0.2) +
  geom_vline(xintercept = 0.5, color = STANDARD_LINE, linetype = "dashed") +
  geom_vline(xintercept = c(0, 1), color = "#888888", linetype = "dotted") +
  facet_wrap(~ actual, ncol = 1, scales = "free_y") +
  scale_fill_manual(values = PAL$exceeds, guide = "none") +
  labs(title = "Model 2: predicted probability of being above 1,413",
       subtitle = sprintf("Split by the actual result; dashed = 0.5 cutoff;\ndotted = 0 and 1; %s samples",
                          format(n2, big.mark = ",")),
       x = "Predicted probability (not capped)", y = "Samples", caption = CAPTION_SOURCE)
save_fig(p3, "fig16_m2_probability_by_actual", height = 5.5)

# ---------- tables the report reads (scripts/10_report_tables.R) ----------
write_csv(tibble(predicted = c("Above 1,413", "At or below 1,413"),
                 actual_above = c(conf[1, 1], conf[2, 1]), actual_at_or_below = c(conf[1, 2], conf[2, 2]),
                 total = c(sum(conf[1, ]), sum(conf[2, ]))),
          "output/tables/m2_confusion_table.csv")
write_csv(tibble(
  model = c(rep("Model 1: log10 bacteria", 3), rep("Model 2: above 1,413 (LPM)", 9)),
  measure = c("Rows used", "R-squared", "RMSE (log10 units)",
              "Rows used", "R-squared", "Smallest predicted probability", "Largest predicted probability",
              "Predictions below 0", "Predictions above 1", "Share outside 0-1 (%)",
              "Share classified correctly at 0.5 (%)", "Share correct by always guessing above (%)"),
  value = c(n1, round(r2_1, 4), round(rmse_1, 4),
            n2, round(r2_2, 4), round(min(prob), 4), round(max(prob), 4),
            below0, above1, round(100 * (below0 + above1) / n2, 1),
            round(100 * accuracy, 1), round(100 * majority, 1))),
  "output/tables/model_fit_measures.csv")

# ---------- fit summary for the report ----------
writeLines(c(
  "# Model fit summary (written by scripts/08_models.R)", "",
  "Predictors in both models: south_bay, outlet_nearby, days_since_rain, rain_prev_3d_in, month (compared with January).",
  sprintf("Rows used: %s of %s; rows left out for missing values: %d.", format(n1, big.mark = ","),
          format(nrow(d), big.mark = ","), nrow(d) - n1), "",
  "## Model 1: log10_bacteria", "", "```", eq1, "```", "",
  sprintf("R-squared %.4f; RMSE %.4f log10 units; %s rows.", r2_1, rmse_1, format(n1, big.mark = ",")), "",
  "## Model 2: exceeds_1413 (linear probability model)", "", "```", eq2, "```", "",
  sprintf("R-squared %.4f; predicted probability from %.4f to %.4f; %d below 0 and %d above 1 (%.1f%% of %s).",
          r2_2, min(prob), max(prob), below0, above1, 100 * (below0 + above1) / n2, format(n2, big.mark = ",")),
  sprintf("Cutoff 0.5: %.1f%% classified correctly vs %.1f%% by always guessing the more common category.",
          100 * accuracy, 100 * majority),
  sprintf("Predicted above & actually above: %d; predicted above & actually at or below: %d; predicted at or below & actually above: %d; predicted at or below & actually at or below: %d.",
          conf[1, 1], conf[1, 2], conf[2, 1], conf[2, 2])),
  "output/tables/model_fit_summary.md")

sink()
cat("\nDone. Report: scratch/08_models_report.txt\n")
