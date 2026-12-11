# W14 Case 2: read named entities beside their original text, then count them.
# We use the supplied, actual NER predictions. This analysis needs only R.
# From W14:
#   source("lab/source/NER_Case_Study_W14.R")
#   ner_case <- run_w14_ner_case()
# Optional model inference remains in NER_Supplement_W14.R / People_Network_W14.R.

run_w14_ner_case <- local({
  source_files <- Filter(Negate(is.null), lapply(sys.frames(), function(f) f$ofile))
  script_arg <- grep("^--file=", commandArgs(), value = TRUE)
  script_file <- if (length(source_files)) tail(source_files, 1)[[1]] else
    sub("^--file=", "", script_arg[[1]])
  lab_dir <- dirname(dirname(normalizePath(script_file, mustWork = TRUE)))
  result_dir <- file.path(lab_dir, "results")

  escape_html <- function(x) {
    x <- gsub("&", "&amp;", x, fixed = TRUE)
    x <- gsub("<", "&lt;", x, fixed = TRUE)
    x <- gsub(">", "&gt;", x, fixed = TRUE)
    x <- gsub('"', "&quot;", x, fixed = TRUE)
    gsub("'", "&#39;", x, fixed = TRUE)
  }
  palettes <- list(
    ORG = c(background = "#e8f1fb", ink = "#064c7e", border = "#0271bb"),
    LOC = c(background = "#e6f3eb", ink = "#235641", border = "#4c8b6a"),
    MISC = c(background = "#fff0d8", ink = "#805115", border = "#b77a28"),
    PER = c(background = "#f1e9f8", ink = "#613a7b", border = "#8a60a5"))

  highlight <- function(text, spans, prefix) {
    spans <- spans[!is.na(spans$entity) & nzchar(spans$entity), , drop = FALSE]
    positions <- lapply(seq_len(nrow(spans)), function(i) {
      hit <- gregexpr(spans$entity[[i]], text, fixed = TRUE)[[1]]
      # These displayed examples have one unambiguous exact occurrence per
      # predicted span. Repeated/nested strings need an explicit offset review.
      if (length(hit) != 1L || hit[[1]] < 0L) {
        stop("Review the span offsets before highlighting: ", spans$entity[[i]])
      }
      data.frame(entity = spans$entity[[i]], tag = spans$tag[[i]],
                 score = spans$score[[i]], start = unname(hit[[1]]),
                 end = unname(hit[[1]]) + nchar(spans$entity[[i]]) - 1L,
                 stringsAsFactors = FALSE)
    })
    positions <- do.call(rbind, positions)
    positions <- positions[order(positions$start), , drop = FALSE]
    if (nrow(positions) > 1L && any(head(positions$end, -1L) >= tail(positions$start, -1L))) {
      stop("Overlapping predicted strings need manual offset review.")
    }
    positions$html_id <- paste0(prefix, "-", seq_len(nrow(positions)))
    pieces <- character()
    cursor <- 1L
    for (i in seq_len(nrow(positions))) {
      s <- positions[i, ]
      if (cursor < s$start) pieces <- c(pieces, escape_html(substr(text, cursor, s$start - 1L)))
      color <- palettes[[s$tag]]
      stopifnot(!is.null(color))
      pieces <- c(pieces, sprintf(
        '<span id="%s" class="ner-case-span" style="background:%s;color:%s;border-bottom:2px solid %s;padding:0 2px">%s<small style="font-size:0.65em;font-weight:600;margin-left:3px">%s</small></span>',
        s$html_id, color[["background"]], color[["ink"]], color[["border"]],
        escape_html(s$entity), escape_html(s$tag)))
      cursor <- s$end + 1L
    }
    if (cursor <= nchar(text)) pieces <- c(pieces, escape_html(substr(text, cursor, nchar(text))))
    list(html = paste0(pieces, collapse = ""), spans = positions)
  }
  table_html <- function(x) {
    display_names <- c(entity = "Entity", tag = "Type", mentions = "Mentions",
                       distinct_sentences = "Distinct sentences", person_label = "Politician")
    headings <- names(x)
    available <- headings %in% names(display_names)
    headings[available] <- unname(display_names[headings[available]])
    head <- paste0("<th>", escape_html(headings), "</th>", collapse = "")
    rows <- apply(x, 1L, function(r) paste0("<tr><td>",
      paste(escape_html(as.character(r)), collapse = "</td><td>"), "</td></tr>"))
    paste0("<table><thead><tr>", head, "</tr></thead><tbody>",
           paste0(rows, collapse = ""), "</tbody></table>")
  }

  function() {
    sample <- read.csv(file.path(result_dir, "ner-entities.csv"),
                       stringsAsFactors = FALSE, fileEncoding = "UTF-8")
    sentences <- read.csv(file.path(lab_dir, "data", "ner-sentences.csv"),
                          stringsAsFactors = FALSE, fileEncoding = "UTF-8")
    people <- read.csv(file.path(result_dir, "people-reviewed-mentions.csv"),
                       stringsAsFactors = FALSE, fileEncoding = "UTF-8")
    stopifnot(nrow(sentences) == 6L, nrow(sample) == 16L,
              all(sample$sentence_id %in% sentences$sentence_id))

    frequency <- aggregate(list(mentions = rep(1L, nrow(sample))),
      sample[, c("entity", "tag")], sum)
    frequency$distinct_sentences <- vapply(seq_len(nrow(frequency)), function(i) {
      length(unique(sample$sentence_id[sample$entity == frequency$entity[[i]] &
                                       sample$tag == frequency$tag[[i]]]))
    }, integer(1))
    frequency <- frequency[order(-frequency$mentions, frequency$entity), , drop = FALSE]
    labels <- aggregate(list(mentions = rep(1L, nrow(sample))),
                         sample[, "tag", drop = FALSE], sum)
    labels <- labels[order(-labels$mentions, labels$tag), , drop = FALSE]
    retained <- people[people$decision == "include", , drop = FALSE]
    politician_frequency <- aggregate(list(mentions = rep(1L, nrow(retained))),
      retained[, c("person_id", "person_label")], sum)
    politician_frequency$distinct_sentences <- vapply(
      politician_frequency$person_id,
      function(id) length(unique(retained$sentence_id[retained$person_id == id])), integer(1))
    politician_frequency <- politician_frequency[
      order(-politician_frequency$distinct_sentences, politician_frequency$person_label), , drop = FALSE]
    write.csv(frequency, file.path(result_dir, "ner-case-entity-frequency.csv"), row.names = FALSE)
    write.csv(labels, file.path(result_dir, "ner-case-label-frequency.csv"), row.names = FALSE)
    write.csv(politician_frequency, file.path(result_dir, "ner-case-politician-frequency.csv"), row.names = FALSE)

    example_a <- sample[sample$sentence_id == "ner_01", , drop = FALSE]
    example_b <- sample[sample$sentence_id == "ner_04", , drop = FALSE]
    all_spans <- read.csv(file.path(result_dir, "people-ner-all-spans.csv"),
                         stringsAsFactors = FALSE, fileEncoding = "UTF-8")
    example_c <- all_spans[all_spans$doc_id == "ie_08_p31_s180" &
                           !is.na(all_spans$tag), , drop = FALSE]
    a <- highlight(unique(example_a$text_id), example_a, "ner-case-lenihan")
    b <- highlight(unique(example_b$text_id), example_b, "ner-case-burton")
    c <- highlight(unique(example_c$text_id), example_c, "ner-case-gilmore")
    a$spans$source_id <- "ner_01"
    b$spans$source_id <- "ner_04"
    c$spans$source_id <- "ie_08_p31_s180"
    write.csv(rbind(a$spans, b$spans, c$spans),
              file.path(result_dir, "ner-case-highlighted-spans.csv"), row.names = FALSE)
    legend <- '<p class="ner-case-legend"><strong>ORG</strong> = organisation, <strong>LOC</strong> = location, <strong>MISC</strong> = miscellaneous, <strong>PER</strong> = person candidate</p>'
    html <- paste0(
      '<style>.ner-case-examples{font-family:system-ui,sans-serif;max-width:1000px;margin:28px auto;padding:0 18px;color:#1f2a37;line-height:1.5}.ner-case-examples section{margin:32px 0}.ner-case-examples h3{color:#314f4f}.ner-case-examples table{border-collapse:collapse;width:100%;font-size:16px}.ner-case-examples th,.ner-case-examples td{text-align:left;padding:8px 10px;border-bottom:1px solid #d6e4ee}.ner-case-examples small{color:#5f6f7f}</style>',
      '<div class="ner-case-examples">', legend,
      '<section><h3>Lenihan: the six-sentence NER sample</h3><p style="font-size:1.1em;line-height:1.7">',
      a$html, '</p><p><small>Source: ner_01. Coloured spans and type labels reproduce saved model predictions.</small></p></section>',
      '<section><h3>Burton: the six-sentence NER sample</h3><p style="font-size:1.1em;line-height:1.7">',
      b$html, '</p><p><small>Source: ner_04. Irish is MISC, while Ireland is LOC under this model.</small></p></section>',
      '<section><h3>Gilmore: the full fourteen-speech extraction</h3><p style="font-size:1.1em;line-height:1.7">',
      c$html, '</p><p><small>Source: ie_08_p31_s180. PER is a model prediction. Our worked politician review excludes the office title Taoiseach.</small></p></section>',
      '<section><h3>Entity frequencies in six selected sentences</h3>', table_html(frequency),
      '<p>16 spans, 12 distinct entity strings. These counts describe this selected sample.</p></section>',
      '<section><h3>Reviewed politician frequencies across fourteen speeches</h3>',
      table_html(politician_frequency[, c("person_label", "mentions", "distinct_sentences")]),
      '<p>70 retained mentions, 33 reviewed politicians. The alias decisions define this population.</p></section></div>')
    writeLines(html, file.path(result_dir, "ner-case-highlighted-examples.html"), useBytes = TRUE)
    # Small fragments let slides and the handout use the same exact spans.
    for (name in c("lenihan", "burton", "gilmore")) {
      value <- switch(name, lenihan = a$html, burton = b$html, gilmore = c$html)
      writeLines(value, file.path(result_dir, paste0("ner-case-", name, "-fragment.html")), useBytes = TRUE)
    }
    output <- c(
      "Case 2: saved NER predictions, aggregated in R without Python.",
      "Six selected sentences: 16 spans, 12 distinct entity strings.",
      "", capture.output(print(frequency, row.names = FALSE)),
      "", "Full fourteen-speech population: worked review retains 70 mentions of 33 politicians.",
      "The first five politicians below are sorted by distinct sentence count.",
      capture.output(print(head(politician_frequency, 5L), row.names = FALSE)),
      "", "Mention frequency describes attention in these texts. It does not establish approval or influence.")
    writeLines(output, file.path(result_dir, "ner-case-recorded-output.txt"))
    if (requireNamespace("jsonlite", quietly = TRUE)) {
      jsonlite::write_json(list(
        analysis_completed = format(Sys.time(), "%Y-%m-%d %H:%M:%S %z", tz = "Asia/Taipei"),
        analysis = "R aggregation and exact-match highlighting of saved NER predictions; no new inference",
        sample_sentences = nrow(sentences), sample_spans = nrow(sample),
        sample_entity_strings = nrow(frequency),
        full_population_speeches = 14L, reviewed_politician_mentions = nrow(retained),
        reviewed_politicians = nrow(politician_frequency),
        highlighted_examples = 3L, highlighted_spans = nrow(a$spans) + nrow(b$spans) + nrow(c$spans),
        span_alignment = "Exact literal matches in selected original sentences; ambiguous repeated or overlapping strings require review",
        model = "flair/ner-english-fast", inference_date = "2026-12-09"),
        file.path(result_dir, "ner-case-analysis-runtime.json"), pretty = TRUE, auto_unbox = TRUE)
    }
    cat(paste(output, collapse = "\n"), "\n")
    invisible(list(sample_frequency = frequency, labels = labels,
                   politician_frequency = politician_frequency,
                   highlighted_html = html,
                   fragments = list(lenihan = a$html, burton = b$html, gilmore = c$html)))
  }
})

if (sys.nframe() == 0L) run_w14_ner_case()
