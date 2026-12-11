# W14: people explicitly mentioned in the Irish budget speeches.
# From W14, read the supplied predictions and reproduce the graph in R:
#   source("lab/source/People_Network_W14.R")
#   people <- run_people_network("saved")
# Optional full NER rerun, in a fresh R session with an existing Flair Python:
#   Sys.setenv(W14_FLAIR_PYTHON = "/path/to/python")
#   source("lab/source/People_Network_W14.R")
#   people <- run_people_network("infer")
#
# A co-mention edge counts distinct shared UDPipe sentence units. The source
# speaker is metadata. Speaking about a person does not automatically put the
# speaker's own name into the sentence or create a co-mention edge.

run_people_network <- local({
  source_files <- Filter(Negate(is.null), lapply(sys.frames(), function(f) f$ofile))
  script_arg <- grep("^--file=", commandArgs(), value = TRUE)
  script_file <- if (length(source_files)) tail(source_files, 1)[[1]] else
    sub("^--file=", "", script_arg[[1]])
  lab_dir <- dirname(dirname(normalizePath(script_file, mustWork = TRUE)))
  result_dir <- file.path(lab_dir, "results")
  asset_dir <- file.path(dirname(lab_dir), "assets", "results")

  function(mode = c("saved", "infer")) {
    mode <- match.arg(mode)
    sentences <- read.csv(file.path(lab_dir, "data", "people-network-sentences.csv"),
                          stringsAsFactors = FALSE, fileEncoding = "UTF-8")
    stopifnot(!anyDuplicated(sentences$sentence_id), !anyNA(sentences$text))
    candidates_file <- file.path(result_dir, "people-person-candidates.csv")
    alias_file <- file.path(result_dir, "people-alias-review.csv")

    if (mode == "infer") {
      for (p in c("reticulate", "flaiR", "jsonlite")) {
        if (!requireNamespace(p, quietly = TRUE)) stop("Install the R package: ", p)
      }
      python <- Sys.getenv("W14_FLAIR_PYTHON", unset = "")
      if (!nzchar(python)) python <- Sys.getenv("RETICULATE_PYTHON", unset = "")
      if (!nzchar(python) || !file.exists(path.expand(python))) {
        stop("Set W14_FLAIR_PYTHON to an existing Python executable with Flair, ",
             "in a fresh R session, or choose mode = 'saved'.")
      }
      Sys.setenv(RETICULATE_PYTHON = path.expand(python))
      reticulate::use_python(path.expand(python), required = TRUE)
      flair <- flaiR::import_flair()
      torch <- reticulate::import("torch")
      reticulate::py_set_attr(flair, "device", torch$device("cpu"))
      torch$set_num_threads(1L)
      flair$set_seed(2026L)
      model_path <- Sys.getenv("W14_NER_MODEL", unset = "")
      cached <- list.files(path.expand("~/.flair/models/ner-english-fast"),
        pattern = "pytorch_model.bin$", recursive = TRUE, full.names = TRUE)
      if (!nzchar(model_path) && length(cached)) model_path <- cached[[1]]
      if (!nzchar(model_path)) model_path <- "flair/ner-english-fast"
      tagger <- flaiR::load_tagger_ner(model_path, show_tags = FALSE)
      warnings <- character()
      started <- format(Sys.time(), "%Y-%m-%d %H:%M:%S %z", tz = "Asia/Taipei")
      all_spans <- withCallingHandlers(flaiR::get_entities(
        texts = sentences$text, doc_ids = sentences$sentence_id,
        tagger = tagger, show.text_id = TRUE, device = "cpu",
        batch_size = 100L, verbose = TRUE),
        warning = function(w) warnings <<- c(warnings, conditionMessage(w)))
      all_spans <- as.data.frame(all_spans)
      write.csv(all_spans, file.path(result_dir, "people-ner-all-spans.csv"),
                row.names = FALSE, fileEncoding = "UTF-8")
      per <- all_spans[!is.na(all_spans$tag) & all_spans$tag == "PER", , drop = FALSE]
      write.csv(per, candidates_file, row.names = FALSE, fileEncoding = "UTF-8")
      meta <- reticulate::import("importlib.metadata")
      jsonlite::write_json(list(
        started = started,
        completed = format(Sys.time(), "%Y-%m-%d %H:%M:%S %z", tz = "Asia/Taipei"),
        timezone = "Asia/Taipei", model = "flair/ner-english-fast",
        source_sentences = nrow(sentences),
        entity_spans = sum(!is.na(all_spans$entity)), PER_spans = nrow(per),
        device = "cpu", seed = 2026L,
        flaiR = as.character(utils::packageVersion("flaiR")),
        flair = meta$version("flair"), torch = meta$version("torch"),
        python = reticulate::import("platform")$python_version(),
        sentence_segmentation = "UDPipe english-ewt UD 2.5; doc_id + paragraph_id + sentence_id",
        sentence_input_md5 = unname(tools::md5sum(file.path(lab_dir, "data", "people-network-sentences.csv"))),
        extraction_warnings = warnings,
        interpretation = "PER model predictions become politician candidates, followed by an explicit manual alias review"),
        file.path(result_dir, "people-runtime.json"), pretty = TRUE, auto_unbox = TRUE)
    }

    candidates <- read.csv(candidates_file, stringsAsFactors = FALSE,
                           fileEncoding = "UTF-8")
    stopifnot(all(candidates$doc_id %in% sentences$sentence_id))
    if (!file.exists(alias_file)) {
      print(sort(table(candidates$entity), decreasing = TRUE))
      cat("\nReview the PER candidates and supply people-alias-review.csv before drawing politician links.\n")
      return(invisible(candidates))
    }
    alias <- read.csv(alias_file, stringsAsFactors = FALSE, fileEncoding = "UTF-8")
    stopifnot(!anyDuplicated(alias$entity),
              all(unique(candidates$entity) %in% alias$entity),
              all(alias$decision %in% c("include", "exclude")))
    reviewed <- merge(candidates, alias, by = "entity", all.x = TRUE, sort = FALSE)
    names(reviewed)[names(reviewed) == "doc_id"] <- "sentence_id"
    reviewed$doc_id <- sentences$doc_id[match(reviewed$sentence_id, sentences$sentence_id)]
    reviewed$speaker <- sentences$speaker[match(reviewed$sentence_id, sentences$sentence_id)]
    write.csv(reviewed, file.path(result_dir, "people-reviewed-mentions.csv"),
              row.names = FALSE, fileEncoding = "UTF-8")

    mentions <- unique(reviewed[reviewed$decision == "include",
      c("sentence_id", "person_id", "person_label")])
    pair_records <- lapply(split(mentions, mentions$sentence_id), function(s) {
      ids <- sort(unique(s$person_id))
      if (length(ids) < 2L) return(NULL)
      pairs <- t(utils::combn(ids, 2L))
      data.frame(sentence_id = s$sentence_id[[1]], from = pairs[, 1], to = pairs[, 2],
                 stringsAsFactors = FALSE)
    })
    pair_records <- do.call(rbind, pair_records)
    if (is.null(pair_records)) {
      pair_records <- data.frame(sentence_id = character(), from = character(), to = character())
    }
    pair_records <- unique(pair_records)
    edges <- if (nrow(pair_records)) aggregate(
      list(shared_sentences = rep(1L, nrow(pair_records))),
      pair_records[, c("from", "to")], sum) else
      data.frame(from = character(), to = character(), shared_sentences = integer())
    nodes <- unique(mentions[, c("person_id", "person_label")])
    nodes <- nodes[order(nodes$person_label), , drop = FALSE]
    nodes$mention_sentences <- vapply(nodes$person_id,
      function(id) length(unique(mentions$sentence_id[mentions$person_id == id])), integer(1))
    edges$from_label <- nodes$person_label[match(edges$from, nodes$person_id)]
    edges$to_label <- nodes$person_label[match(edges$to, nodes$person_id)]
    edges <- edges[order(-edges$shared_sentences, edges$from_label, edges$to_label), , drop = FALSE]
    write.csv(nodes, file.path(result_dir, "people-nodes.csv"), row.names = FALSE)
    write.csv(edges, file.path(result_dir, "people-edges.csv"), row.names = FALSE)
    pair_records$doc_id <- sentences$doc_id[match(pair_records$sentence_id, sentences$sentence_id)]
    pair_records$speaker <- sentences$speaker[match(pair_records$sentence_id, sentences$sentence_id)]
    pair_records$text <- sentences$text[match(pair_records$sentence_id, sentences$sentence_id)]
    write.csv(pair_records, file.path(result_dir, "people-edge-sentences.csv"),
              row.names = FALSE, fileEncoding = "UTF-8")

    if (!requireNamespace("igraph", quietly = TRUE)) stop("Install igraph to draw the graph.")
    g <- igraph::graph_from_data_frame(edges[, c("from", "to", "shared_sentences")],
                                     directed = FALSE, vertices = nodes)
    # Keep all reviewed politicians in the exported node table. The figure
    # displays connected nodes only and states that choice explicitly.
    display_g <- igraph::induced_subgraph(g, vids = which(igraph::degree(g) > 0))
    if (igraph::vcount(display_g) == 0L) stop("No politician co-mention edges. Read the empty edge table rather than manufacturing a connected graph.")
    membership <- igraph::components(display_g)$membership
    component_ids <- unique(membership)
    component_ids <- component_ids[order(vapply(component_ids,
      function(id) sum(membership == id), integer(1)), decreasing = TRUE)]
    layout <- matrix(0, nrow = igraph::vcount(display_g), ncol = 2)
    for (j in seq_along(component_ids)) {
      idx <- which(membership == component_ids[j])
      n <- length(idx)
      center <- c(((j - 1L) %% 4L) * 3.7, -floor((j - 1L) / 4L) * 3.4)
      if (n == 1L) layout[idx, ] <- center else {
        angle <- seq(0, 2 * pi, length.out = n + 1L)[seq_len(n)]
        layout[idx, ] <- cbind(cos(angle), sin(angle)) * 1.2 +
          matrix(center, nrow = n, ncol = 2, byrow = TRUE)
      }
    }
    draw <- function() {
      fixed <- data.frame(
        person_id = c("brian_cowen", "bertie_ahern", "brian_lenihan", "charlie_mccreevy",
                      "devins", "scanlan", "ronald_reagan", "ted_kennedy"),
        x = c(0.5, 4, 2.25, 2.25, 6.5, 10, 6.5, 10),
        y = c(2, 2, 4, 0, 3.5, 3.5, 0.5, 0.5),
        label_y = c(2, 2, 4.5, -0.5, 4, 4, 0, 0),
        label_x = c(-0.05, 4.55, 2.25, 2.25, 6.5, 10, 6.5, 10),
        label_hjust = c(1, 0, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5))
      if (all(igraph::V(display_g)$name %in% fixed$person_id) &&
          requireNamespace("ggplot2", quietly = TRUE)) {
        points <- merge(nodes, fixed, by = "person_id")
        lines <- edges
        lines$x <- fixed$x[match(lines$from, fixed$person_id)]
        lines$y <- fixed$y[match(lines$from, fixed$person_id)]
        lines$xend <- fixed$x[match(lines$to, fixed$person_id)]
        lines$yend <- fixed$y[match(lines$to, fixed$person_id)]
        p <- ggplot2::ggplot() +
          ggplot2::geom_segment(data = lines,
            ggplot2::aes(x = x, y = y, xend = xend, yend = yend,
                         linewidth = shared_sentences),
            colour = "#0271bb") +
          ggplot2::scale_linewidth_continuous(range = c(0.8, 1.6), guide = "none") +
          ggplot2::geom_point(data = points, ggplot2::aes(x = x, y = y),
            shape = 21, size = 4.5, fill = "#eef6fb", colour = "#0271bb") +
          ggplot2::geom_text(data = points,
            ggplot2::aes(x = label_x, y = label_y, label = person_label, hjust = label_hjust),
            colour = "#314f4f", size = 5.5, family = "sans") +
          ggplot2::geom_label(data = lines,
            ggplot2::aes(x = (x + xend) / 2, y = (y + yend) / 2,
                         label = shared_sentences),
            size = 4.7, colour = "#314f4f", fill = "white", linewidth = 0,
            label.padding = grid::unit(0.1, "lines")) +
          ggplot2::coord_equal(xlim = c(-2.1, 11.4), ylim = c(-0.9, 5.2), clip = "off") +
          ggplot2::theme_void(base_size = 16, base_family = "sans") +
          ggplot2::labs(
            title = "Politicians named in the same sentence",
            caption = sprintf("Connected nodes shown: %d of %d reviewed politicians. Edge labels count shared sentence units.",
                              igraph::vcount(display_g), igraph::vcount(g))) +
          ggplot2::theme(plot.title = ggplot2::element_text(colour = "#314f4f", size = 20, face = "bold", hjust = 0),
                         plot.caption = ggplot2::element_text(colour = "#5f6f7f", size = 12, hjust = 0),
                         plot.background = ggplot2::element_rect(fill = "white", colour = NA),
                         plot.margin = ggplot2::margin(12, 12, 12, 12))
        print(p)
        return(invisible(NULL))
      }
      par(mar = c(2, 1, 3, 1), family = "sans")
      plot(display_g, layout = layout, rescale = FALSE,
           xlim = range(layout[, 1]) + c(-1.7, 1.7),
           ylim = range(layout[, 2]) + c(-1.3, 1.5),
           vertex.label = igraph::V(display_g)$person_label,
           vertex.label.color = "#314f4f", vertex.label.cex = 0.94,
           vertex.label.dist = 0.5, vertex.label.degree = -pi / 2,
           vertex.color = "#eef6fb", vertex.frame.color = "#0271bb", vertex.size = 12,
           edge.color = "#0271bb", edge.width = 1.5 * igraph::E(display_g)$shared_sentences,
           edge.label = igraph::E(display_g)$shared_sentences, edge.label.cex = 0.9,
           edge.label.color = "#314f4f")
      title(main = "Politicians named in the same sentence", col.main = "#314f4f", cex.main = 1.2)
      mtext(sprintf("Connected nodes shown: %d of %d reviewed politicians. Edge labels count shared sentence units.",
                    igraph::vcount(display_g), igraph::vcount(g)),
            side = 1, line = 0.3, cex = 0.88, col = "#5f6f7f")
    }
    grDevices::png(file.path(asset_dir, "people-network.png"), width = 1500, height = 900,
                   res = 150, type = "cairo")
    draw(); grDevices::dev.off()
    grDevices::svg(file.path(asset_dir, "people-network.svg"), width = 10, height = 6)
    draw(); grDevices::dev.off()
    summary <- c(
      paste("Original speeches:", length(unique(sentences$doc_id))),
      paste("UDPipe sentence units:", nrow(sentences)),
      paste("Model PER spans:", nrow(candidates)),
      paste("Distinct PER strings:", length(unique(candidates$entity))),
      paste("Reviewed politician nodes:", igraph::vcount(g)),
      paste("Same-sentence politician pairs:", igraph::ecount(g)),
      paste("Shared sentence units containing at least two reviewed politicians:",
            length(unique(pair_records$sentence_id))),
      paste("Isolated politician nodes:", sum(igraph::degree(g) == 0)),
      paste("Connected nodes shown in the figure:", igraph::vcount(display_g)),
      "Edge rule: explicit names in a shared UDPipe sentence unit.",
      "The speaker remains metadata. A co-mention edge has no cooperation/opposition label.")
    writeLines(c(summary, "", capture.output(print(edges, row.names = FALSE))),
               file.path(result_dir, "people-recorded-output.txt"))
    cat(paste(summary, collapse = "\n"), "\n\n")
    print(edges, row.names = FALSE)
    invisible(list(nodes = nodes, edges = edges, source_sentences = pair_records,
                   reviewed = reviewed, graph = g))
  }
})

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  run_people_network(if ("--infer" %in% args) "infer" else "saved")
}
