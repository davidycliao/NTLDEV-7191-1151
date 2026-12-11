# Exact visible W14 slide code. Run blocks in order from W14.

# Slide 48: lab-ner-aliases / block 1
ner_spans <- read.csv(
  "lab/results/people-ner-all-spans.csv")
ner_people <- subset(ner_spans, tag == "PER")
nrow(ner_people)
# [1] 232

# Slide 48: lab-ner-aliases / block 2
alias_review <- read.csv(
  "lab/results/people-alias-review.csv")
stopifnot(!anyDuplicated(alias_review$entity))
subset(alias_review,
  entity %in% c("Ahern", "Bertie Ahern"))[
  c("entity", "person_id", "decision")]

# Slide 49: lab-ner-counts / block 1
reviewed_mentions <- merge(
  ner_people, alias_review, by = "entity",
  all.x = TRUE, sort = FALSE)
ahern <- subset(reviewed_mentions,
  decision == "include" &
  person_id == "bertie_ahern")

# Slide 49: lab-ner-counts / block 2
as.data.frame(table(ahern$entity))
#           Var1 Freq
#          Ahern    1
#   Bertie Ahern    4
nrow(ahern)
# [1] 5

# Slide 50: lab-ner-locations / block 1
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

# Slide 51: lab-ner-locations-part2 / block 1
location_counts <- as.data.frame(
  table(ner_locations$entity))
names(location_counts) <- c("location", "mentions")
location_counts$location <- as.character(
  location_counts$location)
location_counts <- location_counts[
  order(-location_counts$mentions,
        location_counts$location), ]
head(location_counts, 10)

# Slide 52: lab-ner-location-coverage / block 1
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

# Slide 53: lab-ner-location-coverage-part2 / block 1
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

# Slide 54: lab-ner-location-plot / block 1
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

# Slide 55: lab-ner-location-plot-part2 / block 1
dir.create("output", showWarnings = FALSE)
ggsave("output/location-mentions.png",
  location_plot, width = 10, height = 4.8)
location_examples <- subset(ner_locations,
  doc_id %in% c("ie_01_p20_s52", "ie_03_p4_s23",
                "ie_08_p10_s80") &
  entity %in% c("Ireland", "Sainsburys", "Lisbon"))
location_examples[
  c("doc_id", "entity", "score", "text_id")]

# Slide 62: immigration-e01a / block 1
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

# Slide 63: immigration-e01b / block 1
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

# Slide 64: immigration-e02b / block 1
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

# Slide 64: immigration-e02b / block 2
feats <- featnames(dfm_trim(dfm(toks_clean),
  min_termfreq = 5))
toks_clean <- tokens_select(toks_clean,
  pattern = feats, padding = TRUE)
length(feats)
# [1] 3694

# Slide 65: immigration-e03 / block 1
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

# Slide 66: immigration-e04 / block 1
set.seed(71914)
immig_fit <- conText(immigration ~ party + gender,
  data = toks_clean, pre_trained = fasttext,
  transform = TRUE, transform_matrix = ft_transform,
  window = 6L, valuetype = "fixed",
  jackknife = FALSE, permute = FALSE,
  verbose = FALSE)
rownames(immig_fit)
# [1] "(Intercept)" "party_R"     "gender_M"
