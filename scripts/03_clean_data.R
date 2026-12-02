# 03_clean_data.R
# Prompt 5.3: carry out the cleaning steps Tyler approved in documentation/cleaning_plan.md
# (option (a) for all 18 steps, 2026-12-02).
# Reads data/raw (never changes it). Writes:
#   data/processed/beach_samples_clean.csv    (one row = one water sample)
#   documentation/wrangling_log.md            (rewritten each run: one row per step)
#   data/lookup/station_lookup_TEMPLATE.csv   (only if data/lookup/station_lookup.csv does not exist yet)
# Stops if any row count differs from the count expected in the plan.
# Run from the project folder:  source("scripts/03_clean_data.R")

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
})

BACTERIA_FILE <- "data/raw/safetoswim_geomeans_2020-present.csv"
RAIN_FILE     <- "data/raw/noaa_rainfall_USW00023188_2021-10_2025-12.csv"
LOOKUP_FILE   <- "data/lookup/station_lookup.csv"
OUT_FILE      <- "data/processed/beach_samples_clean.csv"
SCRIPT        <- "03_clean_data.R"

EXPECTED_ROWS       <- 14643   # from the audit (Prompt 5.1) and the plan (Prompt 5.2)
EXPECTED_BELOW      <- 1639
EXPECTED_ABOVE      <- 21
EXPECTED_SOUTH_BAY  <- 9318
SOUTH_BAY_EXTRA     <- c("EH-010", "EH-030", "EH-050", "EH-060")   # plus every IB- station (step 14)

log_rows <- list()
logstep <- function(step, what, why, before, after) {
  log_rows[[length(log_rows) + 1]] <<- data.frame(
    Step = step, `What changed` = what, Why = why,
    `Rows before` = format(before, big.mark = ","), `Rows after` = format(after, big.mark = ","),
    Script = SCRIPT, check.names = FALSE, stringsAsFactors = FALSE)
  cat(sprintf("Step %-4s rows %s -> %s  | %s\n", step, format(before, big.mark = ","), format(after, big.mark = ","), what))
}
check <- function(ok, msg) if (!ok) stop("STOPPED: ", msg, call. = FALSE)

# ---------------- Step 1: keep project-scope rows ----------------
raw <- read_csv(BACTERIA_FILE, col_types = cols(.default = col_character()), na = character(), progress = FALSE)
n_raw <- nrow(raw); c_raw <- ncol(raw)
d <- raw |>
  filter(grepl("San Diego", ParentProject, fixed = TRUE),
         grepl("enterococc", Analyte, ignore.case = TRUE),
         grepl("pcr", MethodName, ignore.case = TRUE)) |>
  mutate(.date = as.Date(substr(SampleDate, 1, 10))) |>
  filter(.date >= as.Date("2022-05-05"), .date <= as.Date("2025-12-31"))
rm(raw)
check(nrow(d) == EXPECTED_ROWS, paste("step 1 kept", nrow(d), "rows; expected", EXPECTED_ROWS))
logstep("1", "Kept San Diego County (ParentProject contains 'San Diego') enterococcus results tested by ddPCR, 2022-05-05 to 2025-12-31",
        "Project scope in all three problem statements; one method and one unit", n_raw, nrow(d))

# ---------------- Steps 2-4: keep, rename and convert columns ----------------
n <- nrow(d)
d <- d |>
  transmute(
    station_code        = StationCode,
    station_name        = StationName,
    sample_date         = as.Date(substr(SampleDate, 1, 10)),
    sample_datetime     = substr(SampleDateTime, 1, 16),          # local time as text, "YYYY-MM-DD HH:MM"
    result_copies_100ml = suppressWarnings(as.numeric(Result)),
    result_qualifier    = ResultQualCode,
    latitude            = suppressWarnings(as.numeric(TargetLatitude)),
    longitude           = suppressWarnings(as.numeric(TargetLongitude))
  )
check(!anyNA(d$result_copies_100ml), "some results did not convert to numbers")
check(!anyNA(d$sample_date), "some sample dates did not convert")
check(!anyNA(d$latitude) && !anyNA(d$longitude), "some coordinates did not convert")
logstep("2", paste0("Kept 8 of ", c_raw, " columns: StationCode, StationName, SampleDate, SampleDateTime, Result, ResultQualCode, TargetLatitude, TargetLongitude"),
        "Only these are used; the rest stay in the raw file", n, nrow(d))
logstep("3", "Renamed to station_code, station_name, sample_date, sample_datetime, result_copies_100ml, result_qualifier, latitude, longitude",
        "Plain names for code and figures; originals recorded in the codebook", n, nrow(d))
logstep("4", "Converted result, latitude and longitude to numbers and sample_date to a date (no values changed; 0 failed conversions)",
        "Stored as text in the file", n, nrow(d))

# ---------------- Steps 5-9: unusual values (kept) ----------------
d$below_limit <- as.integer(d$result_qualifier == "<")
d$above_limit <- as.integer(d$result_qualifier == ">")
check(sum(d$below_limit) == EXPECTED_BELOW, paste("below-limit count is", sum(d$below_limit), "; expected", EXPECTED_BELOW))
check(sum(d$above_limit) == EXPECTED_ABOVE, paste("above-limit count is", sum(d$above_limit), "; expected", EXPECTED_ABOVE))
logstep("5", paste0("Added below_limit (1 = result recorded as '375 or less'): ", sum(d$below_limit), " flagged; values kept as recorded"),
        "Publisher's value kept; flag lets the analysis treat them separately", n, nrow(d))
logstep("6", paste0("Added above_limit (1 = result capped at the test's upper limit): ", sum(d$above_limit), " flagged; values kept"),
        "True value is at least this high", n, nrow(d))
logstep("7", paste0("Kept results equal to 0 unchanged (", sum(d$result_copies_100ml == 0), " row)"),
        "Plausible; log10(result + 1) handles 0", n, nrow(d))
logstep("8", paste0("Kept results above 100,000 unchanged (", sum(d$result_copies_100ml > 1e5), " rows)"),
        "Real sewage events, not errors", n, nrow(d))
sameday <- d |> count(station_code, sample_date) |> filter(n > 1)
logstep("9", paste0("Kept all samples taken at the same beach on the same day (", sum(sameday$n), " rows in ", nrow(sameday), " beach-days)"),
        "Each is a real water sample; one row is one sample", n, nrow(d))

# ---------------- Steps 10-11: targets ----------------
d$log10_bacteria <- log10(d$result_copies_100ml + 1)
d$exceeds_1413   <- as.integer(d$result_copies_100ml > 1413)
logstep("10", "Added log10_bacteria = log10(result_copies_100ml + 1)", "Numeric target on a log scale; results are very skewed", n, nrow(d))
logstep("11", paste0("Added exceeds_1413 = 1 if result_copies_100ml > 1,413, else 0 (", sum(d$exceeds_1413), " of ", nrow(d), " = 1)"),
        "Yes-or-no target: above the state safety standard", n, nrow(d))

# ---------------- Step 12: join rainfall ----------------
rain <- read_csv(RAIN_FILE, col_types = cols(.default = col_character()), progress = FALSE) |>
  transmute(date = as.Date(DATE), prcp = as.numeric(PRCP)) |>
  arrange(date)
check(nrow(rain) == length(seq(min(rain$date), max(rain$date), by = "day")) && !anyDuplicated(rain$date) && !anyNA(rain$prcp),
      "rainfall days are not complete, unique and non-missing")
p <- rain$prcp; m <- length(p)
lagk <- function(k) c(rep(NA, k), p[seq_len(m - k)])
rain$rain_same_day_in <- p
rain$rain_prev_1d_in  <- lagk(1)
rain$rain_prev_3d_in  <- lagk(1) + lagk(2) + lagk(3)
last_wet <- as.Date(NA); ds <- integer(m)
for (i in seq_len(m)) {
  if (p[i] >= 0.2) last_wet <- rain$date[i]
  ds[i] <- if (is.na(last_wet)) NA_integer_ else as.integer(rain$date[i] - last_wet)
}
rain$days_since_rain <- ds
rain$prcp <- NULL
d <- left_join(d, rain, by = c("sample_date" = "date"))
check(nrow(d) == n, paste("the rainfall join changed the row count to", nrow(d)))
check(!anyNA(d$rain_prev_3d_in) && !anyNA(d$days_since_rain), "some samples have no rainfall values after the join")
d$within_72h_of_rain <- as.integer(d$days_since_rain <= 3)
logstep("12", "Joined airport rainfall by sample date (many samples to one day); added rain_same_day_in, rain_prev_1d_in, rain_prev_3d_in, days_since_rain, within_72h_of_rain; 0 samples without a rainfall match",
        "Rain is a driver in all three problem statements", n, nrow(d))

# ---------------- Steps 13-14: season and South Bay ----------------
d$month       <- factor(month.abb[as.integer(format(d$sample_date, "%m"))], levels = month.abb, ordered = TRUE)
d$wet_season  <- as.integer(as.integer(format(d$sample_date, "%m")) %in% c(10, 11, 12, 1, 2, 3, 4))
logstep("13", "Added month (Jan to Dec, ordered) and wet_season (1 = October to April)", "Season as a driver", n, nrow(d))
d$south_bay <- as.integer(grepl("^IB-", d$station_code) | d$station_code %in% SOUTH_BAY_EXTRA)
check(sum(d$south_bay) == EXPECTED_SOUTH_BAY, paste("South Bay rows are", sum(d$south_bay), "; expected", EXPECTED_SOUTH_BAY))
logstep("14", paste0("Added south_bay = 1 for all IB- stations plus EH-010, EH-030, EH-050, EH-060 (", length(unique(d$station_code[d$south_bay == 1])),
                     " stations, ", sum(d$south_bay), " rows)"),
        "South Bay shoreline, Mexico border to Coronado, as defined in the problem statements", n, nrow(d))

# ---------------- Steps 15-16: station lookup (beach names, outlet nearby) ----------------
stations <- d |> distinct(station_code, station_name, latitude, longitude) |> arrange(station_code)
if (file.exists(LOOKUP_FILE)) {
  lk <- read_csv(LOOKUP_FILE, col_types = cols(.default = col_character()), progress = FALSE)
  check(all(c("station_code", "place_name", "outlet_nearby") %in% names(lk)), "lookup file is missing a required column")
  check(!anyDuplicated(lk$station_code), "lookup file lists a station more than once")
  d <- left_join(d, lk[, c("station_code", "place_name", "outlet_nearby")], by = "station_code")
  check(nrow(d) == n, "the lookup join changed the row count")
  d$beach_name    <- ifelse(!is.na(d$place_name) & d$place_name != "", d$place_name, d$station_name)
  d$outlet_nearby <- ifelse(tolower(d$outlet_nearby) %in% c("yes", "1"), 1L, ifelse(tolower(d$outlet_nearby) %in% c("no", "0"), 0L, NA_integer_))
  d$place_name    <- NULL
  logstep("15", paste0("Added beach_name from data/lookup/station_lookup.csv (", sum(d$beach_name != d$station_name), " rows got a supplied place name)"),
          "Readable beach names; 13 stations had only a code", n, nrow(d))
  logstep("16", paste0("Added outlet_nearby (1 = near a river, lagoon or storm-drain mouth) from the lookup: ",
                       sum(d$outlet_nearby == 1, na.rm = TRUE), " rows yes, ", sum(d$outlet_nearby == 0, na.rm = TRUE), " no, ",
                       sum(is.na(d$outlet_nearby)), " not yet assigned"),
          "Named in all three problem statements; assigned by Tyler from County records", n, nrow(d))
} else {
  tmpl <- stations |>
    mutate(name_is_code_only = ifelse(station_name == station_code, "yes", ""),
           name_mentions_water = ifelse(grepl("river|lagoon|creek|slough", station_name, ignore.case = TRUE), "yes", ""),
           place_name = "", outlet_nearby = "") |>
    left_join(d |> count(station_code, name = "samples"), by = "station_code")
  dir.create("data/lookup", showWarnings = FALSE, recursive = TRUE)
  write_csv(tmpl, "data/lookup/station_lookup_TEMPLATE.csv")
  d$beach_name <- d$station_name
  d$outlet_nearby <- NA_integer_
  logstep("15", "Not yet done: data/lookup/station_lookup.csv does not exist; beach_name set to station_name for now. Template written to data/lookup/station_lookup_TEMPLATE.csv",
          "Waiting for Tyler's place names", n, nrow(d))
  logstep("16", "Not yet done: outlet_nearby left blank (missing) for all rows until the lookup is filled in",
          "Waiting for Tyler's outlet assignments", n, nrow(d))
}

# ---------------- Steps 17-18: kept ----------------
logstep("17", "Kept all rows although DataQuality is 'Unknown data quality' for every row (column not carried forward)",
        "Not reviewed by the state, not failed; stated as a limitation", n, nrow(d))
logstep("18", paste0("Kept the largest rain day unchanged (", max(rain$rain_same_day_in), " in on ", rain$date[which.max(rain$rain_same_day_in)], ")"),
        "Matches a known storm; plausible", n, nrow(d))

# ---------------- Save ----------------
check(nrow(d) == EXPECTED_ROWS, "final row count differs from the plan")
d <- d |> select(station_code, station_name, beach_name, latitude, longitude, south_bay, outlet_nearby,
                 sample_date, sample_datetime, month, wet_season,
                 result_copies_100ml, result_qualifier, below_limit, above_limit, log10_bacteria, exceeds_1413,
                 rain_same_day_in, rain_prev_1d_in, rain_prev_3d_in, days_since_rain, within_72h_of_rain)
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
write_csv(d, OUT_FILE)

lg <- do.call(rbind, log_rows)
esc <- function(x) gsub("\\|", "/", x)
writeLines(c("# Wrangling log", "",
             paste0("_Rewritten by scripts/", SCRIPT, " on ", format(Sys.time(), "%Y-%m-%d %H:%M %Z"),
                    ". Steps follow documentation/cleaning_plan.md (all option (a), approved 2026-12-02)._"), "",
             "| Step | What changed | Why | Rows before | Rows after | Script |", "|---|---|---|---|---|---|",
             apply(lg, 1, function(r) paste0("| ", paste(esc(r), collapse = " | "), " |"))),
           "documentation/wrangling_log.md")

cat("\nSaved", OUT_FILE, ":", format(nrow(d), big.mark = ","), "rows x", ncol(d), "columns\n")
cat("Rows: raw", format(n_raw, big.mark = ","), "-> processed", format(nrow(d), big.mark = ","), "\n")
