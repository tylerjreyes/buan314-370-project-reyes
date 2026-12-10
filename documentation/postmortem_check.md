# Postmortem check (Prompt 13.2)

Checked 2026-12-10 against documentation/postmortem_evidence.md, documentation/prompt_log.md (lines L5-L82) and the commit history. List only: the postmortem text is not changed and no rating is argued for or against.

## Ratings: entries that support each one, and entries that point the other way

| # | Task | Tyler's rating | Supports | Points the other way |
|---|---|---|---|---|
| 1 | Brainstorming | Strong partner | L9 (2026-11-18): "Found 2013 UCLA/Heal the Bay study ...; state data public with dictionary; flagged May 2022 change to ddPCR testing" | L7 (2026-11-18): "beginner club choice fails: shot-level data not public"; L8 (2026-11-18): "no winner declared" |
| 2 | Problem statements | Useful with supervision | L20 (2026-11-30): "Draft 4 lost earlier elements (counts 2/3/4); draft 5 rebuilt from draft 3" | L15 (2026-11-18): "three drafts of my statements" ... "counts fell from 5/6/7 to 1/2/3 to 0/0/1": the drafts are recorded as Tyler's and Claude's role as listing problems, so the lost details were in a draft, not in Claude's output |
| 3 | Searching for data | Useful with supervision | L22 (2026-11-30): "this link doesnt work" ... "Gave working dataset pages" | L11 (2026-11-18): "Listed 6 sources ... ranked state 2020-present file first", the file used for the whole project |
| 4 | Data viability | Strong partner | L19 (2026-11-30): "rescreen with South Bay shoreline ... separate" ... "All beaches with South Bay flag: 0.60 / 0.59" | L18 (2026-11-30): "All rain variables below 0.1"; L21 (2026-11-30): "2 concern"; L29 (2026-11-30): Tyler overruled the license rating, "lets just pass it" |
| 5 | Data and provenance | Useful with supervision | L24 (2026-11-30): "3 items marked UNVERIFIED"; L25-L28 (2026-11-30): Tyler supplied the dates, author and policy pages | L23 (2026-11-30): "recorded addresses, times, sizes, MD5 checksums"; L67 (2026-12-09): the download script later flagged the publisher's newer file ("MD5 differs") |
| 6 | Cleaning | Useful with supervision | L53 (2026-12-07): "first run failed one test" ... "I had told Tyler 34 tests; the correct count is 33" | L33 (2026-12-02): "All count checks passed"; L35 (2026-12-02): "still 14,643 rows" |
| 7 | Codebook | Useful with supervision | L36 (2026-12-02): "5 UNDOCUMENTED notes" | L36 (2026-12-02): "22 variables documented ... range checks built in" |
| 8 | Exploration | Useful with supervision | L42 (2026-12-07): "could not find the heat map ... caption was cut off"; L75 (2026-12-09): "corrected Claude's wrong numbers for 'What I found' #11" | L38 (2026-12-07): "19 tables saved in output/tables with counts and small-group flags"; L40 (2026-12-07): Claude "flagged that my row 10 wording contradicts the table" |
| 9 | Visualizations | Left more to be desired | L45 (2026-12-07): "outlet green vs grey fell to 11.9 under deutan"; L46 (2026-12-07): "source caption cut off ...; padded 'n=  20' labels; dry-level label overlapped ...; long y-axis title collided with the caption"; L47, L49, L50: reruns | L45 and L48 (2026-12-07): the color problem and the review findings came from checks Claude ran itself ("Ran style_check()"; "listed problems most serious first") |
| 10 | Interactive HTML | Strong partner | L79 (2026-12-09): "Mismatched numbers: none; outside loads: none"; L80 (2026-12-09): live and "the same version as docs/index.html" | L79 (2026-12-09): "Fixed two awkward phrases" |
| 11 | Regression models | Strong partner | L56 (2026-12-09): "checks passed (worked rows match, mean probability = share yes 0.5741)"; L61 (2026-12-09): "Explained the log10 slope ... and the fit measures" | L56 (2026-12-09): "Fixed clipped subtitles in Figs 14 and 16 and the date shown as a number"; L59 (2026-12-09): "case 3 ... matched 0 real samples" |
| 12 | Version control | Strong partner | L14 (2026-11-18): "first commit 9539edd; I published it as a public repo with GitHub Desktop"; commit history: 64 commits on 10 dates | No record |
| 13 | Replication package | Left more to be desired | L64 (2026-12-09): "Step 13 failed"; L66 (2026-12-09): "run stopped at step 1" | L62 (2026-12-09): "first run: 12 steps ok in 1.1 minutes"; L67 (2026-12-09): fresh copy "All 13 steps ok ... processed data, 27 of 28 tables and all 22 figure files match" |
| 14 | LaTeX report | Useful with supervision | L71 (2026-12-09): "First compile found an unescaped underscore ... and four over-wide tables/equations" | L73 (2026-12-09): "0 errors, 0 undefined references"; L74 (2026-12-09): number audit; L77 (2026-12-09): "Overleaf compiled the zip with no errors" |
| 15 | Presentation | Not done | L81 (2026-12-10): "we arent doing a presentation anymore" | — |

## Claims in the six answers with nothing in the record behind them, or that differ from it

1. **Answer 3:** "Claude told me that all 34 validation tests had passed". The record (L53, 2026-12-07) says "I had told Tyler 34 tests; the correct count is 33". It records a wrong count, not a claim that 34 tests passed.
2. **Answer 2:** "There were several times when I had to rerun scripts because figure titles were cut off". The reruns are recorded (L47, L50, L56). The record does not show that Tyler found the cut-off titles: L46 and L56 list them as found in Claude's review.
3. **Answer 4:** "Later in the project, I confirmed that the third prediction scenario should use 112 days". This matches L59 (2026-12-09), where the change is recorded after Claude reported that case 3 matched 0 real samples. Supported; listed only because the 112-day value came from Claude's suggestion.
4. **Answer 4:** "I became more comfortable questioning Claude's results". Supported by L65 (2026-12-09), "that doesnt count". The earliest recorded overrule, L29 "lets just pass it", is from 2026-11-30, early in the project.
5. **Answers 1 and 5:** these are judgments and plans ("most important findings", "could independently develop the business problem"). The record cannot confirm or contradict them.

## Course checkpoint items

- At least one "strong partner" (tasks 1, 4, 10, 11, 12) and one "left more to be desired" (tasks 9, 13): met.
- "Every row says what you supplied or caught": the task 7 (Codebook) row describes Claude's output only, with no contribution of Tyler's.
- "Every rating points to a specific moment in the prompt log": rows 1, 7, 9, 11 and 12 describe the task in general, without one dated moment or a quoted prompt.
- Six answers: about 690 words (target 500-800).
