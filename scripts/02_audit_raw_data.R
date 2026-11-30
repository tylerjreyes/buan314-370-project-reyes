# 02_audit_raw_data.R
# Prompt 5.1: audit the raw data before any cleaning. Report only:
# fixes nothing, drops nothing, saves no data file.
# Writes documentation/data_audit.md (a report) and prints a short summary.
# Run from the project folder:  source("scripts/02_audit_raw_data.R")

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
})

BACTERIA_FILE <- "data/raw/safetoswim_geomeans_2020-present.csv"
RAIN_FILE     <- "data/raw/noaa_rainfall_USW00023188_2021-10_2025-12.csv"

# Field names exactly as listed in the publisher's data dictionary (PDF, updated 11/06/2025)
DICTIONARY_FIELDS <- c(
  "Program", "ParentProject", "Project", "StationName", "StationCode", "SampleDate", "CollectionTime",
  "LocationCode", "CollectionDepth", "UnitCollectionDepth", "SampleTypeCode", "CollectionReplicate",
  "ResultsReplicate", "LabBatch", "LabSampleID", "MatrixName", "MethodName", "Analyte", "Unit", "Result",
  "Observation", "MDL", "RL", "ResultQualCode", "QACode", "BatchVerification", "ComplianceCode",
  "SampleComments", "CollectionComments", "ResultsComments", "BatchComments", "EventCode", "ProtocolCode",
  "SampleAgency", "GroupSamples", "CollectionMethodName", "Latitude", "Longitude",
  "CollectionDeviceDescription", "CalibrationDate", "PositionWaterColumn", "PrepPreservationName",
  "PrepPreservationDate", "DigestExtractMethod", "DigestExtractDate", "AnalysisDate", "DilutionFactor",
  "ExpectedValue", "LabAgency", "SubmittingAgency", "SubmissionCode", "OccupationMethod", "StartingBank",
  "DistanceFromBank", "UnitDistanceFromBank", "StreamWidth", "UnitStreamWidth", "StationWaterDepth",
  "UnitStationWaterDepth", "HydroMod", "HydroModLoc", "LocationDetailWQ Comments", "ChannelWidth",
  "UpstreamLength", "DownStreamLength", "TotalReach", "LocationDetailBA Comments", "SampleID",
  "DW_AnalyteName", "Datum", "DataSource", "SampleDateTime", "Region Number", "DataQuality",
  "DataQualityIndicator", "ResultSub", "ResultSubComments", "30DayGeoMean", "30DayCount",
  "30DayCutoffDate", "6WeekGeoMean", "6WeekCount", "6WeekCutoffDate")
# File column -> dictionary field, where the names differ in more than spacing
ALIASES <- c(TargetLatitude = "Latitude", TargetLongitude = "Longitude",
             GeoMean_30Day = "30DayGeoMean", Count_30Day = "30DayCount", CutoffDate_30Day = "30DayCutoffDate",
             GeoMean_6Week = "6WeekGeoMean", Count_6Week = "6WeekCount", CutoffDate_6Week = "6WeekCutoffDate")

# ---------- helpers ----------
esc <- function(x) { x <- as.character(x); x[is.na(x)] <- "NA"; gsub("\\|", "/", gsub("[\r\n]+", " ", x)) }
md_table <- function(df) {
  df <- as.data.frame(df, stringsAsFactors = FALSE)
  if (nrow(df) == 0) return("_(no rows)_")
  body <- vapply(seq_len(nrow(df)), function(i) paste0("| ", paste(esc(unlist(df[i, ])), collapse = " | "), " |"), "")
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"), body)
}
num_fmt <- function(x) format(signif(x, 4), big.mark = ",", scientific = FALSE, trim = TRUE)

profile <- function(d) {
  do.call(rbind, lapply(names(d), function(col) {
    x <- d[[col]]
    miss <- x == "" | x == "NA"
    v <- x[!miss]
    nv <- suppressWarnings(as.numeric(v))
    is_num  <- length(v) > 0 && !anyNA(nv)
    is_date <- length(v) > 0 && !is_num && all(grepl("^\\d{4}-\\d{2}-\\d{2}", v))
    type <- if (length(v) == 0) "empty" else if (is_num) "numeric" else if (is_date) "date/time" else "text"
    mn <- md <- mean_ <- mx <- top <- ""
    if (is_num) {
      mn <- num_fmt(min(nv)); md <- num_fmt(median(nv)); mean_ <- num_fmt(mean(nv)); mx <- num_fmt(max(nv))
    } else if (is_date) {
      mn <- substr(min(v), 1, 19); mx <- substr(max(v), 1, 19)
    }
    if (!is_num && length(v) > 0) {
      tb <- sort(table(v), decreasing = TRUE)[1:min(3, length(unique(v)))]
      top <- paste0(substr(names(tb), 1, 40), " (", format(as.integer(tb), big.mark = ","), ")", collapse = "; ")
    }
    data.frame(Column = col, Type = type, `Share missing` = sprintf("%.1f%%", 100 * mean(miss)),
               `Distinct values` = format(length(unique(v)), big.mark = ","),
               Minimum = mn, Median = md, Mean = mean_, Maximum = mx,
               `Most common values (count)` = top, check.names = FALSE, stringsAsFactors = FALSE)
  }))
}

examples <- function(df, rows, cols) {
  if (length(rows) == 0) return("_(none)_")
  md_table(df[head(rows, 3), cols])
}

# ---------- read ----------
d <- read_csv(BACTERIA_FILE, col_types = cols(.default = col_character()), na = character(), progress = FALSE)
rain <- read_csv(RAIN_FILE, col_types = cols(.default = col_character()), na = character(), progress = FALSE)

d$.date <- as.Date(substr(d$SampleDate, 1, 10))
scope_rows <- which(grepl("San Diego", d$ParentProject, fixed = TRUE) &
                    grepl("enterococc", d$Analyte, ignore.case = TRUE) &
                    grepl("pcr", d$MethodName, ignore.case = TRUE) &
                    d$.date >= as.Date("2022-05-05") & d$.date <= as.Date("2025-12-31"))
s <- d[scope_rows, ]
s$.result <- suppressWarnings(as.numeric(s$Result))
s$.lat <- suppressWarnings(as.numeric(s$TargetLatitude))
s$.lon <- suppressWarnings(as.numeric(s$TargetLongitude))

key_cols <- c("StationCode", "StationName", "SampleDateTime", "MethodName", "Unit", "Result",
              "ResultQualCode", "MDL", "RL", "ResultSub")

# ---------- problems ----------
problems <- list()
add <- function(name, count, scope, ex) problems[[length(problems) + 1]] <<- list(name = name, count = as.numeric(count), scope = scope, ex = ex)

# 1. Duplicated identifiers
k_full <- paste(d$StationCode, d$SampleDateTime, d$Analyte, d$MethodName, d$CollectionReplicate,
                d$ResultsReplicate, d$SampleTypeCode)
dup_full <- which(duplicated(k_full) | duplicated(k_full, fromLast = TRUE))
add("Duplicated identifiers: same station, sample date-time, bacteria type, method, replicates and sample type (rows involved)",
    length(dup_full), "whole file", examples(d, dup_full, c("StationCode", "SampleDateTime", "Analyte", "MethodName", "Result", "DataSource")))
k_s <- paste(s$StationCode, s$SampleDateTime)
dup_s <- which(duplicated(k_s) | duplicated(k_s, fromLast = TRUE))
add("Duplicated identifiers in project scope: same station and sample date-time (rows involved)",
    length(dup_s), "project scope", examples(s, dup_s, key_cols))
k_sd <- paste(s$StationCode, s$.date)
sameday <- which(duplicated(k_sd) | duplicated(k_sd, fromLast = TRUE))
add("More than one sample at the same station on the same day (different times) (rows involved)",
    length(sameday), "project scope", examples(s, sameday[order(k_sd[sameday])], key_cols))

# 2. Impossible or implausible values
add("Result not a number or blank", sum(is.na(s$.result)), "project scope",
    examples(s, which(is.na(s$.result)), key_cols))
add("Result below the measurable limit (ResultQualCode \"<\")", sum(s$ResultQualCode == "<"), "project scope",
    examples(s, which(s$ResultQualCode == "<"), key_cols))
add("Result above the measurable limit (ResultQualCode \">\")", sum(s$ResultQualCode == ">"), "project scope",
    examples(s, which(s$ResultQualCode == ">"), key_cols))
add("Result equal to 0", sum(s$.result == 0, na.rm = TRUE), "project scope",
    examples(s, which(s$.result == 0), key_cols))
add("Result above 100,000 copies per 100 mL (very high; not impossible)", sum(s$.result > 1e5, na.rm = TRUE), "project scope",
    examples(s, which(s$.result > 1e5)[order(-s$.result[which(s$.result > 1e5)])], key_cols))
add("MDL or RL holds the dictionary's placeholder -88 (unknown)", sum(s$MDL %in% c("-88", "-88.0") | s$RL %in% c("-88", "-88.0")),
    "project scope", examples(s, which(s$MDL %in% c("-88", "-88.0") | s$RL %in% c("-88", "-88.0")), key_cols))
bad_xy <- which(is.na(s$.lat) | is.na(s$.lon) | s$.lat < 32.5 | s$.lat > 33.5 | s$.lon < -117.7 | s$.lon > -116.9)
add("Latitude/longitude missing or outside San Diego County's coast (32.5-33.5 N, 116.9-117.7 W)", length(bad_xy),
    "project scope", examples(s, bad_xy, c("StationCode", "StationName", "TargetLatitude", "TargetLongitude")))

# 3. Categories spelled more than one way
nm <- s |> distinct(StationCode, StationName) |> count(StationCode) |> filter(n > 1)
rows_nm <- which(s$StationCode %in% nm$StationCode)
add("Station codes recorded with more than one station name (rows involved)", length(rows_nm), "project scope",
    examples(s, rows_nm[!duplicated(paste(s$StationCode[rows_nm], s$StationName[rows_nm]))], c("StationCode", "StationName")))
code_only <- which(s$StationName == s$StationCode)
add(paste0("Station name is only the code, with no place name (", length(unique(s$StationCode[code_only])), " stations; rows involved)"),
    length(code_only), "project scope",
    examples(s, code_only[!duplicated(s$StationCode[code_only])], c("StationCode", "StationName", "TargetLatitude", "TargetLongitude")))
xy <- s |> distinct(StationCode, TargetLatitude, TargetLongitude) |> count(StationCode) |> filter(n > 1)
rows_xy <- which(s$StationCode %in% xy$StationCode)
add("Station codes recorded with more than one latitude/longitude (rows involved)", length(rows_xy), "project scope",
    examples(s, rows_xy[!duplicated(paste(s$StationCode[rows_xy], s$TargetLatitude[rows_xy]))], c("StationCode", "TargetLatitude", "TargetLongitude")))
ent_spell <- unique(d$Analyte[grepl("enterococc", d$Analyte, ignore.case = TRUE)])
add(paste0("Spellings of the enterococcus bacteria name in the whole file: ", paste(ent_spell, collapse = "; ")),
    length(ent_spell) - 1, "whole file (count = extra spellings beyond one)", "_(see name)_")
ent_units <- d[grepl("enterococc", d$Analyte, ignore.case = TRUE), ] |> count(MethodName, Unit) |> group_by(MethodName) |> filter(n() > 1) |> ungroup()
add("Enterococcus methods reported in more than one unit (whole file; outside project scope)", nrow(ent_units),
    "whole file", md_table(ent_units))

# 4. Dates outside the stated period
out_file <- which(d$.date < as.Date("2020-01-01") | d$.date > as.Date("2026-11-30"))
add("Sample dates before 2020-01-01 or after the download date (2026-11-30)", length(out_file), "whole file",
    examples(d, out_file, c("StationCode", "SampleDate", "Analyte")))
sd_after <- which(grepl("San Diego", d$ParentProject, fixed = TRUE) & grepl("enterococc", d$Analyte, ignore.case = TRUE) &
                  grepl("pcr", d$MethodName, ignore.case = TRUE) & d$.date > as.Date("2025-12-31"))
add("San Diego ddPCR enterococcus samples after 2025-12-31 (the end of the stated period)", length(sd_after), "whole file",
    examples(d, sd_after, c("StationCode", "SampleDate", "Result")))
t0 <- which(grepl("00:00:00$", s$CollectionTime) | s$CollectionTime %in% c("", "NA"))
add("Collection time unknown (recorded as 00:00, the dictionary's default for unknown)", length(t0), "project scope",
    examples(s, t0, c("StationCode", "SampleDate", "CollectionTime", "SampleDateTime")))

# 5. Columns stored as the wrong type
add("Result is stored as text in the file (the dictionary says it is kept as text to retain trailing zeros); must be converted to a number",
    nrow(s), "project scope (every row)", examples(s, 1:3, c("StationCode", "Result")))
add("SampleDate and CollectionTime are stored as date-time text; CollectionTime carries a dummy date of 1900-01-01",
    sum(grepl("^1900-01-01", s$CollectionTime)), "project scope", examples(s, 1:3, c("SampleDate", "CollectionTime", "SampleDateTime")))
add("DataQuality is \"Unknown data quality\" (not reviewed by the project, per the dictionary)",
    sum(s$DataQuality == "Unknown data quality"), "project scope", examples(s, 1:3, c("StationCode", "DataQuality", "DataQualityIndicator")))

# 6. Columns the data dictionary does not explain
norm <- function(x) tolower(gsub("[ _]", "", x))
mapped <- ifelse(names(d) %in% names(ALIASES), ALIASES[names(d)], names(d))
mapped <- mapped[names(d) != ".date"]; file_cols <- setdiff(names(d), ".date")
undoc <- file_cols[!norm(mapped) %in% norm(DICTIONARY_FIELDS)]
renamed <- file_cols[file_cols != mapped & norm(mapped) %in% norm(DICTIONARY_FIELDS) | (norm(file_cols) %in% norm(DICTIONARY_FIELDS) & !file_cols %in% DICTIONARY_FIELDS)]
absent <- DICTIONARY_FIELDS[!norm(DICTIONARY_FIELDS) %in% norm(mapped)]
add(paste0("Columns not explained by the data dictionary: ", if (length(undoc)) paste(undoc, collapse = ", ") else "none"),
    length(undoc), "whole file", "_(column names only)_")
add(paste0("Columns documented under a different name in the dictionary: ",
           if (length(renamed)) paste(paste0(renamed, " = ", mapped[match(renamed, file_cols)]), collapse = "; ") else "none"),
    length(renamed), "whole file", "_(column names only)_")
add(paste0("Dictionary fields missing from the file: ", if (length(absent)) paste(absent, collapse = ", ") else "none"),
    length(absent), "whole file", "_(column names only)_")

# 7. Rainfall file
rd <- as.Date(rain$DATE); rp <- suppressWarnings(as.numeric(rain$PRCP))
add("Rainfall: missing, negative or non-numeric daily values", sum(is.na(rp) | rp < 0), "rainfall file",
    examples(rain, which(is.na(rp) | rp < 0), names(rain)))
add("Rainfall: duplicated or missing calendar days", sum(duplicated(rd)) + (as.integer(max(rd) - min(rd)) + 1 - length(unique(rd))),
    "rainfall file", "_(none expected)_")
add("Rainfall: very large daily totals (2 inches or more; plausible in a storm, flagged to check)", sum(rp >= 2, na.rm = TRUE),
    "rainfall file", examples(rain, which(rp >= 2), names(rain)))

# ---------- write the audit ----------
prof_full  <- profile(d[, setdiff(names(d), ".date")])
prof_scope <- profile(s[, c("StationCode", "StationName", "SampleDate", "CollectionTime", "SampleDateTime", "MethodName",
                            "Unit", "Result", "ResultQualCode", "MDL", "RL", "ResultSub", "TargetLatitude",
                            "TargetLongitude", "DataQuality", "SampleAgency", "DataSource")])
prof_rain  <- profile(rain)

summary_tbl <- data.frame(Problem = vapply(problems, `[[`, "", "name"),
                          Count = format(vapply(problems, `[[`, 0, "count"), big.mark = ","),
                          Scope = vapply(problems, `[[`, "", "scope"), stringsAsFactors = FALSE)

out <- c(
  "# Data audit (raw data, before cleaning)",
  "",
  paste0("_Written by scripts/02_audit_raw_data.R on ", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), ". Report only: nothing was fixed, dropped or saved._"),
  "",
  paste0("- **Bacteria file:** ", basename(BACTERIA_FILE), ", ", format(nrow(d), big.mark = ","), " rows x ", ncol(d) - 1, " columns."),
  paste0("- **Project scope** (used below where marked): San Diego County (ParentProject contains \"San Diego\"), enterococcus, ddPCR method, 2022-05-05 to 2025-12-31: ",
         format(nrow(s), big.mark = ","), " rows at ", length(unique(s$StationCode)), " stations. This is a filter for the audit only; no rows were removed from any file."),
  paste0("- **Rainfall file:** ", basename(RAIN_FILE), ", ", nrow(rain), " rows x ", ncol(rain), " columns."),
  "",
  "## Column profile: whole bacteria file",
  "", md_table(prof_full), "",
  "## Column profile: project scope (columns the project uses)",
  "", md_table(prof_scope), "",
  "## Column profile: rainfall file",
  "", md_table(prof_rain), "",
  "## Problems found",
  "", md_table(summary_tbl), "",
  "## Example rows for each problem", ""
)
for (i in seq_along(problems)) {
  out <- c(out, paste0("### ", i, ". ", problems[[i]]$name), "",
           paste0("Count: ", format(problems[[i]]$count, big.mark = ","), " (", problems[[i]]$scope, ")"), "",
           problems[[i]]$ex, "")
}
writeLines(out, "documentation/data_audit.md")

cat("Audit written to documentation/data_audit.md\n\nProblems found:\n")
print(summary_tbl, row.names = FALSE, right = FALSE)
