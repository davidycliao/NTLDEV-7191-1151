# W14 Lab case code. Run blocks in order from W14.

# Lab section: lab-prepare / block 1
packages <- c("quanteda", "quanteda.textmodels",
  "quanteda.textplots", "textrank", "ggplot2",
  "ggrepel", "quanteda.textstats",
  "conText")
missing <- setdiff(packages,
  rownames(installed.packages()))
if (length(missing) > 0)
  install.packages(missing,
    repos = "https://cloud.r-project.org")

# Lab section: lab-prepare / block 2
# Open W14_lab.Rproj in RStudio or Positron.
getwd()
stopifnot(file.exists("W14_lab.Rproj"),
  file.exists("lab/data/irish_budget2010.csv"))

# Lab section: lab-tools / block 1
library(quanteda)
library(quanteda.textmodels)
library(quanteda.textplots)
library(textrank)
library(ggplot2)
library(ggrepel)
quanteda_options(threads = 1)

# Lab section: lab-tools / block 2
speeches <- read.csv(
  "lab/data/irish_budget2010.csv",
  stringsAsFactors = FALSE)
nrow(speeches)
# [1] 14

# Lab section: keyword-original / block 1
original_tokens <- tokens(speeches$text,
  remove_punct = TRUE, remove_symbols = TRUE,
  remove_numbers = TRUE)
original_tokens <- tokens_tolower(original_tokens)
dfm_original <- dfm(original_tokens)
docnames(dfm_original) <- speeches$doc_id

# Lab section: keyword-original / block 2
direction <- match(c("ie_02", "ie_01"),
  speeches$doc_id)
set.seed(7197)
wf_original <- textmodel_wordfish(
  dfm_original, dir = direction)
dim(dfm_original)
# [1] 14 4885

# Lab section: keyword-inputs / block 1
annotation <- read.csv(
  "lab/data/irish_budget2010_udpipe.csv",
  stringsAsFactors = FALSE)
annotation$term <- tolower(ifelse(
  is.na(annotation$lemma) |
    annotation$lemma %in% c("", "_"),
  annotation$token, annotation$lemma))

# Lab section: keyword-inputs / block 2
annotation$candidate <-
  annotation$upos %in% c("NOUN", "VERB", "ADJ") &
  !annotation$term %in% stopwords("en") &
  grepl("[[:alpha:]]", annotation$term)

# Lab section: keyword-textrank / block 1
sentence_id <- interaction(annotation$doc_id,
  annotation$paragraph_id, annotation$sentence_id,
  drop = TRUE)
words <- unlist(lapply(split(annotation$term,
  sentence_id), c, NA_character_), use.names = FALSE)
relevant <- unlist(lapply(split(annotation$candidate,
  sentence_id), c, FALSE), use.names = FALSE)

# Lab section: keyword-textrank / block 2
textrank_result <- textrank_keywords(
  words, relevant = relevant)
head(textrank_result$terms, 8)
# [1] "tax" "public" "people" "new"
# [5] "economic" "service" "welfare" "budget"
length(textrank_result$terms)
# [1] 705

# Lab section: keyword-result-structure / block 1
str(textrank_result, max.level = 1)
# List of 4
#  $ terms : chr [1:705] "tax" "public" "people" ...
#  $ pagerank : List of 3
#  $ keywords : data.frame, 2836 rows, 3 columns
#  $ keywords_by_ngram : data.frame,
#    3362 rows, 3 columns
# Class: "textrank_keywords"

# Lab section: keyword-result-structure / block 2
head(subset(textrank_result$keywords_by_ngram,
  ngram == 2), 3)
#            keyword ngram freq
# 706 public-service     2   73
# 707 social-welfare     2   71
# 708  child-benefit     2   43

# Lab section: keyword-counts / block 1
candidate_rows <- subset(annotation, candidate)
speech_terms <- split(candidate_rows$term,
  factor(candidate_rows$doc_id,
    levels = speeches$doc_id))
dfm_pos <- dfm(as.tokens(speech_terms))

# Lab section: keyword-counts / block 2
dfm_keywords <- dfm_select(dfm_pos,
  pattern = textrank_result$terms, valuetype = "fixed")
dfm_pos <- dfm_trim(dfm_pos, min_docfreq = 2)
dfm_keywords <- dfm_trim(dfm_keywords,
  min_docfreq = 2)
dim(dfm_keywords)
# [1] 14 586

# Lab section: keyword-fit-plot / block 1
direction <- match(c("ie_02", "ie_01"),
  speeches$doc_id)
set.seed(71914)
wf_pos <- textmodel_wordfish(dfm_pos, dir = direction)
set.seed(71914)
wf_keywords <- textmodel_wordfish(
  dfm_keywords, dir = direction)

# Lab section: keyword-fit-plot / block 2
keyword_plot <- textplot_scale1d(wf_keywords,
  doclabels = paste(speeches$speaker,
    speeches$party, sep = " · "))
print(keyword_plot)

# Lab section: keyword-rank-data / block 1
speaker_labels <- paste(speeches$speaker,
  speeches$party, sep = " · ")
model_order <- c("Original W8", "POS filter",
  "POS + TextRank")
rank_data <- data.frame(
  speaker = rep(speaker_labels, 3),
  model = rep(model_order, each = nrow(speeches)),
  rank = c(rank(wf_original$theta),
    rank(wf_pos$theta), rank(wf_keywords$theta)))

# Lab section: keyword-rank-data / block 2
rank_data$speaker <- factor(rank_data$speaker,
  levels = speaker_labels[order(wf_original$theta)])
rank_data$model <- factor(rank_data$model,
  levels = model_order)
rank_matrix <- cbind(Original = rank(wf_original$theta),
  POS = rank(wf_pos$theta),
  TextRank = rank(wf_keywords$theta))
round(cor(rank_matrix, method = "spearman"), 3)

# Lab section: keyword-rank-plot / block 1
rank_plot <- ggplot(rank_data, aes(rank, speaker)) +
  geom_point(size = 3, colour = "#0271bb") +
  facet_wrap(~ model, nrow = 1) +
  scale_x_continuous(breaks = c(1, 4, 7, 10, 14),
    limits = c(0.5, 14.5)) +
  labs(x = "Rank within each model", y = NULL) +
  theme_minimal(base_size = 16)
print(rank_plot)

# Lab section: keyword-rank-plot / block 2
dir.create("output", showWarnings = FALSE)
ggsave("output/wordfish-ranks.png", rank_plot,
  width = 12.8, height = 7.3, dpi = 180)
write.csv(rank_data,
  "output/wordfish-ranks.csv", row.names = FALSE)

# Lab section: keyword-word-data / block 1
original_words <- data.frame(
  model = "Original W8", term = wf_original$features,
  coef(wf_original, margin = "features"))
pos_words <- data.frame(
  model = "POS filter", term = wf_pos$features,
  coef(wf_pos, margin = "features"))

# Lab section: keyword-word-data / block 2
keyword_words <- data.frame(
  model = "POS + TextRank", term = wf_keywords$features,
  coef(wf_keywords, margin = "features"))
word_parameters <- rbind(
  original_words, pos_words, keyword_words)
word_parameters$model <- factor(
  word_parameters$model, levels = model_order)
nrow(word_parameters)
# [1] 7031

# Lab section: keyword-word-support / block 1
word_parameters$frequency <- c(
  colSums(dfm_original), colSums(dfm_pos),
  colSums(dfm_keywords))
word_parameters$documents <- c(
  docfreq(dfm_original), docfreq(dfm_pos),
  docfreq(dfm_keywords))
label_candidates <- subset(word_parameters,
  frequency >= 20 & documents >= 3)

# Lab section: keyword-word-support-part2 / block 1
label_candidates <- label_candidates[
  order(label_candidates$model, label_candidates$beta), ]
label_candidates$within_model <- ave(
  label_candidates$beta, label_candidates$model,
  FUN = seq_along)
label_candidates$model_n <- ave(
  label_candidates$beta, label_candidates$model,
  FUN = length)

# Lab section: keyword-word-plot / block 1
interpretation_words <- subset(label_candidates,
  within_model <= 2 | within_model > model_n - 2)
interpretation_words <- unique(rbind(
  interpretation_words[names(word_parameters)],
  subset(word_parameters,
    term %in% c("tax", "government"))))

# Lab section: keyword-word-plot / block 2
interpretation_plot <- ggplot(
  word_parameters, aes(beta, psi)) +
  geom_point(colour = "grey55", alpha = .2, size = .8) +
  geom_point(data = interpretation_words,
    colour = "#0271bb", size = 1.6) +
  geom_text_repel(data = interpretation_words,
    aes(label = term), colour = "#0271bb", size = 5,
    seed = 71914, max.overlaps = Inf) +
  facet_wrap(~ model, nrow = 1, scales = "fixed")

# Lab section: keyword-word-save / block 1
interpretation_plot <- interpretation_plot +
  labs(x = "Wordfish beta (discrimination)",
    y = "Wordfish psi (baseline usage parameter)") +
  theme_minimal(base_size = 16)
print(interpretation_plot)
ggsave("output/wordfish-words.png",
  interpretation_plot, width = 15, height = 6.2,
  dpi = 180)

# Lab section: keyword-word-save / block 2
interpretation_words[c(
  "model", "term", "frequency", "documents")]
stopifnot(nrow(word_parameters) == 7031,
  nrow(interpretation_words) == 18)
write.csv(word_parameters,
  "output/wordfish-words.csv", row.names = FALSE)

# Lab section: keyword-phrases-select / block 1
textrank_phrases <- textrank_keywords(words,
  relevant = relevant, sep = "_")
phrase_vocabulary <- subset(
  textrank_phrases$keywords_by_ngram,
  ngram >= 2)$keyword
length(phrase_vocabulary)
# [1] 2657

# Lab section: keyword-phrases-select / block 2
phrase_words <- ifelse(annotation$candidate &
  annotation$term %in% textrank_result$terms,
  annotation$term, "__gap__")
phrase_tokens <- as.tokens(
  split(phrase_words, sentence_id))
phrase_tokens <- tokens_remove(phrase_tokens,
  "__gap__", valuetype = "fixed", padding = TRUE)

# Lab section: keyword-phrases-count / block 1
phrase_tokens <- tokens_ngrams(phrase_tokens,
  n = 2:5, concatenator = "_")
phrase_sentence_counts <- dfm(phrase_tokens)
docvars(phrase_sentence_counts, "speech_id") <-
  sub("\\..*$", "", docnames(phrase_sentence_counts))
dfm_phrases <- dfm_group(phrase_sentence_counts,
  groups = docvars(phrase_sentence_counts, "speech_id"))
dfm_phrases <- dfm_select(dfm_phrases,
  pattern = phrase_vocabulary, valuetype = "fixed")
dfm_phrases <- dfm_trim(dfm_phrases, min_docfreq = 2)
dfm_phrases <- dfm_phrases[speeches$doc_id, ]
dim(dfm_phrases)
range(ntoken(dfm_phrases))
# [1] 14 425
# [1] 17 370

# Lab section: keyword-phrases-fit / block 1
set.seed(71914)
wf_phrases <- textmodel_wordfish(
  dfm_phrases, dir = direction)
cor(wf_keywords$theta, wf_phrases$theta,
  method = "spearman")
# [1] 0.4637363

# Lab section: keyword-phrases-fit / block 2
word_comparison <- subset(word_parameters,
  model == "POS + TextRank")
word_comparison$model <- "TextRank words"
phrase_comparison <- data.frame(
  model = "TextRank phrases (2-5 words)",
  term = wf_phrases$features, beta = wf_phrases$beta,
  psi = wf_phrases$psi,
  frequency = as.numeric(colSums(dfm_phrases)),
  documents = as.numeric(docfreq(dfm_phrases)))

# Lab section: keyword-phrases-support / block 1
feature_comparison <- rbind(
  word_comparison, phrase_comparison)
feature_comparison$model <- factor(
  feature_comparison$model, levels = c(
    "TextRank words", "TextRank phrases (2-5 words)"))
feature_comparison$label <- gsub(
  "_", " ", feature_comparison$term, fixed = TRUE)

# Lab section: keyword-phrases-support / block 2
word_support <- subset(word_comparison,
  frequency >= 20 & documents >= 3)
phrase_support <- subset(phrase_comparison,
  frequency >= 20 & documents >= 3)
nrow(phrase_support)
# [1] 7

# Lab section: keyword-phrases-labels / block 1
comparison_labels <- rbind(
  head(word_support[order(word_support$beta), ], 2),
  head(word_support[order(-word_support$beta), ], 2),
  head(word_support[order(-word_support$frequency), ], 2),
  phrase_support)
comparison_labels <- unique(comparison_labels)
comparison_labels$label <- gsub(
  "_", " ", comparison_labels$term, fixed = TRUE)
comparison_labels$model <- factor(
  comparison_labels$model,
  levels = levels(feature_comparison$model))
nrow(comparison_labels)
# [1] 13

# Lab section: keyword-phrases-plot / block 1
phrase_feature_plot <- ggplot(feature_comparison,
  aes(beta, psi)) +
  geom_point(colour = "grey55", alpha = .25, size = 1) +
  geom_point(data = comparison_labels,
    colour = "#0271bb", size = 1.9) +
  ggrepel::geom_text_repel(data = comparison_labels,
    aes(label = label), colour = "#0271bb", size = 5.1,
    seed = 71914, max.overlaps = Inf) +
  facet_wrap(~ model, nrow = 1, scales = "fixed") +
  labs(x = "Wordfish beta (discrimination)",
    y = "Wordfish psi (baseline usage parameter)") +
  theme_minimal(base_size = 17) +
  theme(strip.text = element_text(
    face = "bold", size = 17))

# Lab section: keyword-phrases-save / block 1
print(phrase_feature_plot)
ggsave("output/textrank-phrase-comparison.png",
  phrase_feature_plot, width = 12.8, height = 5.4,
  dpi = 180)
