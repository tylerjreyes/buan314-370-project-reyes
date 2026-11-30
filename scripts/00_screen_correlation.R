# 00_screen_correlation.R
# Prompt 2.3: read-only correlation screen. Joins airport rainfall to San Diego
# enterococcus samples IN MEMORY ONLY; saves no data. Screens all beaches, the
# South Bay shoreline, and the rest of the county separately.
# A copy of the printed report goes to scratch/ (ignored by Git).
# Run from the project folder:  source("scripts/00_screen_correlation.R")

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
})

RAIN_FILE <- "data/raw/noaa_rainfall_USW00023188_2021-10_2025-12.csv"

# Working definition (Tyler to confirm): ocean shoreline from the Mexico border to
# Coronado, reached by Tijuana River flows. San Diego Bay sites are NOT included.
SOUTH_BAY_EXTRA <- c("EH-010", "EH-030", "EH-050", "EH-060")
is_south_bay <- function(code) grepl("^IB-", code) | code %in% SOUTH_BAY_EXTRA

main <- function() {
  dir.create("scratch", showWarnings = FALSE)
  sink("scratch/00_correlation_report.txt", split = TRUE)
  on.exit(sink(), add = TRUE)
  old <- options(width = 250); on.exit(options(old), add = TRUE)
  cat("Run at:", format(Sys.time()), "  Rain file:", RAIN_FILE, "\n\n")

  # ---------------- Rainfall ----------------
  rain <- read_csv(RAIN_FILE, col_types = cols(.default = col_character()), progress = FALSE) |>
    transmute(date = as.Date(DATE), prcp = as.numeric(PRCP)) |>
    arrange(date)
  span <- seq(min(rain$date), max(rain$date), by = "day")
  cat("== 1. Rainfall file check ==\n")
  cat("Days in file:", nrow(rain), " Days in span:", length(span),
      " Duplicated dates:", sum(duplicated(rain$date)),
      " Missing rain values:", sum(is.na(rain$prcp)),
      " Days with 0.2 in or more:", sum(rain$prcp >= 0.2, na.rm = TRUE), "\n\n")
  if (nrow(rain) != length(span) || any(duplicated(rain$date))) stop("Rainfall days are not complete and unique; stopping.")

  p <- rain$prcp; n <- length(p)
  lagk <- function(k) c(rep(NA, k), p[seq_len(n - k)])
  rain$rain_same_day <- p
  rain$rain_prev_1d  <- lagk(1)
  rain$rain_prev_3d  <- lagk(1) + lagk(2) + lagk(3)
  last_wet <- as.Date(NA); ds <- integer(n)
  for (i in seq_len(n)) {
    if (!is.na(p[i]) && p[i] >= 0.2) last_wet <- rain$date[i]
    ds[i] <- if (is.na(last_wet)) NA_integer_ else as.integer(rain$date[i] - last_wet)
  }
  rain$days_since_rain <- ds   # 0 = at least 0.2 in fell on the sample day itself

  # ---------------- Bacteria ----------------
  cols_needed <- c("ParentProject", "StationName", "StationCode", "SampleDate", "Analyte", "MethodName",
                   "Result", "TargetLatitude", "TargetLongitude")
  d <- read_csv("data/raw/safetoswim_geomeans_2020-present.csv", col_select = all_of(cols_needed),
                col_types = cols(.default = col_character()), na = character(), progress = FALSE)
  dd <- d |>
    filter(grepl("San Diego", ParentProject, fixed = TRUE),
           grepl("enterococc", Analyte, ignore.case = TRUE),
           grepl("pcr", MethodName, ignore.case = TRUE)) |>
    mutate(date = as.Date(substr(SampleDate, 1, 10)),
           Result = suppressWarnings(as.numeric(Result)),
           latitude = suppressWarnings(as.numeric(TargetLatitude)),
           south_bay = is_south_bay(StationCode)) |>
    filter(date >= as.Date("2022-05-05")) |>
    left_join(rain, by = "date")
  rm(d)
  cat("== 2. Joined rows (in memory only) ==\n")
  cat("All samples:", nrow(dd), " South Bay:", sum(dd$south_bay), " Rest of county:", sum(!dd$south_bay),
      " Missing days-since-rain:", sum(is.na(dd$days_since_rain)), "\n")
  cat("South Bay stations:", paste(sort(unique(dd$StationCode[dd$south_bay])), collapse = ", "), "\n\n")

  build <- function(x) {
    m <- x |>
      transmute(
        log10_bacteria     = log10(Result + 1),
        exceeds_1413       = as.integer(Result > 1413),
        rain_same_day_in   = rain_same_day,
        rain_prev_1d_in    = rain_prev_1d,
        rain_prev_3d_in    = rain_prev_3d,
        days_since_rain    = days_since_rain,
        within_72h_of_rain = as.integer(days_since_rain <= 3),
        wet_season_oct_apr = as.integer(as.integer(format(date, "%m")) %in% c(10, 11, 12, 1, 2, 3, 4)),
        latitude           = latitude,
        south_bay          = as.integer(south_bay)
      )
    m[vapply(m, function(v) length(unique(na.omit(v))) > 1, logical(1))]
  }

  screen <- function(x, label) {
    m <- build(x)
    cm <- cor(m, use = "pairwise.complete.obs")
    nn <- crossprod(!is.na(as.matrix(m)))
    cat("\n################ ", label, " (", nrow(x), " samples, ", length(unique(x$StationCode)),
        " stations) ################\n", sep = "")
    cat("-- Correlation matrix (rounded to 2 decimals) --\n")
    print(round(cm, 2))
    for (t in c("log10_bacteria", "exceeds_1413")) {
      others <- setdiff(colnames(cm), c("log10_bacteria", "exceeds_1413"))
      r <- cm[t, others]; r <- r[order(-abs(r))]
      cat("-- Top 5 with", t, "--\n")
      print(head(data.frame(variable = names(r), correlation = round(r, 3),
                            rows_used = nn[t, names(r)]), 5), row.names = FALSE)
    }
    cat("-- Group averages by days since 0.2 in of rain --\n")
    g <- x |>
      mutate(days_bin = cut(days_since_rain, c(-1, 0, 1, 2, 3, 7, 14, 30, Inf),
                            labels = c("0 (rain that day)", "1", "2", "3", "4-7", "8-14", "15-30", "31+"))) |>
      group_by(days_bin) |>
      summarise(samples = n(), median_result = median(Result, na.rm = TRUE),
                pct_above_1413 = round(100 * mean(Result > 1413, na.rm = TRUE), 1), .groups = "drop")
    print(as.data.frame(g), row.names = FALSE)
    cat("-- Group averages by rain in the previous 3 days --\n")
    g2 <- x |>
      mutate(rain_bin = cut(rain_prev_3d, c(-Inf, 0, 0.1, 0.5, 1, Inf),
                            labels = c("none", "0.01-0.1", "0.11-0.5", "0.51-1.0", "over 1.0"))) |>
      group_by(rain_bin) |>
      summarise(samples = n(), median_result = median(Result, na.rm = TRUE),
                pct_above_1413 = round(100 * mean(Result > 1413, na.rm = TRUE), 1), .groups = "drop")
    print(as.data.frame(g2), row.names = FALSE)
  }

  screen(dd, "ALL BEACHES")
  screen(dd[dd$south_bay, ], "SOUTH BAY SHORELINE")
  screen(dd[!dd$south_bay, ], "REST OF COUNTY")
  invisible(NULL)
}

main()
