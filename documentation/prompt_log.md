# Prompt log

| Date | My prompt (as written) | What was done (one line) | Files changed |
|---|---|---|---|
| 2026-11-16 | Prompt 0.1 (Check my computer): check Git, R/RStudio and packages; do not install anything yet | Reported versions; renv and janitor missing; installed after my yes (renv 1.3.1, janitor 2.2.1); re-check showed nothing missing | none (software only) |
| 2026-11-18 | Prompt 1.1 (Brainstorm by interview), filled in from my resume | Asked interview questions; I skipped two (Evisions, finance ops); proposed 8 candidates; I picked #7, San Diego beach water quality after rain | none |
| 2026-11-18 | "lets brainstorm some other surfing or golf related ideas"; "beginner level golfers ... choose the wrong club" | Proposed 7 more surf/golf/tennis ideas; beginner club choice fails: shot-level data not public | none |
| 2026-11-18 | Prompt 1.2 (Stress-test the shortlist) on #7, G1 (pro golf), T1 (pro tennis) | Scored all three; no winner declared; I kept #7 | none |
| 2026-11-18 | "stress test 7 again, make sure it hasnt already been done, theres data viable" | Found 2013 UCLA/Heal the Bay study of LA and Orange County beaches; state data public with dictionary; flagged May 2022 change to ddPCR testing | none |
| 2026-11-18 | Prompt 1.3 (Draft the three problem statements) | Drafted descriptive, predictive, prescriptive statements and five-part table; gaps marked. My own rewrite still to do | none |
| 2026-11-18 | Prompt 2.1 (Search for candidate data sets) | Listed 6 sources; licenses not stated on any page; ranked state 2020-present file first; noted ddPCR results listed from 2017 | none |
| 2026-11-18 | Prompt 3.1 (Build the project skeleton) | Created folder layout, README, .gitignore, CLAUDE.md (R) and documentation files with table headings | README.md, .gitignore, CLAUDE.md, documentation/*.md, folder placeholders (.gitkeep) |
| 2026-11-18 | Pasted the course CLAUDE.md rules text (with "[R | ]" left in) | Confirmed CLAUDE.md already saved with the same rules and Language set to R; no change made | none |
| 2026-11-18 | Prompt 3.2 (Connect the folder to GitHub), username tylerjreyes | Checked for files over 50 MB (none); put folder under Git; first commit 9539edd; I published it as a public repo with GitHub Desktop; confirmed GitHub main = 9539edd | .git (new), documentation/prompt_log.md |
| 2026-11-18 | Prompt 1.4 (Critique my wording), three drafts of my statements | Listed problems only; counts fell from 5/6/7 to 1/2/3 to 0/0/1; saved my third draft verbatim to proposal.md | documentation/proposal.md, documentation/prompt_log.md |
| 2026-11-30 | "how do I download them into github or whatever the directions want" | Explained: download to the Mac folder, not GitHub; added the 400 MB state CSV to .gitignore so it is never committed | .gitignore, documentation/prompt_log.md |
| 2026-11-30 | Prompt 2.2 (Inspect a downloaded file) on the 2020-present state CSV, downloaded 2026-11-30 2:41 pm PT | Wrote read-only script; I ran it in RStudio. 631,235 rows x 81 cols statewide; San Diego enterococcus by ddPCR since 2022-05-05: 14,643 samples, 78 stations, ends 2025-12-31; 57.4% above 1,413; 0 duplicated samples; DataQuality all "Unknown" | scripts/00_inspect_raw_data.R, .gitignore, documentation/prompt_log.md |
