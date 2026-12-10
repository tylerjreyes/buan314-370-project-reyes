# 11_page_data.R
# Prompt 11.1: build, from the processed data, exactly the data each view of the interactive
# report (docs/index.html) needs, as one JSON data file, and write the same data into the marked
# block inside docs/index.html so the page is rebuilt whenever the data change.
# Views follow documentation/interactive_plan.md, plus the three model figures of the static report.
# Summaries and binning are recorded in documentation/wrangling_log.md (section "Page data").
# Reads data/processed/beach_samples_clean.csv and the raw NOAA file (calendar days with no samples,
# as in scripts/05_explore.R). Writes output/tables/page_data.json and the data block in docs/index.html.
# Run from the project folder:  source("scripts/11_page_data.R")

suppressPackageStartupMessages({ library(readr); library(dplyr); library(jsonlite) })
options(readr.show_progress = FALSE)

d <- read_csv("data/processed/beach_samples_clean.csv",
              col_types = cols(sample_datetime = col_character(), .default = col_guess()),
              show_col_types = FALSE, progress = FALSE)
BANDS <- c("0", "1", "2", "3", "4-7", "8-14", "15-30", "31+")
band <- function(x) factor(as.character(cut(x, c(-1, 0, 1, 2, 3, 7, 14, 30, Inf), labels = BANDS)), levels = BANDS)
d <- d |> mutate(band = band(days_since_rain),
                 area = ifelse(south_bay == 1, "South Bay shoreline", "Rest of county"),
                 month = factor(month, levels = month.abb))
pct <- function(x) round(100 * mean(x), 1)
views <- list()

# ---- Figure 1 (fig07): outlets, three scopes ----
views$outlets <- bind_rows(
  d |> mutate(scope = "All beaches"),
  d |> filter(south_bay == 0) |> mutate(scope = "Rest of county"),
  d |> filter(south_bay == 1) |> mutate(scope = "South Bay shoreline")) |>
  mutate(outlet = ifelse(outlet_nearby == 1, "At an outlet", "Not at an outlet")) |>
  group_by(scope, outlet) |> summarise(samples = n(), above = sum(exceeds_1413), share = pct(exceeds_1413), .groups = "drop")

# ---- Figure 2 (fig08) and the explorer: share above 1,413 by area and days-since band ----
by_band <- function(x, a) x |> group_by(band) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = pct(exceeds_1413), .groups = "drop") |>
  mutate(area = a, band = as.character(band))
views$by_band <- bind_rows(by_band(d, "All beaches"),
                           by_band(filter(d, south_bay == 1), "South Bay shoreline"),
                           by_band(filter(d, south_bay == 0), "Rest of county")) |>
  group_by(area) |> mutate(dry_share = share[band == "31+"], above_dry = round(share - dry_share, 1)) |> ungroup()

# ---- Figure 3 (fig10): month by area ----
views$month <- d |> group_by(area, month) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = pct(exceeds_1413), .groups = "drop") |>
  mutate(month = as.character(month))

# ---- Figure 4 (fig11): every beach with 30+ samples ----
clean_name <- function(name) { n <- sub("^[A-Z]{2}-[0-9]+-", "", name); n <- sub(", San Diego$", "", n); sub(" \\(.*\\)$", "", n) }
views$beaches <- d |> group_by(station_code, beach_name, area, outlet_nearby) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = pct(exceeds_1413), .groups = "drop") |>
  filter(samples >= 30) |>
  transmute(station = station_code, beach = clean_name(beach_name), area,
            outlet = ifelse(outlet_nearby == 1, "yes", "no"), samples, above, share) |>
  arrange(desc(share))

# ---- Figure 5 (fig12): samples per calendar day by days since rain ----
rain <- read_csv("data/raw/noaa_rainfall_USW00023188_2021-10_2025-12.csv", col_types = cols(.default = col_character())) |>
  transmute(date = as.Date(DATE), prcp = as.numeric(PRCP)) |> arrange(date)
last_wet <- as.Date(NA); rain$days_since <- NA_integer_
for (i in seq_len(nrow(rain))) { if (rain$prcp[i] >= 0.2) last_wet <- rain$date[i]; rain$days_since[i] <- as.integer(rain$date[i] - last_wet) }
cal <- rain |> filter(date >= as.Date("2022-05-05"), date <= as.Date("2025-12-31")) |>
  left_join(d |> count(date = sample_date, name = "n"), by = "date") |> mutate(n = coalesce(n, 0L), band = band(days_since))
views$sampling <- cal |> group_by(band) |>
  summarise(calendar_days = n(), days_without_samples = sum(n == 0), per_day = round(mean(n), 1), .groups = "drop") |>
  mutate(band = as.character(band))

# ---- Figure 6 (fig13): correlation matrix, same 12 variables and labels as the static figure ----
hv <- c(log10_bacteria = "Bacteria, log10", exceeds_1413 = "Above 1,413 (1 = yes)",
        rain_same_day_in = "Rain on sample day (in)", rain_prev_1d_in = "Rain day before (in)",
        rain_prev_3d_in = "Rain, previous 3 days (in)", days_since_rain = "Days since 0.2 in of rain",
        within_72h_of_rain = "Within 72 h of rain (1 = yes)", wet_season = "Wet season (1 = yes)",
        south_bay = "South Bay shoreline (1 = yes)", outlet_nearby = "At an outlet (1 = yes)",
        latitude = "Latitude", longitude = "Longitude")
views$corr <- list(labels = unname(hv), r = unname(round(cor(d[, names(hv)]), 2)))

# ---- Models (same specification as scripts/08_models.R) ----
f <- "south_bay + outlet_nearby + days_since_rain + rain_prev_3d_in + month"
m1 <- lm(as.formula(paste("log10_bacteria ~", f)), data = d)
m2 <- lm(as.formula(paste("exceeds_1413 ~", f)), data = d)
p1 <- fitted(m1); e1 <- residuals(m1); p2 <- fitted(m2)
bin2 <- function(x, y, w) tibble(x = floor(x / w) * w + w / 2, y = floor(y / w) * w + w / 2) |>
  count(x, y, name = "n") |> mutate(x = round(x, 3), y = round(y, 3))
views$m1_pred_actual <- list(bin = 0.1, cells = bin2(p1, d$log10_bacteria, 0.1))   # Figure 7 (fig14)
views$m1_errors <- list(bin = 0.1, cells = bin2(p1, e1, 0.1))                     # Figure 8 (fig15)
views$m2_prob <- tibble(bin = floor(p2 / 0.025) * 0.025, actual = ifelse(d$exceeds_1413 == 1, "Above 1,413", "At or below 1,413")) |>
  count(actual, bin, name = "n") |> mutate(bin = round(bin, 3))                   # Figure 9 (fig16)
LAB <- c("(Intercept)" = "Intercept", south_bay = "South Bay shoreline (1 = yes)", outlet_nearby = "At an outlet (1 = yes)",
         days_since_rain = "Days since 0.2 in of rain", rain_prev_3d_in = "Rain in previous 3 days (in)")
lab <- function(t) ifelse(t %in% names(LAB), LAB[t], paste0("Month: ", sub("^month", "", t)))
ci1 <- confint(m1); ci2 <- confint(m2)
views$estimates <- tibble(predictor = lab(names(coef(m1))),
  m1 = signif(coef(m1), 4), m1_lo = signif(ci1[, 1], 4), m1_hi = signif(ci1[, 2], 4),
  m2 = signif(coef(m2), 4), m2_lo = signif(ci2[, 1], 4), m2_hi = signif(ci2[, 2], 4))
yes <- p2 >= 0.5
views$fit <- list(rows = nrow(d), m1_r2 = round(summary(m1)$r.squared, 2), m1_rmse = round(sqrt(mean(e1^2)), 2),
  m2_r2 = round(summary(m2)$r.squared, 2), m2_min = round(min(p2), 3), m2_max = round(max(p2), 3),
  below0 = sum(p2 < 0), above1 = sum(p2 > 1), accuracy = pct(yes == (d$exceeds_1413 == 1)),
  majority = round(100 * max(mean(d$exceeds_1413), 1 - mean(d$exceeds_1413)), 1),
  confusion = list(pred_above_actual_above = sum(yes & d$exceeds_1413 == 1), pred_above_actual_below = sum(yes & d$exceeds_1413 == 0),
                   pred_below_actual_above = sum(!yes & d$exceeds_1413 == 1), pred_below_actual_below = sum(!yes & d$exceeds_1413 == 0)))
cases <- tibble(case = c("Spring storm, regular beach", "Dry fall day, regular beach", "Summer day in the South Bay"),
                south_bay = c(0, 0, 1), outlet_nearby = 0, days_since_rain = c(2, 30, 112), rain_prev_3d_in = c(0.5, 0, 0),
                month = factor(c("Apr", "Oct", "Jul"), levels = month.abb))
views$scenarios <- cases |> mutate(month = as.character(month),
  copies = round(10^predict(m1, cases |> mutate(month = factor(month, levels = month.abb))) - 1),
  chance = round(100 * predict(m2, cases |> mutate(month = factor(month, levels = month.abb))), 1))

views$meta <- list(rows = nrow(d), stations = n_distinct(d$station_code), first = as.character(min(d$sample_date)),
                   last = as.character(max(d$sample_date)), built = format(Sys.time(), "%Y-%m-%d %H:%M %Z"))

# ---------- write the JSON file and the block in the page ----------
json <- toJSON(views, dataframe = "rows", auto_unbox = TRUE, digits = NA)
writeLines(json, "output/tables/page_data.json")
page <- "docs/index.html"
if (file.exists(page)) {
  h <- readLines(page, warn = FALSE)
  a <- grep("PAGE-DATA-START", h, fixed = TRUE); b <- grep("PAGE-DATA-END", h, fixed = TRUE)
  stopifnot(length(a) == 1, length(b) == 1, b > a)
  h <- c(h[1:a], paste0("<script id=\"page-data\" type=\"application/json\">", json, "</script>"), h[b:length(h)])
  writeLines(h, page)
  cat("Wrote the data block in", page, "\n")
}

# ---------- record the summaries in the wrangling log ----------
wl <- readLines("documentation/wrangling_log.md", warn = FALSE)
cut_at <- grep("^## Page data", wl)
if (length(cut_at)) wl <- wl[seq_len(cut_at[1] - 2)]
writeLines(c(wl, "", "## Page data (scripts/11_page_data.R, for docs/index.html)", "",
  "No rows are dropped or changed. The page receives summaries of the 14,643 processed rows:",
  "- Shares above 1,413 are rounded to 0.1 percentage point; correlations to 0.01; model estimates to 4 significant digits.",
  "- Figure 4 lists only beaches with 30 or more samples (55 of 78), as in the static report.",
  "- Figures 7 and 8 (Model 1) are drawn from counts of samples in 0.1 x 0.1 log10-unit cells instead of 14,643 single points.",
  "- Figure 9 (Model 2) is drawn from counts in predicted-probability bins 0.025 wide, as in the static figure.",
  "- Sampling per day (Figure 5) uses every calendar day from 2022-05-05 to 2025-12-31 from the raw NOAA file, as in scripts/05_explore.R."),
  "documentation/wrangling_log.md")

# ---------- report ----------
cat(sprintf("output/tables/page_data.json: %s bytes\n", format(file.size("output/tables/page_data.json"), big.mark = ",")))
n_rec <- sapply(views, function(v) if (is.data.frame(v)) nrow(v) else if (!is.null(v$cells)) nrow(v$cells) else length(unlist(v)))
print(data.frame(view = names(n_rec), records = n_rec), row.names = FALSE)
cat("\nVerify against output/tables:\n")
cat(" outlets, all beaches at an outlet:", views$outlets$share[views$outlets$scope == "All beaches" & views$outlets$outlet == "At an outlet"], "% (q07: 22.4)\n")
cat(" rest of county 31+ days:", views$by_band$share[views$by_band$area == "Rest of county" & views$by_band$band == "31+"], "% (q08: 15.9)\n")
cat(" rest of county October:", views$month$share[views$month$area == "Rest of county" & views$month$month == "Oct"], "% (q10a: 12)\n")
cat(" beaches with 30+ samples:", nrow(views$beaches), "(fig11_all_beaches_30plus.csv: 55 rows)\n")
cat(" samples per day, 31+ band:", views$sampling$per_day[views$sampling$band == "31+"], "(q12b: 12.3)\n")
cat(" correlation South Bay vs log10:", views$corr$r[9, 1], "(q13: 0.60)\n")
cat(" model 1 cells sum to", sum(views$m1_pred_actual$cells$n), "rows; model 2 bins sum to", sum(views$m2_prob$n), "(14,643)\n")
cat(" accuracy", views$fit$accuracy, "% (model_fit_measures: 80.2); scenario 1 copies", views$scenarios$copies[1], "(scenario_predictions: 1605)\n")
