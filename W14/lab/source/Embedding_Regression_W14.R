# W14 Case 3: cross-lingual sentence-context embedding regression.
# From W14: source("lab/source/Embedding_Regression_W14.R")
#            embedding <- run_embedding_regression()
# The default uses saved, newly computed multilingual vectors and needs only R.
# Optional fresh inference: run_embedding_regression(recompute = TRUE).
# This is a sentence-context adaptation of embedding regression, not an ALC
# conText replication, classifier, causal estimate, or speaker stance index.

.embedding_paths <- local({
  src <- Filter(Negate(is.null), lapply(sys.frames(), function(f) f$ofile))
  if (!length(src)) stop("Load this helper with source().")
  lab <- dirname(dirname(normalizePath(tail(src, 1)[[1]], mustWork = TRUE)))
  list(lab = lab, data = file.path(lab, "data"), results = file.path(lab, "results"),
       plots = file.path(dirname(lab), "assets", "results"))
})

prepare_coal_contexts <- function() {
  p <- .embedding_paths
  read <- function(name) read.csv(file.path(p$data, name), stringsAsFactors = FALSE,
                                  fileEncoding = "UTF-8")
  save <- function(x, name) write.csv(x, file.path(p$data, name), row.names = FALSE,
                                     fileEncoding = "UTF-8")
  sentences <- read("coal-source-sentences.csv")
  benchmark <- read("coal-speaker-benchmark.csv")
  stopifnot(!anyDuplicated(sentences$source_sentence_id),
            !anyDuplicated(benchmark$speech_id))
  # The target dictionary is declared before inspecting any model results.
  # English: whole 'coal', including the coal part of a hyphenated expression.
  # German: kohle anywhere in a word, including Steinkohle/Importkohle/
  # Anthrazitkohle compounds; exclude kohlenwasserstoff* (hydrocarbon).
  # Context boundaries count Unicode letter/number tokens; punctuation and all
  # function words inside the original substring remain untouched.
  dictionary <- data.frame(language = c("EN", "DE", "DE"),
    rule = c("whole coal", "Unicode word containing kohle", "word beginning kohlenwasserstoff"),
    decision = c("include", "include", "exclude"),
    reason = c("coal-related target", "German coal compounds", "hydrocarbon, not coal"))
  save(dictionary, "coal-target-dictionary.csv")
  windows <- list(); review <- list(); nw <- 0L; nr <- 0L
  for (i in seq_len(nrow(sentences))) {
    s <- sentences[i, ]; text <- s$text
    at <- gregexpr("[\\p{L}\\p{N}]+", text, perl = TRUE)[[1]]
    if (at[1] < 0L) next
    len <- attr(at, "match.length")
    words <- substring(text, at, at + len - 1L); low <- tolower(words)
    hit <- if (s$language == "EN") which(low == "coal") else which(grepl("kohle", low, fixed = TRUE))
    if (!length(hit)) next
    for (j in hit) {
      exclude <- s$language == "DE" && grepl("^kohlenwasserstoff", low[j])
      nr <- nr + 1L
      review[[nr]] <- data.frame(source_sentence_id = s$source_sentence_id,
        speech_id = s$speech_id, language = s$language, target = words[j],
        token_index = j, decision = if (exclude) "exclude" else "include",
        reason = if (exclude) "hydrocarbon compound" else "declared coal dictionary")
      if (exclude || !s$speech_id %in% benchmark$speech_id) next
      b <- benchmark[match(s$speech_id, benchmark$speech_id), ]
      left <- max(1L, j - 6L); right <- min(length(at), j + 6L)
      nw <- nw + 1L
      windows[[nw]] <- data.frame(window_id = sprintf("coal_w%04d", nw),
        source_sentence_id = s$source_sentence_id, speech_id = s$speech_id,
        speaker_id = b$speaker_id, speaker = b$speaker, language = s$language,
        sentence_index = s$sentence_index, target = words[j], target_token = j,
        start_token = left, end_token = right, start_char = at[left],
        end_char = at[right] + len[right] - 1L,
        context = substr(text, at[left], at[right] + len[right] - 1L),
        text = text)
    }
  }
  windows <- do.call(rbind, windows); review <- do.call(rbind, review)
  save(review, "coal-target-review.csv")
  # Pair SOURCE CONTRIBUTIONS first, before averaging repeated speakers.
  # Both language profiles then draw from the same underlying contributions.
  # A genuine coal reference in only one translation is a pairing exclusion,
  # not a semantic false positive. This rule is declared before fitting.
  pairing <- benchmark[c("speech_id", "speaker_id", "speaker")]
  pairing$n_EN <- vapply(pairing$speech_id, function(id)
    length(unique(windows$source_sentence_id[windows$speech_id == id & windows$language == "EN"])), 0L)
  pairing$n_DE <- vapply(pairing$speech_id, function(id)
    length(unique(windows$source_sentence_id[windows$speech_id == id & windows$language == "DE"])), 0L)
  pairing$included <- pairing$n_EN > 0L & pairing$n_DE > 0L
  pairing$reason <- ifelse(pairing$included, "coal contexts in both translations",
    ifelse(pairing$n_EN == 0L & pairing$n_DE == 0L, "no retained coal contexts in either translation",
           "coal contexts in only one translation; exclude for source-contribution pairing"))
  save(pairing, "coal-pairing-review.csv")
  windows <- windows[windows$speech_id %in% pairing$speech_id[pairing$included], ]
  # Repeated paired contributions by the same actual named person share one ID.
  speakers <- unique(benchmark[c("speaker_id", "speaker")])
  speakers$n_EN <- vapply(speakers$speaker_id, function(id)
    length(unique(windows$source_sentence_id[windows$speaker_id == id & windows$language == "EN"])), 0L)
  speakers$n_DE <- vapply(speakers$speaker_id, function(id)
    length(unique(windows$source_sentence_id[windows$speaker_id == id & windows$language == "DE"])), 0L)
  speakers$included <- speakers$n_EN > 0L & speakers$n_DE > 0L
  # Average only source contributions with retained contexts in BOTH languages.
  target_benchmark <- benchmark[benchmark$speech_id %in% unique(windows$speech_id), ]
  speakers$human_stance <- vapply(speakers$speaker_id, function(id)
    mean(target_benchmark$human_stance_speech[target_benchmark$speaker_id == id]), 0)
  speakers$speech_ids <- vapply(speakers$speaker_id, function(id)
    paste(target_benchmark$speech_id[target_benchmark$speaker_id == id], collapse = ";"), "")
  save(speakers, "coal-cohort.csv")
  windows <- windows[windows$speaker_id %in% speakers$speaker_id[speakers$included], ]
  rownames(windows) <- NULL
  save(windows, "coal-target-windows.csv")
  list(windows = windows, cohort = speakers, dictionary = dictionary, review = review,
       benchmark = benchmark, sentences = sentences, pairing = pairing)
}

run_embedding_regression <- function(recompute = FALSE, permutations = 999L,
                                      seed = 1403L, make_plots = TRUE) {
  for (package in c("ggplot2", "jsonlite")) if (!requireNamespace(package, quietly = TRUE))
    stop("Install the R package: ", package)
  p <- .embedding_paths
  dir.create(p$results, showWarnings = FALSE, recursive = TRUE)
  dir.create(p$plots, showWarnings = FALSE, recursive = TRUE)
  input <- prepare_coal_contexts(); windows <- input$windows
  vector_path <- file.path(p$results, "embedding-window-vectors.csv")
  if (recompute) {
    python <- Sys.getenv("W14_EMBEDDING_PYTHON", unset = Sys.which("python3"))
    if (!nzchar(python)) stop("Set W14_EMBEDDING_PYTHON to an existing Python with sentence-transformers.")
    status <- system2(python, c(shQuote(file.path(p$lab, "source", "Embedding_Inference_W14.py")),
       "--lab-dir", shQuote(p$lab)))
    if (status != 0L) stop("Optional multilingual inference failed; saved vectors remain available.")
  }
  if (!file.exists(vector_path)) stop("Saved multilingual vectors are missing. Use recompute = TRUE once.")
  read <- function(name) read.csv(file.path(p$results, paste0("embedding-", name, ".csv")),
                                 stringsAsFactors = FALSE, fileEncoding = "UTF-8")
  save <- function(x, name) write.csv(x, file.path(p$results, paste0("embedding-", name, ".csv")),
                                     row.names = FALSE, fileEncoding = "UTF-8")
  cache <- read("window-vectors")
  stopifnot(!anyDuplicated(cache$window_id), setequal(cache$window_id, windows$window_id))
  cache <- cache[match(windows$window_id, cache$window_id), ]
  dims <- grep("^d[0-9]+$", names(cache), value = TRUE)
  stopifnot(length(dims) == 512L)
  W <- as.matrix(cache[dims]); stopifnot(all(is.finite(W)))
  metadata <- jsonlite::read_json(file.path(p$results, "embedding-model-metadata.json"), simplifyVector = TRUE)
  # Validate the actual encoded input rather than CSV bytes: CRLF versus LF or
  # another valid CSV quoting style must not force students to rerun the model.
  # The original file hashes remain in metadata as inference provenance.
  encoded <- read("encoded-inputs")
  stopifnot(!anyDuplicated(encoded$window_id), setequal(encoded$window_id, windows$window_id))
  encoded <- encoded[match(windows$window_id, encoded$window_id), ]
  if (!identical(enc2utf8(encoded$context), enc2utf8(windows$context)))
    stop("Actual context strings changed since inference. Run recompute = TRUE; do not reuse stale vectors.")
  stopifnot(max(abs(sqrt(rowSums(W^2)) - 1)) < 1e-5)
  # Average target windows within each sentence first, then give every source
  # sentence equal weight inside a speaker-language profile. A sentence with
  # repeated target words is therefore not counted multiple times.
  sentence_ids <- unique(windows$source_sentence_id)
  S <- t(vapply(sentence_ids, function(sid)
    colMeans(W[windows$source_sentence_id == sid, , drop = FALSE]), numeric(ncol(W))))
  sentence_meta <- windows[match(sentence_ids, windows$source_sentence_id),
    c("source_sentence_id", "speech_id", "speaker_id", "speaker", "language", "text")]
  sentence_meta$n_windows <- as.integer(table(factor(windows$source_sentence_id, levels = sentence_ids)))
  save(cbind(sentence_meta, as.data.frame(S)), "sentence-vectors")
  keys <- unique(paste(sentence_meta$speaker_id, sentence_meta$language, sep = "__"))
  key_sentence <- paste(sentence_meta$speaker_id, sentence_meta$language, sep = "__")
  Y0 <- t(vapply(keys, function(key) colMeans(S[key_sentence == key, , drop = FALSE]), numeric(ncol(S))))
  Y <- Y0 / sqrt(rowSums(Y0^2))
  profiles <- sentence_meta[match(keys, key_sentence), c("speaker_id", "speaker", "language")]
  profiles$profile_id <- keys
  profiles$n_sentences <- vapply(keys, function(key) sum(key_sentence == key), 0L)
  profiles$n_windows <- vapply(keys, function(key) sum(windows$speaker_id == strsplit(key, "__", fixed = TRUE)[[1]][1] &
       windows$language == strsplit(key, "__", fixed = TRUE)[[1]][2]), 0L)
  cohort <- input$cohort[input$cohort$included, ]
  profiles$human_stance <- cohort$human_stance[match(profiles$speaker_id, cohort$speaker_id)]
  profiles$speech_ids <- cohort$speech_ids[match(profiles$speaker_id, cohort$speaker_id)]
  speaker_ids <- sort(unique(profiles$speaker_id)); n_speakers <- length(speaker_ids)
  stopifnot(all(table(profiles$speaker_id) == 2L),
            all(table(profiles$language) == n_speakers), !anyNA(profiles$human_stance))
  profiles$stance_centered <- profiles$human_stance - mean(cohort$human_stance)
  profiles$language_DE <- as.integer(profiles$language == "DE")
  save(profiles, "profiles"); save(cbind(profiles[c("profile_id")], as.data.frame(Y)), "profile-vectors")

  # The vectors are the RESPONSE; human-coded stance and language are predictors.
  # Fit every vector coordinate with the same ordinary least-squares design.
  X <- model.matrix(~ stance_centered + language_DE, data = profiles)
  fit <- lm.fit(x = X, y = Y)
  stopifnot(fit$rank == ncol(X))
  B <- fit$coefficients
  norms <- sqrt(rowSums(B^2)); names(norms) <- rownames(B)
  coefficients <- data.frame(term = rownames(B), norm = unname(norms),
    squared_norm = unname(norms^2), interpretation = c("fitted reference centroid",
      "semantic association per one human-score unit, controlling language",
      "German-English vector difference, controlling human score"))
  save(coefficients, "coefficients")
  save(data.frame(term = rep(rownames(B), each = ncol(B)), dimension = rep(colnames(Y), nrow(B)),
                  estimate = as.vector(t(B))), "coefficient-vectors")

  # Pre-specified diagnostic: allow the score association to differ by language.
  XI <- model.matrix(~ stance_centered * language_DE, data = profiles)
  BI <- lm.fit(XI, Y)$coefficients
  interaction <- data.frame(term = rownames(BI), norm = sqrt(rowSums(BI^2)))
  save(interaction, "interaction-diagnostic")
  # Leave ONE WHOLE SPEAKER (both translations) out. This is a sensitivity
  # range over refits, not a confidence interval or held-out prediction score.
  loo <- do.call(rbind, lapply(speaker_ids, function(id) {
    keep <- profiles$speaker_id != id
    b <- lm.fit(X[keep, , drop = FALSE], Y[keep, , drop = FALSE])$coefficients
    data.frame(left_out = id, speaker = profiles$speaker[match(id, profiles$speaker_id)],
      term = rownames(b), norm = sqrt(rowSums(b^2)))
  }))
  save(loo, "leave-one-speaker")
  # Randomize the externally coded score among whole speakers. Both translated
  # profiles move together; language and paired context data stay fixed.
  # Exchangeability is an association null, not randomized treatment assignment.
  set.seed(seed); observed <- norms["stance_centered"]
  scores <- cohort$human_stance[match(speaker_ids, cohort$speaker_id)]
  permutations <- as.integer(permutations)
  null <- vapply(seq_len(permutations), function(b) {
    xp <- X
    xp[, "stance_centered"] <- sample(scores)[match(profiles$speaker_id, speaker_ids)] - mean(scores)
    bb <- lm.fit(xp, Y)$coefficients["stance_centered", ]
    sqrt(sum(bb^2))
  }, 0)
  permutation <- data.frame(permutation = seq_len(permutations), stance_norm = null)
  save(permutation, "permutations")
  p_value <- (1 + sum(null >= observed)) / (1 + permutations)

  # Alignment check: can each language's centroid retrieve the SAME speaker
  # among all other-language speaker centroids? This is not stance accuracy.
  en <- which(profiles$language == "EN"); de <- which(profiles$language == "DE")
  de <- de[match(profiles$speaker_id[en], profiles$speaker_id[de])]
  sim <- Y[en, , drop = FALSE] %*% t(Y[de, , drop = FALSE])
  retrieval <- do.call(rbind, lapply(c("EN_to_DE", "DE_to_EN"), function(direction) {
    M <- if (direction == "EN_to_DE") sim else t(sim)
    data.frame(direction = direction, speaker_id = profiles$speaker_id[en],
      speaker = profiles$speaker[en], own_translation_cosine = diag(M),
      own_translation_rank = vapply(seq_len(nrow(M)), function(i)
        1L + sum(M[i, ] > M[i, i]), 0L),
      top_match = profiles$speaker[en][max.col(M, ties.method = "first")])
  }))
  retrieval$top1 <- retrieval$own_translation_rank == 1L
  save(retrieval, "retrieval")
  retrieval_summary <- do.call(rbind, lapply(split(retrieval, retrieval$direction), function(x)
    data.frame(direction = x$direction[1], top1_hits = sum(x$top1), candidates = nrow(x),
      top1_rate = mean(x$top1), median_own_rank = median(x$own_translation_rank),
      chance_top1 = 1/n_speakers)))
  save(retrieval_summary, "retrieval-summary")
  save(data.frame(EN_speaker = rep(profiles$speaker[en], each = length(de)),
    DE_speaker = rep(profiles$speaker[de], times = length(en)),
    cosine = as.vector(t(sim))), "retrieval-pairs")

  # Label illustrative source passages by their cosine to the fitted profile
  # centroid. They are in-sample explanations, not held-out model validation.
  fitted <- X %*% B
  sentence_unit <- S / sqrt(rowSums(S^2))
  examples <- do.call(rbind, lapply(seq_len(nrow(profiles)), function(i) {
    ids <- which(key_sentence == profiles$profile_id[i])
    cosine <- as.vector(sentence_unit[ids, , drop = FALSE] %*%
      (fitted[i, ] / sqrt(sum(fitted[i, ]^2))))
    j <- ids[which.max(cosine)]
    data.frame(profiles[i, c("profile_id", "speaker_id", "speaker", "language", "human_stance")],
      source_sentence_id = sentence_meta$source_sentence_id[j],
      speech_id = sentence_meta$speech_id[j], cosine_to_fitted_centroid = max(cosine),
      text = sentence_meta$text[j])
  }))
  save(examples, "source-examples")
  # A display example is selected by sentence availability, not by coefficient.
  example_ids <- head(cohort$speaker_id[order(-pmin(cohort$n_EN, cohort$n_DE), cohort$speaker)], 1L)
  example_rows <- examples[examples$speaker_id %in% example_ids, ]
  save(example_rows, "bilingual-example")
  save(windows[windows$source_sentence_id %in% example_rows$source_sentence_id,
    c("window_id", "source_sentence_id", "speaker", "language", "target", "start_token", "end_token", "context", "text")],
    "window-example")
  source_excluded <- sum(input$sentences$speech_id == 0L)
  diagnostics <- list(
    analysis = "Fresh W14 classroom sentence-context embedding regression; not original research replication",
    source = "European Parliament coal-subsidy debate, multilingual research archive",
    model = metadata$model, revision = metadata$revision, dimensions = ncol(Y),
    source_sentences_EN_DE = nrow(input$sentences), unlabelled_speech0_sentences = source_excluded,
    english_target = "whole coal, including hyphen component; not coalition",
    german_target = "kohle anywhere within a Unicode word, including Steinkohle/Importkohle/Anthrazitkohle compounds; excluding kohlenwasserstoff*",
    hydrocarbon_occurrences_excluded = sum(input$review$decision == "exclude"),
    speakers = n_speakers, profiles = nrow(profiles), context_sentences = nrow(S),
    paired_source_contributions = sum(input$pairing$included),
    cohort_rule = "retain source contributions with coal contexts in BOTH EN and DE, then aggregate repeated contributions by actual speaker",
    target_windows = nrow(W), sentence_counts = as.list(table(sentence_meta$language)),
    window_counts = as.list(table(windows$language)),
    human_score_range = range(cohort$human_stance),
    human_positive_speakers = sum(cohort$human_stance > 0), human_negative_speakers = sum(cohort$human_stance < 0),
    human_score_source = "English coding job EN1 subsidyMean = mean(-1/0/+1 coder ratings); repeated matched contributions equal-speech mean",
    human_score_direction = "higher scores indicate more coded support for continuing or extending coal subsidies; not approval of a phase-out proposal",
    raw_position_label = "separate qualitative reference; not converted to a binary label",
    aggregation = "normalized window vectors -> mean within sentence -> equal-sentence speaker-language mean -> normalize",
    regression = "512-dimensional context centroid Y ~ centered continuous human stance + German indicator",
    stance_norm = unname(observed), language_norm = unname(norms["language_DE"]),
    permutation_p = p_value, permutations = permutations, permutation_seed = seed,
    permutation_null = "human score exchangeable across whole speakers; both translations move together",
    loo_stance_norm_range = range(loo$norm[loo$term == "stance_centered"]),
    loo_interpretation = "whole-speaker leave-one-out sensitivity range; not confidence interval",
    retrieval = lapply(split(retrieval, retrieval$direction), function(x) list(
      top1_hits = sum(x$top1), candidates = nrow(x), top1_rate = mean(x$top1),
      median_own_rank = median(x$own_translation_rank), median_own_cosine = median(x$own_translation_cosine))),
    retrieval_chance_top1 = 1/n_speakers,
    example = example_rows,
    truncated_windows = metadata$truncated_windows,
    limitations = c("small, selected translated debate corpus; no population generalization",
      "human benchmark is a speaker-level average, not a sentence-level ground truth",
      "coefficient length has no positive/negative political direction",
      "language difference includes translation and encoder differences",
      "retrieval checks shared-space behavior; it is not political-label prediction accuracy"))
  jsonlite::write_json(diagnostics, file.path(p$results, "embedding-summary.json"),
                       auto_unbox = TRUE, pretty = TRUE, digits = 12)
  saveRDS(list(profiles = profiles, vectors = Y, coefficients = B, summary = diagnostics),
          file.path(p$results, "embedding-analysis.rds"))

  if (make_plots) {
    gg <- asNamespace("ggplot2")
    theme <- ggplot2::theme_minimal(base_size = 17) +
      ggplot2::theme(plot.title = ggplot2::element_text(face = "bold", size = 22),
        plot.subtitle = ggplot2::element_text(size = 14), panel.grid.minor = ggplot2::element_blank(),
        plot.caption = ggplot2::element_text(hjust = 0, size = 11))
    save_plot <- function(g, stem, width, height) {
      ggplot2::ggsave(file.path(p$plots, paste0("embedding-", stem, ".png")),
        g, width = width, height = height, dpi = 180, bg = "white")
      ggplot2::ggsave(file.path(p$plots, paste0("embedding-", stem, ".svg")),
        g, width = width, height = height, bg = "white")
    }
    g <- ggplot2::ggplot(permutation, ggplot2::aes(x = stance_norm)) +
      ggplot2::geom_histogram(bins = 30, fill = "#77A4C1", colour = "white") +
      ggplot2::geom_vline(xintercept = observed, colour = "#C34433", linewidth = 1.25) +
      ggplot2::labs(title = "Is the observed association unusual under shuffled scores?",
        subtitle = sprintf("%s paired speakers; %s whole-speaker permutations | p = %.3f", n_speakers, permutations, p_value),
        x = "Length of the human-stance coefficient vector", y = "Permutations",
        caption = "Red line = observed association. Both translations move together.\nAssociation under an exchangeability null; not a causal effect or stance accuracy.") + theme
    save_plot(g, "permutation", 11.5, 6.2)
    retrieval_plot <- retrieval
    retrieval_plot$direction <- factor(retrieval_plot$direction, levels = c("EN_to_DE", "DE_to_EN"),
                                 labels = c("English → German", "German → English"))
    g <- ggplot2::ggplot(retrieval_plot, ggplot2::aes(x = own_translation_rank)) +
      ggplot2::geom_histogram(binwidth = 1, boundary = .5, fill = "#245E7D", colour = "white") +
      ggplot2::facet_wrap(~ direction, nrow = 1) +
      ggplot2::scale_x_continuous(breaks = seq(1, n_speakers, by = 4), limits = c(.5, n_speakers + .5)) +
      ggplot2::labs(title = "Can one translation retrieve the same speaker?",
        subtitle = sprintf("Rank among %s candidates in the other language; 1 = best match", n_speakers),
        x = "Rank of the same speaker's other-language context centroid", y = "Speakers",
        caption = sprintf("Chance top-1 reference = 1/%s = %.1f%%. Retrieval is a shared-space diagnostic, not stance accuracy.",
                          n_speakers, 100/n_speakers)) + theme
    save_plot(g, "retrieval-ranks", 11.5, 6.2)
    retrieval_summary$label <- sprintf("%s/%s\n%.1f%%", retrieval_summary$top1_hits,
                                      retrieval_summary$candidates, 100*retrieval_summary$top1_rate)
    retrieval_summary$direction_label <- factor(retrieval_summary$direction,
      levels = c("EN_to_DE", "DE_to_EN"), labels = c("English → German", "German → English"))
    g <- ggplot2::ggplot(retrieval_summary, ggplot2::aes(direction_label, top1_rate)) +
      ggplot2::geom_col(width = .55, fill = "#245E7D") +
      ggplot2::geom_text(ggplot2::aes(label = label), vjust = -.35, size = 6) +
      ggplot2::geom_hline(yintercept = 1/n_speakers, colour = "#C34433", linetype = "dashed", linewidth = .9) +
      ggplot2::scale_y_continuous(limits = c(0, 1.06), breaks = c(0, .25, .5, .75, 1),
        labels = function(x) paste0(round(100*x), "%")) +
      ggplot2::labs(title = "Can one translation retrieve the same speaker?",
        subtitle = sprintf("Top-1 match among %s other-language candidates", n_speakers),
        x = NULL, y = "Same-speaker retrieval rate",
        caption = sprintf("Dashed line = chance reference, 1/%s = %.1f%%. Median own-speaker rank = 1 in both directions.\nA shared-space diagnostic; not political-label prediction accuracy.", n_speakers, 100/n_speakers)) + theme
    save_plot(g, "retrieval", 11.5, 6.2)
    # Coordinate 1 is for showing the response-versus-predictor design only;
    # projections are not estimated political positions.
    plot_profiles <- profiles; plot_profiles$coordinate <- Y[, 1]
    plot_profiles$fitted_coordinate <- fitted[, 1]
    g <- ggplot2::ggplot(plot_profiles, ggplot2::aes(human_stance, coordinate, colour = language)) +
      ggplot2::geom_point(size = 2.8, alpha = .8) +
      ggplot2::geom_line(ggplot2::aes(y = fitted_coordinate, group = language), linewidth = 1) +
      ggplot2::scale_colour_manual(values = c(EN = "#245E7D", DE = "#CA7152")) +
      ggplot2::labs(title = "The context vector is the response",
        subtitle = "One illustrative coordinate out of 512; all coordinates enter the regression",
        x = "External English human-coded coal-subsidy score", y = "Embedding coordinate 1", colour = "Language",
        caption = "Lines follow the primary model: a shared human-score slope plus a language shift.\nThis coordinate is not a stance scale.") + theme
    save_plot(g, "design", 11.5, 6.2)
  }
  cat(sprintf("Context windows: %s | source sentences: %s\n", nrow(W), nrow(S)))
  cat(sprintf("Paired speakers: %s | speaker-language profiles: %s | dimensions: %s\n", n_speakers, nrow(Y), ncol(Y)))
  print(coefficients[c("term", "norm")], row.names = FALSE)
  cat(sprintf("Whole-speaker permutation p: %.3f (%s permutations)\n", p_value, permutations))
  cat(sprintf("Leave-one-speaker stance norm range: %.4f to %.4f (sensitivity, not CI)\n",
              diagnostics$loo_stance_norm_range[1], diagnostics$loo_stance_norm_range[2]))
  for (nm in names(diagnostics$retrieval)) {
    z <- diagnostics$retrieval[[nm]]
    cat(sprintf("%s retrieval: %s/%s top-1; median rank %.1f\n", nm, z$top1_hits, z$candidates, z$median_own_rank))
  }
  invisible(list(windows = windows, sentences = sentence_meta, profiles = profiles,
    vectors = Y, coefficients = coefficients, permutations = permutation,
    loo = loo, retrieval = retrieval, examples = examples, summary = diagnostics))
}
