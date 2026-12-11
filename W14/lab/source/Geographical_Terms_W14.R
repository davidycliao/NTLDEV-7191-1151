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
