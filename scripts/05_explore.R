# 05_explore.R
# Prompt 6.2: compute the summary table that answers each sub-question in documentation/eda_plan.md.
# Numbers only: no charts, no interpretation. Every mean, median and percentage shows its count.
# Groups with fewer than 30 samples are flagged. Column headings use codebook labels.
# Reads data/processed/beach_samples_clean.csv (and, for q12 only, the raw rainfall file to get a
# full calendar including days with no samples). Writes output/tables/qNN_*.csv.
# Run from the project folder:  source("scripts/05_explore.R")

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tidyr)
})

d <- read_csv("data/processed/beach_samples_clean.csv", show_col_types = FALSE, progress = FALSE)
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
dir.create("scratch", showWarnings = FALSE)
sink("scratch/05_explore_report.txt", split = TRUE)
on.exit_sink <- function() sink()
options(width = 200)

band_days <- function(x) cut(x, c(-1, 0, 1, 2, 3, 7, 14, 30, Inf),
                             labels = c("0 (rain that day)", "1", "2", "3", "4-7", "8-14", "15-30", "31+"))
band_rain <- function(x) cut(x, c(-Inf, 0, 0.1, 0.5, Inf), labels = c("none", "0.01-0.1", "0.11-0.5", "over 0.5"))
yn <- function(x, yes, no) factor(ifelse(x == 1, yes, no), levels = c(no, yes))
small <- function(n) ifelse(n < 30, "yes", "")

# common summary for a grouped table
summ <- function(g) g |> summarise(
  `Samples (n)` = n(),
  `Above 1,413 (n)` = sum(exceeds_1413),
  `Share above 1,413 (%)` = round(100 * mean(exceeds_1413), 1),
  `Median enterococcus (copies/100 mL)` = median(result_copies_100ml),
  `Median log10 bacteria` = round(median(log10_bacteria), 2),
  .groups = "drop") |>
  mutate(`Fewer than 30 samples` = small(`Samples (n)`))

save <- function(tab, file, title) {
  write_csv(tab, file.path("output/tables", file))
  cat("\n==========", title, "->", file, "==========\n")
  print(as.data.frame(tab), row.names = FALSE)
}

d <- d |> mutate(
  days_band  = band_days(days_since_rain),
  rain_band  = band_rain(rain_prev_3d_in),
  area       = yn(south_bay, "South Bay shoreline", "Rest of county"),
  outlet     = yn(outlet_nearby, "At an outlet", "Not at an outlet"),
  window72   = yn(within_72h_of_rain, "Within 72 h of rain", "Outside 72 h"),
  season     = yn(wet_season, "Wet season (Oct-Apr)", "Dry season (May-Sep)"),
  month      = factor(month, levels = month.abb),
  year       = as.integer(format(sample_date, "%Y")))

# ---------- q01 ----------
r <- d$result_copies_100ml
q01 <- tibble(
  Measure = c("Samples (n)", "Minimum", "First quartile", "Median", "Mean", "Third quartile", "Maximum",
              "Above 1,413 (n)", "Share above 1,413 (%)", "Below the test's limit, '375 or less' (n)", "Capped at the upper limit (n)"),
  `Enterococcus (copies/100 mL)` = c(length(r), min(r), quantile(r, .25), median(r), round(mean(r)), quantile(r, .75), max(r),
              sum(d$exceeds_1413), round(100 * mean(d$exceeds_1413), 1), sum(d$below_limit), sum(d$above_limit)))
save(q01, "q01_bacteria_overall.csv", "Q1 Bacteria levels, all samples")
q01b <- d |> mutate(`log10 bacteria band` = cut(log10_bacteria, 0:7, right = FALSE, include.lowest = TRUE)) |>
  count(`log10 bacteria band`, name = "Samples (n)") |> mutate(`Share of samples (%)` = round(100 * `Samples (n)` / sum(`Samples (n)`), 1))
save(q01b, "q01b_bacteria_log_bands.csv", "Q1b Samples by log10 bacteria band (3.15 = 1,413)")

# ---------- q02 ----------
cnt <- function(v, name) d |> count(level = {{ v }}, name = "Samples (n)") |>
  mutate(Variable = name, level = as.character(level), `Share of samples (%)` = round(100 * `Samples (n)` / sum(`Samples (n)`), 1)) |>
  select(Variable, Level = level, `Samples (n)`, `Share of samples (%)`)
q02 <- bind_rows(cnt(days_band, "Days since 0.2 in of rain"), cnt(rain_band, "Rain in previous 3 days (in)"),
                 cnt(window72, "Within 72 h of rain"), cnt(area, "South Bay shoreline"),
                 cnt(outlet, "At an outlet"), cnt(season, "Season"))
save(q02, "q02_drivers_distribution.csv", "Q2 How samples are spread across rain and groups")

# ---------- q03 ----------
ct <- cor.test(d$rain_prev_3d_in, d$log10_bacteria)
q03 <- tibble(Measure = c("Correlation: rain in previous 3 days vs log10 bacteria", "Rows used"),
              Value = c(round(unname(ct$estimate), 3), nrow(d)))
save(q03, "q03a_rain_correlation.csv", "Q3a Correlation")
q03b <- d |> group_by(`Rain in previous 3 days (in)` = rain_band) |> summ()
save(q03b, "q03b_by_rain_band.csv", "Q3b Bacteria by rain in previous 3 days")

# ---------- q04 ----------
q04 <- d |> group_by(`Days since 0.2 in of rain` = days_band) |> summ()
save(q04, "q04_by_days_since_rain.csv", "Q4 Bacteria by days since rain")

# ---------- q05 ----------
q05 <- d |> count(`Within 72 h of rain` = window72, exceeds = yn(exceeds_1413, "Above 1,413", "At or below 1,413")) |>
  pivot_wider(names_from = exceeds, values_from = n, values_fill = 0) |>
  mutate(`Samples (n)` = `At or below 1,413` + `Above 1,413`,
         `Share above 1,413 (%)` = round(100 * `Above 1,413` / `Samples (n)`, 1),
         `Fewer than 30 samples` = small(`Samples (n)`))
save(q05, "q05_72h_window.csv", "Q5 Inside vs outside the 72-hour window")

# ---------- q06 ----------
q06 <- d |> group_by(`South Bay shoreline` = area) |> summarise(
  `Samples (n)` = n(),
  `First quartile (copies/100 mL)` = quantile(result_copies_100ml, .25),
  `Median enterococcus (copies/100 mL)` = median(result_copies_100ml),
  `Third quartile (copies/100 mL)` = quantile(result_copies_100ml, .75),
  `Median log10 bacteria` = round(median(log10_bacteria), 2),
  `Above 1,413 (n)` = sum(exceeds_1413), `Share above 1,413 (%)` = round(100 * mean(exceeds_1413), 1), .groups = "drop")
save(q06, "q06_south_bay_vs_rest.csv", "Q6 South Bay shoreline vs rest of county")

# ---------- q07 ----------
q07 <- bind_rows(
  d |> group_by(`At an outlet` = outlet) |> summ() |> mutate(Scope = "All beaches", .before = 1),
  d |> filter(south_bay == 0) |> group_by(`At an outlet` = outlet) |> summ() |> mutate(Scope = "Rest of county only", .before = 1),
  d |> filter(south_bay == 1) |> group_by(`At an outlet` = outlet) |> summ() |> mutate(Scope = "South Bay shoreline only", .before = 1))
save(q07, "q07_outlet.csv", "Q7 At an outlet vs not")

# ---------- q08 ----------
q08 <- d |> group_by(`South Bay shoreline` = area, `Days since 0.2 in of rain` = days_band) |> summ()
save(q08, "q08_days_since_by_area.csv", "Q8 Days since rain, South Bay vs rest of county")
back <- q08 |> group_by(`South Bay shoreline`) |> group_modify(function(g, k) {
  base <- g$`Share above 1,413 (%)`[g$`Days since 0.2 in of rain` == "31+"]
  ok <- g |> filter(`Days since 0.2 in of rain` != "31+", abs(`Share above 1,413 (%)` - base) <= 5, `Samples (n)` >= 30)
  tibble(`Dry-weather share above 1,413, 31+ days (%)` = base,
         `First band within 5 points of dry weather (bands with 30+ samples)` = if (nrow(ok)) as.character(ok$`Days since 0.2 in of rain`[1]) else "none before 31+")
}) |> ungroup()
save(back, "q08b_return_to_dry_weather.csv", "Q8b When each group is back near its dry-weather rate")

# ---------- q09 ----------
q09 <- d |> filter(south_bay == 0) |> group_by(`At an outlet` = outlet, `Days since 0.2 in of rain` = days_band) |> summ()
save(q09, "q09_days_since_by_outlet_rest.csv", "Q9 Rest of county: days since rain, outlet vs not")

# ---------- q10 ----------
q10 <- d |> group_by(`South Bay shoreline` = area, Month = month) |> summ()
save(q10, "q10a_by_month.csv", "Q10a By month")
q10b <- d |> group_by(`South Bay shoreline` = area, Season = season) |> summ()
save(q10b, "q10b_by_season.csv", "Q10b By season")
q10c <- d |> count(Year = year, Month = month, name = "Samples (n)") |> pivot_wider(names_from = Month, values_from = `Samples (n)`, values_fill = 0)
save(q10c, "q10c_samples_by_year_month.csv", "Q10c Samples per month, by year")

# ---------- q11 ----------
q11 <- d |> group_by(`Station ID` = station_code, `Beach name` = beach_name, `South Bay shoreline` = area, `At an outlet` = outlet) |>
  summ() |> arrange(desc(`Share above 1,413 (%)`), desc(`Samples (n)`))
save(q11, "q11_by_beach.csv", "Q11 By beach, highest share above 1,413 first")

# ---------- q12 ----------
q12a <- d |> group_by(`South Bay shoreline` = area) |> summarise(
  `Samples (n)` = n(), `Below the limit, '375 or less' (n)` = sum(below_limit), `Capped at upper limit (n)` = sum(above_limit),
  `Median, all samples` = median(result_copies_100ml),
  `Median, excluding below-limit and capped` = median(result_copies_100ml[below_limit == 0 & above_limit == 0]),
  `Share above 1,413, all (%)` = round(100 * mean(exceeds_1413), 1),
  `Share above 1,413, excluding below-limit and capped (%)` = round(100 * mean(exceeds_1413[below_limit == 0 & above_limit == 0]), 1),
  .groups = "drop")
save(q12a, "q12a_unusual_values.csv", "Q12a Below-limit and capped results, and whether they move the answers")

rain <- read_csv("data/raw/noaa_rainfall_USW00023188_2021-10_2025-12.csv", col_types = cols(.default = col_character()), progress = FALSE) |>
  transmute(date = as.Date(DATE), prcp = as.numeric(PRCP)) |> arrange(date)
last_wet <- as.Date(NA); rain$days_since <- NA_integer_
for (i in seq_len(nrow(rain))) { if (rain$prcp[i] >= 0.2) last_wet <- rain$date[i]; rain$days_since[i] <- as.integer(rain$date[i] - last_wet) }
cal <- rain |> filter(date >= as.Date("2022-05-05"), date <= as.Date("2025-12-31")) |>
  left_join(d |> count(date = sample_date, name = "samples"), by = "date") |>
  mutate(samples = coalesce(samples, 0L), `Days since 0.2 in of rain` = band_days(days_since))
q12b <- cal |> group_by(`Days since 0.2 in of rain`) |> summarise(
  `Calendar days (n)` = n(), `Days with no samples (n)` = sum(samples == 0),
  `Average samples per day` = round(mean(samples), 1), .groups = "drop")
save(q12b, "q12b_sampling_by_days_since_rain.csv", "Q12b How much sampling happens at each point after rain (all calendar days)")
big <- cal |> arrange(desc(prcp)) |> slice(1:5) |> pull(date)
q12c <- bind_rows(lapply(big, function(b) cal |> filter(date >= b, date <= b + 7) |>
  transmute(`Storm date` = b, `Rain on storm day (in)` = cal$prcp[cal$date == b], `Days after storm` = as.integer(date - b), `Samples that day (n)` = samples))) |>
  pivot_wider(names_from = `Days after storm`, values_from = `Samples that day (n)`, names_prefix = "Day ")
save(q12c, "q12c_samples_after_5_biggest_storms.csv", "Q12c Samples on each of the 7 days after the 5 wettest days")

sink()
cat("\nSaved", length(list.files("output/tables", pattern = "^q")), "tables in output/tables\n")

# =====================================================================
# Prompt 6.4: correlation matrix of every numeric variable (including the
# yes-or-no target and every other 0/1 variable), saved as a table and a heat map.
# =====================================================================
suppressPackageStartupMessages(library(ggplot2))
sink("scratch/06_correlation_report.txt", split = TRUE)

# Codebook labels (short forms for the heat map). 0/1 coding is in documentation/codebook.md.
corr_vars <- c(
  log10_bacteria      = "Bacteria, log10 (numeric target)",
  exceeds_1413        = "Above 1,413 (1 = yes; yes/no target)",
  result_copies_100ml = "Bacteria (copies/100 mL)",
  rain_same_day_in    = "Rain on sample day (in)",
  rain_prev_1d_in     = "Rain day before (in)",
  rain_prev_3d_in     = "Rain in previous 3 days (in)",
  days_since_rain     = "Days since 0.2 in of rain",
  within_72h_of_rain  = "Within 72 h of rain (1 = yes)",
  wet_season          = "Wet season Oct-Apr (1 = yes)",
  south_bay           = "South Bay shoreline (1 = yes)",
  outlet_nearby       = "At an outlet (1 = yes)",
  latitude            = "Latitude (degrees N)",
  longitude           = "Longitude (degrees)",
  below_limit         = "Below test limit (1 = yes)",
  above_limit         = "Capped at upper limit (1 = yes)")

cm_data <- d[, names(corr_vars)]
rows_used <- sum(complete.cases(cm_data))
cm <- cor(cm_data)
cm_tab <- as.data.frame(round(cm, 2))
cm_tab <- cbind(Variable = unname(corr_vars[rownames(cm_tab)]), cm_tab)
names(cm_tab)[-1] <- unname(corr_vars[names(cm_tab)[-1]])
write_csv(cm_tab, "output/tables/q13_correlation_matrix.csv")
cat("========== Correlation matrix ->", "q13_correlation_matrix.csv ==========\n")
cat("Rows used:", rows_used, "of", nrow(d), "(no missing values)\n")
print(cm_tab, row.names = FALSE)

# Pairs with |r| >= 0.2, strongest first
pairs <- which(upper.tri(cm), arr.ind = TRUE)
pair_tab <- tibble(
  `Variable 1` = unname(corr_vars[rownames(cm)[pairs[, 1]]]),
  `Variable 2` = unname(corr_vars[colnames(cm)[pairs[, 2]]]),
  Correlation  = round(cm[pairs], 2)) |>
  filter(abs(Correlation) >= 0.2) |>
  arrange(desc(abs(Correlation))) |>
  mutate(`Rows used` = rows_used)
write_csv(pair_tab, "output/tables/q13b_correlation_pairs_0.2_or_more.csv")
cat("\n========== Pairs with correlation of 0.2 or more in absolute value ->", "q13b_correlation_pairs_0.2_or_more.csv ==========\n")
print(as.data.frame(pair_tab), row.names = FALSE)

# Heat map: value in every cell, color scale centered on zero
lv <- unname(corr_vars)
hm <- as.data.frame(as.table(cm)) |>
  mutate(Var1 = factor(corr_vars[as.character(Var1)], levels = rev(lv)),
         Var2 = factor(corr_vars[as.character(Var2)], levels = lv))
p <- ggplot(hm, aes(Var2, Var1, fill = Freq)) +
  geom_tile(color = "white") +
  geom_text(aes(label = sprintf("%.2f", Freq)), size = 2.6) +
  scale_fill_gradient2(low = "#2166AC", mid = "#FFFFFF", high = "#B2182B", midpoint = 0, limits = c(-1, 1),
                       name = "Correlation") +
  labs(title = "Location on the coast relates to bacteria far more than rain does",
       x = NULL, y = NULL,
       caption = paste0("Source: State Water Resources Control Board (San Diego County, ddPCR enterococcus, May 2022-Dec 2025) ",
                        "and NOAA rainfall at San Diego International Airport.\n", format(rows_used, big.mark = ","), " water samples.")) +
  theme_minimal(base_size = 10) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), panel.grid = element_blank(),
        plot.title.position = "plot", plot.caption = element_text(hjust = 0, size = 7))
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)
ggsave("output/figures/fig_correlation_heatmap.png", p, width = 9, height = 7.5, dpi = 200, bg = "white")
ggsave("output/figures/fig_correlation_heatmap.pdf", p, width = 9, height = 7.5, bg = "white")
cat("\nHeat map saved: output/figures/fig_correlation_heatmap.png and .pdf\n")

# Verify: compare with the Prompt 2.3 screen (all beaches, scripts/00_screen_correlation.R,
# values copied from scratch/00_correlation_report.txt on 2026-11-30)
screen <- tribble(
  ~v1,              ~v2,                  ~r_screen,
  "log10_bacteria", "exceeds_1413",        0.77,
  "log10_bacteria", "rain_same_day_in",    0.04,
  "log10_bacteria", "rain_prev_1d_in",     0.03,
  "log10_bacteria", "rain_prev_3d_in",     0.04,
  "log10_bacteria", "days_since_rain",    -0.09,
  "log10_bacteria", "within_72h_of_rain",  0.05,
  "log10_bacteria", "wet_season",         -0.01,
  "log10_bacteria", "latitude",           -0.56,
  "log10_bacteria", "south_bay",           0.60,
  "exceeds_1413",   "rain_same_day_in",    0.03,
  "exceeds_1413",   "rain_prev_1d_in",     0.03,
  "exceeds_1413",   "rain_prev_3d_in",     0.04,
  "exceeds_1413",   "days_since_rain",    -0.08,
  "exceeds_1413",   "within_72h_of_rain",  0.05,
  "exceeds_1413",   "wet_season",          0.04,
  "exceeds_1413",   "latitude",           -0.54,
  "exceeds_1413",   "south_bay",           0.59,
  "result_copies_100ml", "log10_bacteria", 0.52,
  "result_copies_100ml", "exceeds_1413",   0.20)
cmp <- screen |> mutate(`Variable 1` = unname(corr_vars[v1]), `Variable 2` = unname(corr_vars[v2]),
                        `Prompt 2.3 screen` = r_screen, `Cleaned data` = round(cm[cbind(v1, v2)], 2),
                        Change = round(`Cleaned data` - `Prompt 2.3 screen`, 2),
                        `Changed by more than 0.05` = ifelse(abs(Change) > 0.05, "yes", "")) |>
  select(`Variable 1`, `Variable 2`, `Prompt 2.3 screen`, `Cleaned data`, Change, `Changed by more than 0.05`)
write_csv(cmp, "output/tables/q13c_compare_with_screen.csv")
cat("\n========== Comparison with the Prompt 2.3 screen -> q13c_compare_with_screen.csv ==========\n")
print(as.data.frame(cmp), row.names = FALSE)
sink()
