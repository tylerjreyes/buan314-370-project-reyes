# 06_figure_style.R
# Prompt 7.1: one style and one palette for every figure in the project.
# Every figure script loads this file:  source("scripts/06_figure_style.R")
# It also writes docs/palette.json so the HTML report uses the same colors, and,
# when run on its own, saves a sample figure and a color-vision check.

suppressPackageStartupMessages(library(ggplot2))

# ---------- Fixed colors: a category keeps its color everywhere ----------
# Based on the Okabe-Ito palette, designed to stay distinguishable with color-vision deficiency.
PAL <- list(
  area = c("South Bay shoreline" = "#D55E00",   # vermillion
           "Rest of county"      = "#0072B2"),  # blue
  outlet = c("At an outlet"      = "#009E73",   # bluish green
             "Not at an outlet"  = "#C8C8C8"),  # light grey (lighter than the green so it still differs in color-blind vision)
  window72 = c("Within 72 h of rain" = "#E69F00",  # orange
               "Outside 72 h"        = "#C8C8C8"), # light grey
  exceeds = c("Above 1,413"       = "#CC79A7",  # reddish purple
              "At or below 1,413" = "#56B4E9"), # sky blue
  # Ordered categories get one hue from dark (just after rain) to light (long dry)
  days_band = setNames(grDevices::colorRampPalette(c("#08306B", "#9ECAE1"))(8),
                       c("0 (rain that day)", "1", "2", "3", "4-7", "8-14", "15-30", "31+"))
)
STANDARD_LINE <- "#333333"   # the 1,413 safety standard, drawn as a dashed line
INK <- "#222222"

theme_project <- function(base_size = 13) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background   = element_rect(fill = "white", color = NA),
      panel.background  = element_rect(fill = "white", color = NA),
      panel.grid.major  = element_line(color = "#E5E5E5", linewidth = 0.4),
      panel.grid.minor  = element_blank(),
      plot.title        = element_text(face = "bold", color = INK, size = rel(1.1)),
      plot.title.position = "plot",
      plot.subtitle     = element_text(color = "#444444"),
      plot.caption      = element_text(color = "#555555", size = rel(0.7), hjust = 0),
      plot.caption.position = "plot",
      axis.title        = element_text(color = INK),
      axis.text         = element_text(color = "#333333"),
      legend.position   = "top",
      legend.title      = element_blank(),
      strip.text        = element_text(face = "bold", color = INK)
    )
}
theme_set(theme_project())

CAPTION_SOURCE <- "Source: State Water Resources Control Board (San Diego County ddPCR enterococcus, May 2022-Dec 2025);\nNOAA rainfall, San Diego International Airport."
save_fig <- function(p, name, height = 4.5) {
  dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)
  ggsave(file.path("output/figures", paste0(name, ".png")), p, width = 6.5, height = height, dpi = 300, bg = "white")
  ggsave(file.path("output/figures", paste0(name, ".pdf")), p, width = 6.5, height = height, bg = "white")
  invisible(p)
}

# ---------- Colors for the HTML report ----------
json_obj <- function(v) paste0("{", paste0('"', names(v), '": "', v, '"', collapse = ", "), "}")
dir.create("docs", showWarnings = FALSE)
writeLines(c("{", paste0('  "', names(PAL), '": ', vapply(PAL, json_obj, ""), collapse = ",\n"),
             paste0(',  "standard_line": "', STANDARD_LINE, '"'), "}"), "docs/palette.json")

# ---------- Sample figure and color-vision check: run style_check() ----------
style_check <- function() {
  sw <- do.call(rbind, lapply(names(PAL), function(v)
    data.frame(variable = v, category = names(PAL[[v]]), hex = unname(PAL[[v]]), i = seq_along(PAL[[v]]))))
  sw$variable <- factor(sw$variable, levels = names(PAL))
  p <- ggplot(sw, aes(i, variable)) +
    geom_tile(aes(fill = hex), width = 0.95, height = 0.8, color = "white") +
    geom_text(aes(label = category), size = 1.9, color = ifelse(sw$hex %in% c("#C8C8C8", "#9ECAE1", "#E69F00", "#56B4E9"), "black", "white")) +
    scale_fill_identity() + scale_y_discrete(limits = rev(levels(sw$variable))) +
    labs(title = "Every category has one fixed color", x = NULL, y = NULL,
         caption = "Okabe-Ito colors; days since rain uses one hue from dark to light.") +
    theme(axis.text.x = element_blank(), panel.grid = element_blank())
  save_fig(p, "fig00_palette", height = 3.5)

  # Simulate the three common color-vision deficiencies (Machado et al. 2009, full severity)
  # and measure how far apart each pair of colors in a variable stays (CIE76 color difference).
  M <- list(
    protan = matrix(c(0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998), 3, byrow = TRUE),
    deutan = matrix(c(0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940, 0.968881), 3, byrow = TRUE),
    tritan = matrix(c(1.255528, -0.076749, -0.178779, -0.078411, 0.930809, 0.147602, 0.004733, 0.691367, 0.303900), 3, byrow = TRUE))
  to_lin <- function(c) ifelse(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055)^2.4)
  to_srgb <- function(c) { c <- pmin(pmax(c, 0), 1); ifelse(c <= 0.0031308, 12.92 * c, 1.055 * c^(1 / 2.4) - 0.055) }
  lab <- function(hex, m = diag(3)) {
    rgb <- t(grDevices::col2rgb(hex)) / 255
    sim <- to_srgb(t(m %*% t(to_lin(rgb))))
    grDevices::convertColor(sim, from = "sRGB", to = "Lab")
  }
  res <- do.call(rbind, lapply(names(PAL), function(v) {
    cols <- PAL[[v]]
    do.call(rbind, lapply(c("normal", names(M)), function(k) {
      L <- lab(cols, if (k == "normal") diag(3) else M[[k]])
      dmin <- if (nrow(L) > 1) min(dist(L)) else NA
      data.frame(variable = v, vision = k, smallest_difference = round(dmin, 1))
    }))
  }))
  chk <- tidyr::pivot_wider(res, names_from = vision, values_from = smallest_difference)
  cat("Smallest color difference between categories of each variable (CIE76; about 10 is clearly visible, 20+ is easy):\n")
  print(as.data.frame(chk), row.names = FALSE)
  cat("\nSaved output/figures/fig00_palette.png/.pdf and docs/palette.json\n")
}
