# run_all.R
# Prompt 9.1: master script. Runs every numbered script in order, each in its own clean
# environment, and reports each step as it finishes. At the end it prints the total time
# and every file the run wrote or changed.
#
# How to run: open buan314-370-project-reyes.Rproj in RStudio, then in the Console type
#   source("run_all.R")
# Needs internet the first time only (step 01 downloads the ~400 MB state bacteria file).
# A copy of everything printed is saved in scratch/run_all_log.txt.

if (!file.exists("buan314-370-project-reyes.Rproj"))
  stop("Run this from the project folder: open buan314-370-project-reyes.Rproj in RStudio first.")

needed <- c("readr", "dplyr", "tidyr", "ggplot2", "stringr", "jsonlite")
missing <- needed[!vapply(needed, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Missing packages: ", paste(missing, collapse = ", "),
                          ". Restore them first (see README, step 3).")

for (d in c("scratch", "data/processed", "output/tables", "output/figures", "docs"))
  dir.create(d, showWarnings = FALSE, recursive = TRUE)

STEPS <- data.frame(
  # 01 runs first: in a fresh copy the 416 MB state file is not there until it downloads it
  script = c("01_download_data.R", "00_inspect_raw_data.R", "00_screen_correlation.R",
             "02_audit_raw_data.R", "03_clean_data.R", "03b_validate_data.R",
             "04_build_codebook.R", "05_explore.R", "06_figure_style.R", "07_figures.R",
             "08_models.R", "08b_scenarios.R", "09_record_versions.R",
             "10_report_tables.R", "11_page_data.R"),
  what = c("Download raw data (skips files already present)", "Inspect the raw bacteria file",
           "Screen correlations (rain vs bacteria)", "Audit the raw data",
           "Clean and join into the processed file", "Validate the processed data (33 tests)",
           "Build the codebook", "Exploration tables and correlation matrix",
           "Figure style, palette and color-vision check", "Report figures",
           "Fit both regression models", "Scenario predictions",
           "Record R and package versions", "Report tables, equations and figures",
           "Data for the interactive page"),
  stringsAsFactors = FALSE)

run_start <- Sys.time()
cat("Run started", format(run_start, "%Y-%m-%d %H:%M:%S %Z"), "\n")
cat(R.version.string, "\n\n")
timing <- data.frame(step = integer(), script = character(), seconds = numeric(), status = character())

KEEP <- c(ls(globalenv()), "KEEP", "i", "f", "t0", "env", "out", "secs")
for (i in seq_len(nrow(STEPS))) {
  # some scripts load 06_figure_style.R into the global environment; clear it between steps
  rm(list = setdiff(ls(globalenv()), KEEP), envir = globalenv())
  f <- file.path("scripts", STEPS$script[i])
  cat(sprintf("[%2d/%d] %-26s %s ... ", i, nrow(STEPS), STEPS$script[i], STEPS$what[i]))
  t0 <- Sys.time()
  env <- new.env(parent = globalenv())          # clean environment for each script
  out <- tryCatch({
    capture.output(suppressMessages({
      source(f, local = env)
      if (STEPS$script[i] == "06_figure_style.R") env$style_check()   # sample figure + color check
    }))
    "ok"
  }, error = function(e) conditionMessage(e))
  while (sink.number() > 0) sink()             # close any report a script left open
  graphics.off()
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  timing <- rbind(timing, data.frame(step = i, script = STEPS$script[i], seconds = round(secs, 1),
                                     status = if (out == "ok") "ok" else "FAILED"))
  if (out != "ok") {
    cat("FAILED\n\nError in", f, ":\n", out, "\n")
    stop("Run stopped at step ", i, " (", STEPS$script[i], "). Nothing after it was run.")
  }
  cat(sprintf("done (%.1f s)\n", secs))
}

total <- as.numeric(difftime(Sys.time(), run_start, units = "secs"))
cat(sprintf("\nAll %d steps finished in %.1f minutes.\n", nrow(STEPS), total / 60))

# ---------- Files this run wrote or changed ----------
files <- list.files(c("data", "output", "documentation", "docs", "scratch"), recursive = TRUE, full.names = TRUE)
info <- file.info(files)
written <- files[info$mtime >= run_start - 1]
cat("\nFiles written or changed by this run (", length(written), "):\n", sep = "")
cat(paste0("  ", sort(written)), sep = "\n")

sink("scratch/run_all_log.txt")
cat("Run started", format(run_start, "%Y-%m-%d %H:%M:%S %Z"), "|", R.version.string, "\n\n")
print(timing, row.names = FALSE)
cat(sprintf("\nTotal: %.1f minutes\n\nFiles written or changed (%d):\n", total / 60, length(written)))
cat(paste0("  ", sort(written)), sep = "\n")
sink()
