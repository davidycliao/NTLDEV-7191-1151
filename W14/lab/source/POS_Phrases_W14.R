# Short POS noun-phrase candidates from the original UDPipe token rows.
# This is a surface POS-pattern heuristic, not dependency parsing.
# Guide: https://bnosac.github.io/udpipe/docs/doc7.html (Option 5)
# API: https://search.r-project.org/CRAN/refmans/udpipe/html/keywords_phrases.html
# A = ADJ, N = NOUN, and every other tag marks a boundary.
# Within each original document/paragraph/sentence, find A*N+ matches of 2-4 tokens.
# Choose the longest available match at each start, left to right, without overlap.
# We never remove intervening punctuation or words before looking for a phrase.

extract_pos_phrases <- function(annotation, min_n = 2L, max_n = 4L) {
  required <- c("doc_id", "paragraph_id", "sentence_id", "token_id", "token", "lemma", "upos", "sentence")
  stopifnot(all(required %in% names(annotation)), min_n >= 2L, max_n >= min_n)
  x <- as.data.frame(annotation)
  x$source_row <- seq_len(nrow(x))
  x$position <- suppressWarnings(as.integer(as.character(x$token_id)))
  x$term <- tolower(ifelse(is.na(x$lemma) | x$lemma %in% c("", "_"), x$token, x$lemma))
  x$phrase_tag <- ifelse(x$upos == "ADJ", "A", ifelse(x$upos == "NOUN", "N", "B"))
  x$phrase_tag[is.na(x$phrase_tag) | is.na(x$position) | !grepl("[[:alpha:]]", x$term)] <- "B"
  groups <- split(seq_len(nrow(x)), interaction(
    x$doc_id, x$paragraph_id, x$sentence_id, drop = TRUE, lex.order = TRUE))
  selected <- list()
  spans <- list()
  number <- 0L
  for (ids in groups) {
    sentence <- x[sort(ids), ]
    if (nrow(sentence) < min_n) next
    candidates <- udpipe::keywords_phrases(sentence$phrase_tag,
      term = sentence$term, pattern = "A*N+", is_regex = TRUE,
      ngram_max = max_n, detailed = TRUE)
    candidates <- candidates[candidates$ngram >= min_n & candidates$ngram <= max_n, ]
    if (!nrow(candidates)) next
    candidates <- candidates[order(candidates$start, -candidates$ngram), ]
    previous_end <- 0L
    for (j in seq_len(nrow(candidates))) {
      candidate <- candidates[j, ]
      if (candidate$start <= previous_end) next
      rows <- sentence[seq.int(candidate$start, candidate$end), ]
      # Guard against missing original positions as well as table-row gaps.
      if (anyNA(rows$position) || any(diff(rows$position) != 1L) ||
          any(diff(rows$source_row) != 1L)) next
      number <- number + 1L
      id <- sprintf("NP%05d", number)
      selected[[number]] <- data.frame(
        phrase_id = id, doc_id = rows$doc_id[1],
        paragraph_id = rows$paragraph_id[1], sentence_id = rows$sentence_id[1],
        start_token = rows$position[1], end_token = tail(rows$position, 1),
        ngram = nrow(rows), surface = paste(rows$token, collapse = " "),
        lemma_phrase = paste(rows$term, collapse = " "),
        term = paste(rows$term, collapse = "_"),
        upos_pattern = paste(rows$upos, collapse = " "),
        sentence = rows$sentence[1], stringsAsFactors = FALSE)
      rows$phrase_id <- id
      spans[[number]] <- rows[c("phrase_id", "source_row", "doc_id", "paragraph_id",
        "sentence_id", "token_id", "position", "token", "lemma", "term", "upos", "sentence")]
      previous_end <- candidate$end
    }
  }
  if (!length(selected)) {
    empty <- data.frame(phrase_id = character(), doc_id = character(),
      paragraph_id = integer(), sentence_id = integer(), start_token = integer(),
      end_token = integer(), ngram = integer(), surface = character(),
      lemma_phrase = character(), term = character(), upos_pattern = character(),
      sentence = character())
    x$phrase_id <- character(nrow(x))
    return(list(occurrences = empty, tokens = x[FALSE, c("phrase_id", "source_row",
      "doc_id", "paragraph_id", "sentence_id", "token_id", "position", "token", "lemma", "term", "upos", "sentence")]))
  }
  list(occurrences = do.call(rbind, selected), tokens = do.call(rbind, spans))
}

# Small handcrafted checks of boundaries and match selection.
# These are implementation checks, not predictions for research texts.
check_pos_phrase_boundaries <- function() {
  toy <- function(words, tags, ids = seq_along(words),
                  docs = rep("test", length(words)),
                  sentences = rep(1L, length(words))) {
    data.frame(doc_id = docs, paragraph_id = 1L, sentence_id = sentences,
      token_id = as.character(ids), token = words, lemma = words,
      upos = tags, sentence = paste(words, collapse = " "))
  }
  extract <- function(x) extract_pos_phrases(x)$occurrences
  longest <- extract(toy(c("social", "welfare", "payment"), c("ADJ", "NOUN", "NOUN")))
  bounded <- extract(toy(letters[1:8], rep("NOUN", 8)))
  checks <- c(
    punctuation_is_a_boundary = nrow(extract(toy(c("social", ",", "welfare"),
      c("ADJ", "PUNCT", "NOUN")))) == 0L,
    determiner_is_a_boundary = nrow(extract(toy(c("public", "the", "service"),
      c("ADJ", "DET", "NOUN")))) == 0L,
    sentence_boundary_is_preserved = nrow(extract(toy(c("social", "welfare"),
      c("ADJ", "NOUN"), sentences = c(1L, 2L)))) == 0L,
    document_boundary_is_preserved = nrow(extract(toy(c("social", "welfare"),
      c("ADJ", "NOUN"), docs = c("one", "two")))) == 0L,
    missing_token_position_is_a_boundary = nrow(extract(toy(c("social", "welfare"),
      c("ADJ", "NOUN"), ids = c(1L, 3L)))) == 0L,
    propn_tag_is_a_boundary = nrow(extract(toy(c("European", "Commission"),
      c("PROPN", "PROPN")))) == 0L,
    longest_match_retains_three_tokens = nrow(longest) == 1L && longest$ngram == 3L &&
      longest$term == "social_welfare_payment",
    max_four_tokens_and_no_overlap = nrow(bounded) == 2L && all(bounded$ngram == 4L) &&
      bounded$start_token[2] > bounded$end_token[1])
  stopifnot(all(checks))
  checks
}
