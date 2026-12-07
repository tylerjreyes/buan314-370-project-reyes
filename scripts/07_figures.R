# 07_figures.R
# Prompt 7.2: the report figures, one per chosen sub-question (2, 4, 8, 11, 12).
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

# ---------- Figure 2 ----------
t2 <- d |> count(days_band, window, name = "samples") |> mutate(share = round(100 * samples / sum(samples), 1))
p2 <- ggplot(t2, aes(days_band, samples, fill = window)) +
  geom_col(width = 0.75) +
  geom_text(aes(label = paste0(format(samples, big.mark = ",", trim = TRUE), "\n", share, "%")), vjust = -0.25, size = 3, lineheight = 0.9) +
  scale_fill_manual(values = PAL$window72) +
  scale_x_discrete(labels = BAND_LABELS) +
  scale_y_continuous(labels = scales::comma, expand = expansion(mult = c(0, 0.18))) +
  labs(title = "Only 3% of samples are taken within 72 hours of rain",
       x = X_DAYS, y = "Water samples (n)",
       caption = paste0(CAPTION_SOURCE, "\n", N, " water samples."))
save_fig(p2, "fig02_samples_by_days_since_rain")
show(t2, "Figure 2: samples by days since rain",
     "x = days since rain (ordered category, 8 bands); y = number of samples (numeric count); color = within/outside 72 h (category, 2); no size, shape or panels")

# ---------- Figure 4 ----------
t4 <- d |> group_by(days_band, window) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = round(100 * mean(exceeds_1413), 1), .groups = "drop") |>
  mutate(small = samples < 30)
dry4 <- t4$share[t4$days_band == "31+"]
p4 <- ggplot(t4, aes(days_band, share, fill = window)) +
  geom_col(aes(alpha = small), width = 0.75) +
  geom_hline(yintercept = dry4, linetype = "dashed", color = STANDARD_LINE) +
  geom_text(aes(label = paste0(share, "%\nn=", format(samples, big.mark = ",", trim = TRUE))), vjust = -0.25, size = 2.8, lineheight = 0.9) +
  scale_fill_manual(values = PAL$window72) +
  scale_alpha_manual(values = c(`FALSE` = 1, `TRUE` = 0.45), guide = "none") +
  scale_x_discrete(labels = BAND_LABELS) +
  scale_y_continuous(limits = c(0, 100), expand = expansion(mult = c(0, 0.02))) +
  labs(title = "More samples fail in the days after rain than after a dry month",
       subtitle = paste0("Dashed line: share after 31+ dry days (", dry4, "%)"),
       x = X_DAYS, y = "Above 1,413 copies/100 mL (%)",
       caption = paste0(CAPTION_SOURCE, "\n", N, " water samples. Faded bars rest on fewer than 30 samples."))
save_fig(p4, "fig04_share_above_by_days_since_rain")
show(t4, "Figure 4: share above 1,413 by days since rain",
     "x = days since rain (ordered category); y = share above 1,413 (numeric, %); color = within/outside 72 h (category, 2); transparency = fewer than 30 samples (yes/no); no panels")

# ---------- Figure 8 ----------
t8 <- d |> group_by(area, days_band) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = round(100 * mean(exceeds_1413), 1), .groups = "drop") |>
  mutate(small = samples < 30)
dry8 <- t8 |> filter(days_band == "31+") |> select(area, dry = share)
p8 <- ggplot(t8, aes(days_band, share, color = area, group = area)) +
  geom_hline(data = dry8, aes(yintercept = dry, color = area), linetype = "dashed", linewidth = 0.5, show.legend = FALSE) +
  geom_line(linewidth = 0.9) +
  geom_point(aes(shape = small), size = 2.6, fill = "white", stroke = 1) +
  scale_color_manual(values = PAL$area) +
  scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 21), labels = c(`FALSE` = "30+ samples", `TRUE` = "fewer than 30"), name = NULL) +
  scale_x_discrete(labels = BAND_LABELS) +
  scale_y_continuous(limits = c(0, 100)) +
  labs(title = "Both areas take 2-4 weeks, not 72 hours, to get back to normal",
       subtitle = "Dashed lines: each area's level after 31+ dry days",
       x = X_DAYS, y = "Above 1,413 copies/100 mL (%)",
       caption = paste0(CAPTION_SOURCE, "\n", N, " water samples (South Bay shoreline ", format(sum(d$south_bay), big.mark = ","),
                        "; rest of county ", format(sum(d$south_bay == 0), big.mark = ","), ")."))
save_fig(p8, "fig08_return_to_normal_by_area")
show(t8, "Figure 8: share above 1,413 by days since rain, by area",
     "x = days since rain (ordered category); y = share above 1,413 (numeric, %); color = area (category, 2; overlaid in one panel so the two are compared on one scale); shape = fewer than 30 samples (yes/no); dashed lines = each area's dry level")

# ---------- Figure 11 ----------
clean_name <- function(code, name) {
  n <- sub("^[A-Z]{2}-[0-9]+-", "", name); n <- sub(", San Diego$", "", n)   # drop the leading station code and ", San Diego"
  paste0(n, " (", code, ")")
}
t11 <- d |> group_by(station_code, beach_name, area) |>
  summarise(samples = n(), above = sum(exceeds_1413), share = round(100 * mean(exceeds_1413), 1), .groups = "drop") |>
  filter(samples >= 30) |>
  mutate(label = clean_name(station_code, beach_name)) |>
  arrange(share) |> mutate(label = factor(label, levels = label))
p11 <- ggplot(t11, aes(share, label, color = area)) +
  geom_segment(aes(x = 0, xend = share, yend = label), linewidth = 0.4, alpha = 0.5) +
  geom_point(size = 2.2) +
  scale_color_manual(values = PAL$area) +
  scale_x_continuous(limits = c(0, 100), expand = expansion(mult = c(0, 0.02))) +
  labs(title = "Beaches near the border are the worst; North County is the safest",
       x = "Samples above 1,413 copies per 100 mL (%)", y = NULL,
       caption = paste0(CAPTION_SOURCE, "\n", nrow(t11), " beaches with 30 or more samples (", format(sum(t11$samples), big.mark = ","),
                        " of ", N, " water samples); ", n_distinct(d$station_code) - nrow(t11), " beaches with fewer are left out.")) +
  theme(axis.text.y = element_text(size = 7), panel.grid.major.y = element_blank())
save_fig(p11, "fig11_beaches_ranked", height = 9)
show(t11 |> arrange(desc(share)) |> select(station_code, label, area, samples, above, share), "Figure 11: beaches ranked",
     "x = share above 1,413 (numeric, %); y = beach (category, ordered by the x value); color = area (category, 2); no size, shape or panels")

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

cat("\nSaved 5 figures (PNG and PDF) in output/figures\n")
