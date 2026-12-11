# W14 Case 4: connect flaiR word vectors to conText in R.
# Open W14_lab.Rproj. Run these standard R calls in order.
# Python and large models are needed only for the optional preparation script.
# Inspect input/output structures only; no substantive results comparison.

# ---- E01a. Read the supplied Congressional Record texts ----
library(quanteda)
library(conText)
library(ggplot2)
quanteda_options(threads = 1)
congress <- read.csv(
  "lab/data/immigration/congress-sample.csv")
nrow(congress)
table(congress$party, congress$gender)

# ---- E01b. Read matching FastText vectors and transformation ----
fasttext <- as.matrix(read.csv(
  "lab/data/immigration/fasttext-subset.csv",
  row.names = 1, check.names = FALSE))
ft_transform <- as.matrix(read.csv(
  "lab/data/immigration/fasttext-transform.csv",
  row.names = 1, check.names = FALSE))
dim(fasttext)
dim(ft_transform)

# ---- E02a. Tokenize and preserve positions when removing words ----
cr <- corpus(congress, docid_field = "doc_id",
  text_field = "text")
toks <- tokens(cr, remove_punct = TRUE,
  remove_symbols = TRUE, remove_numbers = TRUE)
toks <- tokens_tolower(toks)
toks_clean <- tokens_remove(toks,
  stopwords("en"), padding = TRUE)
head(as.list(toks_clean)[[1]], 12)

# ---- E02b. Keep a shared local vocabulary without closing gaps ----
feats <- featnames(dfm_trim(dfm(toks_clean),
  min_termfreq = 5))
toks_clean <- tokens_select(toks_clean,
  pattern = feats, padding = TRUE)
length(feats)

# ---- E03. Turn immigration windows into context vectors ----
immig_toks <- tokens_context(toks_clean,
  pattern = "immigration", window = 6L,
  valuetype = "fixed")
immig_dfm <- dfm(immig_toks)
immig_dem <- dem(immig_dfm, pre_trained = fasttext,
  transform = TRUE, transform_matrix = ft_transform,
  verbose = FALSE)
dim(immig_dem)
head(immig_dem@docvars[c("party", "gender")], 3)

# ---- E04. Regress target contexts on party and gender ----
set.seed(71914)
immig_fit <- conText(immigration ~ party + gender,
  data = toks_clean, pre_trained = fasttext,
  transform = TRUE, transform_matrix = ft_transform,
  window = 6L, valuetype = "fixed",
  jackknife = FALSE, permute = FALSE,
  verbose = FALSE)
rownames(immig_fit)
