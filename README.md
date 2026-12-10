# When Is It Safe to Surf After Rain? Bacteria Levels at San Diego Beaches

**Author:** Tyler Reyes
**Course:** BUAN 314-370, University of San Diego, Knauss School of Business
**Language:** R

**Interactive report:** https://tylerjreyes.github.io/buan314-370-project-reyes/

**Postmortem:** [documentation/postmortem.md](documentation/postmortem.md)

## Deliverables

| Deliverable | Link |
|---|---|
| Static report (PDF) | [report/report.pdf](report/report.pdf) (LaTeX source in `report/static`, compiled in Overleaf) |
| Interactive report (GitHub Pages) | [https://tylerjreyes.github.io/buan314-370-project-reyes/](https://tylerjreyes.github.io/buan314-370-project-reyes/) |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) (evidence: [documentation/postmortem_evidence.md](documentation/postmortem_evidence.md)) |

## Problem statements

**Descriptive (what happened).** The San Diego County beach-program manager wants to compare bacteria levels and the percentage of samples above the state safety standard of 1,413 DNA copies per 100 mL across San Diego County beaches from May 2022 through December 2025. Each row represents one water sample, compared by month, days since rainfall of at least 0.2 inches, whether the site is near a river, lagoon, or storm-drain outlet based on county records, and whether the beach is along the South Bay shoreline (yes/no), to determine if the 72-hour warning rule should change. The South Bay shoreline includes beaches from the Mexico border to Coronado that may be affected by Tijuana River flows.

**Predictive (what could happen).** Each morning before lab results come back, the San Diego County beach-program manager wants to predict bacteria levels in DNA copies per 100 mL and whether they will exceed 1,413 DNA copies per 100 mL. Using individual water samples from May 2022 through December 2025, the predictions would consider rainfall totals from the previous 1–3 days, days since rain, month, beach location, nearby outlets identified in county records, and whether the beach is along the South Bay shoreline (yes/no) to help decide whether to post or lift warnings.

**Prescriptive (what should be done).** The San Diego County beach-program manager needs to decide how many days to keep warnings posted at each beach after rainfall of at least 0.2 inches, using individual water samples collected from May 2022 through December 2025. The goal is to minimize warning days when bacteria levels are below 1,413 DNA copies per 100 mL while keeping the percentage of sampled days without warnings that exceed this standard under 5%, using the current number of weekly water samples. The recommended warning length may differ for South Bay beaches because elevated bacteria levels can also occur during dry weather.

## Data

| | Bacteria samples | Rainfall |
|---|---|---|
| Source | California State Water Resources Control Board, *Surface Water - Fecal Indicator Bacteria Monitoring Results, 2020 to present*, California Open Data Portal ([data.ca.gov](https://data.ca.gov/dataset/surface-water-fecal-indicator-bacteria-results)) | NOAA NCEI, Global Historical Climatology Network - Daily (GHCN-Daily), station USW00023188 (San Diego International Airport), daily precipitation |
| File | `safetoswim_geomeans_2020-present.csv` (~416 MB) and its data dictionary | `noaa_rainfall_USW00023188_2021-10_2025-12.csv` |
| Used | San Diego County enterococcus samples tested by ddPCR, 2022-05-05 to 2025-12-31: 14,643 samples at 78 stations | Daily rainfall, 2021-10-01 to 2025-12-31 (1,553 days) |
| License | No license attached; listed as intended for public access and use. Water Boards Conditions of Use: public domain in general (caveat for data collected by others, here the County of San Diego) | No terms stated; NOAA data are generally public domain |
| Citation | California State Water Resources Control Board. Surface Water - Fecal Indicator Bacteria Monitoring Results, 2020 to present. California Open Data Portal. Accessed 2026-11-30. | Menne, M.J., et al. (2012). Global Historical Climatology Network - Daily (GHCN-Daily), Version 3. Station USW00023188, PRCP, 2021-10-01 to 2025-12-31. NOAA National Climatic Data Center. doi:10.7289/V5D21VHZ. Accessed 2026-11-30. |
| How to obtain | Downloaded automatically by `scripts/01_download_data.R` (too large for GitHub, so not in the repository) | Included in `data/raw/` |

Details: `documentation/data_provenance.md`. The state file is updated by the publisher. The version used has MD5 `d89c3783fc8afb185192df53716af9af` (recorded in `documentation/raw_checksums.csv`); step 01 reports whether a new download matches, and step 03 stops if the row counts differ from the ones in the cleaning plan.

## Software

- R 4.6.1 and RStudio
- Packages: readr, dplyr, tidyr, ggplot2, stringr, jsonlite (exact versions: `documentation/software_versions.txt`)

To restore the same versions, open `documentation/software_versions.txt` and paste its last lines into the R Console: they install the `remotes` package and then each package at the recorded version. Package updates can change results, so use these lines if a newer version gives different output.

## How to run

1. Install R and RStudio, then download this repository (green **Code** button → **Download ZIP**, and unzip it).
2. Open `buan314-370-project-reyes.Rproj` in RStudio.
3. In the Console, install the packages: `install.packages(c("readr", "dplyr", "tidyr", "ggplot2", "stringr", "jsonlite"))`. For the exact versions I used, paste instead the install lines at the bottom of `documentation/software_versions.txt`.
4. Restart R (**Session → Restart R**).
5. In the Console, run `source("run_all.R")`. It runs every script in order and lists the files it wrote.

**Expected run time:** about 1 minute (1.1 minutes on my Mac, 2026-12-09), plus the time to download the 416 MB state file on the first run.

## Folder map

| Folder | What it holds |
|---|---|
| `run_all.R` | Master script: runs every numbered script in order |
| `data/raw/` | Files exactly as downloaded; never edited (the state bacteria file is downloaded by step 01) |
| `data/lookup/` | Hand-made station table: place names and outlet yes/no for the 78 stations, with sources |
| `data/processed/` | `beach_samples_clean.csv`: one row per water sample, written by the scripts |
| `documentation/` | Proposal, provenance, audit, cleaning plan, wrangling log, codebook, exploration plan, figure review, model plan, prompt log |
| `scripts/` | Numbered scripts |
| `output/tables/` | Summary tables, model estimates and predictions |
| `output/figures/` | Figures for the reports (PNG and PDF) |
| `report/static/` | LaTeX source for Overleaf, and the compiled PDF |
| `docs/` | The interactive report (`index.html`), served by GitHub Pages; `palette.json` |
| `scratch/` | Printed reports from each run (not in the repository) |

## Script table

| Order | Script | What it does | Reads | Writes | Packages |
|---|---|---|---|---|---|
| 1 | `01_download_data.R` | Downloads raw files that are missing; records size, MD5 and download facts | the three source URLs | `data/raw/*`, `documentation/raw_checksums.csv`, Download record in `documentation/data_provenance.md` | readr |
| 2 | `00_inspect_raw_data.R` | Read-only first look at the raw state file | `data/raw/safetoswim_geomeans_2020-present.csv` | `scratch/00_inspect_report.txt` | readr, dplyr |
| 3 | `00_screen_correlation.R` | Read-only correlation screen of rain vs bacteria (all beaches, South Bay, rest of county) | raw state file, raw NOAA file | `scratch/00_correlation_report.txt` | readr, dplyr |
| 4 | `02_audit_raw_data.R` | Audits the raw data before cleaning (report only) | raw state file, raw NOAA file | `documentation/data_audit.md` | readr, dplyr |
| 5 | `03_clean_data.R` | Carries out the 18 approved cleaning steps, joins rainfall and the station lookup; stops if counts differ | raw files, `data/lookup/station_lookup.csv` | `data/processed/beach_samples_clean.csv`, `documentation/wrangling_log.md` | readr, dplyr |
| 6 | `03b_validate_data.R` | 33 tests on the processed data; stops if any fails | processed file, wrangling log, raw state file | `output/tables/validation_results.csv` | readr, dplyr |
| 7 | `04_build_codebook.R` | Builds the codebook; types, missing shares and ranges computed from the data | processed file | `documentation/codebook.md` | readr |
| 8 | `05_explore.R` | Tables answering the 12 exploration sub-questions; correlation matrix | processed file, raw NOAA file | `output/tables/q01`-`q13c`, `output/figures/fig_correlation_heatmap.*` | readr, dplyr, tidyr, ggplot2 |
| 9 | `06_figure_style.R` | Project theme and fixed colors; sample figure and color-vision check (`style_check()`) | none | `docs/palette.json`, `output/figures/fig00_palette.*` | ggplot2, tidyr |
| 10 | `07_figures.R` | Report figures 7, 8, 10, 11, 12 and the correlation heat map (13) | processed file, `output/tables/q12b_*.csv` | `output/figures/fig07`-`fig13.*`, `output/tables/fig11_all_beaches_30plus.csv` | readr, dplyr, ggplot2, stringr |
| 11 | `08_models.R` | Linear regression for log10 bacteria and linear probability model for above 1,413, on all rows | processed file | `output/tables/m1_*`, `m2_*`, `model_fit_summary.md`, `output/figures/fig14`-`fig16.*` | readr, dplyr, ggplot2 |
| 12 | `08b_scenarios.R` | Predictions from both models for three cases | processed file | `output/tables/scenario_predictions.csv` | readr, dplyr |
| 13 | `09_record_versions.R` | Records the R and package versions; checks no loaded package is left out | all scripts (text) | `documentation/software_versions.txt` | none beyond base R |
| 14 | `10_report_tables.R` | Builds the static report's tables, equations and appendices and copies its figures, all from output files | `output/tables/*`, `documentation/codebook.md`, `documentation/wrangling_log.md`, `output/figures/*.pdf` | `report/static/tables/*.tex`, `report/static/figures/*.pdf` | readr, dplyr |
| 15 | `11_page_data.R` | Builds the data for the interactive page from the processed data and writes it into `docs/index.html` | processed file, raw NOAA file | `output/tables/page_data.json`, data block in `docs/index.html`, "Page data" section of the wrangling log | readr, dplyr, jsonlite |

## AI-use statement

I used Claude to help write R scripts, find data sources, create visualizations, and check my wording throughout the project. I chose the topic, developed the problem statements and expectations, selected the predictors, and worked through the findings and model interpretations with AI assistance. I checked the AI's work by rerunning scripts, reviewing the 33 data tests, checking predictions by hand, and identifying inconsistencies such as the incorrect test count.
