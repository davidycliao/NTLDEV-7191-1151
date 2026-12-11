# W14: exact code shown in the student slides
# Open W14_lab.Rproj and run these blocks in order.
# Saved POS labels, NER review, vectors and shuffled scores are inputs.

# ---- Slide 3: Prepare R and open the supplied project / block 1 ----
packages <- c("quanteda", "quanteda.textmodels",
  "quanteda.textplots", "textrank", "ggplot2",
  "ggrepel", "quanteda.textstats",
  "conText")
missing <- setdiff(packages,
  rownames(installed.packages()))
if (length(missing) > 0)
  install.packages(missing,
    repos = "https://cloud.r-project.org")

# ---- Slide 3: Prepare R and open the supplied project / block 2 ----
# Open W14_lab.Rproj in RStudio or Positron.
getwd()
stopifnot(file.exists("W14_lab.Rproj"),
  file.exists("lab/data/irish_budget2010.csv"))

# ---- Slide 4: Load the tools and read the speeches / block 1 ----
library(quanteda)
library(quanteda.textmodels)
library(quanteda.textplots)
library(textrank)
library(ggplot2)
library(ggrepel)
quanteda_options(threads = 1)

# ---- Slide 4: Load the tools and read the speeches / block 2 ----
speeches <- read.csv(
  "lab/data/irish_budget2010.csv",
  stringsAsFactors = FALSE)
nrow(speeches)
# [1] 14

# ---- Slide 6: Reproduce the original Week 8 model / block 1 ----
original_tokens <- tokens(speeches$text,
  remove_punct = TRUE, remove_symbols = TRUE,
  remove_numbers = TRUE)
original_tokens <- tokens_tolower(original_tokens)
dfm_original <- dfm(original_tokens)
docnames(dfm_original) <- speeches$doc_id

# ---- Slide 6: Reproduce the original Week 8 model / block 2 ----
direction <- match(c("ie_02", "ie_01"),
  speeches$doc_id)
set.seed(7197)
wf_original <- textmodel_wordfish(
  dfm_original, dir = direction)
dim(dfm_original)
# [1] 14 4885

# ---- Slide 7: Choose content words with POS labels / block 1 ----
annotation <- read.csv(
  "lab/data/irish_budget2010_udpipe.csv",
  stringsAsFactors = FALSE)
annotation$term <- tolower(ifelse(
  is.na(annotation$lemma) |
    annotation$lemma %in% c("", "_"),
  annotation$token, annotation$lemma))

# ---- Slide 7: Choose content words with POS labels / block 2 ----
annotation$candidate <-
  annotation$upos %in% c("NOUN", "VERB", "ADJ") &
  !annotation$term %in% stopwords("en") &
  grepl("[[:alpha:]]", annotation$term)

# ---- Slide 8: Use TextRank to select one vocabulary / block 1 ----
sentence_id <- interaction(annotation$doc_id,
  annotation$paragraph_id, annotation$sentence_id,
  drop = TRUE)
words <- unlist(lapply(split(annotation$term,
  sentence_id), c, NA_character_), use.names = FALSE)
relevant <- unlist(lapply(split(annotation$candidate,
  sentence_id), c, FALSE), use.names = FALSE)

# ---- Slide 8: Use TextRank to select one vocabulary / block 2 ----
textrank_result <- textrank_keywords(
  words, relevant = relevant)
head(textrank_result$terms, 8)
# [1] "tax" "public" "people" "new"
# [5] "economic" "service" "welfare" "budget"
length(textrank_result$terms)
# [1] 705

# ---- Slide 9: Read the TextRank result / block 1 ----
str(textrank_result, max.level = 1)
# List of 4
#  $ terms : chr [1:705] "tax" "public" "people" ...
#  $ pagerank : List of 3
#  $ keywords : data.frame, 2836 rows, 3 columns
#  $ keywords_by_ngram : data.frame,
#    3362 rows, 3 columns
# Class: "textrank_keywords"

# ---- Slide 9: Read the TextRank result / block 2 ----
head(subset(textrank_result$keywords_by_ngram,
  ngram == 2), 3)
#            keyword ngram freq
# 706 public-service     2   73
# 707 social-welfare     2   71
# 708  child-benefit     2   43

# ---- Slide 10: Turn the selected words into raw counts / block 1 ----
candidate_rows <- subset(annotation, candidate)
speech_terms <- split(candidate_rows$term,
  factor(candidate_rows$doc_id,
    levels = speeches$doc_id))
dfm_pos <- dfm(as.tokens(speech_terms))

# ---- Slide 10: Turn the selected words into raw counts / block 2 ----
dfm_keywords <- dfm_select(dfm_pos,
  pattern = textrank_result$terms, valuetype = "fixed")
dfm_pos <- dfm_trim(dfm_pos, min_docfreq = 2)
dfm_keywords <- dfm_trim(dfm_keywords,
  min_docfreq = 2)
dim(dfm_keywords)
# [1] 14 586

# ---- Slide 11: Fit Wordfish and draw the positions / block 1 ----
direction <- match(c("ie_02", "ie_01"),
  speeches$doc_id)
set.seed(71914)
wf_pos <- textmodel_wordfish(dfm_pos, dir = direction)
set.seed(71914)
wf_keywords <- textmodel_wordfish(
  dfm_keywords, dir = direction)

# ---- Slide 11: Fit Wordfish and draw the positions / block 2 ----
keyword_plot <- textplot_scale1d(wf_keywords,
  doclabels = paste(speeches$speaker,
    speeches$party, sep = " · "))
print(keyword_plot)

# ---- Slide 12: Build one table for the three rankings / block 1 ----
speaker_labels <- paste(speeches$speaker,
  speeches$party, sep = " · ")
model_order <- c("Original W8", "POS filter",
  "POS + TextRank")
rank_data <- data.frame(
  speaker = rep(speaker_labels, 3),
  model = rep(model_order, each = nrow(speeches)),
  rank = c(rank(wf_original$theta),
    rank(wf_pos$theta), rank(wf_keywords$theta)))

# ---- Slide 12: Build one table for the three rankings / block 2 ----
rank_data$speaker <- factor(rank_data$speaker,
  levels = speaker_labels[order(wf_original$theta)])
rank_data$model <- factor(rank_data$model,
  levels = model_order)
rank_matrix <- cbind(Original = rank(wf_original$theta),
  POS = rank(wf_pos$theta),
  TextRank = rank(wf_keywords$theta))
round(cor(rank_matrix, method = "spearman"), 3)

# ---- Slide 13: Draw and save the ranking comparison / block 1 ----
rank_plot <- ggplot(rank_data, aes(rank, speaker)) +
  geom_point(size = 3, colour = "#0271bb") +
  facet_wrap(~ model, nrow = 1) +
  scale_x_continuous(breaks = c(1, 4, 7, 10, 14),
    limits = c(0.5, 14.5)) +
  labs(x = "Rank within each model", y = NULL) +
  theme_minimal(base_size = 16)
print(rank_plot)

# ---- Slide 13: Draw and save the ranking comparison / block 2 ----
dir.create("output", showWarnings = FALSE)
ggsave("output/wordfish-ranks.png", rank_plot,
  width = 12.8, height = 7.3, dpi = 180)
write.csv(rank_data,
  "output/wordfish-ranks.csv", row.names = FALSE)

# ---- Slide 15: Read word parameters from each fitted model / block 1 ----
original_words <- data.frame(
  model = "Original W8", term = wf_original$features,
  coef(wf_original, margin = "features"))
pos_words <- data.frame(
  model = "POS filter", term = wf_pos$features,
  coef(wf_pos, margin = "features"))

# ---- Slide 15: Read word parameters from each fitted model / block 2 ----
keyword_words <- data.frame(
  model = "POS + TextRank", term = wf_keywords$features,
  coef(wf_keywords, margin = "features"))
word_parameters <- rbind(
  original_words, pos_words, keyword_words)
word_parameters$model <- factor(
  word_parameters$model, levels = model_order)
nrow(word_parameters)
# [1] 7031

# ---- Slide 16: Select supported word examples for labels / block 1 ----
word_parameters$frequency <- c(
  colSums(dfm_original), colSums(dfm_pos),
  colSums(dfm_keywords))
word_parameters$documents <- c(
  docfreq(dfm_original), docfreq(dfm_pos),
  docfreq(dfm_keywords))
label_candidates <- subset(word_parameters,
  frequency >= 20 & documents >= 3)

# ---- Slide 17: Select supported word examples for labels / block 1 ----
label_candidates <- label_candidates[
  order(label_candidates$model, label_candidates$beta), ]
label_candidates$within_model <- ave(
  label_candidates$beta, label_candidates$model,
  FUN = seq_along)
label_candidates$model_n <- ave(
  label_candidates$beta, label_candidates$model,
  FUN = length)

# ---- Slide 18: Draw the same word examples in three panels / block 1 ----
interpretation_words <- subset(label_candidates,
  within_model <= 2 | within_model > model_n - 2)
interpretation_words <- unique(rbind(
  interpretation_words[names(word_parameters)],
  subset(word_parameters,
    term %in% c("tax", "government"))))

# ---- Slide 18: Draw the same word examples in three panels / block 2 ----
interpretation_plot <- ggplot(
  word_parameters, aes(beta, psi)) +
  geom_point(colour = "grey55", alpha = .2, size = .8) +
  geom_point(data = interpretation_words,
    colour = "#0271bb", size = 1.6) +
  geom_text_repel(data = interpretation_words,
    aes(label = term), colour = "#0271bb", size = 5,
    seed = 71914, max.overlaps = Inf) +
  facet_wrap(~ model, nrow = 1, scales = "fixed")

# ---- Slide 19: Print and save our word comparison / block 1 ----
interpretation_plot <- interpretation_plot +
  labs(x = "Wordfish beta (discrimination)",
    y = "Wordfish psi (baseline usage parameter)") +
  theme_minimal(base_size = 16)
print(interpretation_plot)
ggsave("output/wordfish-words.png",
  interpretation_plot, width = 15, height = 6.2,
  dpi = 180)

# ---- Slide 19: Print and save our word comparison / block 2 ----
interpretation_words[c(
  "model", "term", "frequency", "documents")]
stopifnot(nrow(word_parameters) == 7031,
  nrow(interpretation_words) == 18)
write.csv(word_parameters,
  "output/wordfish-words.csv", row.names = FALSE)

# ---- Slide 20: Select TextRank phrases of two to five words / block 1 ----
textrank_phrases <- textrank_keywords(words,
  relevant = relevant, sep = "_")
phrase_vocabulary <- subset(
  textrank_phrases$keywords_by_ngram,
  ngram >= 2)$keyword
length(phrase_vocabulary)
# [1] 2657

# ---- Slide 20: Select TextRank phrases of two to five words / block 2 ----
phrase_words <- ifelse(annotation$candidate &
  annotation$term %in% textrank_result$terms,
  annotation$term, "__gap__")
phrase_tokens <- as.tokens(
  split(phrase_words, sentence_id))
phrase_tokens <- tokens_remove(phrase_tokens,
  "__gap__", valuetype = "fixed", padding = TRUE)

# ---- Slide 21: Count phrases in the original speeches / block 1 ----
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

# ---- Slide 22: Fit a separate phrase-count Wordfish model / block 1 ----
set.seed(71914)
wf_phrases <- textmodel_wordfish(
  dfm_phrases, dir = direction)
cor(wf_keywords$theta, wf_phrases$theta,
  method = "spearman")
# [1] 0.4637363

# ---- Slide 22: Fit a separate phrase-count Wordfish model / block 2 ----
word_comparison <- subset(word_parameters,
  model == "POS + TextRank")
word_comparison$model <- "TextRank words"
phrase_comparison <- data.frame(
  model = "TextRank phrases (2-5 words)",
  term = wf_phrases$features, beta = wf_phrases$beta,
  psi = wf_phrases$psi,
  frequency = as.numeric(colSums(dfm_phrases)),
  documents = as.numeric(docfreq(dfm_phrases)))

# ---- Slide 23: Keep feature counts beside the parameters / block 1 ----
feature_comparison <- rbind(
  word_comparison, phrase_comparison)
feature_comparison$model <- factor(
  feature_comparison$model, levels = c(
    "TextRank words", "TextRank phrases (2-5 words)"))
feature_comparison$label <- gsub(
  "_", " ", feature_comparison$term, fixed = TRUE)

# ---- Slide 23: Keep feature counts beside the parameters / block 2 ----
word_support <- subset(word_comparison,
  frequency >= 20 & documents >= 3)
phrase_support <- subset(phrase_comparison,
  frequency >= 20 & documents >= 3)
nrow(phrase_support)
# [1] 7

# ---- Slide 24: Label common phrases and word examples / block 1 ----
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

# ---- Slide 25: Draw the word–phrase comparison / block 1 ----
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

# ---- Slide 26: Display and save our comparison / block 1 ----
print(phrase_feature_plot)
ggsave("output/textrank-phrase-comparison.png",
  phrase_feature_plot, width = 12.8, height = 5.4,
  dpi = 180)

# ---- Slide 29: Read the comments and their reference labels / block 1 ----
library(quanteda)
library(quanteda.textstats)
library(ggplot2)
hate_data <- read.csv(
  "lab/data/taiwan-hate/reference.csv")
hate_segments <- read.csv(
  "lab/data/taiwan-hate/tokens.csv")
table(hate_data$label)

# ---- Slide 29: Read the comments and their reference labels / block 2 ----
stopifnot(!anyDuplicated(hate_data$doc_id),
  setequal(hate_data$doc_id, hate_segments$doc_id))
hate_data$tokens <- hate_segments$tokens[
  match(hate_data$doc_id, hate_segments$doc_id)]
hate_data$group <- factor(hate_data$label,
  levels = c("NonHateSpeech", "HateSpeech"))
head(hate_data[c("doc_id", "label", "tokens")], 2)

# ---- Slide 30: Count the prepared Chinese words / block 1 ----
hate_words <- strsplit(hate_data$tokens,
  " ", fixed = TRUE)
names(hate_words) <- hate_data$doc_id
hate_tokens <- as.tokens(hate_words)
hate_counts <- dfm(hate_tokens)
dim(hate_counts)

# ---- Slide 30: Count the prepared Chinese words / block 2 ----
hate_group_counts <- dfm_group(hate_counts,
  groups = hate_data$group)
hate_token_n <- ntoken(hate_group_counts)
hate_comment_n <- table(hate_data$group)
print(hate_comment_n)
print(hate_token_n)
# Non-hate: 31,168 words; hate: 5,823 words

# ---- Slide 31: Find words that distinguish the groups / block 1 ----
hate_keyness <- textstat_keyness(
  hate_group_counts,
  target = which(docnames(hate_group_counts) ==
    "HateSpeech"), measure = "lr")
hate_keyness$p <- NULL
head(hate_keyness[c("feature", "G2")])

# ---- Slide 31: Find words that distinguish the groups / block 2 ----
hate_keyness$hate_per_1000 <-
  1000 * hate_keyness$n_target /
  hate_token_n["HateSpeech"]
hate_keyness$nonhate_per_1000 <-
  1000 * hate_keyness$n_reference /
  hate_token_n["NonHateSpeech"]
hate_keyness$comment_support <- as.integer(
  docfreq(hate_counts)[hate_keyness$feature])

# ---- Slide 32: Choose words for a readable comparison / block 1 ----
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

# ---- Slide 33: Choose words for a readable comparison / block 1 ----
hate_keyness_display <- hate_keyness_display[
  order(-hate_keyness_display$G2), ]
hate_keyness_top <- rbind(
  head(subset(hate_keyness_display, G2 > 0), 6),
  tail(subset(hate_keyness_display, G2 < 0), 6))
hate_keyness_top$feature <- factor(
  hate_keyness_top$feature,
  levels = hate_keyness_top$feature[
    order(hate_keyness_top$G2)])

# ---- Slide 34: Draw the keyness comparison / block 1 ----
hate_keyness_top$label_group <- ifelse(
  hate_keyness_top$G2 > 0,
  "Hate reference", "Non-hate reference")
hate_colours <- c("Non-hate reference" = "#307a9b",
                  "Hate reference" = "#b65335")
hate_keyness_plot <- ggplot(hate_keyness_top,
  aes(G2, feature, fill = label_group)) +
  geom_col(width = 0.74) +
  geom_vline(xintercept = 0, colour = "#55616a")

# ---- Slide 35: Draw the keyness comparison / block 1 ----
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

# ---- Slide 37: Find comments containing the same word / block 1 ----
hate_binary <- dfm_weight(hate_counts,
  scheme = "boolean")
hate_has_taiwan <-
  as.numeric(hate_binary[, "台灣"]) > 0
hate_taiwan_n <- table(
  hate_data$group[hate_has_taiwan])
print(hate_taiwan_n)
# NonHateSpeech: 195; HateSpeech: 26

# ---- Slide 37: Find comments containing the same word / block 2 ----
hate_taiwan_counts <- dfm_group(
  hate_binary[hate_has_taiwan, ],
  groups = hate_data$group[hate_has_taiwan])
hate_taiwan_rates <-
  100 * as.matrix(hate_taiwan_counts) /
  as.numeric(hate_taiwan_n[
    docnames(hate_taiwan_counts)])
hate_taiwan_rates[, c("國家", "支持", "主權")]

# ---- Slide 38: Keep the neighbour counts beside their rates / block 1 ----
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

# ---- Slide 38: Keep the neighbour counts beside their rates / block 2 ----
hate_cooccurrence$difference_pp <-
  hate_cooccurrence$hate_pct -
  hate_cooccurrence$nonhate_pct
hate_cooccurrence$pooled_pair_comments <-
  hate_cooccurrence$nonhate_pair_comments +
  hate_cooccurrence$hate_pair_comments
hate_cooccurrence$comment_support <- as.integer(
  docfreq(hate_counts)[hate_cooccurrence$feature])

# ---- Slide 39: Use one neighbour list for both groups / block 1 ----
hate_context_candidates <- subset(hate_cooccurrence,
  feature != "台灣" &
  !feature %in% hate_display_stopwords &
  grepl("^[\\p{Han}]{2,}$", feature, perl = TRUE) &
  comment_support >= 3 & pooled_pair_comments >= 10)
hate_context_candidates <- hate_context_candidates[
  order(hate_context_candidates$difference_pp,
    hate_context_candidates$feature), ]

# ---- Slide 40: Use one neighbour list for both groups / block 1 ----
hate_context_selected <- rbind(
  head(subset(hate_context_candidates,
    difference_pp < 0), 6),
  tail(subset(hate_context_candidates,
    difference_pp > 0), 6))
hate_context_selected$feature <- factor(
  hate_context_selected$feature,
  levels = hate_context_selected$feature)

# ---- Slide 41: Draw matching neighbours on one axis / block 1 ----
hate_context_long <- rbind(
  data.frame(feature = hate_context_selected$feature,
    label_group = "Non-hate reference",
    pct = hate_context_selected$nonhate_pct),
  data.frame(feature = hate_context_selected$feature,
    label_group = "Hate reference",
    pct = hate_context_selected$hate_pct))

# ---- Slide 42: Draw matching neighbours on one axis / block 1 ----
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

# ---- Slide 44: Save the figure and return to the comments / block 1 ----
ggsave("output/hate-cooccurrence.png",
  hate_context_plot, width = 12.6, height = 4.5,
  device = grDevices::png, type = "cairo")
hate_kwic <- kwic(hate_tokens, pattern = "台灣",
  window = 10, valuetype = "fixed")
head(hate_kwic, 6)

# ---- Slide 44: Save the figure and return to the comments / block 2 ----
hate_examples <- subset(hate_data,
  doc_id %in% c("lexicon_0432", "lexicon_0514"))
hate_examples[c("doc_id", "source", "label", "text")]

# ---- Slide 48: Read and review the predicted person names / block 1 ----
ner_spans <- read.csv(
  "lab/results/people-ner-all-spans.csv")
ner_people <- subset(ner_spans, tag == "PER")
nrow(ner_people)
# [1] 232

# ---- Slide 48: Read and review the predicted person names / block 2 ----
alias_review <- read.csv(
  "lab/results/people-alias-review.csv")
stopifnot(!anyDuplicated(alias_review$entity))
subset(alias_review,
  entity %in% c("Ahern", "Bertie Ahern"))[
  c("entity", "person_id", "decision")]

# ---- Slide 49: Join the review and count one person / block 1 ----
reviewed_mentions <- merge(
  ner_people, alias_review, by = "entity",
  all.x = TRUE, sort = FALSE)
ahern <- subset(reviewed_mentions,
  decision == "include" &
  person_id == "bertie_ahern")

# ---- Slide 49: Join the review and count one person / block 2 ----
as.data.frame(table(ahern$entity))
#           Var1 Freq
#          Ahern    1
#   Bertie Ahern    4
nrow(ahern)
# [1] 5

# ---- Slide 50: Count the predicted location names / block 1 ----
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

# ---- Slide 51: Count the predicted location names / block 1 ----
location_counts <- as.data.frame(
  table(ner_locations$entity))
names(location_counts) <- c("location", "mentions")
location_counts$location <- as.character(
  location_counts$location)
location_counts <- location_counts[
  order(-location_counts$mentions,
        location_counts$location), ]
head(location_counts, 10)

# ---- Slide 52: Separate mentions from sentence coverage / block 1 ----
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

# ---- Slide 53: Separate mentions from sentence coverage / block 1 ----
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

# ---- Slide 54: Plot locations and keep their source sentences / block 1 ----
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

# ---- Slide 55: Plot locations and keep their source sentences / block 1 ----
dir.create("output", showWarnings = FALSE)
ggsave("output/location-mentions.png",
  location_plot, width = 10, height = 4.8)
location_examples <- subset(ner_locations,
  doc_id %in% c("ie_01_p20_s52", "ie_03_p4_s23",
                "ie_08_p10_s80") &
  entity %in% c("Ireland", "Sainsburys", "Lisbon"))
location_examples[
  c("doc_id", "entity", "score", "text_id")]

# ---- Slide 62: Open the supplied Congressional Record sample / block 1 ----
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

# ---- Slide 63: Read the vectors prepared through flaiR / block 1 ----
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

# ---- Slide 64: Keep word positions when preparing contexts / block 1 ----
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

# ---- Slide 64: Keep word positions when preparing contexts / block 2 ----
feats <- featnames(dfm_trim(dfm(toks_clean),
  min_termfreq = 5))
toks_clean <- tokens_select(toks_clean,
  pattern = feats, padding = TRUE)
length(feats)
# [1] 3694

# ---- Slide 65: Turn each immigration window into a vector / block 1 ----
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

# ---- Slide 66: Regress immigration contexts on party and gender / block 1 ----
set.seed(71914)
immig_fit <- conText(immigration ~ party + gender,
  data = toks_clean, pre_trained = fasttext,
  transform = TRUE, transform_matrix = ft_transform,
  window = 6L, valuetype = "fixed",
  jackknife = FALSE, permute = FALSE,
  verbose = FALSE)
rownames(immig_fit)
# [1] "(Intercept)" "party_R"     "gender_M"
