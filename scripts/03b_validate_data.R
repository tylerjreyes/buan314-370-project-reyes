# 03b_validate_data.R
# Prompt 5.5: tests that guard the processed data. Checks only; changes nothing.
# Runs every test, prints pass/fail for each, saves output/tables/validation_results.csv,
# and stops with a clear message if any test fails.
# Run from the project folder:  source("scripts/03b_validate_data.R")

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
})

# sample_datetime is stored as text (codebook); read it as text so R does not convert it to a date-time first
d <- read_csv("data/processed/beach_samples_clean.csv", col_types = cols(sample_datetime = col_character(), .default = col_guess()),
              progress = FALSE)
EXPECTED_ROWS <- 14643
results <- list()
test <- function(name, ok, detail = "") {
  results[[length(results) + 1]] <<- data.frame(Test = name, Result = ifelse(isTRUE(ok), "PASS", "FAIL"), Detail = detail,
                                                stringsAsFactors = FALSE)
}
in_range <- function(x, lo, hi) all(!is.na(x) & x >= lo & x <= hi)
binary <- c("south_bay", "outlet_nearby", "wet_season", "below_limit", "above_limit", "exceeds_1413", "within_72h_of_rain")

# 1. Identifier unique
dup <- sum(duplicated(paste(d$station_code, d$sample_datetime)))
test("Identifier (station_code + sample_datetime) is unique", dup == 0, paste(dup, "duplicated"))

# 2. Row count
test(paste("Row count equals", format(EXPECTED_ROWS, big.mark = ",")), nrow(d) == EXPECTED_ROWS, paste(nrow(d), "rows"))
test("No missing values in any column", !anyNA(d), paste(sum(is.na(d)), "missing cells"))

# 3. Numeric variables inside their codebook ranges
test("latitude within 32.5 to 33.5", in_range(d$latitude, 32.5, 33.5), paste(range(d$latitude), collapse = " to "))
test("longitude within -117.7 to -116.9", in_range(d$longitude, -117.7, -116.9), paste(range(d$longitude), collapse = " to "))
test("sample_date within 2022-05-05 to 2025-12-31", in_range(d$sample_date, as.Date("2022-05-05"), as.Date("2025-12-31")),
     paste(range(d$sample_date), collapse = " to "))
test("result_copies_100ml is 0 or more", in_range(d$result_copies_100ml, 0, Inf), paste(range(d$result_copies_100ml), collapse = " to "))
test("log10_bacteria is 0 or more", in_range(d$log10_bacteria, 0, Inf), paste(round(range(d$log10_bacteria), 3), collapse = " to "))
for (v in c("rain_same_day_in", "rain_prev_1d_in", "rain_prev_3d_in"))
  test(paste(v, "is 0 or more"), in_range(d[[v]], 0, Inf), paste(range(d[[v]]), collapse = " to "))
test("days_since_rain is a whole number, 0 or more", in_range(d$days_since_rain, 0, Inf) && all(d$days_since_rain == round(d$days_since_rain)),
     paste(range(d$days_since_rain), collapse = " to "))

# 4. Categorical variables take only their codebook values
for (v in binary) test(paste(v, "takes only 0 and 1"), all(d[[v]] %in% c(0, 1)), paste(sort(unique(d[[v]])), collapse = ", "))
test("result_qualifier takes only =, <, >", all(d$result_qualifier %in% c("=", "<", ">")), paste(sort(unique(d$result_qualifier)), collapse = " "))
test("month takes only Jan to Dec", all(d$month %in% month.abb), paste(length(unique(d$month)), "distinct"))
test("sample_datetime is YYYY-MM-DD HH:MM", all(grepl("^\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}$", d$sample_datetime)), "")
test("78 stations", n_distinct(d$station_code) == 78, paste(n_distinct(d$station_code), "stations"))

# 5. Derived variables agree with the columns they come from
test("exceeds_1413 = 1 exactly when result > 1,413", all(d$exceeds_1413 == as.integer(d$result_copies_100ml > 1413)), "")
test("log10_bacteria = log10(result + 1)", all(abs(d$log10_bacteria - log10(d$result_copies_100ml + 1)) < 1e-9), "")
test("below_limit = 1 exactly when qualifier is <", all(d$below_limit == as.integer(d$result_qualifier == "<")), paste(sum(d$below_limit), "flagged"))
test("above_limit = 1 exactly when qualifier is >", all(d$above_limit == as.integer(d$result_qualifier == ">")), paste(sum(d$above_limit), "flagged"))
test("within_72h_of_rain = 1 exactly when days_since_rain <= 3", all(d$within_72h_of_rain == as.integer(d$days_since_rain <= 3)), "")
sb <- as.integer(grepl("^IB-", d$station_code) | d$station_code %in% c("EH-010", "EH-030", "EH-050", "EH-060"))
test("south_bay matches its definition (IB- plus EH-010/030/050/060)", all(d$south_bay == sb), paste(sum(d$south_bay), "rows"))
test("each station has one latitude/longitude, one south_bay and one outlet value",
     nrow(distinct(d, station_code, latitude, longitude, south_bay, outlet_nearby)) == n_distinct(d$station_code), "")

# 6. Row accounting from the wrangling log adds up
wl <- readLines("documentation/wrangling_log.md")
rows <- grep("^\\| [0-9]+ \\|", wl, value = TRUE)
cells <- lapply(strsplit(rows, "\\|"), trimws)
before <- as.numeric(gsub(",", "", vapply(cells, `[`, "", 5)))
after  <- as.numeric(gsub(",", "", vapply(cells, `[`, "", 6)))
chain_ok <- length(before) > 1 && all(after[-length(after)] == before[-1])
test("Wrangling log: each step's rows after = next step's rows before", chain_ok, paste(length(rows), "steps"))
test("Wrangling log: last rows after = processed rows", tail(after, 1) == nrow(d), paste(tail(after, 1), "vs", nrow(d)))
raw_rows <- nrow(read_csv("data/raw/safetoswim_geomeans_2020-present.csv", col_select = 1, col_types = "c", progress = FALSE))
test("Wrangling log: first rows before = rows in the raw file", before[1] == raw_rows, paste(before[1], "vs", raw_rows, "raw"))

res <- do.call(rbind, results)
write_csv(res, "output/tables/validation_results.csv")
print(res, row.names = FALSE, right = FALSE)
cat("\n", sum(res$Result == "PASS"), "of", nrow(res), "tests passed. Saved output/tables/validation_results.csv\n")
if (any(res$Result == "FAIL")) stop("Validation FAILED: ", paste(res$Test[res$Result == "FAIL"], collapse = "; "), call. = FALSE)
