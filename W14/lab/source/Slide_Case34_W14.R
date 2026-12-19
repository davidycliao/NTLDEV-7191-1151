# W14 Lab case code. Run blocks in order from W14.

# Lab section: lab-ner-aliases / block 1
ner_spans <- read.csv(
  "lab/results/people-ner-all-spans.csv")
ner_people <- subset(ner_spans, tag == "PER")
nrow(ner_people)
# [1] 232

# Lab section: lab-ner-aliases / block 2
alias_review <- read.csv(
  "lab/results/people-alias-review.csv")
stopifnot(!anyDuplicated(alias_review$entity))
subset(alias_review,
  entity %in% c("Ahern", "Bertie Ahern"))[
  c("entity", "person_id", "decision")]

# Lab section: lab-ner-counts / block 1
reviewed_mentions <- merge(
  ner_people, alias_review, by = "entity",
  all.x = TRUE, sort = FALSE)
ahern <- subset(reviewed_mentions,
  decision == "include" &
  person_id == "bertie_ahern")

# Lab section: lab-ner-counts / block 2
as.data.frame(table(ahern$entity))
#           Var1 Freq
#          Ahern    1
#   Bertie Ahern    4
nrow(ahern)
# [1] 5

# Lab section: lab-ner-locations / block 1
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

# Lab section: lab-ner-locations-part2 / block 1
location_counts <- as.data.frame(
  table(ner_locations$entity))
names(location_counts) <- c("location", "mentions")
location_counts$location <- as.character(
  location_counts$location)
location_counts <- location_counts[
  order(-location_counts$mentions,
        location_counts$location), ]
head(location_counts, 10)

# Lab section: lab-ner-location-coverage / block 1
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

# Lab section: lab-ner-location-coverage-part2 / block 1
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

# Lab section: lab-ner-location-plot / block 1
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

# Lab section: lab-ner-location-plot-part2 / block 1
dir.create("output", showWarnings = FALSE)
ggsave("output/location-mentions.png",
  location_plot, width = 10, height = 4.8)
location_examples <- subset(ner_locations,
  doc_id %in% c("ie_01_p20_s52", "ie_03_p4_s23",
                "ie_08_p10_s80") &
  entity %in% c("Ireland", "Sainsburys", "Lisbon"))
location_examples[
  c("doc_id", "entity", "score", "text_id")]

# Lab section: lab-ner-hate / block 1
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

# Lab section: immigration-e01a / block 1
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

# Lab section: immigration-e01b / block 1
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

# Lab section: immigration-e02b / block 1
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

# Lab section: immigration-e02b / block 2
feats <- featnames(dfm_trim(dfm(toks_clean),
  min_termfreq = 5))
toks_clean <- tokens_select(toks_clean,
  pattern = feats, padding = TRUE)
length(feats)
# [1] 3694

# Lab section: immigration-e03 / block 1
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

# Lab section: immigration-e04 / block 1
set.seed(71914)
immig_fit <- conText(immigration ~ party + gender,
  data = toks_clean, pre_trained = fasttext,
  transform = TRUE, transform_matrix = ft_transform,
  window = 6L, valuetype = "fixed",
  jackknife = FALSE, permute = FALSE,
  verbose = FALSE)
rownames(immig_fit)
# [1] "(Intercept)" "party_R"     "gender_M"
