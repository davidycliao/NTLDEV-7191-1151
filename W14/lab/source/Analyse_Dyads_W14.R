# W14: analyse and plot all five reviewed actor pairs.
# Run from W14: source("lab/source/Analyse_Dyads_W14.R", echo = TRUE)
# Blue/orange edges are explicitly coded relationships in selected passages.
# Dashed gray edges are reviewed candidate pairs whose relationship is unclear.
# These worked teaching annotations are not an independently validated corpus.

suppressPackageStartupMessages({
  library(igraph)
  library(ggplot2)
})
dyads_all <- read.csv("lab/data/dyad-annotation.csv", stringsAsFactors = FALSE)
speeches_all <- read.csv("lab/data/irish_budget2010.csv", stringsAsFactors = FALSE)
levels_all <- c("cooperation", "opposition", "unclear")
stopifnot(nrow(dyads_all) == 5L,
          !anyDuplicated(dyads_all[c("source", "target")]),
          all(dyads_all$relation %in% levels_all))
source_text_all <- speeches_all$text[match(dyads_all$doc_id, speeches_all$doc_id)]
quote_check_all <- mapply(function(quote, original) grepl(quote, original, fixed = TRUE),
                          dyads_all$evidence, source_text_all)
name_check_all <- mapply(function(name, quote) grepl(name, quote, fixed = TRUE),
                         dyads_all$target_mention, dyads_all$evidence)
stopifnot(all(quote_check_all), all(name_check_all))

# Count reviewed passages. We do not estimate corpus-wide prevalence from
# these five deliberately selected examples.
dyad_summary_all <- as.data.frame(table(
  relation = factor(dyads_all$relation, levels = levels_all)))
names(dyad_summary_all)[2] <- "reviewed_passages"
g_reviewed_all <- graph_from_data_frame(dyads_all[c("source", "target", "relation")],
                                         directed = TRUE)
explicit_all <- subset(dyads_all, relation != "unclear")
g_explicit_all <- graph_from_data_frame(explicit_all[c("source", "target", "relation")],
                                         directed = TRUE)
speaker_n_all <- length(unique(speeches_all$speaker))
candidate_n_all <- speaker_n_all * (speaker_n_all - 1L)
dyad_topology_all <- data.frame(
  display = c("All reviewed candidate pairs", "Explicitly coded relationships"),
  actors = c(vcount(g_reviewed_all), vcount(g_explicit_all)),
  directed_pairs = c(ecount(g_reviewed_all), ecount(g_explicit_all)))
stopifnot(identical(as.integer(dyad_summary_all$reviewed_passages), c(1L, 2L, 2L)),
          vcount(g_reviewed_all) == 7L, ecount(g_reviewed_all) == 5L,
          vcount(g_explicit_all) == 6L, ecount(g_explicit_all) == 3L,
          candidate_n_all == 182L)

# Fixed coordinates help us read this small worked example. They carry no
# substantive meaning and are not model-estimated political positions.
nodes_all <- data.frame(
  actor = c("ODonnell", "Kenny", "Cuffe", "Gilmore", "Morgan", "Gormley", "Quinn"),
  label = c("O'Donnell", "Kenny", "Cuffe", "Gilmore", "Morgan", "Gormley", "Quinn"),
  x = c(0, 5.5, 0, 5.5, 0, 1.8, 3.7),
  y = c(3, 3, 1.5, 1.5, -0.2, -0.2, -0.2))
plot_edges_all <- dyads_all
plot_edges_all$x <- nodes_all$x[match(plot_edges_all$source, nodes_all$actor)]
plot_edges_all$y <- nodes_all$y[match(plot_edges_all$source, nodes_all$actor)]
plot_edges_all$xend <- nodes_all$x[match(plot_edges_all$target, nodes_all$actor)]
plot_edges_all$yend <- nodes_all$y[match(plot_edges_all$target, nodes_all$actor)]
plot_edges_all$x <- plot_edges_all$x + 0.43
plot_edges_all$xend <- plot_edges_all$xend - 0.43
# The Quinn-to-Gilmore arrow approaches from below, clear of both node labels.
quinn_edge_all <- plot_edges_all$source == "Quinn" & plot_edges_all$target == "Gilmore"
plot_edges_all$x[quinn_edge_all] <- 4.02
plot_edges_all$y[quinn_edge_all] <- 0.08
plot_edges_all$xend[quinn_edge_all] <- 5.18
plot_edges_all$yend[quinn_edge_all] <- 1.22
plot_edges_all$relation <- factor(plot_edges_all$relation, levels = levels_all)
edge_labels_all <- data.frame(
  x = c(2.75, 2.75, .9, 2.75, 5.1),
  y = c(3.38, 1.88, -.63, -.63, .22),
  label = c("joint business outreach", "explicit disagreement", "criticism",
            "agreement wording only", "reference only"),
  relation = c("cooperation", "opposition", "opposition", "unclear", "unclear"))
palette_all <- c(cooperation = "#0271bb", opposition = "#b14b25", unclear = "#7a858d")
counts_all <- data.frame(x = 7.0, y = c(2.25, 1.65, 1.05),
  label = paste(c("Cooperation", "Opposition", "Unclear"),
                dyad_summary_all$reviewed_passages, sep = "     "),
  relation = levels_all)

dyad_plot_all <- ggplot() +
  geom_segment(data = plot_edges_all,
    aes(x = x, y = y, xend = xend, yend = yend, colour = relation, linetype = relation),
    linewidth = 1.0,
    arrow = grid::arrow(length = grid::unit(.18, "inches"), type = "closed")) +
  geom_label(data = nodes_all, aes(x = x, y = y, label = label),
    fill = "#f5f9fc", colour = "#314f4f", linewidth = .3,
    label.padding = grid::unit(.22, "lines"), size = 5.8) +
  geom_label(data = edge_labels_all,
    aes(x = x, y = y, label = label, colour = relation),
    fill = "white", linewidth = 0, size = 4.4, show.legend = FALSE,
    label.padding = grid::unit(.08, "lines")) +
  annotate("text", x = 7, y = 2.92, label = "Reviewed labels", hjust = 0,
           colour = "#314f4f", fontface = "bold", size = 5.8) +
  geom_text(data = counts_all,
    aes(x = x, y = y, label = label, colour = relation),
    hjust = 0, size = 5.1, show.legend = FALSE) +
  annotate("text", x = 7, y = .35, label = "177 other speaker pairs\nremain unreviewed", hjust = 0,
           colour = "#5f6f7f", size = 4.4, lineheight = 1.2) +
  scale_colour_manual(values = palette_all, breaks = levels_all,
    labels = c("Reported joint action", "Expressed opposition", "Reviewed pair: unclear"),
    name = NULL) +
  scale_linetype_manual(values = c(cooperation = "solid", opposition = "solid", unclear = "dashed"),
    guide = "none") +
  guides(colour = guide_legend(override.aes = list(
    linetype = c("solid", "solid", "dashed"), linewidth = 1.1))) +
  coord_cartesian(xlim = c(-.8, 9.5), ylim = c(-1.05, 3.95), clip = "off") +
  theme_void(base_size = 17, base_family = "sans") +
  theme(legend.position = "bottom", legend.text = element_text(size = 13),
        plot.title = element_text(size = 21, face = "bold", colour = "#314f4f"),
        plot.subtitle = element_text(size = 14, colour = "#5f6f7f", margin = margin(b = 15)),
        plot.caption = element_text(size = 12, hjust = 0, colour = "#5f6f7f", lineheight = 1.15),
        plot.background = element_rect(fill = "white", colour = NA),
        plot.margin = margin(20, 25, 20, 25)) +
  labs(title = "Reported relationships and unresolved actor pairs",
       subtitle = "W8 Irish budget speeches: five selected, manually coded passages",
       caption = paste(
         "Arrows follow the speaker's report about a target. Subissues differ across these selected passages.",
         "Dashed gray links show reviewed pairs with insufficient relationship evidence, not confirmed political ties.",
         "Cooperation requires reported joint activity. Agreement alone remains a separate cue.",
         sep = "\n"))

dir.create("assets/results", recursive = TRUE, showWarnings = FALSE)
dir.create("lab/results", recursive = TRUE, showWarnings = FALSE)
ggsave("assets/results/dyad-all-reviewed.png", dyad_plot_all,
       width = 13.5, height = 8, dpi = 160, bg = "white")
ggsave("assets/results/dyad-all-reviewed.svg", dyad_plot_all,
       width = 13.5, height = 8, device = grDevices::svg, bg = "white")
write.csv(dyad_summary_all, "lab/results/dyad-all-reviewed-counts.csv", row.names = FALSE)
write.csv(dyad_topology_all, "lab/results/dyad-all-reviewed-topology.csv", row.names = FALSE)
write.csv(plot_edges_all, "lab/results/dyad-all-reviewed-edges.csv", row.names = FALSE)
writeLines(capture.output({
  cat("Quote and target checks passed for all five passages.\n")
  print(dyad_summary_all, row.names = FALSE)
  print(dyad_topology_all, row.names = FALSE)
  cat("Ordered candidate pairs among 14 original speakers:", candidate_n_all, "\n")
  cat("Unreviewed candidate pairs:", candidate_n_all - nrow(dyads_all), "\n")
  cat("The graph includes five reviewed candidate pairs; two unclear pairs are dashed.\n")
  cat("These selected examples do not estimate corpus-wide relationship prevalence.\n")
}), "lab/results/dyad-all-reviewed-output.txt")
print(dyad_summary_all, row.names = FALSE)
print(dyad_topology_all, row.names = FALSE)
cat("Saved dyad-all-reviewed PNG/SVG and analysis tables.\n")
