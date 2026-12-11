# W14 extended preparation and audit script (optional).
# For the exact classroom copy-along route, open W14_Slide_Code.R.
# This extended route retains additional exports, checks and optional extensions.
optional_network <- identical(tolower(Sys.getenv("W14_OPTIONAL_NETWORK")), "true")
optional_diagnostics <- identical(tolower(Sys.getenv("W14_OPTIONAL_DIAGNOSTICS")), "true")

# Case 1: POS -> TextRank -> shared keyword counts -> Wordfish -> textplot.
# Run from the supplied W14 folder. No model download is needed.
# These are standard package calls; the POS annotation is supplied as a CSV.
# Install once if needed:
# install.packages(c("textrank", "quanteda", "quanteda.textmodels",
#                    "quanteda.textplots", "quanteda.textstats", "ggplot2", "ggrepel", "jsonlite"))

# ---- P00: Load the packages ----
library(textrank)
library(quanteda)
library(quanteda.textmodels)
library(quanteda.textplots)
library(quanteda.textstats)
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
# keywords counts extracted selected-word runs, not all occurrences of a token.
# A word starting a longer run is reported under that longer item instead.
# Its rows are ordered by run frequency, not by PageRank.
print(head(textrank_result$keywords, 3))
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


# Case 2: Taiwanese political comments, keyness, cooccurrence and source reading.
# Run from W14. The saved human reference and segmentation are prepared inputs.
# No classifier is fitted. Source = original sampling channel, not a prediction.
library(quanteda)
library(quanteda.textstats)
library(ggplot2)
quanteda_options(threads = 1)

# H01. Join the original comments to their prepared word segmentation.
hate_data <- read.csv("lab/data/taiwan-hate/reference.csv",
                      stringsAsFactors = FALSE)
hate_segments <- read.csv("lab/data/taiwan-hate/tokens.csv",
                          stringsAsFactors = FALSE)
stopifnot(!anyDuplicated(hate_data$doc_id),
          setequal(hate_data$doc_id, hate_segments$doc_id))
hate_data$tokens <- hate_segments$tokens[
  match(hate_data$doc_id, hate_segments$doc_id)]
hate_data$group <- factor(hate_data$label,
  levels = c("NonHateSpeech", "HateSpeech"))
print(table(hate_data$group))
print(head(hate_data[c("doc_id", "label", "text", "tokens")], 2))

# H02. Preserve the supplied word boundaries, then count every retained word.
hate_words <- strsplit(hate_data$tokens, " ", fixed = TRUE)
names(hate_words) <- hate_data$doc_id
hate_tokens <- as.tokens(hate_words)
hate_counts <- dfm(hate_tokens)
hate_group_counts <- dfm_group(hate_counts, groups = hate_data$group)
hate_token_n <- ntoken(hate_group_counts)
hate_comment_n <- table(hate_data$group)
hate_summary <- data.frame(group = names(hate_comment_n),
  comments = as.integer(hate_comment_n),
  word_tokens = as.numeric(hate_token_n[names(hate_comment_n)]))
hate_summary$mean_word_tokens <- hate_summary$word_tokens / hate_summary$comments
print(hate_summary, row.names = FALSE)

# H03. Compute signed keyness from the full raw count matrix.
hate_keyness <- textstat_keyness(hate_group_counts,
  target = which(docnames(hate_group_counts) == "HateSpeech"), measure = "lr")
hate_keyness$p <- NULL
hate_keyness$hate_per_1000 <- 1000 * hate_keyness$n_target /
  hate_token_n["HateSpeech"]
hate_keyness$nonhate_per_1000 <- 1000 * hate_keyness$n_reference /
  hate_token_n["NonHateSpeech"]
hate_keyness$comment_support <- as.integer(
  docfreq(hate_counts)[hate_keyness$feature])
presence <- dfm_weight(hate_counts, scheme = "boolean")
group_presence <- dfm_group(presence, groups = hate_data$group)
hate_keyness$hate_comment_n <- as.numeric(
  group_presence["HateSpeech", hate_keyness$feature])
hate_keyness$nonhate_comment_n <- as.numeric(
  group_presence["NonHateSpeech", hate_keyness$feature])
hate_keyness$hate_comment_pct <- 100 * hate_keyness$hate_comment_n /
  hate_comment_n["HateSpeech"]
hate_keyness$nonhate_comment_pct <- 100 * hate_keyness$nonhate_comment_n /
  hate_comment_n["NonHateSpeech"]
# Display filtering occurs after keyness and does not change its denominators.
# Negation and pronouns remain available. Ten-comment support avoids showing
# vocabulary concentrated in only a few long, repetitive comments.
hate_display_stopwords <- c("這個", "那個", "一個", "這些", "那些", "什麼",
  "怎麼", "就是", "還是", "也是", "但是", "因為", "所以", "可以",
  "已經", "自己", "真的", "現在", "這樣", "那樣", "知道", "覺得",
  "一樣", "如果", "應該", "這種")
hate_keyness_display <- subset(hate_keyness,
  !feature %in% hate_display_stopwords & comment_support >= 10 &
  grepl("^[\\p{Han}]{2,}$", feature, perl = TRUE))
hate_keyness_display <- hate_keyness_display[
  order(-hate_keyness_display$G2), ]
hate_keyness_top <- rbind(
  head(subset(hate_keyness_display, G2 > 0), 6),
  tail(subset(hate_keyness_display, G2 < 0), 6))
hate_keyness_top$feature <- factor(hate_keyness_top$feature,
  levels = hate_keyness_top$feature[order(hate_keyness_top$G2)])
hate_keyness_top$label_group <- ifelse(hate_keyness_top$G2 > 0,
  "Hate reference", "Non-hate reference")
hate_colours <- c("Non-hate reference" = "#307a9b",
                  "Hate reference" = "#b65335")
hate_keyness_plot <- ggplot(hate_keyness_top,
  aes(G2, feature, fill = label_group)) +
  geom_col(width = 0.74) +
  geom_vline(xintercept = 0, colour = "#55616a") +
  scale_fill_manual(values = hate_colours, breaks = names(hate_colours)) +
  labs(x = "Signed log-likelihood keyness", y = NULL, fill = NULL) +
  theme_minimal(base_size = 18) +
  theme(legend.position = "top", panel.grid.major.y = element_blank())
print(hate_keyness_top[c("feature", "G2", "hate_per_1000",
  "nonhate_per_1000", "comment_support")], row.names = FALSE)
print(hate_keyness_plot)
dir.create("output", showWarnings = FALSE)
ggsave("output/hate-keyness.png", hate_keyness_plot,
       device = grDevices::png, type = "cairo", width = 12.6, height = 4.5)

# H04. One shared context is a complete original comment containing Taiwan.
# 台灣人 is a separate token, so only the exact token 台灣 matches this column.
hate_binary <- dfm_weight(hate_counts, scheme = "boolean")
hate_has_taiwan <- as.numeric(hate_binary[, "台灣"]) > 0
hate_taiwan_n <- table(hate_data$group[hate_has_taiwan])
hate_taiwan_counts <- dfm_group(hate_binary[hate_has_taiwan, ],
  groups = hate_data$group[hate_has_taiwan])
hate_taiwan_rates <- 100 * as.matrix(hate_taiwan_counts) /
  as.numeric(hate_taiwan_n[docnames(hate_taiwan_counts)])
hate_cooccurrence <- data.frame(feature = featnames(hate_counts),
  nonhate_pair_comments = as.numeric(hate_taiwan_counts["NonHateSpeech", ]),
  hate_pair_comments = as.numeric(hate_taiwan_counts["HateSpeech", ]))
hate_cooccurrence$nonhate_pct <- as.numeric(
  hate_taiwan_rates["NonHateSpeech", ])
hate_cooccurrence$hate_pct <- as.numeric(hate_taiwan_rates["HateSpeech", ])
hate_cooccurrence$difference_pp <-
  hate_cooccurrence$hate_pct - hate_cooccurrence$nonhate_pct
hate_cooccurrence$pooled_pair_comments <-
  hate_cooccurrence$nonhate_pair_comments + hate_cooccurrence$hate_pair_comments
hate_cooccurrence$comment_support <- as.integer(
  docfreq(hate_counts)[hate_cooccurrence$feature])
hate_context_candidates <- subset(hate_cooccurrence,
  feature != "台灣" & !feature %in% hate_display_stopwords &
  grepl("^[\\p{Han}]{2,}$", feature, perl = TRUE) &
  comment_support >= 3 & pooled_pair_comments >= 10)
hate_context_candidates <- hate_context_candidates[
  order(hate_context_candidates$difference_pp, hate_context_candidates$feature), ]
hate_context_selected <- rbind(
  head(subset(hate_context_candidates, difference_pp < 0), 6),
  tail(subset(hate_context_candidates, difference_pp > 0), 6))
hate_cooccurrence$display_selected <- hate_cooccurrence$feature %in%
  hate_context_selected$feature
hate_context_selected$feature <- factor(hate_context_selected$feature,
  levels = hate_context_selected$feature)
hate_context_long <- rbind(
  data.frame(feature = hate_context_selected$feature,
    label_group = "Non-hate reference", pct = hate_context_selected$nonhate_pct),
  data.frame(feature = hate_context_selected$feature,
    label_group = "Hate reference", pct = hate_context_selected$hate_pct))
hate_context_plot <- ggplot(hate_context_long,
  aes(pct, feature, colour = label_group)) +
  geom_line(aes(group = feature), colour = "#c7cdd2") +
  geom_point(size = 4) +
  scale_colour_manual(values = hate_colours, breaks = names(hate_colours)) +
  labs(x = "Taiwan-comments with neighbour (%)", y = NULL, colour = NULL) +
  theme_minimal(base_size = 18) + theme(legend.position = "top")
print(hate_taiwan_n)
print(hate_context_selected[c("feature", "nonhate_pair_comments",
  "hate_pair_comments", "nonhate_pct", "hate_pct")], row.names = FALSE)
print(hate_context_plot)
ggsave("output/hate-cooccurrence.png", hate_context_plot,
       device = grDevices::png, type = "cairo", width = 12.6, height = 4.5)

# H05. Read the complete source comment beside its human reference label.
hate_kwic <- kwic(hate_tokens, pattern = "台灣", window = 10,
                  valuetype = "fixed")
print(head(hate_kwic, 6))
hate_examples <- subset(hate_data,
  doc_id %in% c("lexicon_0514", "lexicon_0432"))
print(hate_examples[c("doc_id", "source", "label", "text")], row.names = FALSE)

# Save the preparation records. The slide route recomputes these values in R.
dir.create("lab/results", recursive = TRUE, showWarnings = FALSE)
dir.create("assets/results", recursive = TRUE, showWarnings = FALSE)
hate_summary$taiwan_comments <- as.integer(hate_taiwan_n[hate_summary$group])
hate_summary$mean_taiwan_comment_word_tokens <- as.numeric(tapply(
  ntoken(hate_tokens)[hate_has_taiwan], hate_data$group[hate_has_taiwan], mean)[
    hate_summary$group])
write.csv(hate_summary, "lab/results/hate-sample-summary.csv", row.names = FALSE)
write.csv(hate_keyness, "lab/results/hate-keyness.csv", row.names = FALSE)
write.csv(hate_cooccurrence, "lab/results/hate-cooccurrence.csv", row.names = FALSE)
write.csv(hate_keyness_top, "lab/results/hate-keyness-display.csv", row.names = FALSE)
write.csv(hate_context_selected, "lab/results/hate-cooccurrence-display.csv", row.names = FALSE)
write.csv(hate_examples[c("doc_id", "source", "label", "text")],
          "lab/results/hate-source-examples.csv", row.names = FALSE)
ggsave("assets/results/hate-keyness-slide.png", hate_keyness_plot,
       device = grDevices::png, type = "cairo", width = 12.6, height = 4.5)
ggsave("assets/results/hate-cooccurrence-slide.png", hate_context_plot,
       device = grDevices::png, type = "cairo", width = 12.6, height = 4.5)


# ---- N01: Case 3. Review and merge aliases BEFORE counting mentions ----
# Saved model predictions keep this route entirely in R.
ner_predictions <- read.csv("lab/results/ner-entities.csv", stringsAsFactors = FALSE)
print(ner_predictions[c("speaker", "entity", "tag")], row.names = FALSE)
cat("Read saved NER predictions and the worked alias review.\n")
# Same person, two predicted strings. Source contexts justify this mapping.
alias_review <- read.csv("lab/results/people-alias-review.csv", stringsAsFactors = FALSE)
print(subset(alias_review, entity %in% c("Ahern", "Bertie Ahern"))[
  c("entity", "person_id", "decision", "context_ids")], row.names = FALSE)
reviewed_mentions <- read.csv("lab/results/people-reviewed-mentions.csv", stringsAsFactors = FALSE)
ahern <- subset(reviewed_mentions, decision == "include" & person_id == "bertie_ahern")
print(as.data.frame(table(ahern$entity)), row.names = FALSE)
cat("Merged Bertie Ahern mentions:", nrow(ahern), "\n")
stopifnot(nrow(ahern) == 5L)
# Do not merge an ambiguous surname or an office title automatically.

# Case 3: Count predicted LOC strings and return to their source sentences.
# Run from W14. Saved NER predictions are candidates, not validated places.
# The slide route uses the six N02 blocks; the record export is optional.

# ---- N02a. Read saved spans and select LOC candidates.
library(ggplot2)
ner_spans <- read.csv(
  "lab/results/people-ner-all-spans.csv")
ner_locations <- subset(ner_spans, tag == "LOC")
ner_locations$speech_id <- sub(
  "_p.*", "", ner_locations$doc_id)
nrow(ner_locations)
length(unique(ner_locations$entity))
# [1] 226
# [1] 96

# ---- N02b. Count complete predicted spans, keeping exact written forms.
location_counts <- as.data.frame(
  table(ner_locations$entity))
names(location_counts) <- c("location", "mentions")
location_counts$location <- as.character(
  location_counts$location)
location_counts <- location_counts[
  order(-location_counts$mentions,
        location_counts$location), ]
head(location_counts, 10)

# ---- N02c. Count distinct source sentences and speeches for each string.
location_sentence_rows <- unique(
  ner_locations[c("entity", "doc_id")])
location_sentence_n <- as.data.frame(
  table(location_sentence_rows$entity))
names(location_sentence_n) <-
  c("location", "sentences")
location_speech_rows <- unique(
  ner_locations[c("entity", "speech_id")])
location_speech_n <- as.data.frame(
  table(location_speech_rows$entity))
names(location_speech_n) <- c("location", "speeches")

# ---- N02d. Keep coverage measures beside the raw mention count.
location_counts <- merge(
  location_counts, location_sentence_n,
  by = "location", sort = FALSE)
location_counts <- merge(
  location_counts, location_speech_n,
  by = "location", sort = FALSE)
location_counts <- location_counts[
  order(-location_counts$mentions,
        location_counts$location), ]
head(location_counts, 10)

# ---- N02e. Draw ten exact strings from the saved prediction output.
location_top <- head(location_counts, 10)
location_top$location <- factor(
  location_top$location,
  levels = rev(location_top$location))
location_plot <- ggplot(
  location_top, aes(mentions, location)) +
  geom_col(fill = "#307a9b", width = 0.7) +
  geom_text(aes(label = mentions),
    hjust = -0.2, size = 5) +
  labs(x = "Predicted LOC spans", y = NULL) +
  theme_minimal(base_size = 18) +
  theme(panel.grid.major.y = element_blank())
print(location_plot)

# ---- N02f. Save the figure and inspect original contexts.
dir.create("output", showWarnings = FALSE)
ggsave("output/location-mentions.png",
  location_plot, width = 10, height = 4.8)
location_examples <- subset(ner_locations,
  doc_id %in% c("ie_01_p20_s52", "ie_03_p4_s23",
                "ie_08_p10_s80") &
  entity %in% c("Ireland", "Sainsburys", "Lisbon"))
location_examples[
  c("doc_id", "entity", "score", "text_id")]

# Separate predicted spans can count repeated mentions within one sentence.
# The sentence coverage counts each sentence once for each exact name.
# Keep Britain, UK, United Kingdom and Northern Ireland separate.
# Context tells us what kind of place is mentioned. Sainsburys is a named
# shop or venue in Newry, while Lisbon can serve as treaty shorthand.
# Countries, cities and venues should not be merged into one geographic level.

# Optional preparation records: the slide code recomputes its counts and plot.
dir.create("lab/results", recursive = TRUE, showWarnings = FALSE)
dir.create("assets/results", recursive = TRUE, showWarnings = FALSE)
write.csv(ner_locations, "lab/results/loc-candidate-spans.csv", row.names = FALSE)
write.csv(location_counts, "lab/results/loc-counts.csv", row.names = FALSE)
write.csv(location_examples, "lab/results/loc-source-examples.csv", row.names = FALSE)
ggsave("assets/results/loc-mentions.png", location_plot,
  width = 10, height = 4.8)
loc_examples <- ner_locations[
  ner_locations$doc_id == "ie_01_p20_s52" & ner_locations$entity == "Ireland" |
  ner_locations$doc_id == "ie_03_p4_s23" & ner_locations$entity == "Sainsburys" |
  ner_locations$doc_id == "ie_08_p10_s80" & ner_locations$entity == "Lisbon", ]
loc_examples$worked_reading <- c(
  "A direct geographical reference to Ireland.",
  "A named shop or venue in Newry in this sentence; a place reference at a different level from a country or city.",
  "Treaty shorthand in this context, rather than a direct reference to the city.")
write.csv(loc_examples, "lab/results/loc-examples.csv", row.names = FALSE)
# Numeric-only metadata uses base R, without another package.
writeLines(sprintf('{
  "analysis": "Exact written-form counts of predicted LOC spans, not validated places",
  "source": "lab/results/people-ner-all-spans.csv",
  "model": "flair/ner-english-fast",
  "model_predictions_date": "2026-12-09",
  "count_preparation_date": "2026-12-11 (Asia/Taipei)",
  "total_loc_spans": %d,
  "exact_strings": %d,
  "source_sentences_with_loc": %d,
  "source_speeches_with_loc": %d,
  "alias_merging": false,
  "chart_selection": "Top ten mention counts; ties use alphabetical written form",
  "limitations": ["LOC types and metonymic uses need contextual interpretation.", "Exact strings are not unique geocoded places.", "Frequency does not establish importance, sentiment or policy effects.", "No span offsets are saved; separate rows are predicted mentions."]
}', nrow(ner_locations), nrow(location_counts),
  length(unique(ner_locations$doc_id)),
  length(unique(ner_locations$speech_id))), "lab/results/loc-summary.json")
print(head(location_counts, 10), row.names = FALSE)


# ---- C01: Read the saved cross-lingual profiles and vectors ----
# These are prepared DistilUSE vectors. We refit the regression in C04.
profiles <- read.csv("lab/results/embedding-profiles.csv", stringsAsFactors = FALSE)
profile_vectors <- read.csv("lab/results/embedding-profile-vectors.csv",
                            stringsAsFactors = FALSE)
stopifnot(!anyDuplicated(profiles$profile_id),
          !anyDuplicated(profile_vectors$profile_id),
          setequal(profiles$profile_id, profile_vectors$profile_id))
profile_vectors <- profile_vectors[match(profiles$profile_id, profile_vectors$profile_id), ]
Y <- as.matrix(profile_vectors[-1])
stopifnot(identical(profiles$profile_id, profile_vectors$profile_id),
          ncol(Y) == 512L, all(is.finite(Y)),
          all(table(profiles$speaker_id) == 2L))
contexts <- read.csv("lab/data/coal-target-windows.csv", stringsAsFactors = FALSE)
encoded_inputs <- read.csv("lab/results/embedding-encoded-inputs.csv",
                           stringsAsFactors = FALSE)
stopifnot(!anyDuplicated(contexts$window_id),
          !anyDuplicated(encoded_inputs$window_id),
          setequal(contexts$window_id, encoded_inputs$window_id))
encoded_inputs <- encoded_inputs[match(contexts$window_id, encoded_inputs$window_id), ]
stopifnot(identical(enc2utf8(contexts$context), enc2utf8(encoded_inputs$context)))
embedding_summary <- jsonlite::fromJSON("lab/results/embedding-summary.json")
bilingual_examples <- read.csv("lab/results/embedding-bilingual-example.csv",
                               stringsAsFactors = FALSE)
cat("Read prepared profiles, vectors and context records.\n")

# ---- C02: Inspect the actual English and German input windows ----
print(head(contexts[c("speaker", "language", "target", "context")], 4),
      row.names = FALSE)

# ---- C03: Check the speaker-language response matrix ----
print(dim(Y))
print(head(profiles[c("speaker", "language", "n_sentences", "human_stance")]),
      row.names = FALSE)

# ---- C04: Regress context vectors ON human stance and language ----
X <- model.matrix(~ stance_centered + language_DE, data = profiles)
embedding_fit <- lm.fit(x = X, y = Y)
stopifnot(embedding_fit$rank == ncol(X))
coefficient_lengths <- sqrt(rowSums(embedding_fit$coefficients^2))
print(coefficient_lengths, digits = 7)

# ---- C05: Keep the small-corpus association caveat with the fit ----
cat("Saved whole-speaker permutation p:", embedding_summary$permutation_p, "\n")
# This p-value is a saved preparation check; C04 reruns only the regression.
# The vector is the outcome. This is association, not stance-classifier accuracy.
# Additional shared-space and sensitivity diagnostics are optional reading.
if (optional_diagnostics) {
  print(embedding_summary$retrieval)
  print(embedding_summary$loo_stance_norm_range)
}

# ---- C06: Return to the two source-language versions ----
bilingual <- bilingual_examples
print(bilingual[c("speaker", "language", "source_sentence_id", "text")],
      row.names = FALSE)


# ---- Optional extensions: run after the four core cases ----
# No graph package is loaded or installed on the default core route.
# To opt in: Sys.setenv(W14_OPTIONAL_NETWORK = "true") before source().
if (optional_network) {
  suppressPackageStartupMessages({
    library(udpipe)
    library(igraph)
    library(ggraph)
  })
lexical <- subset(annotation, !is.na(upos) &
  !upos %in% c("PUNCT", "SYM", "NUM", "X") & grepl("[[:alpha:]]", term))
sentences <- unique(annotation[c("doc_id", "paragraph_id", "sentence_id", "sentence")])
# ---- P10: Optional comparison. Count terms in the same sentence ----
nouns_adj <- subset(lexical, upos %in% c("NOUN", "ADJ"))
sentence_terms <- unique(nouns_adj[c("doc_id", "paragraph_id", "sentence_id", "term")])
network_edges <- cooccurrence(sentence_terms,
  group = c("doc_id", "paragraph_id", "sentence_id"), term = "term")
network_edges <- network_edges[order(-network_edges$cooc, network_edges$term1,
                                    network_edges$term2), ]
print(head(network_edges, 8), row.names = FALSE)
# Readable display: terms in >=5 speeches, then the strongest 25 pairs.
term_document_counts <- table(unique(nouns_adj[c("doc_id", "term")])$term)
frequent_terms <- names(term_document_counts[term_document_counts >= 5])
network_display <- head(subset(network_edges, term1 %in% frequent_terms &
                                term2 %in% frequent_terms), 25)
network_graph <- graph_from_data_frame(network_display, directed = FALSE)
cat("Displayed nodes:", vcount(network_graph), "Displayed edges:", ecount(network_graph), "\n")

# ---- P11: Trace a network edge back to its original sentence ----
chosen_edge <- network_display[1, ]
edge_terms <- c(chosen_edge$term1, chosen_edge$term2)
edge_sentences <- merge(subset(sentence_terms, term == edge_terms[1]),
  subset(sentence_terms, term == edge_terms[2]),
  by = c("doc_id", "paragraph_id", "sentence_id"), suffixes = c("_a", "_b"))
edge_sentences <- merge(edge_sentences, sentences,
  by = c("doc_id", "paragraph_id", "sentence_id"), sort = FALSE)
edge_sentences <- merge(edge_sentences, speeches[c("doc_id", "speaker")],
  by = "doc_id", sort = FALSE)
cat("Edge:", paste(edge_terms, collapse = " / "), "Shared sentences:", chosen_edge$cooc, "\n")
stopifnot(nrow(edge_sentences) == chosen_edge$cooc)
print(edge_sentences[1, c("doc_id", "speaker", "paragraph_id", "sentence_id")], row.names = FALSE)
cat(strwrap(edge_sentences$sentence[1], width = 75), sep = "\n")

}


# Optional network export uses standard plotting calls.
if (optional_network) {
  set.seed(71914)
  network_plot <- ggraph(network_graph, layout = "fr") +
    geom_edge_link(aes(width = cooc), colour = "#9aaab3", alpha = .7) +
    geom_node_point(size = 7, colour = "#0271bb") +
    geom_node_text(aes(label = name), repel = TRUE, size = 5.8, colour = "#314f4f") +
    scale_edge_width(range = c(.7, 3.2), name = "Shared sentences") +
    theme_graph(base_family = "sans", base_size = 20) +
    labs(title = "Nouns and adjectives mentioned together")
  ggsave("assets/results/term-network.png", network_plot,
         width = 11, height = 7, dpi = 180, bg = "white")
  ggsave("assets/results/term-network.svg", network_plot,
         width = 11, height = 7, bg = "white")
  write.csv(network_edges, "lab/results/network-edges.csv", row.names = FALSE)
  write.csv(network_display, "lab/results/network-display-edges.csv", row.names = FALSE)
  write.csv(edge_sentences, "lab/results/network-edge-sentences.csv", row.names = FALSE)
}

# ---- Further opt-in extensions: run selected lines after the core cases ----
# Install graph packages only if choosing an extension:
# install.packages(c("igraph", "ggraph"))
# People co-mentions (saved predictions; R only):
# source("lab/source/People_Network_W14.R")
# people <- run_people_network("saved")
# Issue-specific political dyads (manual evidence coding):
# source("lab/source/Political_Relations_W14.R", echo = TRUE)
# source("lab/source/Analyse_Dyads_W14.R", echo = TRUE)
# Stated causal account (a structural DAG check):
# source("lab/source/DAG_Supplement_W14.R", echo = TRUE)

cat("Finished the four W14 cases. Read keyword-recorded-output.txt for Case 1.\n")
