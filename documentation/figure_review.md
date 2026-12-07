# Figure review (Prompt 7.3)

Reviewed 2026-12-07 from the saved images in output/figures against the course's figure standards and four questions. **Nothing has been changed yet.** Tyler chooses which problems to fix.

## The four questions, per figure

| Figure | 1. Axes | 2. Color, size, shape | 3. Panels or overlay | 4. Mapping fits the variable type? |
|---|---|---|---|---|
| Heat map | Variables on both axes, correlation in the cell | Diverging color centered on 0 | One panel | Yes, but 0/1 flags and numeric variables are mixed in one scale without a marker |
| 2 Samples by days since rain | x = days-since band (ordered), y = sample count | Color = within/outside 72 h | One panel | Ordered bands kept in order; **bands have unequal widths** (1 day vs 16+ days) |
| 4 Share above 1,413 by days since rain | x = band, y = share above (%) | Color = within/outside 72 h; fading = fewer than 30 samples | One panel | Same unequal-width bands |
| 8 Return to normal by area | x = band, y = share above (%) | Color = area; shape = small group | Overlay of 2 areas on one scale (right choice: they do not hide each other) | **Lines join unequal-width bands**, so slopes are not true rates of change |
| 11 Beaches ranked | x = share above (%), y = beach ordered by x | Color = area | One panel | Yes |
| 12 Sampling after rain | x = band, y = samples per calendar day | Color = within/outside 72 h | One panel | Yes; per-day rate removes the unequal-width problem |

## Problems, most serious first

### Figure 8
1. **Lines connect bands of very different lengths** (single days, then 4, 7, 16 and 31+ days) spaced evenly. The drop from "3" to "4-7" looks as fast as the drop from "8-14" to "15-30". *Reader misreads:* how quickly water recovers. *Fix:* points without connecting lines, or place each band at its middle day on a real day scale.
2. **The two areas sit 60 points apart,** so each rise above its own dry level must be judged against a separate dashed line. *Reader misses:* that the rest of county nearly doubles (16% to 27-29%) while the South Bay rises about 10 points. *Alternative chart:* plot "points above own dry level" so both start at zero.
3. **Days 1-2 rest on 8-12 samples per area** (hollow points) yet draw the eye as the peak. *Reader misreads:* the 63-100% peaks as reliable.
4. The title says "2-4 weeks"; the data show each area back within 5 points only in the 15-30 day band, and still above at 8-14 days. Defensible, but the coarse bands cannot pin the day.

### Figure 4
1. **Same unequal-width bands** as Figure 8.
2. **Mixes both areas** (64% of samples are South Bay), so the overall rates mostly show the South Bay. *Reader misreads:* the rain effect for a typical beach. Figure 8 already shows this split, so Figure 4 is largely repeated by Figure 8.
3. **Day 0 ("rain that day")** may include samples taken in the morning before the rain fell. *Reader misreads:* a low same-day effect as real.

### Figure 2
1. **Counts per band follow band length:** "31+" covers 789 of 1,337 calendar days, so it holds most samples partly because it is the longest band. *Reader misreads:* how much less often the County samples after rain. Figure 12 answers this correctly (samples per calendar day), so Figure 2 is largely repeated by Figure 12.
2. **Days 1 and 2 bars are invisible** (20 and 21 samples on a 0-10,000 scale); only the labels show them.

### Figure 11
1. **55 beaches at 7-point text** is unreadable on a slide. *Alternative:* the 10 worst and 10 best, with the full list in the HTML report.
2. **No sample counts:** beaches with 30-60 samples and beaches with 1,166 are ranked alike. *Reader misreads:* small differences in the middle as real.
3. **"North County is the safest" cannot be checked from the figure:** color shows only South Bay vs rest, and the bottom 15 include Mission Bay, San Diego Bay and Mission Beach as well as Carlsbad, Oceanside, Swami's and Del Mar.

### Figure 12
1. **Day 0 counts calendar days with rain,** including days when samples were taken before the rain started (same issue as Figure 4).
2. Otherwise meets the standards; no change needed.

### Heat map
1. **Not in the project style** (made before the style file): different fonts, size and title format.
2. **Includes variables built from the bacteria result** (raw bacteria, below-limit, capped). *Reader misreads:* 0.52 between "capped" and "bacteria" as a relationship worth noting.
3. **Repeats every value twice** (upper and lower triangles) and uses small text; hard to read on a slide.
4. Latitude, longitude and South Bay carry nearly the same information (-0.97, -0.76, 0.75); three rows say one thing.

## Would a different chart form help?

- **Figures 2 and 12:** keep Figure 12, which answers the question correctly; drop Figure 2 or turn it into one sentence.
- **Figures 4 and 8:** keep Figure 8 with points (no lines) and, optionally, a second panel of "points above own dry level"; Figure 4 then adds little.
- **Figure 11:** top 10 and bottom 10 for the report and slides; the full ranking with hover details in the HTML report.

Dropping Figures 2 and 4 would leave four figures; the course requires six, so two would need replacing (for example the outlet comparison, sub-question 7, and the month pattern, sub-question 10).

## Tyler's decisions

| Choice | Decision (2026-12-07) |
|---|---|
| A. Figure 8: points without lines, plus a panel of points above own dry level | Yes |
| B. Figure 11: 10 worst and 10 best with sample counts; new title; full list to the HTML report | Yes |
| C. Heat map: project style, drop result-derived variables, lower triangle only | Yes (new file fig13_correlation_heatmap) |
| D. Figures 2 and 4 | D2: replaced by Figure 7 (outlets) and Figure 10 (month); old images moved to scratch/retired_figures |
