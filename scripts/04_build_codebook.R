# 04_build_codebook.R
# Prompt 5.4: build documentation/codebook.md from the processed data.
# Labels, units, sources and definitions are written below by hand (definitions quoted
# from the publisher's data dictionary where it has one; where the publisher states nothing, the note says
# what was checked, how the field is read, and that this is a limitation (revised 2026-12-10).
# Type, share missing and range/values are COMPUTED from the data, so they always match it.
# Also checks each variable against its expected range and prints any mismatch.
# Reads data/processed/beach_samples_clean.csv; changes no data.
# Run from the project folder:  source("scripts/04_build_codebook.R")

suppressPackageStartupMessages(library(readr))

d <- read_csv("data/processed/beach_samples_clean.csv", show_col_types = FALSE, progress = FALSE)

DICT <- "Publisher's data dictionary (Safe to Swim FIB Monitoring Results, updated 11/06/2025)"
NOAA <- "NOAA NCEI GHCN-Daily, station USW00023188, downloaded with units=standard"
LOOK <- "data/lookup/station_lookup.csv (hand-made; see data/lookup/README.md)"

# name, label, units, from (raw column), transformation, notes, expected check
cb <- list(
  list("station_code", "Sampling station ID", "none", "StationCode", "Renamed only",
       paste0(DICT, ": \"An alphanumeric code that represents the sampling site at which the sample was collected.\""),
       function(x) !anyNA(x)),
  list("station_name", "Station name as recorded by the publisher", "none", "StationName", "Renamed only",
       paste0(DICT, ": \"The name of the station at which the sample was collected.\" 13 stations are recorded with the code only."),
       function(x) !anyNA(x)),
  list("beach_name", "Readable beach name", "none", "StationName + lookup place_name",
       "place_name from the lookup where supplied (13 code-only stations), otherwise station_name",
       paste0("Not in the dictionary: ", LOOK, ". 8 names were made from coordinates."),
       function(x) !anyNA(x)),
  list("latitude", "Latitude of the sampling site", "decimal degrees (north)", "TargetLatitude", "Renamed; converted to number",
       paste0(DICT, " (field Latitude): \"The latitude in decimal degrees of the sample site (should be positive).\""),
       function(x) all(x >= 32.5 & x <= 33.5)),
  list("longitude", "Longitude of the sampling site", "decimal degrees (negative = west)", "TargetLongitude", "Renamed; converted to number",
       paste0(DICT, " (field Longitude): \"The longitude in decimal degrees of the sample site (should be negative).\""),
       function(x) all(x >= -117.7 & x <= -116.9)),
  list("south_bay", "On the South Bay shoreline (Mexico border to Coronado)", "1 = yes, 0 = no", "StationCode",
       "1 for every IB- station plus EH-010, EH-030, EH-050, EH-060 (cleaning plan step 14)",
       "Project definition, not in the dictionary.", function(x) all(x %in% c(0, 1))),
  list("outlet_nearby", "Sampling site is at an outlet, river, lagoon, creek, estuary or drain", "1 = yes, 0 = no", "lookup outlet_nearby",
       "1 when the County names the site after an outlet (14 stations); approved by Tyler 2026-12-02 (step 16)",
       paste0("Not in the dictionary: ", LOOK, "; based on the County's site names, not a measured distance."),
       function(x) all(x %in% c(0, 1))),
  list("sample_date", "Date the water sample was collected", "date (YYYY-MM-DD)", "SampleDate", "Renamed; time part removed; converted to date",
       paste0(DICT, ": \"Refers to the date the sample was collected in the field.\""),
       function(x) all(x >= as.Date("2022-05-05") & x <= as.Date("2025-12-31"))),
  list("sample_datetime", "Date and time the water sample was collected", "text, YYYY-MM-DD HH:MM", "SampleDateTime", "Renamed; seconds removed",
       paste0(DICT, ": \"Combines the date value from the SampleDate field and the time value from the CollectionTime field.\" Time zone: not stated in the dictionary. The California Open Data Portal's publisher guidance (CA-Data docs-publishers-guide, date-and-time) says date and time fields are local Pacific time unless the data dictionary says otherwise, so read as local Pacific time; not confirmed for this file (a limitation). The analysis uses only the date."),
       function(x) all(grepl("^\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}$", x))),
  list("month", "Month the sample was collected", "Jan to Dec (ordered)", "SampleDate", "Month abbreviation of sample_date (step 13)",
       "Derived; not in the dictionary.", function(x) all(x %in% month.abb)),
  list("wet_season", "Collected in the wet season (October to April)", "1 = yes, 0 = no", "SampleDate", "1 if month is Oct, Nov, Dec, Jan, Feb, Mar or Apr (step 13)",
       "Derived; season definition is the project's.", function(x) all(x %in% c(0, 1))),
  list("result_copies_100ml", "Enterococcus level in the sample", "DNA copies per 100 mL", "Result (unit from Unit)", "Renamed; converted to number; values unchanged",
       paste0(DICT, ": \"Final numeric result of a given analyte, stored as text to retain trailing zeros.\" Unit column: copies/100 mL; method ddPCR."),
       function(x) all(x >= 0)),
  list("result_qualifier", "Result qualifier code", "\"=\", \"<\" or \">\"", "ResultQualCode", "Renamed only",
       paste0(DICT, ": \"A code that indicates specific details about the analytical result... Default value is '=', which means that the recorded result is the actual result.\" Meaning of \"<\" and \">\": not defined in the dictionary (it points to an external list). Water Boards data-entry guidance uses this field to record \">\" and non-detect results; in this file every \"<\" result is recorded as 375 and every \">\" result as 3,333,333 or 4,000,000, so read as below the test's lower limit and above its upper limit. Not confirmed by the publisher (a limitation); read as below/above the test's limit."),
       function(x) all(x %in% c("=", "<", ">"))),
  list("below_limit", "Result is below the test's limit (recorded as 375, meaning 375 or less)", "1 = yes, 0 = no", "ResultQualCode",
       "1 if result_qualifier is \"<\" (step 5)", "Derived. \"<\" read as below the test's lower limit (recorded as 375); not confirmed by the publisher, see result_qualifier (a limitation).", function(x) all(x %in% c(0, 1))),
  list("above_limit", "Result is capped at the test's upper limit (true value is higher)", "1 = yes, 0 = no", "ResultQualCode",
       "1 if result_qualifier is \">\" (step 6)", "Derived. \">\" read as above the test's upper limit (true value is higher); not confirmed by the publisher, see result_qualifier (a limitation).", function(x) all(x %in% c(0, 1))),
  list("log10_bacteria", "Enterococcus level on a log scale (numeric target)", "log10 of (DNA copies per 100 mL + 1)", "Result",
       "log10(result_copies_100ml + 1) (step 10)", "Derived. 0 = a result of 0; 3.15 = the 1,413 standard.", function(x) all(x >= 0)),
  list("exceeds_1413", "Above the state safety standard (yes-or-no target)", "1 = above 1,413 copies per 100 mL, 0 = not", "Result",
       "1 if result_copies_100ml > 1,413 (step 11)", "Derived. Standard: 1,413 DNA copies per 100 mL (San Diego County ddPCR threshold).", function(x) all(x %in% c(0, 1))),
  list("rain_same_day_in", "Rainfall on the sample date", "inches", "PRCP (NOAA)", "Joined by date (step 12)",
       paste0(NOAA, ". PRCP = daily precipitation. Hours of the observation day: not stated in the GHCN-Daily readme checked 2026-12-10; read as the calendar day at the airport. A limitation for samples taken early in the morning, when part of a storm may fall on the previous day's total."), function(x) all(x >= 0)),
  list("rain_prev_1d_in", "Rainfall on the day before the sample", "inches", "PRCP (NOAA)", "PRCP of sample_date minus 1 day (step 12)",
       NOAA, function(x) all(x >= 0)),
  list("rain_prev_3d_in", "Total rainfall over the 3 days before the sample", "inches", "PRCP (NOAA)", "Sum of PRCP for sample_date minus 1, 2 and 3 days (step 12)",
       NOAA, function(x) all(x >= 0)),
  list("days_since_rain", "Days since the last day with at least 0.2 inch of rain", "days (0 = at least 0.2 in on the sample date)", "PRCP (NOAA)",
       "sample_date minus the latest date on or before it with PRCP >= 0.2 (step 12)",
       "Derived. 0.2 inch is the County's rain-advisory trigger.", function(x) all(x >= 0 & x == round(x))),
  list("within_72h_of_rain", "Within 3 days of at least 0.2 inch of rain", "1 = yes, 0 = no", "PRCP (NOAA)",
       "1 if days_since_rain <= 3 (step 12)", "Derived; mirrors the County's 72-hour advisory.", function(x) all(x %in% c(0, 1)))
)

names_cb <- vapply(cb, `[[`, "", 1)
problems <- c()
if (!setequal(names_cb, names(d))) problems <- c(problems, paste("Columns in data but not in codebook:", paste(setdiff(names(d), names_cb), collapse = ", "),
                                                             "| In codebook but not in data:", paste(setdiff(names_cb, names(d)), collapse = ", ")))

fmt <- function(x) format(signif(x, 4), big.mark = ",", scientific = FALSE, trim = TRUE)
rows <- lapply(cb, function(e) {
  x <- d[[e[[1]]]]
  type <- if (inherits(x, "Date")) "date" else if (is.numeric(x)) {
    if (all(na.omit(x) %in% c(0, 1))) "binary (0/1)" else if (all(na.omit(x) == round(na.omit(x)))) "integer" else "numeric"
  } else "text"
  miss <- sprintf("%.1f%%", 100 * mean(is.na(x)))
  rng <- if (inherits(x, "Date")) paste(min(x, na.rm = TRUE), "to", max(x, na.rm = TRUE)) else
    if (type == "binary (0/1)") paste0("0 (", sum(x == 0, na.rm = TRUE), "), 1 (", sum(x == 1, na.rm = TRUE), ")") else
    if (is.numeric(x)) paste(fmt(min(x, na.rm = TRUE)), "to", fmt(max(x, na.rm = TRUE))) else {
      u <- unique(na.omit(x))
      if (length(u) <= 12) paste(u, collapse = ", ") else paste(length(u), "distinct values")
    }
  ok <- tryCatch(isTRUE(e[[7]](na.omit(x))), error = function(err) FALSE)
  if (!ok) problems <<- c(problems, paste0(e[[1]], ": values fall outside the expected range (", rng, ")"))
  data.frame(Name = e[[1]], Label = e[[2]], Type = type, Units = e[[3]], `Allowed values or range` = rng,
             `Share missing` = miss, `From (raw column)` = e[[4]], Transformation = e[[5]], Notes = e[[6]],
             check.names = FALSE, stringsAsFactors = FALSE)
})
tb <- do.call(rbind, rows)
esc <- function(x) gsub("\\|", "/", x)
writeLines(c("# Codebook", "",
             paste0("_Built by scripts/04_build_codebook.R on ", format(Sys.time(), "%Y-%m-%d %H:%M %Z"),
                    " from data/processed/beach_samples_clean.csv (", format(nrow(d), big.mark = ","), " rows, ", ncol(d),
                    " columns). Type, share missing and range are computed from the data. One row of the data is one water sample._"), "",
             paste0("| ", paste(names(tb), collapse = " | "), " |"), paste0("|", paste(rep("---", ncol(tb)), collapse = "|"), "|"),
             apply(tb, 1, function(r) paste0("| ", paste(esc(r), collapse = " | "), " |"))),
           "documentation/codebook.md")

cat("Codebook written: documentation/codebook.md (", nrow(tb), "variables )\n")
if (length(problems)) { cat("\nMISMATCHES:\n"); cat(paste("-", problems), sep = "\n") } else cat("Check: every variable matches its stated range and allowed values; 0 mismatches.\n")
