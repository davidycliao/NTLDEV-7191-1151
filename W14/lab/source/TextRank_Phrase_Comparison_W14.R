# TextRank words versus TextRank phrases of 2-5 original tokens.
# Open W14_lab.Rproj and run from W14. No model download is required.
library(textrank)
library(quanteda)
library(quanteda.textmodels)
library(ggplot2)
library(ggrepel)
library(jsonlite)
quanteda_options(threads = 1)
options(width = 90, digits = 6)

# Shared setup: same original speeches, occurrence eligibility and word graph.
speeches <- read.csv("lab/data/irish_budget2010.csv", stringsAsFactors = FALSE)
annotation <- read.csv("lab/data/irish_budget2010_udpipe.csv",
  stringsAsFactors = FALSE,
  colClasses = c(token_id = "character", head_token_id = "character"))
annotation$term <- tolower(ifelse(
  is.na(annotation$lemma) | annotation$lemma %in% c("", "_"),
  annotation$token, annotation$lemma))
annotation$candidate <- annotation$upos %in% c("NOUN", "VERB", "ADJ") &
  !annotation$term %in% stopwords("en") & grepl("[[:alpha:]]", annotation$term)
sentence_id <- interaction(annotation$doc_id, annotation$paragraph_id,
  annotation$sentence_id, drop = TRUE)
words <- unlist(lapply(split(annotation$term, sentence_id),
  c, NA_character_), use.names = FALSE)
relevant <- unlist(lapply(split(annotation$candidate, sentence_id),
  c, FALSE), use.names = FALSE)
textrank_result <- textrank_keywords(words, relevant = relevant)
candidate_rows <- subset(annotation, candidate)
speech_terms <- split(candidate_rows$term,
  factor(candidate_rows$doc_id, levels = speeches$doc_id))
dfm_pos <- dfm(as.tokens(speech_terms))
dfm_keywords <- dfm_select(dfm_pos,
  pattern = textrank_result$terms, valuetype = "fixed")
dfm_keywords <- dfm_trim(dfm_keywords, min_docfreq = 2)
direction <- match(c("ie_02", "ie_01"), speeches$doc_id)
set.seed(71914)
wf_keywords <- textmodel_wordfish(dfm_keywords, dir = direction)

# Q01. Change only the phrase separator; the graph and selected words stay fixed.
# Underscores distinguish between-token boundaries from a token's own hyphen.
stopifnot(!any(grepl("_", textrank_result$terms, fixed = TRUE)))
textrank_phrases <- textrank_keywords(words, relevant = relevant, sep = "_")
stopifnot(identical(textrank_phrases$terms, textrank_result$terms))
phrase_vocabulary <- subset(textrank_phrases$keywords_by_ngram, ngram >= 2)$keyword
print(head(subset(textrank_phrases$keywords_by_ngram, ngram == 2), 3))

# Q02. Preserve ineligible occurrences as gaps before making contiguous phrases.
# as.tokens(list(...,"",...)) would discard an empty string. Remove a visible
# marker AFTER token conversion so padding really remains in the tokens object.
stopifnot(!"__gap__" %in% annotation$term)
phrase_words <- ifelse(annotation$candidate &
  annotation$term %in% textrank_result$terms, annotation$term, "__gap__")
phrase_tokens <- as.tokens(split(phrase_words, sentence_id))
phrase_tokens <- tokens_remove(phrase_tokens,
  "__gap__", valuetype = "fixed", padding = TRUE)
phrase_tokens <- tokens_ngrams(phrase_tokens, n = 2:5, concatenator = "_")
phrase_sentence_counts <- dfm(phrase_tokens)

# Q03. Count phrases in the same fourteen speeches and apply the common filter.
# Sentence IDs from interaction() have the form speech.paragraph.sentence.
docvars(phrase_sentence_counts, "speech_id") <-
  sub("\\..*$", "", docnames(phrase_sentence_counts))
dfm_phrases <- dfm_group(phrase_sentence_counts,
  groups = docvars(phrase_sentence_counts, "speech_id"))
dfm_phrases <- dfm_select(dfm_phrases,
  pattern = phrase_vocabulary, valuetype = "fixed")
dfm_phrases <- dfm_trim(dfm_phrases, min_docfreq = 2)
dfm_phrases <- dfm_phrases[speeches$doc_id, ]
print(dim(dfm_keywords)); print(dim(dfm_phrases)); print(range(ntoken(dfm_phrases)))

# Q04. Estimate actual phrase coefficients using raw counts, not PageRank scores.
set.seed(71914)
wf_phrases <- textmodel_wordfish(dfm_phrases, dir = direction)
print(cor(wf_keywords$theta, wf_phrases$theta, method = "spearman"))

# Q05. Keep parameter values beside their frequency and document support.
word_comparison <- data.frame(model = "TextRank words", term = wf_keywords$features,
  beta = wf_keywords$beta, psi = wf_keywords$psi,
  frequency = as.numeric(colSums(dfm_keywords)),
  documents = as.numeric(docfreq(dfm_keywords)))
phrase_comparison <- data.frame(model = "TextRank phrases (2-5 words)",
  term = wf_phrases$features, beta = wf_phrases$beta, psi = wf_phrases$psi,
  frequency = as.numeric(colSums(dfm_phrases)),
  documents = as.numeric(docfreq(dfm_phrases)))
feature_comparison <- rbind(word_comparison, phrase_comparison)
feature_comparison$model <- factor(feature_comparison$model,
  levels = c("TextRank words", "TextRank phrases (2-5 words)"))
feature_comparison$label <- gsub("_", " ", feature_comparison$term, fixed = TRUE)

# Q06. Choose labels only. All fitted features remain in the grey clouds.
word_label_candidates <- subset(word_comparison, frequency >= 20 & documents >= 3)
phrase_label_candidates <- subset(phrase_comparison, frequency >= 20 & documents >= 3)
comparison_labels <- rbind(
  head(word_label_candidates[order(word_label_candidates$beta), ], 2),
  head(word_label_candidates[order(-word_label_candidates$beta), ], 2),
  head(word_label_candidates[order(-word_label_candidates$frequency), ], 2),
  phrase_label_candidates)
comparison_labels <- unique(comparison_labels)
comparison_labels$label <- gsub("_", " ", comparison_labels$term, fixed = TRUE)
comparison_labels$model <- factor(comparison_labels$model,
  levels = levels(feature_comparison$model))
print(comparison_labels[c("model", "term", "frequency", "documents")], row.names = FALSE)

# Q07. Show two real parameter clouds on shared display limits.
phrase_feature_plot <- ggplot(feature_comparison, aes(beta, psi)) +
  geom_point(colour = "grey55", alpha = .25, size = 1) +
  geom_point(data = comparison_labels, colour = "#0271bb", size = 1.9) +
  ggrepel::geom_text_repel(data = comparison_labels, aes(label = label),
    colour = "#0271bb", size = 5.1, seed = 71914, max.overlaps = Inf) +
  facet_wrap(~ model, nrow = 1, scales = "fixed") +
  labs(x = "Wordfish beta (discrimination)",
       y = "Wordfish psi (baseline usage parameter)") +
  theme_minimal(base_size = 17) +
  theme(strip.text = element_text(face = "bold", size = 17))
print(phrase_feature_plot)

# Verify that phrase formation crosses neither gaps nor sentence boundaries.
boundary_example <- as.tokens(list(gap = c("public", "__gap__", "service"),
  adjacent = c("public", "service"), sentence_one = "public", sentence_two = "service"))
boundary_example <- tokens_remove(boundary_example, "__gap__",
  valuetype = "fixed", padding = TRUE)
boundary_example <- tokens_ngrams(boundary_example, n = 2:5, concatenator = "_")
stopifnot(length(boundary_example[["gap"]]) == 0L,
  identical(as.character(boundary_example[["adjacent"]]), "public_service"),
  length(boundary_example[["sentence_one"]]) == 0L,
  length(boundary_example[["sentence_two"]]) == 0L)
expected_phrases <- subset(textrank_phrases$keywords_by_ngram, ngram >= 2)
observed_frequency <- colSums(phrase_sentence_counts)
phrase_frequency_check <- expected_phrases
phrase_frequency_check$eligible_occurrences <- as.numeric(
  observed_frequency[phrase_frequency_check$keyword])
phrase_frequency_check$eligible_occurrences[is.na(
  phrase_frequency_check$eligible_occurrences)] <- 0
stopifnot(all(names(observed_frequency) %in% expected_phrases$keyword),
  all(phrase_frequency_check$eligible_occurrences <= phrase_frequency_check$freq),
  identical(docnames(dfm_keywords), speeches$doc_id),
  identical(docnames(dfm_phrases), speeches$doc_id), ncol(dfm_keywords) == 586L,
  all(ntoken(dfm_phrases) > 0), all(is.finite(wf_keywords$theta)),
  all(is.finite(wf_phrases$theta)), all(is.finite(wf_phrases$beta)),
  all(is.finite(wf_phrases$psi)),
  wf_keywords$theta[direction[1]] < wf_keywords$theta[direction[2]],
  wf_phrases$theta[direction[1]] < wf_phrases$theta[direction[2]])

# Save only new-prefix records; retain earlier model results unchanged.
dir.create("lab/results", recursive = TRUE, showWarnings = FALSE)
dir.create("assets/results", recursive = TRUE, showWarnings = FALSE)
ggsave("assets/results/textrank-phrase-comparison.png", phrase_feature_plot,
  width = 12.8, height = 5.4, dpi = 180)
write.csv(feature_comparison, "lab/results/textrank-phrase-word-parameters.csv", row.names = FALSE)
write.csv(comparison_labels, "lab/results/textrank-phrase-labels.csv", row.names = FALSE)
write.csv(phrase_frequency_check, "lab/results/textrank-phrase-frequency-check.csv", row.names = FALSE)
write.csv(data.frame(term = featnames(dfm_phrases),
  frequency = as.numeric(colSums(dfm_phrases)), documents = as.numeric(docfreq(dfm_phrases))),
  "lab/results/textrank-phrase-vocabulary.csv", row.names = FALSE)
phrase_positions <- speeches[c("doc_id", "speaker", "party")]
phrase_positions$theta_words <- wf_keywords$theta
phrase_positions$theta_phrases <- wf_phrases$theta
phrase_positions$rank_words <- rank(wf_keywords$theta)
phrase_positions$rank_phrases <- rank(wf_phrases$theta)
write.csv(phrase_positions, "lab/results/textrank-phrase-positions.csv", row.names = FALSE)
phrase_speech_counts <- data.frame(doc_id = speeches$doc_id,
  words = as.numeric(ntoken(dfm_keywords)), phrases = as.numeric(ntoken(dfm_phrases)))
write.csv(phrase_speech_counts, "lab/results/textrank-phrase-speech-counts.csv", row.names = FALSE)
phrase_summary <- list(
  record_type = "New TextRank words versus 2-5 token phrases Wordfish comparison",
  run_time_taipei = format(Sys.time(), tz = "Asia/Taipei", usetz = TRUE),
  speeches = nrow(speeches), word_features = ncol(dfm_keywords),
  phrase_features = ncol(dfm_phrases),
  phrase_vocabulary_before_document_frequency_filter = length(phrase_vocabulary),
  phrase_token_lengths = 2:5, selected_word_vocabulary = length(textrank_result$terms),
  word_counts = sum(dfm_keywords), phrase_counts = sum(dfm_phrases),
  minimum_phrase_counts_per_speech = min(ntoken(dfm_phrases)),
  maximum_phrase_counts_per_speech = max(ntoken(dfm_phrases)),
  common_document_frequency_filter = "at least two speeches",
  phrase_count_rule = "Original sentence order; ineligible occurrences marked then removed with padding=TRUE; contiguous 2:5 ngrams; no gap/sentence crossing; overlapping phrases counted",
  separator = "underscore between tokens; no original selected token contains underscore",
  unigrams_unchanged = TRUE,
  phrase_table_and_model_counts_differ = "Table extraction uses selected word strings; model counts also require original occurrence-level POS eligibility and preserve gaps",
  rank_correlation = cor(wf_keywords$theta, wf_phrases$theta, method = "spearman"),
  wordfish_direction = "Bruton lower; Lenihan higher", seed = 71914,
  label_rule = "frequency>=20 and documents>=3; words: two lowest beta, two highest beta, two most frequent; phrases: every qualifying phrase; duplicate rows removed; labels do not filter the model",
  label_candidate_counts = c(words = nrow(word_label_candidates), phrases = nrow(phrase_label_candidates)),
  labelled_features = comparison_labels,
  model_diagnostics = list(all_parameters_finite = TRUE,
    iteration_count = "not exposed by this quanteda.textmodels object",
    convergence_warning = "none during this recorded run"),
  display = "Shared display limits, separately fitted parameters; readable phrase labels do not validate political scaling; overlapping phrases add feature dependence")
write_json(phrase_summary, "lab/results/textrank-phrase-summary.json",
  pretty = TRUE, auto_unbox = TRUE, digits = 12)
cat("\nMATRIX DIMENSIONS\n"); print(dim(dfm_keywords)); print(dim(dfm_phrases))
cat("RAW COUNTS\n"); print(c(words = sum(dfm_keywords), phrases = sum(dfm_phrases)))
cat("PHRASE COUNTS PER SPEECH\n"); print(phrase_speech_counts, row.names = FALSE)
cat("RANK CORRELATION\n"); print(phrase_summary$rank_correlation)
cat("All fitted parameters are finite; the package object does not expose iteration counts.\n")
