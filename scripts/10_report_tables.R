# 10_report_tables.R
# Part 10: build the report's tables, equations and figure copies from the project's own output files,
# so that no number in a table is typed by hand.
# Reads output/tables (model estimates, fit measures, classification table, scenarios),
# documentation/codebook.md and documentation/wrangling_log.md, and output/figures (PDF).
# Writes report/static/tables/*.tex and copies the figures the report uses into report/static/figures.
# Run from the project folder:  source("scripts/10_report_tables.R")

suppressPackageStartupMessages({ library(readr); library(dplyr) })
options(readr.show_progress = FALSE)
TAB <- "report/static/tables"; FIG <- "report/static/figures"
dir.create(TAB, showWarnings = FALSE, recursive = TRUE)
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

# ---------- helpers ----------
tex <- function(x) {                       # escape text for LaTeX
  x <- as.character(x)
  stopifnot(!any(grepl("\\", x, fixed = TRUE)))   # no backslashes expected in the source text
  for (ch in c("&", "%", "$", "#", "_", "{", "}")) x <- gsub(ch, paste0("\\", ch), x, fixed = TRUE)
  x <- gsub("~", "\\textasciitilde{}", x, fixed = TRUE)
  x <- gsub("^", "\\textasciicircum{}", x, fixed = TRUE)
  x <- gsub("<=", "$\\le$", x, fixed = TRUE)
  x <- gsub(">=", "$\\ge$", x, fixed = TRUE)
  x <- gsub("<", "\\textless{}", x, fixed = TRUE)
  x <- gsub(">", "\\textgreater{}", x, fixed = TRUE)
  x
}
tt <- function(x) paste0("\\texttt{", gsub("\\_", "\\_\\allowbreak{}", tex(x), fixed = TRUE), "}")   # variable names that may break after _
num <- function(x, d) formatC(x, format = "f", digits = d, big.mark = ",")
read_md_table <- function(path) {          # first markdown table in a file
  l <- readLines(path, warn = FALSE)
  l <- l[grepl("^\\|", l)]
  l <- l[!grepl("^\\|\\s*-", l)]           # drop the |---| line
  cells <- lapply(strsplit(sub("^\\|", "", sub("\\|\\s*$", "", l)), "|", fixed = TRUE), trimws)
  df <- as.data.frame(do.call(rbind, cells[-1]), stringsAsFactors = FALSE)
  names(df) <- cells[[1]]
  df
}
write_tex <- function(lines, file) { writeLines(lines, file.path(TAB, file)); cat("Wrote", file.path(TAB, file), "\n") }
row_tex <- function(...) paste0(paste(..., sep = " & "), " \\\\")

# ---------- Table: key variables (from the codebook) ----------
cb <- read_md_table("documentation/codebook.md")
key <- c("log10_bacteria", "exceeds_1413", "result_copies_100ml", "south_bay", "outlet_nearby",
         "days_since_rain", "rain_prev_3d_in", "month")
k <- cb[match(key, cb$Name), ]
stopifnot(!any(is.na(k$Name)))
write_tex(c(
  "\\begin{table}[htbp]\\centering\\small",
  "\\caption{Key variables (from the codebook, Appendix~\\ref{app:codebook}). One row is one water sample; 14,643 rows.}",
  "\\label{tab:keyvars}",
  "\\begin{tabular}{>{\\raggedright\\arraybackslash}p{3.1cm}>{\\raggedright\\arraybackslash}p{4.7cm}>{\\raggedright\\arraybackslash}p{3.4cm}>{\\raggedright\\arraybackslash}p{3.2cm}}",
  "\\toprule", row_tex("Variable", "Meaning", "Units", "Values or range"), "\\midrule",
  vapply(seq_len(nrow(k)), function(i) row_tex(tt(k$Name[i]), tex(k$Label[i]),
                                               tex(k$Units[i]), tex(k$`Allowed values or range`[i])), ""),
  "\\bottomrule", "\\end{tabular}", "\\end{table}"), "key_variables.tex")

# ---------- Model estimates: both models side by side ----------
e1 <- read_csv("output/tables/m1_log10_bacteria_estimates.csv", show_col_types = FALSE)
e2 <- read_csv("output/tables/m2_exceeds_1413_estimates.csv", show_col_types = FALSE)
stopifnot(identical(e1$term, e2$term))
LAB <- c("(Intercept)" = "Intercept", south_bay = "South Bay shoreline (1 = yes)", outlet_nearby = "At an outlet (1 = yes)",
         days_since_rain = "Days since 0.2 in of rain", rain_prev_3d_in = "Rain in previous 3 days (in)")
lab <- ifelse(e1$term %in% names(LAB), LAB[e1$term], paste0("Month: ", sub("^month", "", e1$term)))
cell <- function(est, lo, hi, d) paste0(num(est, d), " {\\footnotesize[", num(lo, d), ", ", num(hi, d), "]}")
dig <- function(x) ifelse(abs(x) < 0.01, 5, 3)
write_tex(c(
  "\\begin{table}[htbp]\\centering\\small",
  "\\caption{Estimated slopes of both models, with 95\\% confidence intervals in brackets. Model~1: change in log$_{10}$ bacteria; Model~2: change in the probability of being above 1,413 (multiply by 100 for percentage points). Each holds the other predictors fixed. Months are compared with January. 14,643 rows in each model.}",
  "\\label{tab:estimates}",
  "\\begin{tabular}{lrr}", "\\toprule",
  row_tex("Predictor", "Model 1: log$_{10}$ bacteria", "Model 2: probability above 1,413"), "\\midrule",
  vapply(seq_len(nrow(e1)), function(i) row_tex(tex(lab[i]),
         cell(e1$estimate[i], e1$ci95_low[i], e1$ci95_high[i], dig(e1$estimate[i])),
         cell(e2$estimate[i], e2$ci95_low[i], e2$ci95_high[i], dig(e2$estimate[i]))), ""),
  "\\bottomrule", "\\end{tabular}", "\\end{table}"), "model_estimates.tex")

# ---------- Fitted equations ----------
SYM <- c("(Intercept)" = "", south_bay = "\\mathit{SouthBay}", outlet_nearby = "\\mathit{Outlet}",
         days_since_rain = "\\mathit{DaysSinceRain}", rain_prev_3d_in = "\\mathit{Rain3d}")
sym <- function(t) ifelse(t %in% names(SYM), SYM[t], paste0("\\mathit{", sub("^month", "", t), "}"))
eq_lines <- function(e, lhs, label) {
  b <- e$estimate; t <- e$term
  terms <- vapply(seq_along(b)[-1], function(i)
    paste0(ifelse(b[i] < 0, "- ", "+ "), formatC(abs(b[i]), digits = 3, format = "fg"), "\\,", sym(t[i])), "")
  chunks <- split(terms, ceiling(seq_along(terms) / 3))
  body <- paste0(c(paste0(lhs, " ={}& ", formatC(b[1], digits = 3, format = "fg"), " ", paste(chunks[[1]], collapse = " ")),
                   vapply(chunks[-1], function(ch) paste0("& ", paste(ch, collapse = " ")), "")),
                 collapse = " \\\\\n")
  c(paste0("\\begin{equation}\\label{", label, "}"), "\\begin{split}", body, "\\end{split}", "\\end{equation}")
}
write_tex(c(eq_lines(e1, "\\widehat{\\log_{10}(B+1)}", "eq:m1")), "equation_m1.tex")
write_tex(c(eq_lines(e2, "\\widehat{P}(B > 1{,}413)", "eq:m2")), "equation_m2.tex")
write_tex(c(
  "\\noindent where $B$ is enterococcus in DNA copies per 100~mL; $\\mathit{SouthBay}$ and $\\mathit{Outlet}$ are 1 for yes and 0 for no;",
  "$\\mathit{DaysSinceRain}$ is days since the last day with at least 0.2~inch of rain; $\\mathit{Rain3d}$ is inches of rain over the previous 3 days;",
  "and each month term ($\\mathit{Feb}$ to $\\mathit{Dec}$) is 1 in that month and 0 otherwise, so January is the comparison month.",
  "Coefficients are rounded to three significant digits (full values in Table~\\ref{tab:estimates})."), "equation_symbols.tex")

# ---------- Fit measures ----------
fm <- read_csv("output/tables/model_fit_measures.csv", show_col_types = FALSE)
fmt_val <- function(m, v) ifelse(grepl("Rows|below 0|above 1$", m), num(v, 0),
                           ifelse(grepl("%", m, fixed = TRUE), num(v, 1), num(v, ifelse(grepl("R-squared|RMSE", m), 2, 3))))
write_tex(c(
  "\\begin{table}[htbp]\\centering\\small",
  "\\caption{How well each model fits the 14,643 rows it was fitted on (no separate test data).}",
  "\\label{tab:fit}",
  "\\begin{tabular}{llr}", "\\toprule", row_tex("Model", "Measure", "Value"), "\\midrule",
  vapply(seq_len(nrow(fm)), function(i) row_tex(ifelse(i == 1 | fm$model[i] != fm$model[max(i - 1, 1)], tex(fm$model[i]), ""),
                                                tex(fm$measure[i]), fmt_val(fm$measure[i], fm$value[i])), ""),
  "\\bottomrule", "\\end{tabular}", "\\end{table}"), "model_fit.tex")

# ---------- Classification table ----------
ct <- read_csv("output/tables/m2_confusion_table.csv", show_col_types = FALSE)
write_tex(c(
  "\\begin{table}[htbp]\\centering\\small",
  "\\caption{Model~2 predictions against actual results, calling a predicted probability of 0.5 or more a prediction of ``above 1,413''. Counts of samples.}",
  "\\label{tab:confusion}",
  "\\begin{tabular}{lrrr}", "\\toprule", row_tex("Predicted", "Actually above", "Actually at or below", "Total"), "\\midrule",
  vapply(seq_len(nrow(ct)), function(i) row_tex(tex(ct$predicted[i]), num(ct$actual_above[i], 0),
                                                num(ct$actual_at_or_below[i], 0), num(ct$total[i], 0)), ""),
  "\\midrule", row_tex("Total", num(sum(ct$actual_above), 0), num(sum(ct$actual_at_or_below), 0), num(sum(ct$total), 0)),
  "\\bottomrule", "\\end{tabular}", "\\end{table}"), "confusion_table.tex")

# ---------- Scenario predictions ----------
sc <- read_csv("output/tables/scenario_predictions.csv", show_col_types = FALSE)
write_tex(c(
  "\\begin{table}[htbp]\\centering\\small",
  "\\caption{Predictions from both models for three days the manager would ask about. ``Similar samples'' counts real samples with the same area, outlet status and month and similar rain conditions. Every predictor value lies inside the range seen in the data.}",
  "\\label{tab:scenarios}",
  "\\begin{tabular}{>{\\raggedright\\arraybackslash}p{3.3cm}*{7}{>{\\centering\\arraybackslash}p{1.25cm}}}", "\\toprule",
  row_tex("Case", "South Bay", "Days since rain", "Rain 3 days (in)", "Month", "Copies per 100 mL", "Chance above 1,413", "Similar samples"), "\\midrule",
  vapply(seq_len(nrow(sc)), function(i) row_tex(tex(sub("^[0-9]+\\. ", "", sc$case[i])), ifelse(sc$south_bay[i] == 1, "yes", "no"),
         num(sc$days_since_rain[i], 0), num(sc$rain_prev_3d_in[i], 1), tex(sc$month[i]),
         num(sc$predicted_copies_per_100ml[i], 0), paste0(num(100 * sc$predicted_probability_above_1413[i], 1), "\\%"),
         num(sc$similar_samples_in_data[i], 0)), ""),
  "\\bottomrule", "\\end{tabular}", "\\end{table}"), "scenarios.tex")

# ---------- Appendix A: codebook ----------
lt_head <- function(spec, header, caption, label) c(
  paste0("\\begin{longtable}{", spec, "}"), paste0("\\caption{", tex(caption), "}\\label{", label, "}\\\\"),
  "\\toprule", header, "\\midrule", "\\endfirsthead", "\\toprule", header, "\\midrule", "\\endhead",
  "\\bottomrule", "\\endlastfoot")
P <- function(w) paste0(">{\\raggedright\\arraybackslash}p{", w, "}")
write_tex(c("{\\footnotesize",
  lt_head(paste0(P("2.6cm"), P("3.8cm"), P("1.4cm"), P("2.4cm"), P("2.8cm"), P("1cm")),
          row_tex("Variable", "Label", "Type", "Units", "Values or range", "Missing"),
          "Codebook: the 22 variables in the processed data (from documentation/codebook.md).", "tab:codebook"),
  vapply(seq_len(nrow(cb)), function(i) row_tex(tt(cb$Name[i]), tex(cb$Label[i]), tex(cb$Type[i]),
         tex(cb$Units[i]), tex(cb$`Allowed values or range`[i]), tex(cb$`Share missing`[i])), ""),
  "\\end{longtable}}"), "appendix_codebook.tex")

# ---------- Appendix B: wrangling log ----------
wl <- read_md_table("documentation/wrangling_log.md")
write_tex(c("{\\footnotesize",
  lt_head(paste0(P("0.7cm"), P("6cm"), P("4.6cm"), P("1.5cm"), P("1.5cm")),
          row_tex("Step", "What changed", "Why", "Rows before", "Rows after"),
          "Wrangling log: every cleaning step, in order (from documentation/wrangling_log.md, written by the cleaning script).", "tab:wrangling"),
  vapply(seq_len(nrow(wl)), function(i) row_tex(tex(wl$Step[i]), tex(wl$`What changed`[i]), tex(wl$Why[i]),
         tex(wl$`Rows before`[i]), tex(wl$`Rows after`[i])), ""),
  "\\end{longtable}}"), "appendix_wrangling_log.tex")

# ---------- Figures the report uses (PDF, vector) ----------
FIGS <- c("fig07_outlets", "fig08_return_to_normal_by_area", "fig10_by_month", "fig11_beaches_ranked",
          "fig12_sampling_after_rain", "fig13_correlation_heatmap", "fig14_m1_predicted_vs_actual",
          "fig15_m1_errors_vs_predicted", "fig16_m2_probability_by_actual")
src <- file.path("output/figures", paste0(FIGS, ".pdf"))
stopifnot(all(file.exists(src)))
file.copy(src, FIG, overwrite = TRUE)
cat("Copied", length(src), "figures to", FIG, "\n")
