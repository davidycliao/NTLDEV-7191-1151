# W14: complete Lab workflow for the four lecture cases
# Open W14_lab.Rproj and run these blocks in order.
# The lecture explains flows and final exhibits; this file contains the code.
# Saved POS labels, NER review and matched vector tables are inputs.

# ---- Lab: Prepare R and open the supplied project / block 1 ----
packages <- c("quanteda", "quanteda.textmodels",
  "quanteda.textplots", "textrank", "ggplot2",
  "ggrepel", "quanteda.textstats",
  "conText")
missing <- setdiff(packages,
  rownames(installed.packages()))
if (length(missing) > 0)
  install.packages(missing,
    repos = "https://cloud.r-project.org")

# ---- Lab: Prepare R and open the supplied project / block 2 ----
# Open W14_lab.Rproj in RStudio or Positron.
getwd()
stopifnot(file.exists("W14_lab.Rproj"),
  file.exists("lab/data/irish_budget2010.csv"))

# ---- Lab: Load the tools and read the speeches / block 1 ----
library(quanteda)
library(quanteda.textmodels)
library(quanteda.textplots)
library(textrank)
library(ggplot2)
library(ggrepel)
quanteda_options(threads = 1)

# ---- Lab: Load the tools and read the speeches / block 2 ----
speeches <- read.csv(
  "lab/data/irish_budget2010.csv",
  stringsAsFactors = FALSE)
nrow(speeches)
# [1] 14

# ---- Lab: Reproduce the original Week 8 model / block 1 ----
original_tokens <- tokens(speeches$text,
  remove_punct = TRUE, remove_symbols = TRUE,
  remove_numbers = TRUE)
original_tokens <- tokens_tolower(original_tokens)
dfm_original <- dfm(original_tokens)
docnames(dfm_original) <- speeches$doc_id

# ---- Lab: Reproduce the original Week 8 model / block 2 ----
direction <- match(c("ie_02", "ie_01"),
  speeches$doc_id)
set.seed(7197)
wf_original <- textmodel_wordfish(
  dfm_original, dir = direction)
dim(dfm_original)
# [1] 14 4885

# ---- Lab: Choose content words with POS labels / block 1 ----
annotation <- read.csv(
  "lab/data/irish_budget2010_udpipe.csv",
  stringsAsFactors = FALSE)
annotation$term <- tolower(ifelse(
  is.na(annotation$lemma) |
    annotation$lemma %in% c("", "_"),
  annotation$token, annotation$lemma))

# ---- Lab: Choose content words with POS labels / block 2 ----
annotation$candidate <-
  annotation$upos %in% c("NOUN", "VERB", "ADJ") &
  !annotation$term %in% stopwords("en") &
  grepl("[[:alpha:]]", annotation$term)

# ---- Lab: Use TextRank to select one vocabulary / block 1 ----
sentence_id <- interaction(annotation$doc_id,
  annotation$paragraph_id, annotation$sentence_id,
  drop = TRUE)
words <- unlist(lapply(split(annotation$term,
  sentence_id), c, NA_character_), use.names = FALSE)
relevant <- unlist(lapply(split(annotation$candidate,
  sentence_id), c, FALSE), use.names = FALSE)

# ---- Lab: Use TextRank to select one vocabulary / block 2 ----
textrank_result <- textrank_keywords(
  words, relevant = relevant)
head(textrank_result$terms, 8)
# [1] "tax" "public" "people" "new"
# [5] "economic" "service" "welfare" "budget"
length(textrank_result$terms)
# [1] 705

# ---- Lab: Read the TextRank result / block 1 ----
str(textrank_result, max.level = 1)
# List of 4
#  $ terms : chr [1:705] "tax" "public" "people" ...
#  $ pagerank : List of 3
#  $ keywords : data.frame, 2836 rows, 3 columns
#  $ keywords_by_ngram : data.frame,
#    3362 rows, 3 columns
# Class: "textrank_keywords"

# ---- Lab: Read the TextRank result / block 2 ----
head(subset(textrank_result$keywords_by_ngram,
  ngram == 2), 3)
#            keyword ngram freq
# 706 public-service     2   73
# 707 social-welfare     2   71
# 708  child-benefit     2   43

# ---- Lab: Turn the selected words into raw counts / block 1 ----
candidate_rows <- subset(annotation, candidate)
speech_terms <- split(candidate_rows$term,
  factor(candidate_rows$doc_id,
    levels = speeches$doc_id))
dfm_pos <- dfm(as.tokens(speech_terms))

# ---- Lab: Turn the selected words into raw counts / block 2 ----
dfm_keywords <- dfm_select(dfm_pos,
  pattern = textrank_result$terms, valuetype = "fixed")
dfm_pos <- dfm_trim(dfm_pos, min_docfreq = 2)
dfm_keywords <- dfm_trim(dfm_keywords,
  min_docfreq = 2)
dim(dfm_keywords)
# [1] 14 586

# ---- Lab: Fit Wordfish and draw the positions / block 1 ----
direction <- match(c("ie_02", "ie_01"),
  speeches$doc_id)
set.seed(71914)
wf_pos <- textmodel_wordfish(dfm_pos, dir = direction)
set.seed(71914)
wf_keywords <- textmodel_wordfish(
  dfm_keywords, dir = direction)

# ---- Lab: Fit Wordfish and draw the positions / block 2 ----
keyword_plot <- textplot_scale1d(wf_keywords,
  doclabels = paste(speeches$speaker,
    speeches$party, sep = " · "))
print(keyword_plot)

# ---- Lab: Build one table for the three rankings / block 1 ----
speaker_labels <- paste(speeches$speaker,
  speeches$party, sep = " · ")
model_order <- c("Original W8", "POS filter",
  "POS + TextRank")
rank_data <- data.frame(
  speaker = rep(speaker_labels, 3),
  model = rep(model_order, each = nrow(speeches)),
  rank = c(rank(wf_original$theta),
    rank(wf_pos$theta), rank(wf_keywords$theta)))

# ---- Lab: Build one table for the three rankings / block 2 ----
rank_data$speaker <- factor(rank_data$speaker,
  levels = speaker_labels[order(wf_original$theta)])
rank_data$model <- factor(rank_data$model,
  levels = model_order)
rank_matrix <- cbind(Original = rank(wf_original$theta),
  POS = rank(wf_pos$theta),
  TextRank = rank(wf_keywords$theta))
round(cor(rank_matrix, method = "spearman"), 3)

# ---- Lab: Draw and save the ranking comparison / block 1 ----
rank_plot <- ggplot(rank_data, aes(rank, speaker)) +
  geom_point(size = 3, colour = "#0271bb") +
  facet_wrap(~ model, nrow = 1) +
  scale_x_continuous(breaks = c(1, 4, 7, 10, 14),
    limits = c(0.5, 14.5)) +
  labs(x = "Rank within each model", y = NULL) +
  theme_minimal(base_size = 16)
print(rank_plot)

# ---- Lab: Draw and save the ranking comparison / block 2 ----
dir.create("output", showWarnings = FALSE)
ggsave("output/wordfish-ranks.png", rank_plot,
  width = 12.8, height = 7.3, dpi = 180)
write.csv(rank_data,
  "output/wordfish-ranks.csv", row.names = FALSE)

# ---- Lab: Read word parameters from each fitted model / block 1 ----
original_words <- data.frame(
  model = "Original W8", term = wf_original$features,
  coef(wf_original, margin = "features"))
pos_words <- data.frame(
  model = "POS filter", term = wf_pos$features,
  coef(wf_pos, margin = "features"))

# ---- Lab: Read word parameters from each fitted model / block 2 ----
keyword_words <- data.frame(
  model = "POS + TextRank", term = wf_keywords$features,
  coef(wf_keywords, margin = "features"))
word_parameters <- rbind(
  original_words, pos_words, keyword_words)
word_parameters$model <- factor(
  word_parameters$model, levels = model_order)
nrow(word_parameters)
# [1] 7031

# ---- Lab: Select supported word examples for labels / block 1 ----
word_parameters$frequency <- c(
  colSums(dfm_original), colSums(dfm_pos),
  colSums(dfm_keywords))
word_parameters$documents <- c(
  docfreq(dfm_original), docfreq(dfm_pos),
  docfreq(dfm_keywords))
label_candidates <- subset(word_parameters,
  frequency >= 20 & documents >= 3)

# ---- Lab: Select supported word examples for labels / block 1 ----
label_candidates <- label_candidates[
  order(label_candidates$model, label_candidates$beta), ]
label_candidates$within_model <- ave(
  label_candidates$beta, label_candidates$model,
  FUN = seq_along)
label_candidates$model_n <- ave(
  label_candidates$beta, label_candidates$model,
  FUN = length)

# ---- Lab: Draw the same word examples in three panels / block 1 ----
interpretation_words <- subset(label_candidates,
  within_model <= 2 | within_model > model_n - 2)
interpretation_words <- unique(rbind(
  interpretation_words[names(word_parameters)],
  subset(word_parameters,
    term %in% c("tax", "government"))))

# ---- Lab: Draw the same word examples in three panels / block 2 ----
interpretation_plot <- ggplot(
  word_parameters, aes(beta, psi)) +
  geom_point(colour = "grey55", alpha = .2, size = .8) +
  geom_point(data = interpretation_words,
    colour = "#0271bb", size = 1.6) +
  geom_text_repel(data = interpretation_words,
    aes(label = term), colour = "#0271bb", size = 5,
    seed = 71914, max.overlaps = Inf) +
  facet_wrap(~ model, nrow = 1, scales = "fixed")

# ---- Lab: Print and save our word comparison / block 1 ----
interpretation_plot <- interpretation_plot +
  labs(x = "Wordfish beta (discrimination)",
    y = "Wordfish psi (baseline usage parameter)") +
  theme_minimal(base_size = 16)
print(interpretation_plot)
ggsave("output/wordfish-words.png",
  interpretation_plot, width = 15, height = 6.2,
  dpi = 180)

# ---- Lab: Print and save our word comparison / block 2 ----
interpretation_words[c(
  "model", "term", "frequency", "documents")]
stopifnot(nrow(word_parameters) == 7031,
  nrow(interpretation_words) == 18)
write.csv(word_parameters,
  "output/wordfish-words.csv", row.names = FALSE)

# ---- Lab: Select TextRank phrases of two to five words / block 1 ----
textrank_phrases <- textrank_keywords(words,
  relevant = relevant, sep = "_")
phrase_vocabulary <- subset(
  textrank_phrases$keywords_by_ngram,
  ngram >= 2)$keyword
length(phrase_vocabulary)
# [1] 2657

# ---- Lab: Select TextRank phrases of two to five words / block 2 ----
phrase_words <- ifelse(annotation$candidate &
  annotation$term %in% textrank_result$terms,
  annotation$term, "__gap__")
phrase_tokens <- as.tokens(
  split(phrase_words, sentence_id))
phrase_tokens <- tokens_remove(phrase_tokens,
  "__gap__", valuetype = "fixed", padding = TRUE)

# ---- Lab: Count phrases in the original speeches / block 1 ----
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

# ---- Lab: Fit a separate phrase-count Wordfish model / block 1 ----
set.seed(71914)
wf_phrases <- textmodel_wordfish(
  dfm_phrases, dir = direction)
cor(wf_keywords$theta, wf_phrases$theta,
  method = "spearman")
# [1] 0.4637363

# ---- Lab: Fit a separate phrase-count Wordfish model / block 2 ----
word_comparison <- subset(word_parameters,
  model == "POS + TextRank")
word_comparison$model <- "TextRank words"
phrase_comparison <- data.frame(
  model = "TextRank phrases (2-5 words)",
  term = wf_phrases$features, beta = wf_phrases$beta,
  psi = wf_phrases$psi,
  frequency = as.numeric(colSums(dfm_phrases)),
  documents = as.numeric(docfreq(dfm_phrases)))

# ---- Lab: Keep feature counts beside the parameters / block 1 ----
feature_comparison <- rbind(
  word_comparison, phrase_comparison)
feature_comparison$model <- factor(
  feature_comparison$model, levels = c(
    "TextRank words", "TextRank phrases (2-5 words)"))
feature_comparison$label <- gsub(
  "_", " ", feature_comparison$term, fixed = TRUE)

# ---- Lab: Keep feature counts beside the parameters / block 2 ----
word_support <- subset(word_comparison,
  frequency >= 20 & documents >= 3)
phrase_support <- subset(phrase_comparison,
  frequency >= 20 & documents >= 3)
nrow(phrase_support)
# [1] 7

# ---- Lab: Label common phrases and word examples / block 1 ----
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

# ---- Lab: Draw the word–phrase comparison / block 1 ----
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

# ---- Lab: Display and save our comparison / block 1 ----
print(phrase_feature_plot)
ggsave("output/textrank-phrase-comparison.png",
  phrase_feature_plot, width = 12.8, height = 5.4,
  dpi = 180)

# ---- Lab: Read the comments and their reference labels / block 1 ----
library(quanteda)
library(quanteda.textstats)
library(ggplot2)
hate_data <- read.csv(
  "lab/data/taiwan-hate/reference.csv")
hate_segments <- read.csv(
  "lab/data/taiwan-hate/tokens.csv")
table(hate_data$label)

# ---- Lab: Read the comments and their reference labels / block 2 ----
stopifnot(!anyDuplicated(hate_data$doc_id),
  setequal(hate_data$doc_id, hate_segments$doc_id))
hate_data$tokens <- hate_segments$tokens[
  match(hate_data$doc_id, hate_segments$doc_id)]
hate_data$group <- factor(hate_data$label,
  levels = c("NonHateSpeech", "HateSpeech"))
head(hate_data[c("doc_id", "label", "tokens")], 2)

# ---- Lab: Count the prepared Chinese words / block 1 ----
hate_words <- strsplit(hate_data$tokens,
  " ", fixed = TRUE)
names(hate_words) <- hate_data$doc_id
hate_tokens <- as.tokens(hate_words)
hate_counts <- dfm(hate_tokens)
dim(hate_counts)

# ---- Lab: Count the prepared Chinese words / block 2 ----
hate_group_counts <- dfm_group(hate_counts,
  groups = hate_data$group)
hate_token_n <- ntoken(hate_group_counts)
hate_comment_n <- table(hate_data$group)
print(hate_comment_n)
print(hate_token_n)
# Non-hate: 31,168 words; hate: 5,823 words

# ---- Lab: Find words that distinguish the groups / block 1 ----
hate_keyness <- textstat_keyness(
  hate_group_counts,
  target = which(docnames(hate_group_counts) ==
    "HateSpeech"), measure = "lr")
hate_keyness$p <- NULL
head(hate_keyness[c("feature", "G2")])

# ---- Lab: Find words that distinguish the groups / block 2 ----
hate_keyness$hate_per_1000 <-
  1000 * hate_keyness$n_target /
  hate_token_n["HateSpeech"]
hate_keyness$nonhate_per_1000 <-
  1000 * hate_keyness$n_reference /
  hate_token_n["NonHateSpeech"]
hate_keyness$comment_support <- as.integer(
  docfreq(hate_counts)[hate_keyness$feature])

# ---- Lab: Choose words for a readable comparison / block 1 ----
hate_display_stopwords <- c(
  "這個", "那個", "一個", "這些", "那些", "什麼",
  "怎麼", "就是", "還是", "也是", "但是", "因為",
  "所以", "可以", "已經", "自己", "真的", "現在",
  "這樣", "那樣", "知道", "覺得", "一樣", "如果",
  "應該", "這種")
hate_keyness_display <- subset(hate_keyness,
  !feature %in% hate_display_stopwords &
  comment_support >= 10 &
  grepl("^[\\p{Han}]{2,}$", feature, perl = TRUE))

# ---- Lab: Choose words for a readable comparison / block 1 ----
hate_keyness_display <- hate_keyness_display[
  order(-hate_keyness_display$G2), ]
hate_keyness_top <- rbind(
  head(subset(hate_keyness_display, G2 > 0), 6),
  tail(subset(hate_keyness_display, G2 < 0), 6))
hate_keyness_top$feature <- factor(
  hate_keyness_top$feature,
  levels = hate_keyness_top$feature[
    order(hate_keyness_top$G2)])

# ---- Lab: Draw the keyness comparison / block 1 ----
hate_keyness_top$label_group <- ifelse(
  hate_keyness_top$G2 > 0,
  "Hate reference", "Non-hate reference")
hate_colours <- c("Non-hate reference" = "#307a9b",
                  "Hate reference" = "#b65335")
hate_keyness_plot <- ggplot(hate_keyness_top,
  aes(G2, feature, fill = label_group)) +
  geom_col(width = 0.74) +
  geom_vline(xintercept = 0, colour = "#55616a")

# ---- Lab: Draw the keyness comparison / block 1 ----
hate_keyness_plot <- hate_keyness_plot +
  scale_fill_manual(values = hate_colours,
    breaks = names(hate_colours)) +
  labs(x = "Signed log-likelihood keyness",
       y = NULL, fill = NULL) +
  theme_minimal(base_size = 18) +
  theme(legend.position = "top",
    panel.grid.major.y = element_blank())
print(hate_keyness_plot)
dir.create("output", showWarnings = FALSE)
ggsave("output/hate-keyness.png",
  hate_keyness_plot, width = 12.6, height = 4.5,
  device = grDevices::png, type = "cairo")

# ---- Lab: Find comments containing the same word / block 1 ----
hate_binary <- dfm_weight(hate_counts,
  scheme = "boolean")
hate_has_taiwan <-
  as.numeric(hate_binary[, "台灣"]) > 0
hate_taiwan_n <- table(
  hate_data$group[hate_has_taiwan])
print(hate_taiwan_n)
# NonHateSpeech: 195; HateSpeech: 26

# ---- Lab: Find comments containing the same word / block 2 ----
hate_taiwan_counts <- dfm_group(
  hate_binary[hate_has_taiwan, ],
  groups = hate_data$group[hate_has_taiwan])
hate_taiwan_rates <-
  100 * as.matrix(hate_taiwan_counts) /
  as.numeric(hate_taiwan_n[
    docnames(hate_taiwan_counts)])
hate_taiwan_rates[, c("國家", "支持", "主權")]

# ---- Lab: Keep the neighbour counts beside their rates / block 1 ----
hate_cooccurrence <- data.frame(
  feature = featnames(hate_counts),
  nonhate_pair_comments = as.numeric(
    hate_taiwan_counts["NonHateSpeech", ]),
  hate_pair_comments = as.numeric(
    hate_taiwan_counts["HateSpeech", ]))
hate_cooccurrence$nonhate_pct <- as.numeric(
  hate_taiwan_rates["NonHateSpeech", ])
hate_cooccurrence$hate_pct <- as.numeric(
  hate_taiwan_rates["HateSpeech", ])

# ---- Lab: Keep the neighbour counts beside their rates / block 2 ----
hate_cooccurrence$difference_pp <-
  hate_cooccurrence$hate_pct -
  hate_cooccurrence$nonhate_pct
hate_cooccurrence$pooled_pair_comments <-
  hate_cooccurrence$nonhate_pair_comments +
  hate_cooccurrence$hate_pair_comments
hate_cooccurrence$comment_support <- as.integer(
  docfreq(hate_counts)[hate_cooccurrence$feature])

# ---- Lab: Use one neighbour list for both groups / block 1 ----
hate_context_candidates <- subset(hate_cooccurrence,
  feature != "台灣" &
  !feature %in% hate_display_stopwords &
  grepl("^[\\p{Han}]{2,}$", feature, perl = TRUE) &
  comment_support >= 3 & pooled_pair_comments >= 10)
hate_context_candidates <- hate_context_candidates[
  order(hate_context_candidates$difference_pp,
    hate_context_candidates$feature), ]

# ---- Lab: Use one neighbour list for both groups / block 1 ----
hate_context_selected <- rbind(
  head(subset(hate_context_candidates,
    difference_pp < 0), 6),
  tail(subset(hate_context_candidates,
    difference_pp > 0), 6))
hate_context_selected$feature <- factor(
  hate_context_selected$feature,
  levels = hate_context_selected$feature)

# ---- Lab: Draw matching neighbours on one axis / block 1 ----
hate_context_long <- rbind(
  data.frame(feature = hate_context_selected$feature,
    label_group = "Non-hate reference",
    pct = hate_context_selected$nonhate_pct),
  data.frame(feature = hate_context_selected$feature,
    label_group = "Hate reference",
    pct = hate_context_selected$hate_pct))

# ---- Lab: Draw matching neighbours on one axis / block 1 ----
hate_context_plot <- ggplot(hate_context_long,
  aes(pct, feature, colour = label_group)) +
  geom_line(aes(group = feature), colour = "#c7cdd2") +
  geom_point(size = 4) +
  scale_colour_manual(values = hate_colours,
    breaks = names(hate_colours)) +
  labs(x = "Taiwan-comments with neighbour (%)",
       y = NULL, colour = NULL) +
  theme_minimal(base_size = 18) +
  theme(legend.position = "top")
print(hate_context_plot)

# ---- Lab: Save the figure and return to the comments / block 1 ----
ggsave("output/hate-cooccurrence.png",
  hate_context_plot, width = 12.6, height = 4.5,
  device = grDevices::png, type = "cairo")
hate_kwic <- kwic(hate_tokens, pattern = "台灣",
  window = 10, valuetype = "fixed")
head(hate_kwic, 6)

# ---- Lab: Save the figure and return to the comments / block 2 ----
hate_examples <- subset(hate_data,
  doc_id %in% c("lexicon_0432", "lexicon_0514"))
hate_examples[c("doc_id", "source", "label", "text")]

# ---- Lab: Read and review the predicted person names / block 1 ----
ner_spans <- read.csv(
  "lab/results/people-ner-all-spans.csv")
ner_people <- subset(ner_spans, tag == "PER")
nrow(ner_people)
# [1] 232

# ---- Lab: Read and review the predicted person names / block 2 ----
alias_review <- read.csv(
  "lab/results/people-alias-review.csv")
stopifnot(!anyDuplicated(alias_review$entity))
subset(alias_review,
  entity %in% c("Ahern", "Bertie Ahern"))[
  c("entity", "person_id", "decision")]

# ---- Lab: Join the review and count one person / block 1 ----
reviewed_mentions <- merge(
  ner_people, alias_review, by = "entity",
  all.x = TRUE, sort = FALSE)
ahern <- subset(reviewed_mentions,
  decision == "include" &
  person_id == "bertie_ahern")

# ---- Lab: Join the review and count one person / block 2 ----
as.data.frame(table(ahern$entity))
#           Var1 Freq
#          Ahern    1
#   Bertie Ahern    4
nrow(ahern)
# [1] 5

# ---- Lab: Count the predicted location names / block 1 ----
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

# ---- Lab: Count the predicted location names / block 1 ----
location_counts <- as.data.frame(
  table(ner_locations$entity))
names(location_counts) <- c("location", "mentions")
location_counts$location <- as.character(
  location_counts$location)
location_counts <- location_counts[
  order(-location_counts$mentions,
        location_counts$location), ]
head(location_counts, 10)

# ---- Lab: Separate mentions from sentence coverage / block 1 ----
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

# ---- Lab: Separate mentions from sentence coverage / block 1 ----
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

# ---- Lab: Plot locations and keep their source sentences / block 1 ----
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

# ---- Lab: Plot locations and keep their source sentences / block 1 ----
dir.create("output", showWarnings = FALSE)
ggsave("output/location-mentions.png",
  location_plot, width = 10, height = 4.8)
location_examples <- subset(ner_locations,
  doc_id %in% c("ie_01_p20_s52", "ie_03_p4_s23",
                "ie_08_p10_s80") &
  entity %in% c("Ireland", "Sainsburys", "Lisbon"))
location_examples[
  c("doc_id", "entity", "score", "text_id")]

# ---- Lab: Compare predicted names in Taiwan comments / block 1 ----
library(ggplot2)

# HN01. Read every reference comment and the saved, actually predicted spans.
hate_ner_comments <- read.csv("lab/data/taiwan-hate/reference.csv",
  stringsAsFactors = FALSE)
hate_ner_spans <- read.csv("lab/results/hate-ner-spans.csv",
  stringsAsFactors = FALSE)
stopifnot(!anyDuplicated(hate_ner_comments$doc_id), nrow(hate_ner_comments) == 1968,
  all(hate_ner_spans$doc_id %in% hate_ner_comments$doc_id))
hate_ner_comments$group <- factor(hate_ner_comments$label,
  levels = c("NonHateSpeech", "HateSpeech"))
hate_ner_denominators <- data.frame(group = levels(hate_ner_comments$group),
  denominator = as.integer(table(hate_ner_comments$group)))
print(hate_ner_denominators, row.names = FALSE)
print(head(hate_ner_spans, 6), row.names = FALSE)

# HN02. Keep raw model tags and exact written forms; select six name categories.
hate_ner_spans$group <- as.character(hate_ner_comments$group[
  match(hate_ner_spans$doc_id, hate_ner_comments$doc_id)])
hate_ner_span_text <- hate_ner_comments$text[match(hate_ner_spans$doc_id, hate_ner_comments$doc_id)]
stopifnot(all(substring(hate_ner_span_text, hate_ner_spans$start + 1,
  hate_ner_spans$end) == hate_ner_spans$entity))
hate_ner_focus_tags <- c("PERSON", "ORG", "GPE", "LOC", "NORP", "FAC")
hate_ner_focus <- subset(hate_ner_spans, tag %in% hate_ner_focus_tags)
hate_ner_mentions <- unique(hate_ner_focus[c("doc_id", "entity", "group")])
print(table(hate_ner_focus$tag))
# Repetition of a name within a comment counts once in the name-rate analysis.
# 台灣 and 臺灣 remain different strings. NORP is not merged with PERSON or ORG.

# HN03. Count distinct comments, then include both groups for every name.
hate_ner_support <- aggregate(doc_id ~ entity, hate_ner_mentions, length)
names(hate_ner_support)[2] <- "pooled_comments"
hate_ner_support <- hate_ner_support[order(-hate_ner_support$pooled_comments,
  hate_ner_support$entity), ]
hate_ner_counts <- aggregate(doc_id ~ entity + group, hate_ner_mentions, length)
names(hate_ner_counts)[3] <- "comments"
hate_ner_rates <- merge(expand.grid(entity = hate_ner_support$entity,
  group = hate_ner_denominators$group, stringsAsFactors = FALSE),
  hate_ner_counts, by = c("entity", "group"), all.x = TRUE)
hate_ner_rates$comments[is.na(hate_ner_rates$comments)] <- 0L
hate_ner_rates <- merge(hate_ner_rates, hate_ner_denominators, by = "group")
hate_ner_rates$pct <- 100 * hate_ner_rates$comments / hate_ner_rates$denominator
hate_ner_rates <- merge(hate_ner_rates, hate_ner_support, by = "entity")
# Denominators include zero-NER comments: all 1,759 and 209 reference comments.

# HN04. One shared list: the eight most common names across both groups.
hate_ner_selected <- head(hate_ner_support$entity, 8)
hate_ner_display <- subset(hate_ner_rates, entity %in% hate_ner_selected)
hate_ner_display <- hate_ner_display[order(match(hate_ner_display$entity, hate_ner_selected),
  match(hate_ner_display$group, hate_ner_denominators$group)), ]
print(hate_ner_support[1:8, ], row.names = FALSE)
print(hate_ner_display, row.names = FALSE)
# Selection uses pooled distinct-comment support, never the largest group gaps.
# These names are model proposals. A mention does not identify an attacked target.

# HN05. Plot the percentage of all comments mentioning each exact name.
hate_ner_display$entity <- factor(hate_ner_display$entity,
  levels = rev(hate_ner_selected))
hate_ner_display$group <- factor(hate_ner_display$group,
  levels = hate_ner_denominators$group)
hate_ner_pairs <- reshape(hate_ner_display[c("entity", "group", "pct")],
  idvar = "entity", timevar = "group", direction = "wide")
hate_ner_colours <- c(NonHateSpeech = "#307a9b", HateSpeech = "#b65335")
hate_ner_plot <- ggplot(hate_ner_display, aes(pct, entity, colour = group)) +
  geom_segment(data = hate_ner_pairs, aes(x = pct.NonHateSpeech,
    xend = pct.HateSpeech, y = entity, yend = entity),
    inherit.aes = FALSE, colour = "grey78", linewidth = .7) +
  geom_point(size = 3.3) +
  geom_text(data = subset(hate_ner_display, group == "NonHateSpeech"),
    aes(label = comments), vjust = 1.65, size = 4.2, show.legend = FALSE) +
  geom_text(data = subset(hate_ner_display, group == "HateSpeech"),
    aes(label = comments), vjust = -.8, size = 4.2, show.legend = FALSE) +
  scale_colour_manual(values = hate_ner_colours,
    breaks = c("NonHateSpeech", "HateSpeech"),
    labels = c("Non-hate reference (n = 1,759)", "Hate reference (n = 209)")) +
  scale_x_continuous(limits = c(0, NA),
    expand = expansion(mult = c(.02, .08))) +
  labs(x = "Reference comments containing the predicted string (%)",
    y = NULL, colour = NULL,
    caption = "Numbers show distinct comments. Shared top eight by pooled support; predicted strings require source review.") +
  theme_minimal(base_size = 18) +
  theme(legend.position = "top", panel.grid.minor = element_blank(),
    panel.grid.major.y = element_line(colour = "grey92"),
    plot.caption = element_text(size = 11, hjust = 0),
    plot.margin = margin(10, 18, 10, 12))
print(hate_ner_plot)
dir.create("output", showWarnings = FALSE)
ggsave("output/hate-ner-entity-rates.png", hate_ner_plot,
  device = grDevices::png, type = "cairo",
  width = 12.8, height = 5.8, dpi = 180)

# HN06. Check coverage and length before interpreting group differences.
hate_ner_comments$comments <- 1L
hate_ner_comments$any_ner_comments <- as.integer(
  hate_ner_comments$doc_id %in% hate_ner_spans$doc_id)
hate_ner_comments$focus_ner_comments <- as.integer(
  hate_ner_comments$doc_id %in% hate_ner_focus$doc_id)
hate_ner_comments$characters <- nchar(hate_ner_comments$text, type = "chars")
hate_ner_coverage <- aggregate(cbind(comments, any_ner_comments,
  focus_ner_comments, characters) ~ group, hate_ner_comments, sum)
hate_ner_coverage$any_ner_pct <- 100 * hate_ner_coverage$any_ner_comments /
  hate_ner_coverage$comments
hate_ner_coverage$focus_ner_pct <- 100 * hate_ner_coverage$focus_ner_comments /
  hate_ner_coverage$comments
hate_ner_coverage$mean_characters <- hate_ner_coverage$characters / hate_ner_coverage$comments
print(hate_ner_coverage, row.names = FALSE)
# Length is measured in original characters, not segmented word tokens.
# The original sampling channel is also kept distinct from the human label.
hate_ner_source_coverage <- aggregate(cbind(comments, any_ner_comments,
  focus_ner_comments, characters) ~ source + group, hate_ner_comments, sum)
hate_ner_source_coverage$any_ner_pct <- 100 * hate_ner_source_coverage$any_ner_comments /
  hate_ner_source_coverage$comments
hate_ner_source_coverage$focus_ner_pct <- 100 * hate_ner_source_coverage$focus_ner_comments /
  hate_ner_source_coverage$comments
hate_ner_source_coverage$mean_characters <- hate_ner_source_coverage$characters /
  hate_ner_source_coverage$comments
print(hate_ner_source_coverage, row.names = FALSE)

# Different tables answer different questions: span occurrences versus comments.
hate_ner_tag_counts <- aggregate(doc_id ~ tag + group, hate_ner_spans, length)
names(hate_ner_tag_counts)[3] <- "spans"
hate_ner_tag_pairs <- aggregate(doc_id ~ tag + group,
  unique(hate_ner_spans[c("doc_id", "entity", "tag", "group")]), length)
names(hate_ner_tag_pairs)[3] <- "comment_entity_pairs"
hate_ner_tag_comments <- aggregate(doc_id ~ tag + group,
  unique(hate_ner_spans[c("doc_id", "tag", "group")]), length)
names(hate_ner_tag_comments)[3] <- "comments_with_tag"
hate_ner_tag_counts <- merge(hate_ner_tag_counts, hate_ner_tag_pairs, by = c("tag", "group"))
hate_ner_tag_counts <- merge(hate_ner_tag_counts, hate_ner_tag_comments, by = c("tag", "group"))
hate_ner_tag_counts$focus_tag <- hate_ner_tag_counts$tag %in% hate_ner_focus_tags
print(subset(hate_ner_tag_counts, focus_tag), row.names = FALSE)

# HN07. Read the actual predicted spans in the two original source comments.
hate_ner_example_comments <- subset(hate_ner_comments,
  doc_id %in% c("lexicon_0432", "lexicon_0514"),
  select = c("doc_id", "text", "label", "source"))
hate_ner_examples <- merge(hate_ner_example_comments,
  hate_ner_spans[c("doc_id", "entity", "tag", "start", "end")],
  by = "doc_id", all.x = TRUE, sort = FALSE)
hate_ner_examples <- hate_ner_examples[order(hate_ner_examples$doc_id, hate_ner_examples$start), ]
print(hate_ner_examples, row.names = FALSE)
# Offsets use Python conventions: zero-based start and exclusive end.
# The same name can occur in an ordinary description or in an exclusionary claim.

# ---- Lab: Open the supplied Congressional Record sample / block 1 ----
library(quanteda)
library(conText)
library(ggplot2)
quanteda_options(threads = 1)
congress <- read.csv(
  "lab/data/immigration/congress-sample.csv")
nrow(congress)
table(congress$party, congress$gender)
# [1] 400
#    
#       F   M
#   D 100 100
#   R 100 100

# ---- Lab: Read the vectors prepared through flaiR / block 1 ----
fasttext <- as.matrix(read.csv(
  "lab/data/immigration/fasttext-subset.csv",
  row.names = 1, check.names = FALSE))
ft_transform <- as.matrix(read.csv(
  "lab/data/immigration/fasttext-transform.csv",
  row.names = 1, check.names = FALSE))
dim(fasttext)
dim(ft_transform)
# [1] 500 300
# [1] 300 300

# ---- Lab: Keep word positions when preparing contexts / block 1 ----
cr <- corpus(congress, docid_field = "doc_id",
  text_field = "text")
toks <- tokens(cr, remove_punct = TRUE,
  remove_symbols = TRUE, remove_numbers = TRUE)
toks <- tokens_tolower(toks)
toks_clean <- tokens_remove(toks,
  stopwords("en"), padding = TRUE)
head(as.list(toks_clean)[[1]], 12)
# First six printed tokens (excerpt):
# "president" "rise" "today"
# "honor" "one" "great"

# ---- Lab: Keep word positions when preparing contexts / block 2 ----
feats <- featnames(dfm_trim(dfm(toks_clean),
  min_termfreq = 5))
toks_clean <- tokens_select(toks_clean,
  pattern = feats, padding = TRUE)
length(feats)
# [1] 3694

# ---- Lab: Turn each immigration window into a vector / block 1 ----
immig_toks <- tokens_context(toks_clean,
  pattern = "immigration", window = 6L,
  valuetype = "fixed")
immig_dfm <- dfm(immig_toks)
immig_dem <- dem(immig_dfm, pre_trained = fasttext,
  transform = TRUE, transform_matrix = ft_transform,
  verbose = FALSE)
dim(immig_dem)
head(immig_dem@docvars[c("party", "gender")], 3)
# 924 instances of "immigration" found.
# [1] 924 300
#   party gender
# 1     D      F
# 2     D      F
# 3     D      F

# ---- Lab: Regress immigration contexts on party and gender / block 1 ----
set.seed(71914)
immig_fit <- conText(immigration ~ party + gender,
  data = toks_clean, pre_trained = fasttext,
  transform = TRUE, transform_matrix = ft_transform,
  window = 6L, valuetype = "fixed",
  jackknife = FALSE, permute = FALSE,
  verbose = FALSE)
rownames(immig_fit)
# [1] "(Intercept)" "party_R"     "gender_M"
