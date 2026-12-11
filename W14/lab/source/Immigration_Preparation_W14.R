# Optional instructor/pre-class preparation, outside the classroom copy route.
# Run in a fresh R session with a working Flair Python environment.
# Example before starting R:
#   export W14_FLAIR_PYTHON=/path/to/your/flair/python
# No installation or network download is performed by this script.

python <- Sys.getenv("W14_FLAIR_PYTHON")
stopifnot(nzchar(python), file.exists(python))
Sys.setenv(RETICULATE_PYTHON = python,
  HF_HUB_OFFLINE = "1", TRANSFORMERS_OFFLINE = "1")
reticulate::use_python(python, required = TRUE)
# Namespace calls avoid flaiR 0.1.8's optional automatic environment selection.
Sentence <- flaiR::flair_data()$Sentence
WordEmbeddings <- flaiR::flair_embeddings()$WordEmbeddings
flair <- flaiR::import_flair()
torch <- reticulate::import("torch")
flair$device <- torch$device("cpu")

# The current preparation uses cached FastText English news vectors.
# Flair alias: WordEmbeddings("en-news"). A local path prevents a download.
model_file <- path.expand(
  "~/.flair/embeddings/en-fasttext-news-300d-1M")
stopifnot(file.exists(model_file),
  file.exists(paste0(model_file, ".vectors.npy")))
embedding <- WordEmbeddings(model_file)

# Other frameworks exposed by the same flaiR bridge (examples only):
# GloVe: WordEmbeddings("glove")
# FlairEmbeddings <- flaiR::flair_embeddings()$FlairEmbeddings
# flair_forward <- FlairEmbeddings("news-forward")
# TransformerWordEmbeddings <-
#   flaiR::flair_embeddings()$TransformerWordEmbeddings
# bert <- TransformerWordEmbeddings("bert-base-uncased")
# These lines are not executed. New frameworks require their own matching
# vocabulary vectors/transformation; contextual models also need real context.

library(conText)
library(quanteda)
quanteda_options(threads = 1)
data(cr_sample_corpus)
data(cr_glove_subset)
vocabulary <- rownames(cr_glove_subset)
sentence <- Sentence(paste(vocabulary, collapse = " "),
  use_tokenizer = FALSE)
embedding$embed(sentence)
fasttext <- flaiR::process_embeddings(sentence)
stopifnot(identical(rownames(fasttext), vocabulary),
  identical(dim(fasttext), c(500L, 300L)),
  all(is.finite(fasttext)))

congress <- data.frame(doc_id = docnames(cr_sample_corpus),
  text = as.character(cr_sample_corpus),
  docvars(cr_sample_corpus), row.names = NULL)
cr <- corpus(congress, docid_field = "doc_id", text_field = "text")
toks <- tokens(cr, remove_punct = TRUE,
  remove_symbols = TRUE, remove_numbers = TRUE)
toks <- tokens_tolower(toks)
toks_clean <- tokens_remove(toks, stopwords("en"), padding = TRUE)
feats <- featnames(dfm_trim(dfm(toks_clean), min_termfreq = 5))
toks_clean <- tokens_select(toks_clean, pattern = feats, padding = TRUE)
ft_transform <- compute_transform(
  fcm(toks_clean, context = "window", window = 6L,
    count = "frequency", tri = FALSE),
  pre_trained = fasttext, weighting = "log")
stopifnot(identical(dim(ft_transform), c(300L, 300L)),
  all(is.finite(ft_transform)))
colnames(fasttext) <- sprintf("dim_%03d", 1:300)
rownames(ft_transform) <- colnames(ft_transform) <- colnames(fasttext)
dir.create("lab/data/immigration", recursive = TRUE, showWarnings = FALSE)
write.csv(congress, "lab/data/immigration/congress-sample.csv", row.names = FALSE)
write.csv(data.frame(term = rownames(fasttext), fasttext, row.names = NULL),
  "lab/data/immigration/fasttext-subset.csv", row.names = FALSE)
write.csv(data.frame(coordinate = rownames(ft_transform), ft_transform,
  row.names = NULL), "lab/data/immigration/fasttext-transform.csv", row.names = FALSE)
cat("Exported", nrow(congress), "documents,", nrow(fasttext),
  "FastText words and", ncol(fasttext), "coordinates.\n")
