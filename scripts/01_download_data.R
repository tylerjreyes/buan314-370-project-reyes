# 01_download_data.R
# Prompt 4.1: download the raw data into data/raw and record the download facts in
# documentation/data_provenance.md (the "Download record" table).
#
# Rules:
# - Never edits, renames or overwrites a file already in data/raw.
# - If a file is already present, it is NOT downloaded again; its checksum (MD5) is
#   compared with the one recorded in documentation/raw_checksums.csv, if any.
# - No passwords or keys: all three sources are public downloads.
#
# Run from the project folder:  source("scripts/01_download_data.R")

suppressPackageStartupMessages(library(readr))

options(timeout = 3600)  # the bacteria file is about 400 MB

sources <- data.frame(
  file = c(
    "safetoswim_geomeans_2020-present.csv",
    "safe-to-swim_data-dictionary_2025-11-06.pdf",
    "noaa_rainfall_USW00023188_2021-10_2025-12.csv"
  ),
  url = c(
    "https://data.ca.gov/dataset/6723ab78-4530-4e97-ba5e-6ffd17a4c139/resource/15a63495-8d9f-4a49-b43a-3092ef3106b9/download/safetoswim_geomeans_2020-present.csv",
    "https://publish.data.ca.gov/dataset/6723ab78-4530-4e97-ba5e-6ffd17a4c139/resource/5e8e1314-6511-4447-a392-5be07c821e92/download/safe-to-swim_data-dictionary_2025-11-06.pdf",
    "https://www.ncei.noaa.gov/access/services/data/v1?dataset=daily-summaries&stations=USW00023188&startDate=2021-10-01&endDate=2025-12-31&dataTypes=PRCP&units=standard&format=csv&includeStationName=true"
  ),
  stringsAsFactors = FALSE
)

checksum_file <- "documentation/raw_checksums.csv"
recorded <- if (file.exists(checksum_file)) read.csv(checksum_file, stringsAsFactors = FALSE) else
  data.frame(file = character(), md5 = character(), stringsAsFactors = FALSE)

record <- list()
for (i in seq_len(nrow(sources))) {
  f    <- sources$file[i]
  path <- file.path("data/raw", f)

  if (file.exists(path)) {
    how  <- "already present; not downloaded again"
    when <- format(file.mtime(path), "%Y-%m-%d %H:%M %Z")
  } else {
    cat("Downloading", f, "...\n")
    download.file(sources$url[i], path, mode = "wb", quiet = TRUE)
    how  <- "downloaded by this script"
    when <- format(Sys.time(), "%Y-%m-%d %H:%M %Z")
  }

  md5  <- unname(tools::md5sum(path))
  size <- file.size(path)
  prev <- recorded$md5[recorded$file == f]
  check <- if (length(prev) == 0) "first record" else if (identical(prev, md5)) "matches recorded checksum" else
    "DOES NOT MATCH recorded checksum (publisher may have updated the file)"

  rows <- cols <- NA
  if (grepl("\\.csv$", f)) {
    hdr  <- names(read_csv(path, n_max = 0, show_col_types = FALSE))
    cols <- length(hdr)
    rows <- nrow(read_csv(path, col_select = 1, col_types = "c", progress = FALSE))
  }

  cat(sprintf("%-48s %s | %s | %s bytes | MD5 %s | %s\n", f, how, when, format(size, big.mark = ","), md5, check))
  record[[i]] <- data.frame(file = f, url = sources$url[i], when = when, how = how,
                            size = size, md5 = md5, rows = rows, cols = cols, check = check,
                            stringsAsFactors = FALSE)
}
record <- do.call(rbind, record)

# Save checksums the first time a file is seen, so later runs can compare
new <- record[!record$file %in% recorded$file, c("file", "md5")]
if (nrow(new) > 0) write.csv(rbind(recorded, new), checksum_file, row.names = FALSE)

# Rewrite only the "Download record" table in the provenance file
prov  <- readLines("documentation/data_provenance.md")
start <- grep("^## Download record", prov)
stop_ <- grep("^## Provenance fields", prov)
table_lines <- c(
  "## Download record",
  "",
  paste0("_Written by scripts/01_download_data.R on ", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "._"),
  "",
  "| File | Address | Downloaded (date and time) | How | Size (bytes) | MD5 checksum | Rows | Columns | Checksum check |",
  "|---|---|---|---|---|---|---|---|---|",
  sprintf("| %s | %s | %s | %s | %s | %s | %s | %s | %s |", record$file, record$url, record$when, record$how,
          format(record$size, big.mark = ","), record$md5,
          ifelse(is.na(record$rows), "n/a", format(record$rows, big.mark = ",")),
          ifelse(is.na(record$cols), "n/a", record$cols), record$check),
  ""
)
writeLines(c(prov[seq_len(start - 1)], table_lines, prov[stop_:length(prov)]), "documentation/data_provenance.md")

# Verify: row counts and the first five rows of the bacteria file
cat("\nRow count stated on the publisher's page: not stated\n")
cat("Rows in bacteria file:", format(record$rows[1], big.mark = ","), " Rows in rainfall file:", record$rows[3], "\n\n")
cat("First five rows of the bacteria file (selected columns):\n")
print(as.data.frame(read_csv(file.path("data/raw", sources$file[1]), n_max = 5,
                             col_select = c(StationName, SampleDate, Analyte, MethodName, Unit, Result),
                             col_types = cols(.default = col_character()))), row.names = FALSE)
cat("\nFirst five rows of the rainfall file:\n")
print(as.data.frame(read_csv(file.path("data/raw", sources$file[3]), n_max = 5,
                             col_types = cols(.default = col_character()))), row.names = FALSE)
