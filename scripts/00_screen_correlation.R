# 00_screen_correlation.R
# Prompt 2.3: read-only correlation screen. Joins airport rainfall to San Diego
# enterococcus samples IN MEMORY ONLY; saves no data. A copy of the printed report
# goes to scratch/ (ignored by Git).
# Run from the project folder:  source("scripts/00_screen_correlation.R")

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
})

main <- function() {
  dir.create("scratch", showWarnings = FALSE)
  sink("scratch/00_correlation_report.txt", split = TRUE)
  on.exit(sink(), add = TRUE)
  old <- options(width = 250); on.exit(options(old), add = TRUE)
  cat("Run at:", format(Sys.time()), "\n\n")

  # ---------------- Rainfall ----------------
  rain <- read_csv("data/raw/noaa_rainfall_USW00023188_2022-04_2025-12.csv",
                   col_types = cols(.default = col_character()), progress = FALSE) |>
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

  # ---------------- Bacteria (San Diego, enterococcus, ddPCR, from 2022-05-05) ----------------
  cols_needed <- c("ParentProject", "StationName", "StationCode", "SampleDate", "Analyte", "MethodName",
                   "Result", "ResultSub", "MDL", "RL", "DilutionFactor", "TargetLatitude", "TargetLongitude",
                   "GeoMean_30Day", "Count_30Day", "GeoMean_6Week", "Count_6Week")
  d <- read_csv("data/raw/safetoswim_geomeans_2020-present.csv", col_select = all_of(cols_needed),
                col_types = cols(.default = col_character()), na = character(), progress = FALSE)
  dd <- d |>
    filter(grepl("San Diego", ParentProject, fixed = TRUE),
           grepl("enterococc", Analyte, ignore.case = TRUE),
           grepl("pcr", MethodName, ignore.case = TRUE)) |>
    mutate(date = as.Date(substr(SampleDate, 1, 10))) |>
    filter(date >= as.Date("2022-05-05"))
  rm(d)
  num_cols <- c("Result", "ResultSub", "MDL", "RL", "DilutionFactor", "TargetLatitude", "TargetLongitude",
                "GeoMean_30Day", "Count_30Day", "GeoMean_6Week", "Count_6Week")
  dd[num_cols] <- lapply(dd[num_cols], function(x) suppressWarnings(as.numeric(x)))
  dd <- left_join(dd, rain, by = "date")
  cat("== 2. Joined rows (in memory only) ==\n")
  cat("Samples:", nrow(dd), " Samples with no rainfall match:", sum(is.na(dd$prcp)), "\n\n")

  m <- dd |>
    transmute(
      bacteria_result      = Result,
      log10_bacteria       = log10(Result + 1),
      exceeds_1413         = as.integer(Result > 1413),             # yes-or-no target: 1 = above 1,413
      rain_same_day_in     = rain_same_day,
      rain_prev_1d_in      = rain_prev_1d,
      rain_prev_3d_in      = rain_prev_3d,
      days_since_rain      = days_since_rain,
      within_72h_of_rain   = as.integer(days_since_rain <= 3),      # 1 = within 3 days of 0.2 in rain
      wet_season_oct_apr   = as.integer(as.integer(format(date, "%m")) %in% c(10, 11, 12, 1, 2, 3, 4)),
      latitude             = TargetLatitude,
      longitude            = TargetLongitude,
      result_substituted   = ResultSub,
      geomean_30day        = GeoMean_30Day,
      geomean_6week        = GeoMean_6Week,
      count_30day          = Count_30Day,
      count_6week          = Count_6Week,
      mdl = MDL, rl = RL, dilution_factor = DilutionFactor
    )
  keep <- vapply(m, function(x) length(unique(na.omit(x))) > 1, logical(1))
  if (any(!keep)) cat("Left out (only one value):", paste(names(m)[!keep], collapse = ", "), "\n\n")
  m <- m[keep]

  cm <- cor(m, use = "pairwise.complete.obs")
  nn <- crossprod(!is.na(as.matrix(m)))
  cat("== 3. Correlation matrix (pairwise complete rows; rounded to 2 decimals) ==\n")
  print(round(cm, 2))

  same_measure <- c("bacteria_result", "log10_bacteria", "exceeds_1413", "result_substituted",
                    "geomean_30day", "geomean_6week")
  top5 <- function(target) {
    r <- cm[target, setdiff(colnames(cm), target)]
    r <- r[order(-abs(r))]
    out <- data.frame(variable = names(r), correlation = round(r, 3),
                      rows_used = nn[target, names(r)],
                      note = ifelse(names(r) %in% same_measure, "built from the bacteria result itself", ""))
    out_drivers <- head(out[out$note == "", ], 5)
    cat("\n-- Strongest correlations with", target, "(all) --\n")
    print(head(out, 8), row.names = FALSE)
    cat("-- Top 5 possible drivers (excluding measures built from the result) --\n")
    print(out_drivers, row.names = FALSE)
  }
  cat("\n== 4. Top correlations with each target ==\n")
  for (t in c("log10_bacteria", "bacteria_result", "exceeds_1413")) top5(t)

  # ---------------- Verify: group averages ----------------
  cat("\n== 5. Group averages by days since 0.2 in of rain ==\n")
  g <- dd |>
    mutate(days_bin = cut(days_since_rain, c(-1, 0, 1, 2, 3, 7, 14, 30, Inf),
                          labels = c("0 (rain that day)", "1", "2", "3", "4-7", "8-14", "15-30", "31+"))) |>
    group_by(days_bin) |>
    summarise(samples = n(), median_result = median(Result, na.rm = TRUE),
              pct_above_1413 = round(100 * mean(Result > 1413, na.rm = TRUE), 1), .groups = "drop")
  print(as.data.frame(g), row.names = FALSE)

  cat("\n== 6. Group averages by rain in the previous 3 days ==\n")
  g2 <- dd |>
    mutate(rain_bin = cut(rain_prev_3d, c(-Inf, 0, 0.1, 0.5, 1, Inf),
                          labels = c("none", "0.01-0.1", "0.11-0.5", "0.51-1.0", "over 1.0"))) |>
    group_by(rain_bin) |>
    summarise(samples = n(), median_result = median(Result, na.rm = TRUE),
              pct_above_1413 = round(100 * mean(Result > 1413, na.rm = TRUE), 1), .groups = "drop")
  print(as.data.frame(g2), row.names = FALSE)

  cat("\n== 7. By station (all", length(unique(dd$StationCode)), "stations, most-sampled first) ==\n")
  s <- dd |>
    group_by(StationCode, StationName) |>
    summarise(samples = n(), latitude = round(first(TargetLatitude), 4),
              median_result = median(Result, na.rm = TRUE),
              pct_above_1413 = round(100 * mean(Result > 1413, na.rm = TRUE), 1), .groups = "drop") |>
    arrange(desc(samples))
  print(as.data.frame(s), row.names = FALSE)
  cat("\nShare of all samples from the 5 most-sampled stations:",
      round(100 * sum(head(s$samples, 5)) / sum(s$samples), 1), "%\n")
  invisible(NULL)
}

main()
