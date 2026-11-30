# Proposal

## Problem statements

### Descriptive (what happened)

The San Diego County beach-program manager wants to compare bacteria levels and the percentage of samples above the state safety standard of 1,413 DNA copies per 100 mL across San Diego County beaches from May 2022 through December 2025. Each row represents one water sample, compared by month, days since rainfall of at least 0.2 inches, whether the site is near a river, lagoon, or storm-drain outlet based on county records, and whether the beach is along the South Bay shoreline (yes/no), to determine if the 72-hour warning rule should change. The South Bay shoreline includes beaches from the Mexico border to Coronado that may be affected by Tijuana River flows.

### Predictive (what could happen)

Each morning before lab results come back, the San Diego County beach-program manager wants to predict bacteria levels in DNA copies per 100 mL and whether they will exceed 1,413 DNA copies per 100 mL. Using individual water samples from May 2022 through December 2025, the predictions would consider rainfall totals from the previous 1–3 days, days since rain, month, beach location, nearby outlets identified in county records, and whether the beach is along the South Bay shoreline (yes/no) to help decide whether to post or lift warnings.

### Prescriptive (what should be done)

The San Diego County beach-program manager needs to decide how many days to keep warnings posted at each beach after rainfall of at least 0.2 inches, using individual water samples collected from May 2022 through December 2025. The goal is to minimize warning days when bacteria levels are below 1,413 DNA copies per 100 mL while keeping the percentage of sampled days without warnings that exceed this standard under 5%, using the current number of weekly water samples. The recommended warning length may differ for South Bay beaches because elevated bacteria levels can also occur during dry weather.

## Viability scorecard

Data: State Water Resources Control Board, "Surface Water - Fecal Indicator Bacteria Monitoring Results", file safetoswim_geomeans_2020-present.csv (downloaded 2026-11-30, 2:41 pm PT), kept to San Diego County enterococcus samples tested by ddPCR from 2022-05-05; joined by date to NOAA GHCN-Daily rainfall at San Diego International Airport (station USW00023188), downloaded 2026-11-30. Evidence from scripts/00_inspect_raw_data.R and scripts/00_screen_correlation.R (reports in scratch/, not committed).

| Criterion | Score (pass / concern / fail) | Evidence | What would resolve a concern |
|---|---|---|---|
| Access | pass | Both files downloaded by me on 2026-11-30 at no cost and with no account. | |
| License | pass | Bacteria data: data.gov listing says "This dataset is intended for public access and use" and that no license was provided; the Water Boards Conditions of Use (Ownership section, read by me 2026-11-30) says its information is in general public domain and "may be distributed or copied as permitted by law". Rainfall: no explicit terms; NCEI Privacy Policy (read 2026-11-30) calls NCEI data public domain where it mentions data at all. Details and caveats in documentation/data_provenance.md. | Caveat kept on record: the Water Boards policy asks for permission from the owning source for information it did not create (San Diego rows were collected by the County). The 400 MB file stays out of the repository and is obtained by scripts/01_download_data.R. |
| Relevance | pass | Outcome: Result (enterococcus, copies/100 mL). Numeric target: log of Result. Yes/no target: Result above 1,413. Drivers: rainfall in prior 1-3 days, days since 0.2 in of rain (from NOAA), month, beach, South Bay shoreline (yes/no). | "Near an outlet" is not in either file; I will assign it per beach from county records during cleaning. |
| Granularity | pass | One row is one water sample at one station on one date-time; 0 duplicated station + date-time pairs in 14,643 rows. | |
| Size | pass | 14,643 samples at 78 stations (South Bay shoreline 9,318; rest of county 5,325). | |
| Variable mix | pass | Numeric: bacteria result, rain in prior 3 days, rain in prior day, days since rain, latitude. Categorical: beach (78 stations), month, South Bay (yes/no), wet season (yes/no), within 72 h of rain (yes/no). Yes/no target: above 1,413. | |
| Correlation | pass | All beaches (14,643 rows): South Bay yes/no correlates 0.60 with log bacteria and 0.59 with above-1,413. Rain variables alone are weak: 0.04 to -0.09 overall; -0.15 (days since rain) and 0.11 (rain in prior 3 days) with log bacteria in the rest of the county. Group averages, rest of county: 15.9% above 1,413 after 31+ dry days (3,570 samples) vs 37.2% after 0.11-0.5 in of rain in the prior 3 days (137 samples). | Rain is a secondary driver; test a curved rain measure (e.g. rain within 1-2 days) in Part 8 and say plainly that rain explains little on its own. |
| Documentation | pass | Publisher's data dictionary (PDF, updated 11/06/2025) defines every column; NOAA GHCN-Daily readme defines PRCP. | |
| Provenance | pass | Publisher: California State Water Resources Control Board. Data.gov metadata record: data are "sourced from the California Environmental Data Exchange Network (CEDEN) database, BeachWatch database"; the data dictionary's DataSource field says the dataset "compiles monitoring data from multiple databases and sources." San Diego rows come from ParentProject "BeachWatch_San Diego County" (County Department of Environmental Health and Quality sampling). Rainfall: NOAA National Centers for Environmental Information. | |
| Privacy and ethics | pass | Water samples and daily rainfall only; no names, contact details or personal identifiers. Downloaded through the publishers' own pages. | |
| Room to grow | concern | The lever (how many days a warning stays posted) is the county's decision. The data hold the samples, not the warnings actually posted. | A record of past warning postings by beach and date (county Beach and Bay program) would be needed to evaluate the prescriptive statement. |

**Other known issues for later parts:** every San Diego row has DataQuality "Unknown data quality" (not reviewed by the state, not failed); 1,639 results are marked "<" (below the measurable limit) and 21 ">"; South Bay beaches are sampled near daily and most others about weekly; one rain gauge stands in for the whole county; the file has no San Diego ddPCR results after 2025-12-31.

**Recommendation (go / rescope / no-go):** go, with the rescope already made: all beaches, May 2022 through December 2025, with South Bay shoreline (yes/no) as a variable. Decision: _[Tyler]_
