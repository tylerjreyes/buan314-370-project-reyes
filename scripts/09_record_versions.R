# 09_record_versions.R
# Prompt 9.2: record the R version and the version of every package the scripts load,
# in a form that can be used to reinstall the same versions.
# Writes documentation/software_versions.txt. Changes no data.
# Run from the project folder:  source("scripts/09_record_versions.R")

# Packages the project loads (found by reading every script for library() and pkg:: calls)
PKGS <- c("readr", "dplyr", "tidyr", "ggplot2", "stringr", "jsonlite")

# Check: is any package loaded by a script missing from PKGS?
# (this script is skipped: its install lines mention remotes:: as text for the reader, not as a package it loads)
scripts <- setdiff(list.files("scripts", "\\.R$", full.names = TRUE), "scripts/09_record_versions.R")
src <- unlist(lapply(c(scripts, "run_all.R"), readLines, warn = FALSE))
src <- sub("#.*$", "", src)                                   # ignore comments
used <- unique(c(
  unlist(regmatches(src, gregexpr("(?<=library\\()[A-Za-z0-9.]+", src, perl = TRUE))),
  unlist(regmatches(src, gregexpr("[A-Za-z][A-Za-z0-9.]*(?=::)", src, perl = TRUE)))))
base_pkgs <- rownames(installed.packages(priority = "base"))
used <- setdiff(used, base_pkgs)
missing <- setdiff(used, PKGS)
if (length(missing)) stop("Packages loaded by the scripts but not recorded: ", paste(missing, collapse = ", "))

v <- vapply(PKGS, function(p) as.character(packageVersion(p)), "")
lines <- c(
  "# Software versions used for this project",
  paste0("# Recorded by scripts/09_record_versions.R on ", format(Sys.time(), "%Y-%m-%d %H:%M %Z")),
  "",
  paste0("R: ", R.version.string),
  paste0("Platform: ", R.version$platform),
  "",
  "Packages loaded by the scripts (package version):",
  paste0("  ", PKGS, " ", v),
  "",
  "# To reinstall exactly these versions, paste the lines below into the R Console:",
  'install.packages("remotes")',
  paste0('remotes::install_version("', PKGS, '", version = "', v, '", repos = "https://cloud.r-project.org", upgrade = "never")'))
writeLines(lines, "documentation/software_versions.txt")
cat(lines, sep = "\n")
cat("\nPackages loaded by the scripts but missing from the record: none\n")
