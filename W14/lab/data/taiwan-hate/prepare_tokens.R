# Optional segmentation preparation. Run from the supplied W14 folder.
# The class reads the saved segmentation, so jiebaR is not a Lab dependency.
library(jiebaR)
source_file <- "lab/data/taiwan-hate/reference.csv"
destination <- "lab/data/taiwan-hate"
comments <- read.csv(source_file, stringsAsFactors = FALSE)
tokenizer <- worker(user = file.path(destination, "user-dictionary.txt"))
segmented <- lapply(comments$text, function(text) {
  words <- segment(text, tokenizer)
  words <- words[grepl("[[:alpha:]]", words)]
  tolower(words)
})
tokens <- data.frame(doc_id = comments$doc_id,
                    tokens = vapply(segmented, paste, collapse = " ", character(1)))
write.csv(tokens, file.path(destination, "tokens.csv"), row.names = FALSE,
          fileEncoding = "UTF-8")
cat("Prepared", nrow(tokens), "comments with", sum(lengths(segmented)), "word tokens.\n")
