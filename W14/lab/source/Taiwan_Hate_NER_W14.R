# Case 3 extension: predicted names in Taiwan political comments.
# Run from W14. Main analysis needs base R and ggplot2 only.
# CKIP predictions are supplied CSV inputs: no Python, model/API call or download.
# Human hate-speech reference labels are grouping variables, not NER gold labels.
# BEGIN CORE R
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

# END CORE R

# Preparation audit: keep the ambiguous written form 韓 separate from 韓國瑜.
hate_ner_han <- merge(subset(hate_ner_spans, entity == "韓"),
  hate_ner_comments[c("doc_id", "text", "label", "source")],
  by = "doc_id", sort = FALSE)
hate_ner_han_tags <- aggregate(doc_id ~ tag, hate_ner_han, length)
names(hate_ner_han_tags)[2] <- "spans"
hate_ner_han_comments <- aggregate(doc_id ~ tag,
  unique(hate_ner_han[c("doc_id", "tag")]), length)
names(hate_ner_han_comments)[2] <- "comments_with_tag"
hate_ner_han_tags <- merge(hate_ner_han_tags, hate_ner_han_comments, by = "tag")
print(hate_ner_han_tags, row.names = FALSE)

# Save derived tables. The three inference input files remain unchanged.
write.csv(hate_ner_rates, "lab/results/hate-ner-entity-rates.csv", row.names = FALSE)
write.csv(hate_ner_display, "lab/results/hate-ner-display.csv", row.names = FALSE)
write.csv(hate_ner_support, "lab/results/hate-ner-entity-support.csv", row.names = FALSE)
write.csv(hate_ner_coverage, "lab/results/hate-ner-coverage.csv", row.names = FALSE)
write.csv(hate_ner_source_coverage, "lab/results/hate-ner-source-coverage.csv",
  row.names = FALSE)
write.csv(hate_ner_tag_counts, "lab/results/hate-ner-tag-counts.csv", row.names = FALSE)
write.csv(hate_ner_examples, "lab/results/hate-ner-source-examples.csv", row.names = FALSE)
write.csv(hate_ner_han, "lab/results/hate-ner-ambiguous-han.csv", row.names = FALSE)
write.csv(hate_ner_han_tags, "lab/results/hate-ner-ambiguous-han-tags.csv",
  row.names = FALSE)
dir.create("assets/results", recursive = TRUE, showWarnings = FALSE)
file.copy("output/hate-ner-entity-rates.png",
  "assets/results/hate-ner-entity-rates.png", overwrite = TRUE)

# Preparation/audit export only; the classroom calculations above need no jsonlite.
if (requireNamespace("jsonlite", quietly = TRUE)) {
  hate_ner_summary <- list(
    record_type = "Descriptive R analysis of saved actual CKIP Chinese NER spans",
    run_time_taipei = format(Sys.time(), tz = "Asia/Taipei", usetz = TRUE),
    model = "ckiplab/bert-base-chinese-ner",
    comments = nrow(hate_ner_comments), raw_spans = nrow(hate_ner_spans),
    focus_spans = nrow(hate_ner_focus),
    focus_comments = length(unique(hate_ner_focus$doc_id)),
    focus_exact_strings = length(unique(hate_ner_focus$entity)),
    focus_tags = hate_ner_focus_tags,
    denominator_rule = "All reference comments in each human-label group, including comments with zero NER predictions",
    denominators = hate_ner_denominators,
    numerator_rule = "Unique doc_id + exact entity string after filtering focus tags; repeated mentions and multiple tags do not multiply a comment",
    selection_rule = "Shared top eight by pooled distinct-comment support, not group differences",
    display = hate_ner_display,
    coverage = hate_ner_coverage,
    tag_counts = hate_ner_tag_counts,
    source_examples = hate_ner_examples,
    ambiguous_han_tags = hate_ner_han_tags,
    alias_rule = "韓 is preserved as an ambiguous exact string, separate from 韓國瑜 and other forms. Raw model tags remain unchanged; map identities only after source review.",
    offset_rule = "Zero-based start, exclusive end; every saved span checked against original source text",
    interpretation = "A predicted entity is a model proposal. Mention does not establish an attacked target, validate the hate-speech reference label or demonstrate NER accuracy. Exact written forms are not automatically merged.",
    source_selection = "Selected validation comments from Lexicon/BERT sampling channels; descriptive rates do not estimate population prevalence",
    packages = c(R = as.character(getRversion()),
      ggplot2 = as.character(packageVersion("ggplot2"))))
  jsonlite::write_json(hate_ner_summary, "lab/results/hate-ner-analysis-summary.json",
    auto_unbox = TRUE, pretty = TRUE, digits = 10)
}
