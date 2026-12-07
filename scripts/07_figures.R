# 07_figures.R
# Prompt 7.2: the report figures, one per chosen sub-question (7, 8, 10, 11, 12) plus the correlation heat map.
# Figures 2 and 4 were replaced by 7 and 10 after the review (documentation/figure_review.md).
# Loads the project style (scripts/06_figure_style.R). Draws from data/processed only,
# except figure 12, which uses output/tables/q12b_sampling_by_days_since_rain.csv
# (made by scripts/05_explore.R) because it needs calendar days with no samples.
# Saves PNG and PDF, 6.5 inches wide, in output/figures, and prints the table behind each figure.
# Run from the project folder:  source("scripts/07_figures.R")

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(ggplot2)
})
source("scripts/06_figure_style.R")

d <- read_csv("data/processed/beach_samples_clean.csv", show_col_types = FALSE, progress = FALSE)
N <- format(nrow(d), big.mark = ",")
BANDS <- c("0 (rain that day)", "1", "2", "3", "4-7", "8-14", "15-30", "31+")
BAND_LABELS <- c("0", "1", "2", "3", "4-7", "8-14", "15-30", "31+")
d <- d |> mutate(
  days_band = factor(as.character(cut(days_since_rain, c(-1, 0, 1, 2, 3, 7, 14, 30, Inf), labels = BANDS)), levels = BANDS),
  window = factor(ifelse(days_band %in% BANDS[1:4], "Within 72 h of rain", "Outside 72 h"), levels = names(PAL$window72)),
  area = factor(ifelse(south_bay == 1, "South Bay shoreline", "Rest of county"), levels = names(PAL$area)))
X_DAYS <- "Days since 0.2 inch of rain"
show <- function(tab, title, mapping) {
  cat("\n==========", title, "==========\n"); print(as.data.frame(tab), row.names = FALSE)
  cat("Mapping:", mapping, "\n")
}

# ---------- Figure 7 ----------
# Review choice D2 (2026-12-07): replaces Figures 2 and 4, which repeated Figures 12 and 8.
t7 <- bind_rows(
  d |> mutate(scope = "All beaches"),
  d |> filter(south_bay == 0) |> mutate(scope = "Rest of county"),
  d |> filter(south_bay == 1) |> mutate(scope = "South Bay shoreline")) |>
  mutate(scope = factor(scope, levels = c("All beaches", "Rest of county", "South Bay shoreline")),
         outlet = factor(ifelse(outlet_nearby == 1, "At an outlet", "Not at an outlet"), levels = c("Not at an outlet", "At an outlet"))) |>
  group_by(scope, outlet) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = round(100 * mean(exceeds_1413), 1), .groups = "drop")
p7 <- ggplot(t7, aes(scope, share, fill = outlet)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.75) +
  geom_text(aes(label = paste0(share, "%\nn=", format(samples, big.mark = ",", trim = TRUE))),
            position = position_dodge(width = 0.8), vjust = -0.25, size = 2.8, lineheight = 0.9) +
  scale_fill_manual(values = PAL$outlet) +
  scale_y_continuous(limits = c(0, 110), breaks = seq(0, 100, 25), expand = expansion(mult = c(0, 0))) +
  labs(title = "Outlets don't have as big an effect as the South Bay",
       subtitle = "Only 1 of the 14 South Bay beaches is at an outlet",
       x = NULL, y = "Above 1,413 copies/100 mL (%)",
       caption = paste0(CAPTION_SOURCE, "\n", N, " water samples; 'All beaches' combines the other two groups."))
save_fig(p7, "fig07_outlets")
show(t7, "Figure 7: share above 1,413 by outlet, overall and within each area",
     "x = scope (category, 3, in a fixed order); y = share above 1,413 (numeric, %); color = at an outlet or not (category, 2); bars side by side within each scope")

# ---------- Figure 10 ----------
t10 <- d |> mutate(Month = factor(month, levels = month.abb)) |>
  group_by(area, Month) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = round(100 * mean(exceeds_1413), 1), .groups = "drop")
p10 <- ggplot(t10, aes(Month, share, color = area, group = area)) +
  geom_line(linewidth = 0.9) +
  geom_point(size = 2.4) +
  scale_color_manual(values = PAL$area) +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 25)) +
  labs(title = "Spring is worse than fall if you aren't in the South Bay",
       subtitle = "Rest of county: 28-29% in March-April vs 12% in October",
       x = NULL, y = "Above 1,413 copies/100 mL (%)",
       caption = paste0(CAPTION_SOURCE, "\n", N, " water samples, May 2022-Dec 2025 (", min(t10$samples), " to ", max(t10$samples), " per month and area)."))
save_fig(p10, "fig10_by_month")
show(t10, "Figure 10: share above 1,413 by month and area",
     "x = month (ordered category, Jan-Dec, equal spacing so lines are joined); y = share above 1,413 (numeric, %); color = area (category, 2; overlaid)")

# ---------- Figure 8 ----------
# Review fix A (2026-12-07): points without connecting lines (bands have unequal lengths),
# plus a second panel of percentage points above each area's own dry level.
t8 <- d |> group_by(area, days_band) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = round(100 * mean(exceeds_1413), 1), .groups = "drop") |>
  mutate(small = samples < 30)
dry8 <- t8 |> filter(days_band == "31+") |> select(area, dry = share)
t8 <- t8 |> left_join(dry8, by = "area") |> mutate(above_dry = round(share - dry, 1))
P1 <- "Share above 1,413 copies/100 mL (%)"; P2 <- "Percentage points above own 31+ day level"
long8 <- bind_rows(t8 |> mutate(panel = P1, value = share), t8 |> mutate(panel = P2, value = above_dry)) |>
  mutate(panel = factor(panel, levels = c(P1, P2)))
ref8 <- bind_rows(dry8 |> mutate(panel = P1, y = dry), tibble(area = factor(names(PAL$area), levels = names(PAL$area)), panel = P2, y = 0)) |>
  mutate(panel = factor(panel, levels = c(P1, P2)))
p8 <- ggplot(long8, aes(days_band, value, color = area)) +
  geom_hline(data = ref8, aes(yintercept = y, color = area), linetype = "dashed", linewidth = 0.5, show.legend = FALSE) +
  geom_point(aes(shape = small), size = 2.8, fill = "white", stroke = 1.1, position = position_dodge(width = 0.35)) +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_color_manual(values = PAL$area) +
  scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 21), labels = c(`FALSE` = "30+ samples", `TRUE` = "fewer than 30"), name = NULL) +
  scale_x_discrete(labels = BAND_LABELS) +
  labs(title = "Both areas take 2-4 weeks, not 72 hours, to get back to normal",
       subtitle = "Dashed lines: each area's level after 31+ dry days (top) and zero (bottom)",
       x = X_DAYS, y = NULL,
       caption = paste0(CAPTION_SOURCE, "\n", N, " water samples (South Bay shoreline ", format(sum(d$south_bay), big.mark = ","),
                        "; rest of county ", format(sum(d$south_bay == 0), big.mark = ","), ").\nBands are not equal in length, so points are not joined."))
save_fig(p8, "fig08_return_to_normal_by_area", height = 6.5)
show(t8, "Figure 8: share above 1,413 by days since rain, by area, and points above own dry level",
     "x = days since rain (ordered category); y = share above 1,413 (%) in the top panel and points above the area's own 31+ day level in the bottom panel (numeric); color = area (category, 2; overlaid within each panel); shape = fewer than 30 samples (yes/no); panels = the two measures")

# ---------- Figure 11 ----------
# Review fix B (2026-12-07): the 10 worst and 10 best beaches (30+ samples) with sample counts;
# the full ranking goes in the HTML report.
clean_name <- function(code, name) {
  n <- sub("^[A-Z]{2}-[0-9]+-", "", name); n <- sub(", San Diego$", "", n)   # drop the leading station code and ", San Diego"
  n <- sub(" \\(.*\\)$", "", n)                                         # drop added notes in brackets
  stringr::str_wrap(paste0(n, " (", code, ")"), width = 38)
}
all11 <- d |> group_by(station_code, beach_name, area) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = round(100 * mean(exceeds_1413), 1), .groups = "drop") |>
  filter(samples >= 30) |>
  mutate(label = clean_name(station_code, beach_name))
write_csv(all11 |> arrange(desc(share)), "output/tables/fig11_all_beaches_30plus.csv")
worst <- all11 |> arrange(desc(share)) |> slice(1:10) |> mutate(group = "10 worst beaches")
best  <- all11 |> arrange(share) |> slice(1:10) |> mutate(group = "10 best beaches")
t11 <- bind_rows(worst, best) |> mutate(group = factor(group, levels = c("10 worst beaches", "10 best beaches"))) |>
  arrange(share) |> mutate(label = factor(label, levels = unique(label)))
p11 <- ggplot(t11, aes(share, label, color = area)) +
  geom_segment(aes(x = 0, xend = share, yend = label), linewidth = 0.5, alpha = 0.5) +
  geom_point(size = 2.6) +
  geom_text(aes(label = paste0(share, "%  n=", format(samples, big.mark = ",", trim = TRUE))), hjust = -0.15, size = 2.9, color = INK) +
  facet_wrap(~group, ncol = 1, scales = "free_y") +
  scale_color_manual(values = PAL$area) +
  scale_x_continuous(limits = c(0, 118), breaks = seq(0, 100, 25), expand = expansion(mult = c(0, 0))) +
  labs(title = "Worst 10 beaches fail over 70% of the time;\nbest 10, under 7%",
       x = "Above 1,413 copies/100 mL (%)", y = NULL,
       caption = paste0(CAPTION_SOURCE, "\n", sum(t11$samples) |> format(big.mark = ","), " samples at these 20 of the ", nrow(all11),
                        " beaches with 30+ samples; full list in the HTML report.")) +
  coord_cartesian(clip = "off") +
  theme(axis.text.y = element_text(size = 8, lineheight = 0.8), panel.grid.major.y = element_blank(), panel.spacing.y = unit(1, "lines"),
        plot.margin = margin(6, 45, 6, 6))
save_fig(p11, "fig11_beaches_ranked", height = 8)
show(t11 |> arrange(group, desc(share)) |> select(group, station_code, label, area, samples, above, share), "Figure 11: 10 worst and 10 best beaches",
     "x = share above 1,413 (numeric, %); y = beach (category, ordered by x); color = area (category, 2); panels = worst 10 / best 10; label = share and sample count")

# ---------- Figure 12 ----------
t12 <- read_csv("output/tables/q12b_sampling_by_days_since_rain.csv", show_col_types = FALSE) |>
  rename(days_band = 1, calendar_days = 2, no_sample_days = 3, per_day = 4) |>
  mutate(days_band = factor(days_band, levels = BANDS),
         window = factor(ifelse(days_band %in% BANDS[1:4], "Within 72 h of rain", "Outside 72 h"), levels = names(PAL$window72)))
p12 <- ggplot(t12, aes(days_band, per_day, fill = window)) +
  geom_col(width = 0.75) +
  geom_text(aes(label = paste0(per_day, "\n(", calendar_days, " days)")), vjust = -0.25, size = 2.8, lineheight = 0.9) +
  scale_fill_manual(values = PAL$window72) +
  scale_x_discrete(labels = BAND_LABELS) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.2))) +
  labs(title = "The County almost stops testing 1-2 days after rain",
       x = X_DAYS, y = "Average water samples per calendar day",
       caption = paste0(CAPTION_SOURCE, "\n", format(sum(t12$calendar_days), big.mark = ","),
                        " calendar days, May 5, 2022 to Dec 31, 2025, including days with no samples."))
save_fig(p12, "fig12_sampling_after_rain")
show(t12, "Figure 12: sampling per calendar day by days since rain",
     "x = days since rain (ordered category); y = average samples per calendar day (numeric); color = within/outside 72 h (category, 2); no size, shape or panels")


# ---------- Correlation heat map (project style) ----------
# Review fix C (2026-12-07): project style; variables built from the bacteria result itself
# (raw result, below-limit, capped) left out; each value shown once (lower triangle).
hv <- c(log10_bacteria = "Bacteria, log10", exceeds_1413 = "Above 1,413 (1 = yes)",
        rain_same_day_in = "Rain on sample day (in)", rain_prev_1d_in = "Rain day before (in)",
        rain_prev_3d_in = "Rain, previous 3 days (in)", days_since_rain = "Days since 0.2 in of rain",
        within_72h_of_rain = "Within 72 h of rain (1 = yes)", wet_season = "Wet season (1 = yes)",
        south_bay = "South Bay shoreline (1 = yes)", outlet_nearby = "At an outlet (1 = yes)",
        latitude = "Latitude", longitude = "Longitude")
cmh <- cor(d[, names(hv)])
hm <- as.data.frame(as.table(cmh)) |>
  mutate(i = match(Var1, names(hv)), j = match(Var2, names(hv))) |>
  filter(i > j) |>
  mutate(Var1 = factor(hv[as.character(Var1)], levels = rev(hv)), Var2 = factor(hv[as.character(Var2)], levels = hv))
p13 <- ggplot(hm, aes(Var2, Var1, fill = Freq)) +
  geom_tile(color = "white") +
  geom_text(aes(label = sprintf("%.2f", Freq), color = abs(Freq) > 0.6), size = 2.7, show.legend = FALSE) +
  scale_color_manual(values = c(`FALSE` = INK, `TRUE` = "white")) +
  scale_fill_gradient2(low = "#2166AC", mid = "#F7F7F7", high = "#B2182B", midpoint = 0, limits = c(-1, 1), name = "Correlation") +
  scale_x_discrete(limits = unname(hv[-length(hv)])) + scale_y_discrete(limits = unname(rev(hv[-1]))) +
  labs(title = "Location on the coast relates to bacteria far more than rain does", x = NULL, y = NULL,
       caption = paste0(CAPTION_SOURCE, "\n", N, " water samples. Pearson correlation; 1 = yes, 0 = no for yes/no variables.")) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 9), axis.text.y = element_text(size = 9),
        panel.grid = element_blank(), legend.position = "right", legend.title = element_text())
save_fig(p13, "fig13_correlation_heatmap", height = 6)
show(hm |> arrange(desc(abs(Freq))) |> transmute(Var1, Var2, r = round(Freq, 2)) |> head(12), "Heat map: 12 strongest pairs shown",
     "x and y = variables (categories); fill = correlation (numeric, diverging around 0); lower triangle only")

cat("\nSaved 6 figures (PNG and PDF) in output/figures\n")
