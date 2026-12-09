# Report draft: When Is It Safe to Surf After Rain? Bacteria Levels at San Diego Beaches

HOW TO USE THIS FILE
- Write your text after every ✏️ line. Delete the ✏️ prompt when you're done, or leave it; Claude ignores it.
- Lines starting with ">" are help: what goes in the section, your own words already on file, and the numbers you can use. Claude does not copy ">" lines into the report.
- Plain sentences are fine. Write for the beach-program manager, not a programmer. Use the numbers given here; Claude checks every number against the output files later (Prompt 10.2).
- Claude fills in the title page, data table, equations, model tables, figures, references and appendices. You write the words.
- Target: 10-14 pages in the finished PDF. With 9 figures and several tables, that's about 2,500-3,500 words of your text.

---

## Title page
> Claude fills in: title, your name, course, date, links to the repository, interactive report and recording (the last two "to come" for now).

---

## Executive summary (250 words at most)
> Write this LAST. Five things, about one or two sentences each: the problem, the data, your three main findings with numbers, what the models can and cannot predict, and what you recommend.

✏️ The problem:

✏️ The data:

✏️ Finding 1 (with a number):

✏️ Finding 2 (with a number):

✏️ Finding 3 (with a number):

✏️ What the models can and cannot predict:

✏️ What I recommend:

---

## 1. Business problem
> Goes here: the setting (who, what decision), all three problem statements (Claude pastes them from your proposal, word for word), and which two this report takes up (descriptive and predictive).

✏️ The setting, 2-4 sentences (who is the beach-program manager, what decision they make about posting warnings, what the 72-hour rule is, why it matters to surfers and swimmers):

✏️ One sentence saying this report takes up the descriptive and predictive statements, and the prescriptive one is for later (Section 8):

---

## 2. Data
> Goes here: one paragraph on where the data come from, what one row is, how big it is and what it covers. Claude adds a table of the key variables from the codebook.
> Numbers you can use: state file 631,235 rows x 81 columns (downloaded 2026-11-30); kept 14,643 samples at 78 stations, May 5, 2022 to Dec 31, 2025; one row = one water sample; rainfall: 1,553 days at San Diego International Airport (NOAA station USW00023188); test method ddPCR, standard 1,413 DNA copies per 100 mL; 9,318 samples (14 stations) on the South Bay shoreline, 5,325 elsewhere.

✏️ Data paragraph (source, what a row is, size, dates covered, how rain was joined):

---

## 3. Preparing the data
> Goes here: only the cleaning decisions that matter, each with its reason and its effect on the row count. Full list goes in Appendix B automatically.
> Decisions that matter (from the wrangling log):
>   - Step 1: kept San Diego County enterococcus samples tested by ddPCR, 2022-05-05 to 2025-12-31: 631,235 rows -> 14,643.
>   - Steps 5-6: 1,639 results recorded as "375 or less" and 21 capped results were kept as recorded and flagged (no rows dropped).
>   - Step 10: bacteria put on a log10 scale because results are very skewed (0 to 4,000,000).
>   - Step 12: airport rainfall joined by date; every sample matched (0 missing).
>   - Steps 14-16: South Bay yes/no (14 stations), beach names and outlet yes/no added from a lookup table you approved.
>   - Step 17: every row is marked "Unknown data quality" by the state; all kept.
>   - Result: no rows were dropped after step 1; 0 missing values.

✏️ For 3-5 of these: what you decided, why, and what it did to the row count:

---

## 4. Exploratory analysis
> Organized by sub-question. For each figure: say what it shows, with numbers. Your "What I found" words from the exploration are below; turn each into 2-4 sentences. Claude places the figure and writes "Figure N" where you refer to it.

### 4.1 How often do samples fail, and where? (South Bay vs rest of county)
> Your words on file: "over hald do fail" / "south bay isnt usually safe to swim in"
> Numbers: 57.4% of 14,643 samples above 1,413 (8,406); median 2,165. South Bay 79.5% (9,318; median 7,173) vs rest of county 18.7% (5,325; median 449).

✏️

### 4.2 Do outlet beaches fail more? (Figure: outlets)
> Your words on file: "outlets dont have as huge as an efefct as south bay"
> Numbers: overall 22.4% of outlet samples (1,989) vs 62.9% non-outlet (12,654); only 125 of 9,318 South Bay samples are at an outlet; outside the South Bay 17.4% (1,864) vs 19.4% (3,461).

✏️

### 4.3 How long after rain until beaches are back to normal? (Figure: return to normal by area)
> Your words on file: "lots of water isnt safe to begin with" / "it might take longer for areas to go back to normal"
> Numbers: rest of county 27-29% above 1,413 for 4-14 days after rain (912) vs 15.9% after 31+ dry days (3,570); South Bay 85-92% vs 77.3% (6,130). Each back within 5 points of its dry rate only at 15-30 days. Only 433 samples (3.0%) within 72 hours of rain.

✏️

### 4.4 Does the time of year matter? (Figure: by month)
> Your words on file: "spring is worse than fall if you arent in the south bay"
> Numbers: outside the South Bay, March 28.2% (234) and April 28.6% (521) vs October 12.0% (574); South Bay about 79-80% in both wet and dry season.

✏️

### 4.5 Which beaches are worst and best? (Figure: beaches ranked)
> Your words on file: "those areas are the wore"
> Numbers: Border Field 94.6-98.2%, Tijuana Slough 96.0%, Imperial Beach 89.8-94.4%; lowest with 30+ samples: Swami's 4.6%, Buccaneer, Oceanside Pier and Carlsbad 6-8%.

✏️

### 4.6 Are samples taken when it matters? (Figure: sampling after rain)
> Your words on file: "they dont test when it matters most for this project"
> Numbers: 0.5 and 0.7 samples per day on days 1 and 2 after rain vs 12.3 in dry weather; no samples for at least 3 days after each of the 5 wettest days.

✏️

### 4.7 Correlation matrix (Figure: heat map)
> Numbers: south_bay correlates 0.60 with log10 bacteria and 0.59 with above 1,413; every rain variable under 0.1; latitude and longitude -0.97; south_bay and latitude -0.76.

✏️ 2-3 sentences on what the heat map shows:

---

## 5. Predictive models
> Claude adds: both fitted equations, the estimate tables, the fit numbers, the classification table, the three model figures and the scenario table, all built from output/tables.
> Predictors (same in both): South Bay, at an outlet, days since rain, rain in the previous 3 days, month (compared with January). All 14,643 rows; no rows left out.

### 5.1 Why these predictors
> Your expected directions (on file, written before fitting): a higher, "higher becaue te tijuana sewage runs off there"; b higher, "yes the outlet runs more ewege and bacteria into the ocean"; c lower, "water clears over time"; d higher, "rain washes stuff in"; e higher in spring, "more rain then". Outlets came out with no clear effect; your explanation: "theres not enough outlet data directly after it rains..."

✏️ 3-5 sentences: why you chose these five, what you expected, which came out as expected, and why outlets didn't:

### 5.2 Model 1: bacteria level (regression)
> Your interpretation sentence on file (#3): "Holding the other predictors fixed, each additional day since rainfall is associated with a decrease of 0.0008 log10 units in predicted bacteria levels, which is approximately a 0.2% decrease in bacteria levels per day."
> Numbers: R-squared 0.38; RMSE 0.78 log10 units (about a factor of 6); South Bay +1.25 log10 units; rain +0.56 per inch.

✏️ What each slope means (use your sentence above, add South Bay and rain) and how well it fits:

### 5.3 Model 2: above 1,413 yes/no (linear probability model)
> Your sentences on file (#1, #2, #4) — reuse them here.
> Numbers: R-squared 0.37; 80.2% classified correctly (11,741 of 14,643) vs 57.4% by always guessing "above"; predictions from 0.04 to 1.13; 16 (0.1%) above 1, none below 0.

✏️ What the slopes mean, how well it classifies, and the share outside 0-1:

### 5.4 Predictions for three days the manager would ask about
> Numbers: spring storm day, regular beach (2 days after 0.5 in, April): 1,605 copies, 41.6% chance above 1,413 (only 5 similar samples). Dry fall day, regular beach (30 days dry, October): 362 copies, 11.0%. Dry July day in the South Bay (112 days dry): 9,400 copies, 77.8% (607 similar samples).

✏️ 2-4 sentences on what these mean for the manager:

---

## 6. Findings and recommendations
> Goes here: the answer to the descriptive statement (should the 72-hour rule change?), what the models add, what the manager should do or look at next. This is the most important section and it must be yours.

✏️ Answer to the descriptive statement:

✏️ What the models add:

✏️ What the manager should do or look at next (2-4 recommendations):

---

## 7. Limitations
> Cover: coverage (one county, 2022-2025, one rain gauge at the airport), who/what is missing (almost no samples 1-2 days after rain; warnings actually posted are not in the data), measurement (ddPCR; 1,639 "375 or less" values; 21 capped; "Unknown data quality" on every row; outlet list made by hand), what description cannot establish (cause), and that each model was judged on the rows it was fitted to.

✏️

---

## 8. Next steps
> Goes here: how the predictions could be tested and improved in BUAN 381 (e.g., test on 2026 samples the model hasn't seen, other model types for yes/no), and the prescriptive statement again with the decision, objective, constraint and further data needed (a record of past warning postings by beach and date).

✏️

---

## References and appendices
> Claude fills in: data citations (state file, NOAA), Appendix A codebook, Appendix B wrangling log, Appendix C your AI-use statement (already on file).
