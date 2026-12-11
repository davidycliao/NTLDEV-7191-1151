# W14 optional supplement: turn one stated causal account into a graph.
# Open W14_lab.Rproj and run from the W14 folder.
# Provenance: manual teaching transcription of the THREE SELECTED LINKS in
# Folk Theories of Partisan Conflict, Table 1, Democratic Example 1.
# The supplied figure is a simplified representation, not its full stored edge list.
# We do not run an LLM or reconstruct the full study in this exercise.

# ---- D01: Read the response, phrase mapping and coded links ----
suppressPackageStartupMessages(library(igraph))
response <- read.csv("lab/data/dag-teaching-response.csv", stringsAsFactors = FALSE)
phrase_map <- read.csv("lab/data/dag-teaching-phrase-map.csv", stringsAsFactors = FALSE)
nodes <- read.csv("lab/data/dag-teaching-nodes.csv", stringsAsFactors = FALSE)
edges <- read.csv("lab/data/dag-teaching-edges.csv", stringsAsFactors = FALSE)
cat(response$text, "\n\n")
print(phrase_map[c("phrase", "broad_factor", "role")], row.names = FALSE)
print(edges[c("from", "to")], row.names = FALSE)

# ---- D02: Build a directed graph and check its structure ----
# directed = TRUE preserves the coded cause-to-effect direction.
g <- graph_from_data_frame(edges, directed = TRUE, vertices = nodes)
stopifnot(vcount(g) == 4L, ecount(g) == 3L, is_dag(g))
roots <- V(g)$label[degree(g, mode = "in") == 0L]
depth <- numeric(vcount(g))
for (node in as.integer(topo_sort(g, mode = "out"))) {
  following <- as.integer(neighbors(g, node, mode = "out"))
  depth[following] <- pmax(depth[following], depth[node] + 1L)
}
longest_chain <- max(depth)
cat("Nodes:", vcount(g), "\n")
cat("Directed edges:", ecount(g), "\n")
cat("Acyclic:", is_dag(g), "\n")
cat("Upstream starting factors:", paste(roots, collapse = "; "), "\n")
cat("Longest chain (edges):", longest_chain, "\n")
# Acyclic means there is no directed loop. It does not verify the coding or
# establish that the respondent's causal beliefs are true.

# ---- D03: Draw the selected account ----
coords <- rbind(c(-0.72, 0.38), c(-0.72, -0.38), c(0, 0), c(0.77, 0))
display_labels <- c("Partisan\nmedia", "Social\nmedia",
                    "Partisan\ntribalism", "Partisan\nhostility")
node_colours <- c("#B899C9", "#B899C9", "#ECD47C", "#415B5B")
draw_dag <- function() {
  par(mar = c(1.2, 0.5, 0.8, 0.5), family = "sans")
  plot(g, layout = coords, rescale = FALSE, xlim = c(-1.04, 1.07),
       ylim = c(-0.7, 0.7), asp = 0, vertex.shape = "rectangle",
       vertex.size = 38, vertex.size2 = 22, vertex.color = node_colours,
       vertex.frame.color = NA, vertex.label = display_labels,
       vertex.label.color = c("#24323B", "#24323B", "#24323B", "white"),
       vertex.label.cex = 1.35, vertex.label.family = "sans", edge.color = "#0271BB",
       edge.width = 2.8, edge.arrow.size = 0.9, edge.curved = 0,
       edge.label = NA)
}
dir.create("assets/results", recursive = TRUE, showWarnings = FALSE)
png("assets/results/dag-example.png", width = 1680, height = 720, res = 160)
draw_dag()
invisible(dev.off())
svg("assets/results/dag-example.svg", width = 10.5, height = 4.5)
draw_dag()
invisible(dev.off())
cat("Saved assets/results/dag-example.png and dag-example.svg\n")

# ---- D04: Diagnose a feedback link without changing the source example ----
# This extra edge is a CONSTRUCTED CHECK, not a claim from the response.
# Adding tribalism -> partisan media creates a directed feedback loop.
feedback_check <- add_edges(g, c("partisan_tribalism", "partisan_media"))
cat("Acyclic after hypothetical feedback edge:", is_dag(feedback_check), "\n")
stopifnot(!is_dag(feedback_check))
# If a real response includes feedback, preserve it in the coding record and
# review how to represent it. Do not silently drop an arrow just to obtain a DAG.
checks <- data.frame(
  measure = c("nodes", "directed_edges", "is_dag", "upstream_starting_factors",
              "longest_chain_edges", "hypothetical_feedback_is_dag"),
  value = c(vcount(g), ecount(g), is_dag(g), paste(roots, collapse = "; "),
            longest_chain, is_dag(feedback_check)))
write.csv(checks, "lab/data/dag-teaching-checks.csv", row.names = FALSE)
