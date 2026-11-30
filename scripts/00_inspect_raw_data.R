# 00_inspect_raw_data.R
# Prompt 2.2: read-only inspection of the raw state bacteria file.
# Reads data/raw only. Changes, renames and saves no data.
# A copy of the printed report is written to scratch/ (ignored by Git) so it can be reviewed.
# Run from the project folder:  source("scripts/00_inspect_raw_data.R")

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
})

main <- function() {
  raw_file <- list.files("data/raw", pattern = "^safetoswim_geomeans_2020-present.*\\.csv$",
                         full.names = TRUE)
  if (length(raw_file) != 1) {
    stop("Expected exactly one state bacteria CSV in data/raw; found ", length(raw_file))
  }

  dir.create("scratch", showWarnings = FALSE)
  sink("scratch/00_inspect_report.txt", split = TRUE)
  on.exit(sink(), add = TRUE)

  cat("Run at:", format(Sys.time()), "\n")
  cat("File:", basename(raw_file), "  Size (bytes):", file.size(raw_file), "\n\n")

  # Read every column as text so nothing is changed or guessed while reading
  d <- read_csv(raw_file, col_types = cols(.default = col_character()),
                na = character(), progress = FALSE)

  cat("== 1. Size ==\n")
  cat("Rows:", nrow(d), "  Columns:", ncol(d), "\n")
  cat("Row count stated on the publisher's page: not stated\n")
  cat("Reading problems reported by readr:", nrow(problems(d)), "\n\n")

  # ---- Column profile ----
  placeholders <- c("Not Recorded", "NR", "-88", "-88.0", "None", "Not Applicable")
  prof <- do.call(rbind, lapply(names(d), function(col) {
    x <- d[[col]]
    miss <- x == "" | x == "NA"
    v <- x[!miss]
    is_num  <- length(v) > 0 && !anyNA(suppressWarnings(as.numeric(v)))
    is_date <- length(v) > 0 && !is_num && all(grepl("^\\d{4}-\\d{2}-\\d{2}", v))
    data.frame(
      column          = col,
      type            = if (length(v) == 0) "empty" else if (is_num) "numeric" else if (is_date) "date" else "text",
      pct_missing     = round(100 * mean(miss), 1),
      pct_placeholder = round(100 * mean(x %in% placeholders), 1),
      distinct        = length(unique(v))
    )
  }))
  cat("== 2. Every column: type, % blank, % dictionary placeholder codes",
      "(Not Recorded / NR / -88 / None / Not Applicable), distinct non-blank values ==\n")
  print(prof, row.names = FALSE)
  cat("\nNumeric:", sum(prof$type == "numeric"), " Text (categorical):", sum(prof$type == "text"),
      " Date:", sum(prof$type == "date"), " Entirely blank:", sum(prof$type == "empty"), "\n")
  two <- prof$column[prof$type == "text" & prof$distinct == 2]
  cat("Text columns with exactly two categories:",
      if (length(two)) paste(two, collapse = ", ") else "none", "\n\n")

  # ---- Dates ----
  sdate <- as.Date(substr(d$SampleDate, 1, 10))
  cat("== 3. SampleDate range (whole file) ==\n")
  cat("Earliest:", format(min(sdate, na.rm = TRUE)), "  Latest:", format(max(sdate, na.rm = TRUE)), "\n")
  cat("Rows with the 1950-01-01 'unknown date' default:", sum(sdate == as.Date("1950-01-01"), na.rm = TRUE), "\n\n")

  key <- c("Program", "ParentProject", "StationName", "StationCode", "SampleDate", "Analyte",
           "MethodName", "Unit", "Result", "ResultQualCode", "DataQuality", "RegionNumber")
  cat("== 4. Five sample rows, whole file (12 key columns of", ncol(d), ") ==\n")
  print(as.data.frame(head(d[, key], 5)), row.names = FALSE)

  # ---- San Diego region ----
  r9 <- d[d$RegionNumber %in% c("9", "9.0"), ]
  cat("\n== 5. San Diego Regional Board area (RegionNumber 9):", nrow(r9), "rows ==\n")
  cat("-- ParentProject --\n");  print(as.data.frame(count(r9, ParentProject, sort = TRUE)), row.names = FALSE)
  cat("-- Analyte --\n");        print(as.data.frame(count(r9, Analyte, sort = TRUE)), row.names = FALSE)

  sd <- d[grepl("San Diego", d$ParentProject, fixed = TRUE) &
          grepl("enterococc", d$Analyte, ignore.case = TRUE), ]
  cat("\n== 6. San Diego County enterococcus rows (ParentProject contains 'San Diego'; in memory only) ==\n")
  cat("Rows:", nrow(sd), "  Stations:", length(unique(sd$StationCode)), "\n")
  cat("-- Method and unit --\n")
  print(as.data.frame(count(sd, MethodName, Unit, sort = TRUE)), row.names = FALSE)
  cat("-- Rows by year and method --\n")
  print(as.data.frame(count(mutate(sd, year = substr(SampleDate, 1, 4)), year, MethodName)), row.names = FALSE)

  # ---- DNA-method rows since the countywide switch ----
  dd <- sd[grepl("pcr", sd$MethodName, ignore.case = TRUE) &
           as.Date(substr(sd$SampleDate, 1, 10)) >= as.Date("2022-05-05"), ]
  res <- suppressWarnings(as.numeric(dd$Result))
  cat("\n== 7. San Diego enterococcus, PCR method, on or after 2022-05-05 ==\n")
  cat("Rows:", nrow(dd), "  Stations:", length(unique(dd$StationCode)),
      "  Dates:", format(min(as.Date(substr(dd$SampleDate, 1, 10)))), "to",
      format(max(as.Date(substr(dd$SampleDate, 1, 10)))), "\n")
  cat("Result missing or not a number:", sum(is.na(res)), "of", length(res), "\n")
  cat("Result summary:\n"); print(summary(res))
  cat("Results above 1,413:", sum(res > 1413, na.rm = TRUE), "of", sum(!is.na(res)),
      sprintf("(%.1f%%)\n", 100 * mean(res > 1413, na.rm = TRUE)))
  cat("-- ResultQualCode --\n"); print(as.data.frame(count(dd, ResultQualCode, sort = TRUE)), row.names = FALSE)
  cat("-- DataQuality --\n");    print(as.data.frame(count(dd, DataQuality, sort = TRUE)), row.names = FALSE)
  cat("-- SampleTypeCode --\n"); print(as.data.frame(count(dd, SampleTypeCode, sort = TRUE)), row.names = FALSE)
  cat("-- Five sample rows --\n")
  print(as.data.frame(head(dd[, key], 5)), row.names = FALSE)

  # ---- Uniqueness: is one row one water sample? ----
  k1 <- paste(dd$StationCode, dd$SampleDateTime)
  k2 <- paste(k1, dd$CollectionReplicate, dd$ResultsReplicate, dd$SampleTypeCode)
  cat("\n== 8. Uniqueness test (section 7 rows) ==\n")
  cat("Duplicated station + sample date-time:", sum(duplicated(k1)), "\n")
  cat("Duplicated after adding collection replicate, lab replicate and sample type:", sum(duplicated(k2)), "\n")
  dup_keys <- unique(k1[duplicated(k1)])[1:3]
  if (!is.na(dup_keys[1])) {
    cat("-- Example duplicated groups --\n")
    print(as.data.frame(dd[k1 %in% dup_keys,
          c("StationCode", "SampleDateTime", "CollectionReplicate", "ResultsReplicate",
            "SampleTypeCode", "Result", "DataSource")]), row.names = FALSE)
  }
  invisible(NULL)
}

main()
