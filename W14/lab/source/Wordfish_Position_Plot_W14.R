# W14 Case 1: plot the saved, untransformed Wordfish document positions.
# Run from the W14 project root:
#   source("lab/source/Wordfish_Position_Plot_W14.R")
# Input: the three actual fits exported by classroom/W14.R.
# The supplied CSV contains theta estimates but no standard-error columns.
# We therefore draw points only and do not invent uncertainty intervals.

suppressPackageStartupMessages(library(ggplot2))
positions_plot <- read.csv("lab/results/wordfish-positions.csv",
                           stringsAsFactors = FALSE)
theta_columns <- c(all = "theta_all", component = "theta_component", phrase = "theta_phrase")
stopifnot(nrow(positions_plot) == 14L, !anyDuplicated(positions_plot$doc_id),
          all(unname(theta_columns) %in% names(positions_plot)))
anchor_rows <- match(c("Bruton", "Lenihan"), positions_plot$speaker)
stopifnot(!anyNA(anchor_rows), all(vapply(theta_columns, function(column) {
  values <- positions_plot[[column]]
  all(is.finite(values)) && values[anchor_rows[1]] < values[anchor_rows[2]]
}, logical(1))))

position_panels <- do.call(rbind, lapply(names(theta_columns), function(version) {
  data.frame(doc_id = positions_plot$doc_id, speaker = positions_plot$speaker,
             vocabulary = version, theta = positions_plot[[theta_columns[[version]]]])
}))
position_panels$speaker <- factor(position_panels$speaker,
  levels = positions_plot$speaker[order(positions_plot$theta_all)])
position_panels$vocabulary <- factor(position_panels$vocabulary,
  levels = c("all", "component", "phrase"),
  labels = c("All words", "Phrase words", "POS phrases"))

position_plot <- ggplot(position_panels, aes(theta, speaker)) +
  geom_vline(xintercept = 0, colour = "#d3dce2", linewidth = .5) +
  geom_point(colour = "#0271bb", size = 3.6) +
  facet_wrap(~ vocabulary, nrow = 1, scales = "free_x") +
  labs(x = "Wordfish position (theta)", y = NULL) +
  theme_minimal(base_size = 20, base_family = "sans") +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.y = element_line(colour = "#edf1f3"),
        panel.grid.major.x = element_blank(),
        strip.text = element_text(size = 20, face = "bold", colour = "#314f4f"),
        axis.text.y = element_text(size = 19, colour = "#314f4f"),
        axis.text.x = element_text(size = 17),
        axis.title.x = element_text(size = 20, colour = "#314f4f", margin = margin(t = 12)),
        panel.spacing.x = grid::unit(1.1, "lines"),
        plot.margin = margin(12, 18, 12, 12))

dir.create("assets/results", recursive = TRUE, showWarnings = FALSE)
ggsave("assets/results/wordfish-positions.png", position_plot,
       width = 12.5, height = 7, dpi = 180, bg = "white")
ggsave("assets/results/wordfish-positions.svg", position_plot,
       width = 12.5, height = 7, device = grDevices::svg, bg = "white")
cat("Plotted 14 speeches and 42 actual theta estimates.\n")
cat("Each panel represents a separate relative scale; no transformation applied.\n")
cat("Common direction: Bruton below Lenihan.\n")
cat("Points only: the saved position CSV has no standard-error columns.\n")
invisible(position_plot)
