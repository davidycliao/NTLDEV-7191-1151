# Case 1: POS -> TextRank -> shared keyword counts -> Wordfish -> textplot.
# Run from the supplied W14 folder. No model download is needed.
# These are standard package calls; the POS annotation is supplied as a CSV.
# Install once if needed:
# install.packages(c("textrank", "quanteda", "quanteda.textmodels",
#                    "quanteda.textplots", "ggplot2", "ggrepel", "jsonlite"))

# ---- P00: Load the packages ----
library(textrank)
library(quanteda)
library(quanteda.textmodels)
library(quanteda.textplots)
library(ggplot2)
library(jsonlite)
quanteda_options(threads = 1)
options(width = 78, digits = 4)
dir.create("lab/results", recursive = TRUE, showWarnings = FALSE)
dir.create("assets/results", recursive = TRUE, showWarnings = FALSE)

# ---- P01: Read the classic fourteen Irish budget speeches and saved POS labels.
speeches <- read.csv("lab/data/irish_budget2010.csv",
                     stringsAsFactors = FALSE)
annotation <- read.csv("lab/data/irish_budget2010_udpipe.csv",
                       stringsAsFactors = FALSE,
                       colClasses = c(token_id = "character",
                                      head_token_id = "character"))
stopifnot(nrow(speeches) == 14L, !anyDuplicated(speeches$doc_id),
          setequal(annotation$doc_id, speeches$doc_id))
annotation$term <- tolower(ifelse(
  is.na(annotation$lemma) | annotation$lemma %in% c("", "_"),
  annotation$token, annotation$lemma))

# ---- P02: POS chooses candidate occurrences, not only candidate word strings.
annotation$candidate <- annotation$upos %in% c("NOUN", "VERB", "ADJ") &
  !annotation$term %in% stopwords("en") &
  grepl("[[:alpha:]]", annotation$term)
print(head(annotation[c("token", "lemma", "upos", "candidate")]), row.names = FALSE)

# ---- P03: Keep the original sequence and place a boundary after every sentence.
# NA cannot form an edge, and FALSE marks it as ineligible.
sentence_id <- interaction(annotation$doc_id, annotation$paragraph_id,
                           annotation$sentence_id, drop = TRUE)
words <- unlist(lapply(split(annotation$term, sentence_id),
                      c, NA_character_), use.names = FALSE)
relevant <- unlist(lapply(split(annotation$candidate, sentence_id),
                         c, FALSE), use.names = FALSE)
stopifnot(sum(is.na(words)) == length(unique(sentence_id)),
          sum(relevant) == sum(annotation$candidate))

# ---- P04: Rank candidate words using their adjacency in the original sentences.
# The standard default keeps the top one-third of graph words.
# textrank_result$terms contains word features; textrank_result$keywords also reports adjacent phrases.
textrank_result <- textrank_keywords(words, relevant = relevant)
# Inspect the named parts before using the selected word strings.
print(names(textrank_result))
str(textrank_result, max.level = 1)
print(head(textrank_result$terms, 8))
print(length(textrank_result$terms))
# Graph scores are stored inside the pagerank part.
print(head(sort(textrank_result$pagerank$vector,
  decreasing = TRUE), 6))
# Inspect two-word combinations, including pairs inside longer selected-word runs.
# These rows are ordered by extraction frequency, not by PageRank.
print(head(subset(textrank_result$keywords_by_ngram,
  ngram == 2), 3))
# Reference: https://cran.r-project.org/web/packages/textrank/refman/textrank.html

# ---- P05: Build the original W8, POS and keyword count matrices.
# Original W8: lowercased word forms; keep stopwords and every feature.
original_tokens <- tokens(speeches$text, remove_punct = TRUE,
                          remove_symbols = TRUE, remove_numbers = TRUE)
original_tokens <- tokens_tolower(original_tokens)
dfm_original <- dfm(original_tokens)
docnames(dfm_original) <- speeches$doc_id
# POS and TextRank: candidate lemmas without English stopwords; min. two speeches.
# Use ONE shared vocabulary, not a different top-word list for each speech.
candidate_rows <- subset(annotation, candidate)
speech_terms <- split(candidate_rows$term,
  factor(candidate_rows$doc_id, levels = speeches$doc_id))
dfm_pos <- dfm(as.tokens(speech_terms))
dfm_keywords <- dfm_select(dfm_pos, pattern = textrank_result$terms,
                           valuetype = "fixed")
dfm_pos <- dfm_trim(dfm_pos, min_docfreq = 2,
                    docfreq_type = "count")
dfm_keywords <- dfm_trim(dfm_keywords, min_docfreq = 2,
                         docfreq_type = "count")
print(dim(dfm_original))
print(dim(dfm_pos))
print(dim(dfm_keywords))
stopifnot(identical(docnames(dfm_original), speeches$doc_id),
          identical(docnames(dfm_pos), speeches$doc_id),
          identical(docnames(dfm_keywords), speeches$doc_id),
          all(ntoken(dfm_original) > 0),
          all(ntoken(dfm_pos) > 0), all(ntoken(dfm_keywords) > 0))

# ---- P06: Fit all three raw-count matrices with the same direction.
# dir fixes a common orientation: Bruton lower, Lenihan higher.
# TextRank scores select columns; Wordfish receives RAW COUNTS.
direction <- match(c("ie_02", "ie_01"), speeches$doc_id)
# The original model keeps W8's seed; the two new fits keep their existing seed.
set.seed(7197)
wf_original <- textmodel_wordfish(dfm_original, dir = direction,
                                  dispersion = "poisson")
set.seed(71914)
wf_pos <- textmodel_wordfish(dfm_pos, dir = direction,
                              dispersion = "poisson")
set.seed(71914)
wf_keywords <- textmodel_wordfish(dfm_keywords, dir = direction,
                                  dispersion = "poisson")
stopifnot(all(is.finite(wf_original$theta)),
          all(is.finite(wf_pos$theta)), all(is.finite(wf_keywords$theta)),
          wf_original$theta[direction[1]] < wf_original$theta[direction[2]],
          wf_pos$theta[direction[1]] < wf_pos$theta[direction[2]],
          wf_keywords$theta[direction[1]] < wf_keywords$theta[direction[2]])

# ---- P07: Read document positions. Party labels are context, not training labels.
keyword_plot <- textplot_scale1d(wf_keywords,
  doclabels = paste(speeches$speaker, speeches$party, sep = " · ")) +
  labs(title = "Irish budget speeches",
       subtitle = "Wordfish on a shared POS + TextRank vocabulary") +
  theme(plot.background = element_rect(fill = "white", colour = NA))
print(keyword_plot)

# ---- P08: Read word parameters. High TextRank importance is not high discrimination.
feature_plot <- textplot_scale1d(wf_keywords, margin = "features",
  highlighted = c("tax", "welfare", "government", "alternative", "innovation"),
  alpha = 0.15) +
  labs(title = "Keyword importance and scaling weight are different",
       subtitle = "Five labelled examples; labels do not validate the scale") +
  theme(plot.background = element_rect(fill = "white", colour = NA))
print(feature_plot)

# ---- P09: Compare rankings as a sensitivity check, not a measure of accuracy.
keyword_positions <- speeches[c("doc_id", "speaker", "party")]
keyword_positions$theta_original <- wf_original$theta
keyword_positions$theta_pos <- wf_pos$theta
keyword_positions$theta_keywords <- wf_keywords$theta
keyword_positions$rank_original <- rank(wf_original$theta)
keyword_positions$rank_pos <- rank(wf_pos$theta)
keyword_positions$rank_keywords <- rank(wf_keywords$theta)
print(keyword_positions, row.names = FALSE)
keyword_rank_correlation <- cor(wf_pos$theta, wf_keywords$theta, method = "spearman")
print(keyword_rank_correlation)
keyword_rank_correlations <- cor(keyword_positions[c("theta_original", "theta_pos", "theta_keywords")],
                                 method = "spearman")
print(round(keyword_rank_correlations, 3))

# Each panel uses ranks within that model; raw theta units are not interchangeable.
# Keep the same speaker rows, ordered by the original W8 model, in all three panels.
original_order <- paste(speeches$speaker, speeches$party, sep = " · ")[order(wf_original$theta)]
comparison_ranks <- data.frame(
  speaker_label = rep(paste(speeches$speaker, speeches$party, sep = " · "), 3),
  representation = rep(c("Original W8\n4,885 features", "POS filter\n1,560 features",
                         "POS + TextRank\n586 features"), each = nrow(speeches)),
  rank = c(rank(wf_original$theta), rank(wf_pos$theta), rank(wf_keywords$theta)))
comparison_ranks$speaker_label <- factor(comparison_ranks$speaker_label,
                                         levels = original_order)
comparison_ranks$representation <- factor(comparison_ranks$representation,
  levels = c("Original W8\n4,885 features", "POS filter\n1,560 features", "POS + TextRank\n586 features"))
three_way_plot <- ggplot(comparison_ranks, aes(rank, speaker_label)) +
  geom_point(size = 3, colour = "#0271bb") +
  facet_wrap(~ representation, nrow = 1) +
  scale_x_continuous(breaks = c(1, 4, 7, 10, 14), limits = c(0.5, 14.5)) +
  labs(x = "Rank within each model (1 = lower; 14 = higher)", y = NULL) +
  theme_minimal(base_size = 17) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.y = element_line(colour = "#e6ecee"),
        strip.text = element_text(face = "bold", size = 17),
        axis.text.y = element_text(size = 15),
        axis.text.x = element_text(size = 14),
        axis.title.x = element_text(size = 17),
        plot.background = element_rect(fill = "white", colour = NA))
print(three_way_plot)

# ---- Optional word-feature comparison: the three actual model parameter clouds ----
# beta describes discrimination along the fitted text dimension.
# psi is the model's baseline-usage parameter, not the raw occurrence count.
word_parameters <- rbind(
  data.frame(model = "Original W8", term = wf_original$features,
    beta = wf_original$beta, psi = wf_original$psi,
    frequency = as.numeric(colSums(dfm_original)),
    documents = as.numeric(docfreq(dfm_original))),
  data.frame(model = "POS filter", term = wf_pos$features,
    beta = wf_pos$beta, psi = wf_pos$psi,
    frequency = as.numeric(colSums(dfm_pos)),
    documents = as.numeric(docfreq(dfm_pos))),
  data.frame(model = "POS + TextRank", term = wf_keywords$features,
    beta = wf_keywords$beta, psi = wf_keywords$psi,
    frequency = as.numeric(colSums(dfm_keywords)),
    documents = as.numeric(docfreq(dfm_keywords))))
word_parameters$model <- factor(word_parameters$model,
  levels = c("Original W8", "POS filter", "POS + TextRank"))
# Five shared examples plus the original-only negation word 'not'.
word_labels <- subset(word_parameters,
  term %in% c("tax", "welfare", "government", "alternative", "innovation", "not"))
three_way_features_plot <- ggplot(word_parameters, aes(beta, psi)) +
  geom_point(colour = "grey55", alpha = .2, size = .8) +
  geom_point(data = word_labels, colour = "#0271bb", size = 1.6) +
  ggrepel::geom_text_repel(data = word_labels, aes(label = term),
    colour = "#0271bb", size = 5, seed = 71914, max.overlaps = Inf) +
  facet_wrap(~ model, nrow = 1, scales = "free") +
  labs(x = "Wordfish beta (discrimination)",
       y = "Wordfish psi (baseline usage parameter)") +
  theme_minimal(base_size = 16) +
  theme(panel.grid.minor = element_blank(),
        strip.text = element_text(face = "bold", size = 17),
        axis.text = element_text(size = 14),
        axis.title = element_text(size = 16),
        plot.background = element_rect(fill = "white", colour = NA))
print(three_way_features_plot)
# Each panel has its own fitted parameter scales; no extreme features are trimmed.

# ---- Interpretation audit: label comparable, sufficiently observed word examples ----
# These frequency/document conditions choose LABELS ONLY, not model features.
original_candidates <- subset(word_parameters,
  model == "Original W8" & frequency >= 20 & documents >= 3)
original_lower <- head(original_candidates[order(original_candidates$beta), ], 2)
original_lower$role <- "lower"
original_higher <- head(original_candidates[order(-original_candidates$beta), ], 2)
original_higher$role <- "higher"
pos_candidates <- subset(word_parameters,
  model == "POS filter" & frequency >= 20 & documents >= 3)
pos_lower <- head(pos_candidates[order(pos_candidates$beta), ], 2)
pos_lower$role <- "lower"
pos_higher <- head(pos_candidates[order(-pos_candidates$beta), ], 2)
pos_higher$role <- "higher"
keyword_candidates <- subset(word_parameters,
  model == "POS + TextRank" & frequency >= 20 & documents >= 3)
keyword_lower <- head(keyword_candidates[order(keyword_candidates$beta), ], 2)
keyword_lower$role <- "lower"
keyword_higher <- head(keyword_candidates[order(-keyword_candidates$beta), ], 2)
keyword_higher$role <- "higher"
shared_words <- subset(word_parameters, term %in% c("tax", "government"))
shared_words$role <- "shared"
interpretation_words <- rbind(original_lower, original_higher,
  pos_lower, pos_higher, keyword_lower, keyword_higher, shared_words)

# Fixed facet axes show the full common numeric ranges of all 7,031 grey points.
# The models are fitted separately; these are not common political measurement units.
interpretation_plot <- ggplot(word_parameters, aes(beta, psi)) +
  geom_point(colour = "grey55", alpha = .2, size = .8) +
  geom_point(data = interpretation_words, colour = "#0271bb", size = 1.6) +
  ggrepel::geom_text_repel(data = interpretation_words, aes(label = term),
    colour = "#0271bb", size = 5, seed = 71914, max.overlaps = Inf) +
  facet_wrap(~ model, nrow = 1, scales = "fixed") +
  labs(x = "Wordfish beta (discrimination)",
       y = "Wordfish psi (baseline usage parameter)") +
  theme_minimal(base_size = 16) +
  theme(panel.grid.minor = element_blank(),
        strip.text = element_text(face = "bold", size = 17),
        axis.text = element_text(size = 14),
        axis.title = element_text(size = 16),
        plot.background = element_rect(fill = "white", colour = NA))
print(interpretation_plot)



# Optional: TextRank also reports adjacent word runs. These are not the model's
# features here, and not every returned run is a grammatical compound noun.
subset(textrank_result$keywords_by_ngram,
       keyword %in% c("public-service", "social-welfare", "child-benefit"))


# ---- Save the actual keyword analysis under new names ----
# Historical phrase-comparison files are kept unchanged as optional material.
keyword_ranking <- sort(textrank_result$pagerank$vector, decreasing = TRUE)
keyword_terms <- data.frame(term = names(keyword_ranking),
  textrank = unname(keyword_ranking),
  selected = names(keyword_ranking) %in% textrank_result$terms)
keyword_vocabulary <- keyword_terms[keyword_terms$selected, ]
keyword_vocabulary$in_count_matrix <- keyword_vocabulary$term %in% featnames(dfm_keywords)
keyword_sizes <- data.frame(
  representation = c("Original W8", "POS candidates", "POS + TextRank"),
  documents = c(ndoc(dfm_original), ndoc(dfm_pos), ndoc(dfm_keywords)),
  features = c(nfeat(dfm_original), nfeat(dfm_pos), nfeat(dfm_keywords)),
  occurrences = c(sum(ntoken(dfm_original)), sum(ntoken(dfm_pos)), sum(ntoken(dfm_keywords))),
  minimum_speech_occurrences = c(min(ntoken(dfm_original)), min(ntoken(dfm_pos)), min(ntoken(dfm_keywords))))
keyword_weights <- data.frame(term = wf_keywords$features,
  beta = wf_keywords$beta, psi = wf_keywords$psi,
  frequency = as.numeric(colSums(dfm_keywords)),
  documents = as.numeric(docfreq(dfm_keywords)))
keyword_weights$textrank <- unname(keyword_ranking[keyword_weights$term])
keyword_weights <- keyword_weights[order(keyword_weights$beta), ]
print(keyword_sizes, row.names = FALSE)
print(rbind(head(keyword_weights, 6), tail(keyword_weights, 6)), row.names = FALSE)

write.csv(keyword_terms, "lab/results/keyword-textrank-terms.csv", row.names = FALSE)
write.csv(keyword_vocabulary, "lab/results/keyword-selected-vocabulary.csv", row.names = FALSE)
write.csv(keyword_sizes, "lab/results/keyword-matrix-sizes.csv", row.names = FALSE)
write.csv(keyword_positions, "lab/results/keyword-positions.csv", row.names = FALSE)
write.csv(keyword_positions, "lab/results/keyword-three-way-positions.csv", row.names = FALSE)
write.csv(keyword_rank_correlations, "lab/results/keyword-three-way-correlations.csv", row.names = TRUE)
write.csv(keyword_weights, "lab/results/keyword-word-weights.csv", row.names = FALSE)
write.csv(word_parameters, "lab/results/keyword-three-way-word-weights.csv", row.names = FALSE)
write.csv(interpretation_words, "lab/results/keyword-interpretation-words.csv", row.names = FALSE)
ggsave("assets/results/keyword-three-way-interpretation.png", interpretation_plot,
       width = 12, height = 5.5, dpi = 160, bg = "white")
ggsave("assets/results/keyword-three-way-interpretation.svg", interpretation_plot,
       width = 12, height = 5.5, bg = "white")
ggsave("assets/results/keyword-three-way-features.png", three_way_features_plot,
       width = 12, height = 5.5, dpi = 160, bg = "white")
ggsave("assets/results/keyword-three-way-features.svg", three_way_features_plot,
       width = 12, height = 5.5, bg = "white")
ggsave("assets/results/keyword-three-way-ranks.png", three_way_plot,
       width = 12, height = 5.5, dpi = 160, bg = "white")
ggsave("assets/results/keyword-three-way-ranks.svg", three_way_plot,
       width = 12, height = 5.5, bg = "white")
ggsave("assets/results/keyword-wordfish.png", keyword_plot,
       width = 10, height = 6.5, dpi = 180, bg = "white")
ggsave("assets/results/keyword-wordfish.svg", keyword_plot,
       width = 10, height = 6.5, bg = "white")
# A wider, larger-label copy is used in the lecture slide.
ggsave("assets/results/keyword-wordfish-slide.png",
       keyword_plot + labs(title = NULL, subtitle = NULL) +
         theme(text = element_text(size = 18)),
       width = 11, height = 5, dpi = 160, bg = "white")
ggsave("assets/results/keyword-feature-weights.png", feature_plot,
       width = 10, height = 6.5, dpi = 180, bg = "white")
ggsave("assets/results/keyword-feature-weights.svg", feature_plot,
       width = 10, height = 6.5, bg = "white")
keyword_summary <- list(
  record_type = "New classroom POS-TextRank Wordfish analysis",
  run_time_taipei = format(Sys.time(), tz = "Asia/Taipei", usetz = TRUE),
  speeches = nrow(speeches), source_date = "2009-12-09", annotation_rows = nrow(annotation),
  candidate_pos = c("NOUN", "VERB", "ADJ"), stopword_rule = "quanteda::stopwords('en')",
  candidate_occurrences = sum(annotation$candidate),
  graph_terms = length(keyword_ranking), selected_terms = length(textrank_result$terms),
  selection = "textrank_keywords standard default: top one-third of graph terms",
  boundaries = "Original document/paragraph/sentence groups; NA/FALSE separator after each sentence",
  matrix_sizes = keyword_sizes,
  wordfish_input = "Raw counts of eligible POS occurrences using one shared keyword vocabulary",
  original_preparation = "W8 lowercased word forms; punctuation, symbols and numbers removed; stopwords retained; no feature trimming",
  pos_keyword_preparation = "NOUN/VERB/ADJ lemma occurrences; English stopwords removed; features in at least two speeches",
  pos_keyword_minimum_document_frequency = 2,
  comparison_display = "Within-model ranks, not common raw theta units; same speaker rows; no confidence intervals",
  rank_correlation_labels = c("Original W8", "POS", "POS + TextRank"),
  rank_correlations = unname(keyword_rank_correlations),
  document_plot_interval = "textplot_scale1d default: theta plus/minus 1.96 standard errors; conditional model uncertainty",
  wordfish_direction = "Bruton lower; Lenihan higher",
  seed = 71914, original_seed = 7197, dispersion = "poisson", rank_correlation = unname(keyword_rank_correlation),
  highlighted_terms = c("tax", "welfare", "government", "alternative", "innovation"),
  word_feature_comparison = list(
    x = "beta: feature discrimination along each fitted text dimension",
    y = "psi: model baseline usage parameter, not raw counts",
    panel_scales = "Free axes; each model estimates its own parameter scales; no extreme features trimmed",
    grey_points = "All features retained in the corresponding fitted model",
    labelled_terms = c("tax", "welfare", "government", "alternative", "innovation", "not"),
    label_counts = as.list(table(word_labels$model)),
    label_layout_seed = 71914,
    qualification = "Shared direction does not make the three raw parameter scales interchangeable; labels are examples, not validation"),
  extreme_positions = keyword_positions[c(which.min(keyword_positions$theta_keywords),
                                         which.max(keyword_positions$theta_keywords)), ],
  checks = list(finite_positions = all(is.finite(wf_original$theta)) && all(is.finite(wf_pos$theta)) && all(is.finite(wf_keywords$theta)),
                no_empty_speeches = all(ntoken(dfm_keywords) > 0)),
  word_interpretation_comparison = list(
    question = "Does preprocessing make the substantive contrast easier to name?",
    label_rule = "Per model: frequency >=20 and documents >=3, then two lowest-beta and two highest-beta terms, plus shared tax and government",
    label_rule_changes_models = FALSE,
    common_numeric_limits = list(beta = range(word_parameters$beta), psi = range(word_parameters$psi)),
    grey_points = nrow(word_parameters), labelled_points = nrow(interpretation_words),
    qualification = "Models are fitted independently; common plotting limits are not common political units. Cleaner clouds or fewer features do not establish easier substantive interpretation or higher accuracy."),
  interpretation = "An estimated relative text dimension, not validated ideology, policy support, or accuracy.",
  package_versions = c(textrank = as.character(packageVersion("textrank")),
    quanteda = as.character(packageVersion("quanteda")),
    quanteda.textmodels = as.character(packageVersion("quanteda.textmodels")),
    quanteda.textplots = as.character(packageVersion("quanteda.textplots")),
    ggrepel = as.character(packageVersion("ggrepel"))))
jsonlite::write_json(keyword_summary, "lab/results/keywords-summary.json",
                     pretty = TRUE, auto_unbox = TRUE, digits = 12)
writeLines(c("Prepared POS labels -> pooled TextRank -> shared raw counts -> Wordfish",
  capture.output(print(keyword_sizes, row.names = FALSE)),
  paste("Graph terms:", length(keyword_ranking), "| Default selected:", length(textrank_result$terms)),
  capture.output(print(head(keyword_terms, 12), row.names = FALSE)),
  capture.output(print(keyword_positions, row.names = FALSE)),
  paste("POS versus TextRank rank correlation:", signif(keyword_rank_correlation, 7)),
  capture.output(print(round(keyword_rank_correlations, 3))),
  "Caution: relative text positions are not independently validated ideology scores."),
  "lab/results/keyword-recorded-output.txt")
