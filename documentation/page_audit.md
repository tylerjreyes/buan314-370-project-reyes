# Interactive page audit (Prompt 11.5)

Checked 2026-12-09 on docs/index.html as written by run_all.R (step 15) that day. File size: about 108 KB (one file).

| Check | Result |
|---|---|
| 1. Every static-report figure has a counterpart drawn by the page (no image files) | Pass. Figures 1-9 of report.pdf are Figures 1-9 of the page, drawn as SVG by the page's own JavaScript; the page contains 0 images. Figures 7-8 use 0.1 x 0.1 cells of sample counts instead of single points (recorded in the wrangling log). All four model tables are built from the page data. |
| 2. Every number in the page's text against its source | Pass. The prose is the static report text, already audited (documentation/number_audit.md), including the two later corrections. Every number in figures, tables, tooltips and the explorer comes from the data block. That block was compared with an independent Python recomputation from data/processed and the raw NOAA file: 0 differences (model estimates and confidence intervals checked against output/tables/m1_*/m2_* instead). Hand-written subtitles checked: "Only 1 of the 14 South Bay beaches is at an outlet" (q07: 125 samples, one station IB-030; 14 South Bay stations), "28-29% in March-April vs 12% in October" (q10a), "2-4 weeks" (q08b: back within 5 points at 15-30 days), "over 70% ... under 7%" (10 worst 72.7-98.2%, 10 best 0-6.3%). |
| 3. One file, nothing loaded from elsewhere | Pass. Opened in a headless browser: 0 requests outside the file. The only web addresses in the file are two links the reader can click (repository, PDF) and the SVG namespace name. |
| 4. Works copied alone to an empty folder, offline | Pass. Copied alone to an empty folder and opened with the network off: no errors; all figures, tooltips, toggles and the explorer work. |
| 5. Every figure and control works at phone width (390 px) | Pass. No horizontal page scroll; Figures 2, 4 and 6 scroll sideways inside their own box; toggles, radio buttons and the menu are at least 44 px tall; tooltips open by tap and by keyboard focus. |

## Explorer: three settings, computed from the processed data (not by the page), and what the page shows

| Area | Days since 0.2 in of rain | From the processed data | Page shows |
|---|---|---|---|
| Rest of county | 3 | 14 of 40 above 1,413 = 35.0%; dry level 15.9% | 35.0% of 40 samples (14); 15.9% |
| South Bay shoreline | 31+ | 4,737 of 6,130 = 77.3% | 77.3% of 6,130 samples (4,737) |
| All beaches | 1 | 17 of 20 = 85.0%; dry level 54.7%; under 30 samples | 85.0% of 20 samples (17); 54.7%; caution shown |

Other interaction checks: hiding the South Bay in Figure 4 leaves 42 beaches; hiding both areas shows "No beaches selected: turn an area on." instead of an empty chart.

## Mismatched numbers

None.

## Anything loaded from outside the page

None.

Fix made after the audit (wording only): the Figure 2 tooltip for band 0 now reads "Rain of 0.2 in or more that day", and the explorer sentence for 31+ reads "after 31 or more days without 0.2 inch of rain".
