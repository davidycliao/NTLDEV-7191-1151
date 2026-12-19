# W14 Lab case code. Run blocks in order from W14.

# Lab section: hate-inputs / block 1
library(quanteda)
library(quanteda.textstats)
library(ggplot2)
hate_data <- read.csv(
  "lab/data/taiwan-hate/reference.csv")
hate_segments <- read.csv(
  "lab/data/taiwan-hate/tokens.csv")
table(hate_data$label)

# Lab section: hate-inputs / block 2
stopifnot(!anyDuplicated(hate_data$doc_id),
  setequal(hate_data$doc_id, hate_segments$doc_id))
hate_data$tokens <- hate_segments$tokens[
  match(hate_data$doc_id, hate_segments$doc_id)]
hate_data$group <- factor(hate_data$label,
  levels = c("NonHateSpeech", "HateSpeech"))
head(hate_data[c("doc_id", "label", "tokens")], 2)

# Lab section: hate-counts / block 1
hate_words <- strsplit(hate_data$tokens,
  " ", fixed = TRUE)
names(hate_words) <- hate_data$doc_id
hate_tokens <- as.tokens(hate_words)
hate_counts <- dfm(hate_tokens)
dim(hate_counts)

# Lab section: hate-counts / block 2
hate_group_counts <- dfm_group(hate_counts,
  groups = hate_data$group)
hate_token_n <- ntoken(hate_group_counts)
hate_comment_n <- table(hate_data$group)
print(hate_comment_n)
print(hate_token_n)
# Non-hate: 31,168 words; hate: 5,823 words

# Lab section: hate-keyness-code / block 1
hate_keyness <- textstat_keyness(
  hate_group_counts,
  target = which(docnames(hate_group_counts) ==
    "HateSpeech"), measure = "lr")
hate_keyness$p <- NULL
head(hate_keyness[c("feature", "G2")])

# Lab section: hate-keyness-code / block 2
hate_keyness$hate_per_1000 <-
  1000 * hate_keyness$n_target /
  hate_token_n["HateSpeech"]
hate_keyness$nonhate_per_1000 <-
  1000 * hate_keyness$n_reference /
  hate_token_n["NonHateSpeech"]
hate_keyness$comment_support <- as.integer(
  docfreq(hate_counts)[hate_keyness$feature])

# Lab section: hate-keyness-vocabulary / block 1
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

# Lab section: hate-keyness-vocabulary-part2 / block 1
hate_keyness_display <- hate_keyness_display[
  order(-hate_keyness_display$G2), ]
hate_keyness_top <- rbind(
  head(subset(hate_keyness_display, G2 > 0), 6),
  tail(subset(hate_keyness_display, G2 < 0), 6))
hate_keyness_top$feature <- factor(
  hate_keyness_top$feature,
  levels = hate_keyness_top$feature[
    order(hate_keyness_top$G2)])

# Lab section: hate-keyness-plot / block 1
hate_keyness_top$label_group <- ifelse(
  hate_keyness_top$G2 > 0,
  "Hate reference", "Non-hate reference")
hate_colours <- c("Non-hate reference" = "#307a9b",
                  "Hate reference" = "#b65335")
hate_keyness_plot <- ggplot(hate_keyness_top,
  aes(G2, feature, fill = label_group)) +
  geom_col(width = 0.74) +
  geom_vline(xintercept = 0, colour = "#55616a")

# Lab section: hate-keyness-plot-part2 / block 1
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

# Lab section: hate-cooccurrence-code / block 1
hate_binary <- dfm_weight(hate_counts,
  scheme = "boolean")
hate_has_taiwan <-
  as.numeric(hate_binary[, "台灣"]) > 0
hate_taiwan_n <- table(
  hate_data$group[hate_has_taiwan])
print(hate_taiwan_n)
# NonHateSpeech: 195; HateSpeech: 26

# Lab section: hate-cooccurrence-code / block 2
hate_taiwan_counts <- dfm_group(
  hate_binary[hate_has_taiwan, ],
  groups = hate_data$group[hate_has_taiwan])
hate_taiwan_rates <-
  100 * as.matrix(hate_taiwan_counts) /
  as.numeric(hate_taiwan_n[
    docnames(hate_taiwan_counts)])
hate_taiwan_rates[, c("國家", "支持", "主權")]

# Lab section: hate-cooccurrence-table / block 1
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

# Lab section: hate-cooccurrence-table / block 2
hate_cooccurrence$difference_pp <-
  hate_cooccurrence$hate_pct -
  hate_cooccurrence$nonhate_pct
hate_cooccurrence$pooled_pair_comments <-
  hate_cooccurrence$nonhate_pair_comments +
  hate_cooccurrence$hate_pair_comments
hate_cooccurrence$comment_support <- as.integer(
  docfreq(hate_counts)[hate_cooccurrence$feature])

# Lab section: hate-cooccurrence-selection / block 1
hate_context_candidates <- subset(hate_cooccurrence,
  feature != "台灣" &
  !feature %in% hate_display_stopwords &
  grepl("^[\\p{Han}]{2,}$", feature, perl = TRUE) &
  comment_support >= 3 & pooled_pair_comments >= 10)
hate_context_candidates <- hate_context_candidates[
  order(hate_context_candidates$difference_pp,
    hate_context_candidates$feature), ]

# Lab section: hate-cooccurrence-selection-part2 / block 1
hate_context_selected <- rbind(
  head(subset(hate_context_candidates,
    difference_pp < 0), 6),
  tail(subset(hate_context_candidates,
    difference_pp > 0), 6))
hate_context_selected$feature <- factor(
  hate_context_selected$feature,
  levels = hate_context_selected$feature)

# Lab section: hate-cooccurrence-plot / block 1
hate_context_long <- rbind(
  data.frame(feature = hate_context_selected$feature,
    label_group = "Non-hate reference",
    pct = hate_context_selected$nonhate_pct),
  data.frame(feature = hate_context_selected$feature,
    label_group = "Hate reference",
    pct = hate_context_selected$hate_pct))

# Lab section: hate-cooccurrence-plot-part2 / block 1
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

# Lab section: hate-source-code / block 1
ggsave("output/hate-cooccurrence.png",
  hate_context_plot, width = 12.6, height = 4.5,
  device = grDevices::png, type = "cairo")
hate_kwic <- kwic(hate_tokens, pattern = "台灣",
  window = 10, valuetype = "fixed")
head(hate_kwic, 6)

# Lab section: hate-source-code / block 2
hate_examples <- subset(hate_data,
  doc_id %in% c("lexicon_0432", "lexicon_0514"))
hate_examples[c("doc_id", "source", "label", "text")]
