# Fresh-copy test (Prompt 9.3)

**Date:** 2026-12-09. **Copy:** ZIP of github.com/tylerjreyes/buan314-370-project-reyes at commit 35ce1cc, unzipped into Downloads/fresh_copy_test2 (outside the project). Nothing was copied from the working folder. Packages were already installed on the computer; R 4.6.1.
**Run:** `source("run_all.R")` from a restarted R session, following the README: all 13 steps ok in 1.4 minutes, including downloading the 416 MB state file.

## Problems found

| Attempt | Problem | Fix (after Tyler saw the list) |
|---|---|---|
| 1 (commit 02e23ce) | run_all.R ran 00_inspect and 00_screen before 01 downloads the state file, so a fresh copy stopped at step 1 | 01_download_data.R moved to step 1 (commit 35ce1cc) |
| 2 (commit 35ce1cc) | None. The state file downloaded on 2026-12-09 is a newer version (632,054 rows, 416,399,813 bytes; MD5 does not match the 2026-11-30 file with 631,235 rows). The 14,643 in-scope rows are unchanged, so the processed data, every result table and every figure match; only validation_results.csv records the newer raw row count | Not a fix: the publisher updates the file (the README already says so) |

## Output comparison (52 files)

| File | Fresh copy matches? |
|---|---|
| `data/processed/beach_samples_clean.csv` | Yes (identical) |
| `output/tables/fig11_all_beaches_30plus.csv` | Yes (identical) |
| `output/tables/m1_log10_bacteria_estimates.csv` | Yes (identical) |
| `output/tables/m2_exceeds_1413_estimates.csv` | Yes (identical) |
| `output/tables/model_fit_summary.md` | Yes (identical) |
| `output/tables/q01_bacteria_overall.csv` | Yes (identical) |
| `output/tables/q01b_bacteria_log_bands.csv` | Yes (identical) |
| `output/tables/q02_drivers_distribution.csv` | Yes (identical) |
| `output/tables/q03a_rain_correlation.csv` | Yes (identical) |
| `output/tables/q03b_by_rain_band.csv` | Yes (identical) |
| `output/tables/q04_by_days_since_rain.csv` | Yes (identical) |
| `output/tables/q05_72h_window.csv` | Yes (identical) |
| `output/tables/q06_south_bay_vs_rest.csv` | Yes (identical) |
| `output/tables/q07_outlet.csv` | Yes (identical) |
| `output/tables/q08_days_since_by_area.csv` | Yes (identical) |
| `output/tables/q08b_return_to_dry_weather.csv` | Yes (identical) |
| `output/tables/q09_days_since_by_outlet_rest.csv` | Yes (identical) |
| `output/tables/q10a_by_month.csv` | Yes (identical) |
| `output/tables/q10b_by_season.csv` | Yes (identical) |
| `output/tables/q10c_samples_by_year_month.csv` | Yes (identical) |
| `output/tables/q11_by_beach.csv` | Yes (identical) |
| `output/tables/q12a_unusual_values.csv` | Yes (identical) |
| `output/tables/q12b_sampling_by_days_since_rain.csv` | Yes (identical) |
| `output/tables/q12c_samples_after_5_biggest_storms.csv` | Yes (identical) |
| `output/tables/q13_correlation_matrix.csv` | Yes (identical) |
| `output/tables/q13b_correlation_pairs_0.2_or_more.csv` | Yes (identical) |
| `output/tables/q13c_compare_with_screen.csv` | Yes (identical) |
| `output/tables/scenario_predictions.csv` | Yes (identical) |
| `output/tables/validation_results.csv` | **No**: one row differs (raw-file row count 632,054 vs 631,235; the test passes in both) |
| `output/figures/fig00_palette.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig00_palette.png` | Yes (identical) |
| `output/figures/fig07_outlets.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig07_outlets.png` | Yes (identical) |
| `output/figures/fig08_return_to_normal_by_area.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig08_return_to_normal_by_area.png` | Yes (identical) |
| `output/figures/fig10_by_month.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig10_by_month.png` | Yes (identical) |
| `output/figures/fig11_beaches_ranked.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig11_beaches_ranked.png` | Yes (identical) |
| `output/figures/fig12_sampling_after_rain.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig12_sampling_after_rain.png` | Yes (identical) |
| `output/figures/fig13_correlation_heatmap.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig13_correlation_heatmap.png` | Yes (identical) |
| `output/figures/fig14_m1_predicted_vs_actual.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig14_m1_predicted_vs_actual.png` | Yes (identical) |
| `output/figures/fig15_m1_errors_vs_predicted.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig15_m1_errors_vs_predicted.png` | Yes (identical) |
| `output/figures/fig16_m2_probability_by_actual.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig16_m2_probability_by_actual.png` | Yes (identical) |
| `output/figures/fig_correlation_heatmap.pdf` | Yes (only the PDF creation date differs) |
| `output/figures/fig_correlation_heatmap.png` | Yes (identical) |
| `docs/palette.json` | Yes (identical) |

**Documentation files rewritten by the scripts** (compared without their "written on" date line): codebook.md and software_versions.txt identical; data_audit.md, wrangling_log.md (step 1 "rows before") and data_provenance.md (download record) differ only because the raw state file is the newer version.
