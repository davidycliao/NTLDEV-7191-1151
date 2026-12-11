# W14 optional supplement: named entities in the W8 budget speeches.
# From the W14 folder:
#   source("lab/source/NER_Supplement_W14.R")
#   run_w14_ner("saved")                  # read the supplied real predictions
#   run_w14_ner("infer")                  # optionally run the model again
#
# Before "infer", set W14_FLAIR_PYTHON to an existing Python executable with
# Flair installed. Set it before reticulate initializes Python, in a fresh R
# session. The main UDPipe/Wordfish/network exercise does not need Python.
# Model: https://huggingface.co/flair/ner-english-fast
# R interface: https://davidycliao.github.io/flaiR/reference/get_entities.html

run_w14_ner <- local({
  source_files <- Filter(Negate(is.null),
    lapply(sys.frames(), function(frame) frame$ofile))
  script_arg <- grep("^--file=", commandArgs(), value = TRUE)
  script_file <- if (length(source_files)) tail(source_files, 1)[[1]] else
    sub("^--file=", "", script_arg[[1]])
  lab_dir <- dirname(dirname(normalizePath(script_file, mustWork = TRUE)))

  function(mode = c("saved", "infer")) {
    mode <- match.arg(mode)
    sentence_file <- file.path(lab_dir, "data", "ner-sentences.csv")
    result_file <- file.path(lab_dir, "results", "ner-entities.csv")
    sentences <- read.csv(sentence_file, stringsAsFactors = FALSE,
                          fileEncoding = "UTF-8")
    stopifnot(!anyDuplicated(sentences$sentence_id), !anyNA(sentences$text))

    if (mode == "saved") {
      results <- read.csv(result_file, stringsAsFactors = FALSE,
                          fileEncoding = "UTF-8")
      print(results[, c("sentence_id", "speaker", "entity", "tag", "score")],
            row.names = FALSE, digits = 4)
      cat("\nSaved model predictions. We check the labels against the original sentences.\n")
      return(invisible(results))
    }

    for (p in c("reticulate", "flaiR", "jsonlite")) {
      if (!requireNamespace(p, quietly = TRUE)) stop("Install the R package: ", p)
    }
    python <- Sys.getenv("W14_FLAIR_PYTHON", unset = "")
    if (!nzchar(python)) python <- Sys.getenv("RETICULATE_PYTHON", unset = "")
    if (!nzchar(python) || !file.exists(path.expand(python))) {
      stop("In a fresh R session, set W14_FLAIR_PYTHON to an existing Python ",
           "executable with Flair installed. We can use mode = 'saved' to ",
           "read the supplied predictions without setting up Python.")
    }
    # Namespace calls avoid flaiR's interactive environment setup on attach.
    Sys.setenv(RETICULATE_PYTHON = path.expand(python))
    reticulate::use_python(path.expand(python), required = TRUE)
    flair <- flaiR::import_flair()
    torch <- reticulate::import("torch")
    reticulate::py_set_attr(flair, "device", torch$device("cpu"))
    torch$set_num_threads(1L)
    flair$set_seed(2026L)

    model_id <- "flair/ner-english-fast"
    # Existing local model weights can keep the rerun offline. On another
    # computer, the official model ID downloads the model on its first use.
    model_path <- Sys.getenv("W14_NER_MODEL", unset = "")
    cache <- path.expand("~/.flair/models/ner-english-fast")
    cached <- if (dir.exists(cache)) list.files(cache,
      pattern = "pytorch_model.bin$", recursive = TRUE, full.names = TRUE) else character()
    if (!nzchar(model_path) && length(cached)) model_path <- cached[[1]]
    if (!nzchar(model_path)) model_path <- model_id
    tagger <- flaiR::load_tagger_ner(model_path, show_tags = FALSE)

    extraction_warnings <- character()
    started <- format(Sys.time(), "%Y-%m-%d %H:%M:%S %z", tz = "Asia/Taipei")
    predictions <- withCallingHandlers(
      flaiR::get_entities(
        texts = sentences$text, doc_ids = sentences$sentence_id,
        tagger = tagger, show.text_id = TRUE,
        batch_size = 2L, device = "cpu", verbose = FALSE),
      warning = function(w) {
        extraction_warnings <<- c(extraction_warnings, conditionMessage(w))
      })
    predictions <- as.data.frame(predictions)
    names(predictions)[names(predictions) == "doc_id"] <- "sentence_id"
    predictions$doc_id <- sentences$doc_id[match(predictions$sentence_id,
                                              sentences$sentence_id)]
    predictions$speaker <- sentences$speaker[match(predictions$sentence_id,
                                                sentences$sentence_id)]
    predictions$sentence_number <- sentences$sentence_number[
      match(predictions$sentence_id, sentences$sentence_id)]
    predictions <- predictions[, c("sentence_id", "doc_id", "speaker",
      "sentence_number", "text_id", "entity", "tag", "score")]
    write.csv(predictions, result_file, row.names = FALSE, fileEncoding = "UTF-8")

    metadata <- reticulate::import("importlib.metadata")
    runtime <- list(
      started = started,
      completed = format(Sys.time(), "%Y-%m-%d %H:%M:%S %z", tz = "Asia/Taipei"),
      timezone = "Asia/Taipei",
      record_type = "New classroom NER inference on six original budget-speech sentences",
      model = model_id, device = "cpu", seed = 2026L,
      n_sentences = nrow(sentences), n_entities = sum(!is.na(predictions$entity)),
      model_file_md5 = if (file.exists(model_path)) unname(tools::md5sum(model_path)) else NA,
      R = as.character(getRversion()),
      flaiR = as.character(utils::packageVersion("flaiR")),
      reticulate = as.character(utils::packageVersion("reticulate")),
      python = reticulate::import("platform")$python_version(),
      flair = metadata$version("flair"), torch = metadata$version("torch"),
      transformers = metadata$version("transformers"),
      sentence_segmentation = "quanteda::tokens(what = 'sentence'), quanteda 4.3.1",
      extraction_warnings = extraction_warnings,
      interpretation = "Predicted spans and categories, not independently validated reference labels")
    jsonlite::write_json(runtime, file.path(lab_dir, "results", "ner-runtime.json"),
                         pretty = TRUE, auto_unbox = TRUE, na = "null")
    run_w14_ner("saved")
  }
})

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  mode <- if ("--infer" %in% args) "infer" else "saved"
  run_w14_ner(mode)
}
