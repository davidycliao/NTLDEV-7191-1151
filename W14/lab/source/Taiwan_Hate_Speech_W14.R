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
