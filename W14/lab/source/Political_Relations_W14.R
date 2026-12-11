# Optional W14 exercise: actor relationships on a named issue.
# From the W14 project root:
#   source("lab/source/Political_Relations_W14.R", echo = TRUE)
#
# We manually code FIVE selected passages from the original W8 speeches.
# These are worked teaching annotations, not outputs from a validated model.
# An arrow records the direction of a speaker's statement about a target.
# Cooperation here requires explicitly reported joint action. Agreement alone
# remains a separate cue and does not automatically receive that label.

# ---- R01: Read the passages and validate the original wording ----
stopifnot(file.exists("lab/data/irish_budget2010.csv"),
          file.exists("lab/data/dyad-annotation.csv"))
speeches_rel <- read.csv("lab/data/irish_budget2010.csv",
                        stringsAsFactors = FALSE)
dyads <- read.csv("lab/data/dyad-annotation.csv", stringsAsFactors = FALSE)
allowed_relations <- c("cooperation", "opposition", "unclear")
stopifnot(!anyDuplicated(dyads$annotation_id),
          all(dyads$relation %in% allowed_relations),
          all(dyads$source %in% speeches_rel$speaker),
          all(dyads$target %in% speeches_rel$speaker),
          all(dyads$source == dyads$speaker))
source_texts <- speeches_rel$text[match(dyads$doc_id, speeches_rel$doc_id)]
quote_matches <- mapply(function(quote, text) grepl(quote, text, fixed = TRUE),
                        dyads$evidence, source_texts)
name_matches <- mapply(function(name, quote) grepl(name, quote, fixed = TRUE),
                       dyads$target_mention, dyads$evidence)
stopifnot(all(quote_matches), all(name_matches))
cat("Selected passages:", nrow(dyads), "\n")
cat("All evidence quotes match the original speeches:", all(quote_matches), "\n")
print(dyads[c("annotation_id", "source", "target", "subissue", "relation")],
      row.names = FALSE)

# ---- R02: Count annotations and prepare our own coding copy ----
relation_counts <- as.data.frame(table(
  relation = factor(dyads$relation, levels = allowed_relations)))
names(relation_counts)[2] <- "passages"
print(relation_counts, row.names = FALSE)
# We can code this blank copy before comparing with the worked labels.
to_code <- dyads
to_code$relation <- ""
to_code$agreement_cue <- NA
to_code$coding_note <- ""
dir.create("lab/results", recursive = TRUE, showWarnings = FALSE)
write.csv(to_code, "lab/results/dyad-annotation-blank.csv", row.names = FALSE)

# ---- R03: Build a small graph of the explicitly coded relationships ----
if (!requireNamespace("igraph", quietly = TRUE)) stop("Install igraph first.")
shown <- subset(dyads, relation %in% c("cooperation", "opposition"))
relation_graph <- igraph::graph_from_data_frame(
  shown[c("source", "target", "relation", "subissue")], directed = TRUE)
cat("Displayed actors:", igraph::vcount(relation_graph), "\n")
cat("Displayed relationships:", igraph::ecount(relation_graph), "\n")
cat("Two unclear cases remain in the table, outside this display.\n")

positions_rel <- matrix(c(0, 2, 2, 2, 0, 1, 2, 1, 0, 0, 2, 0),
  ncol = 2, byrow = TRUE,
  dimnames = list(c("ODonnell", "Kenny", "Cuffe", "Gilmore", "Morgan", "Gormley"),
                  c("x", "y")))
edge_colours <- ifelse(igraph::E(relation_graph)$relation == "cooperation",
                       "#0271bb", "#b14b25")
vertex_labels <- ifelse(igraph::V(relation_graph)$name == "ODonnell",
                        "O'Donnell", igraph::V(relation_graph)$name)
draw_relationships <- function() {
  par(mar = c(5, 2, 4, 2), family = "sans")
  plot(relation_graph,
    layout = positions_rel[igraph::V(relation_graph)$name, , drop = FALSE],
    vertex.shape = "rectangle", vertex.size = 60, vertex.size2 = 25, vertex.color = "#eef6fb", vertex.frame.color = "#a7bec9",
    vertex.label = vertex_labels, vertex.label.color = "#314f4f",
    vertex.label.cex = 1.05, vertex.label.family = "sans",
    edge.color = edge_colours, edge.width = 3,
    edge.arrow.size = .7, edge.curved = 0,
    edge.label = NA, rescale = FALSE,
    xlim = c(-.3, 2.3), ylim = c(-.4, 2.4), asp = 0)
  text(1, c(2.16, 1.16, .16),
       c("reported joint action", "expressed opposition", "expressed opposition"),
       cex = .95, col = "#314f4f")
  title(main = "Reported actor relationships in budget-debate excerpts",
        col.main = "#314f4f", cex.main = 1.15)
}
dir.create("assets/results", recursive = TRUE, showWarnings = FALSE)
png("assets/results/dyad-relationships.png", width = 1600, height = 1000, res = 160, pointsize = 18)
draw_relationships()
dev.off()
svg("assets/results/dyad-relationships.svg", width = 10, height = 6.25, pointsize = 18)
draw_relationships()
dev.off()

# ---- R04: Return to evidence and keep our decisions separate ----
print(dyads[dyads$annotation_id == "DY03",
            c("source", "target", "relation", "agreement_cue")], row.names = FALSE)
cat(dyads$evidence[dyads$annotation_id == "DY03"], "\n")
cat(dyads$coding_note[dyads$annotation_id == "DY03"], "\n")
write.csv(relation_counts, "lab/results/dyad-relation-counts.csv", row.names = FALSE)
write.csv(shown, "lab/results/dyad-displayed-relationships.csv", row.names = FALSE)
writeLines(c(
  "Source: five selected passages from the original W8 Irish budget speeches.",
  "Record type: worked manual teaching annotations, not automated predictions.",
  "Issue: the 2010 Irish budget and economic response; subissues retained per passage.",
  "Cooperation: explicitly reported joint action involving source and target.",
  "Opposition: explicit disagreement or criticism directed at the named target on the issue.",
  "Unclear: insufficient evidence for those two relationship labels in the selected passage.",
  "Agreement wording is a separate cue; it does not establish joint action.",
  "Target names are explicit in every selected quote; no Minister-only alias resolution.",
  "Graph arrows follow the speaker's report and do not establish reciprocal views.",
  "These selected passages do not estimate the prevalence of relationships in the corpus.",
  "We preserve original evidence and coding notes before extending to a larger sample."
), "lab/results/dyad-codebook.txt")
writeLines(capture.output({
  cat("Selected passages:", nrow(dyads), "\n")
  cat("All evidence quotes match the original speeches:", all(quote_matches), "\n")
  print(dyads[c("annotation_id", "source", "target", "subissue", "relation")],
        row.names = FALSE)
  print(relation_counts, row.names = FALSE)
  cat("Displayed actors:", igraph::vcount(relation_graph), "\n")
  cat("Displayed relationships:", igraph::ecount(relation_graph), "\n")
  cat("Two unclear cases remain in the table, outside this display.\n")
}), "lab/results/dyad-recorded-output.txt")

# ---- R05: Enumerate candidate pairs without inventing relationships ----
actors <- unique(speeches_rel$speaker)
candidate_pairs <- expand.grid(source = actors, target = actors,
                              stringsAsFactors = FALSE)
candidate_pairs <- subset(candidate_pairs, source != target)
stopifnot(length(actors) == 14L, nrow(candidate_pairs) == 182L,
          !anyDuplicated(dyads[c("source", "target")]))
candidate_pairs <- merge(candidate_pairs,
  dyads[c("source", "target", "annotation_id", "issue", "subissue",
          "relation", "evidence", "coding_note")],
  by = c("source", "target"), all.x = TRUE, sort = TRUE)
candidate_pairs$review_status <- ifelse(is.na(candidate_pairs$annotation_id),
                                       "not reviewed", "reviewed passage")
stopifnot(nrow(candidate_pairs) == 182L)
cat("Actors:", length(actors), "\n")
cat("Unordered candidate pairs:", choose(length(actors), 2), "\n")
cat("Ordered candidate pairs:", nrow(candidate_pairs), "\n")
print(table(candidate_pairs$review_status))
cat("Not reviewed is separate from unclear after reading a passage.\n")
write.csv(candidate_pairs, "lab/results/dyad-candidate-pairs.csv", row.names = FALSE)
writeLines(capture.output({
  cat("Actors:", length(actors), "\n")
  cat("Unordered candidate pairs:", choose(length(actors), 2), "\n")
  cat("Ordered candidate pairs:", nrow(candidate_pairs), "\n")
  print(table(candidate_pairs$review_status))
  cat("Not reviewed is separate from unclear after reading a passage.\n")
}), "lab/results/dyad-pair-checks.txt")
