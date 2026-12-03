# W13: exploratory Wordfish scaling of our thirteen generated statements.
# We can run this file from notebooks/ in RStudio, or use Rscript with its path.
# We use text counts, not the assistant ratings or the survey calibration data.
# Method: https://quanteda.io/reference/textmodel_wordfish.html

suppressPackageStartupMessages({
  library(quanteda)
  library(quanteda.textmodels)
  library(ggplot2)
})

# 1. We choose the saved statements. Ratings are excluded from the fitted count matrix.
PROFILE_SET <- "policy"  # "policy" is the current MAS run; "original" is the archived baseline.
input_files <- c(policy = "mas-policy-results.csv", original = "thirteen-country-results.csv")
output_prefixes <- c(policy = "wordfish-policy-statements", original = "wordfish-generated-statements")
if (!PROFILE_SET %in% names(input_files)) stop("PROFILE_SET must be policy or original.")
output_prefix <- unname(output_prefixes[PROFILE_SET])
script_arg <- grep("^--file=", commandArgs(), value = TRUE)
lab_dir <- if (length(script_arg)) {
  normalizePath(file.path(dirname(sub("^--file=", "", script_arg[1])), ".."))
} else {
  normalizePath("..")  # We source this file with notebooks/ as our working directory.
}
input_path <- file.path(lab_dir, "results", unname(input_files[PROFILE_SET]))
if (!file.exists(input_path)) stop("We run from notebooks/ or use Rscript with this file's full path.")
input_md5 <- unname(tools::md5sum(input_path))
recorded <- read.csv(input_path, stringsAsFactors = FALSE, fileEncoding = "UTF-8")
texts <- recorded[c("country", "statement")]
stopifnot(nrow(texts) == 13, !anyNA(texts), !anyDuplicated(texts$country))
results_dir <- file.path(lab_dir, "results")
# The flat Lab ZIP keeps assets inside its root; the repository keeps them one level above lab/.
asset_paths <- c(file.path(lab_dir, "assets", "lab"),
                 file.path(lab_dir, "..", "assets", "lab"))
figure_dir <- asset_paths[dir.exists(asset_paths)][1]
if (is.na(figure_dir)) stop("We keep the supplied assets/lab/ folder with this exercise.")

# 2. We count English words after removing role-label boilerplate.
# We retain negation and contrast words when they occur in the stopword list.
# We do not stem, weight by TF-IDF, or choose terms using ratings or survey means.
role_words <- c(
  "romania", "romanian", "poland", "polish", "greece", "greek", "italy", "italian",
  "lithuania", "lithuanian", "sweden", "swedish", "hungary", "hungarian",
  "spain", "spanish", "netherlands", "dutch", "germany", "german", "france", "french",
  "finland", "finnish", "denmark", "danish", "leader", "leaders", "prime",
  "minister", "ministers", "president", "presidents"
)
role_words <- unique(c(role_words, paste0(role_words, "'s"), paste0(role_words, "’s")))
function_words <- setdiff(stopwords("en"), c("no", "not", "nor", "but", "while", "however", "only"))
toks <- tokens(texts$statement, remove_punct = TRUE, remove_symbols = TRUE,
               remove_numbers = TRUE, remove_url = TRUE)
docnames(toks) <- texts$country
raw_counts <- dfm(tokens_tolower(toks))
toks <- tokens_tolower(toks) |>
  tokens_remove(c(function_words, role_words), valuetype = "fixed")
clean_counts <- dfm(toks)
# Requiring two documents reduces dependence on one-off wording in these short texts.
counts <- dfm_trim(clean_counts, min_docfreq = 2)
stopifnot(ndoc(counts) == 13, nfeat(counts) > 1, all(ntoken(counts) > 0))
preparation <- data.frame(
  country = docnames(counts),
  tokens_after_tokenization = as.integer(ntoken(raw_counts)),
  tokens_after_label_and_stopword_removal = as.integer(ntoken(clean_counts)),
  tokens_retained = as.integer(ntoken(counts)),
  features_retained = as.integer(ntype(counts))
)

# 3. We fit Poisson Wordfish and choose an arbitrary sign.
# dir makes theta[Romania] < theta[Denmark]. It does not define a political scale.
anchors <- match(c("Romania", "Denmark"), docnames(counts))
fit_warnings <- character()
fit <- withCallingHandlers(
  textmodel_wordfish(counts, dir = anchors, dispersion = "poisson",
                    tol = c(1e-6, 1e-8), abs_err = TRUE),
  warning = function(w) fit_warnings <<- c(fit_warnings, conditionMessage(w))
)
finite_estimates <- all(is.finite(c(fit$theta, fit$se.theta, fit$beta, fit$psi, fit$alpha)))
if (!finite_estimates) stop("Non-finite Wordfish estimates: we inspect warnings before interpreting this fit.")
stopifnot(fit$theta[anchors[1]] < fit$theta[anchors[2]], all(fit$se.theta > 0))
positions <- data.frame(
  country = fit$docs, theta = fit$theta, se_theta = fit$se.theta,
  interval_low = fit$theta - 1.96 * fit$se.theta,
  interval_high = fit$theta + 1.96 * fit$se.theta
)
# Display-only affine rescaling; the fitted theta, SE and sign are untouched.
# We keep uncertainty intervals untrimmed, even outside the plotted 0–7 range.
if (PROFILE_SET == "policy") {
  theta_min <- min(positions$theta)
  theta_range <- diff(range(positions$theta))
  stopifnot(is.finite(theta_range), theta_range > 0)
  display_factor <- 7 / theta_range
  positions$wordfish_0_7 <- 7 * (positions$theta - theta_min) / theta_range
  positions$se_wordfish_0_7 <- display_factor * positions$se_theta
  positions$interval_low_0_7 <- positions$wordfish_0_7 - 1.96 * positions$se_wordfish_0_7
  positions$interval_high_0_7 <- positions$wordfish_0_7 + 1.96 * positions$se_wordfish_0_7
}

terms <- data.frame(
  feature = fit$features, beta = fit$beta, psi = fit$psi,
  total_count = as.integer(colSums(counts)),
  document_frequency = as.integer(docfreq(counts)),
  documents = vapply(seq_len(nfeat(counts)), function(j) {
    paste(docnames(counts)[as.numeric(counts[, j]) > 0], collapse = "; ")
  }, character(1))
)
terms <- terms[order(terms$beta, terms$feature), ]
rownames(terms) <- NULL

# We compare with the saved RA judgments only after fitting the text counts.
# Both ranks put the highest observed value first; Wordfish's sign remains arbitrary.
position_columns <- c("country", "theta", "se_theta",
                      if (PROFILE_SET == "policy") c("wordfish_0_7", "se_wordfish_0_7",
                                                    "interval_low_0_7", "interval_high_0_7"))
comparison <- merge(recorded[c("country", "rating")], positions[position_columns],
                    by = "country", sort = FALSE)
names(comparison)[names(comparison) == "rating"] <- "ra_rating_1_7"
comparison$ra_midrank <- rank(-comparison$ra_rating_1_7, ties.method = "average")
comparison$wordfish_rank <- rank(-comparison$theta, ties.method = "average")
figure1_order <- c("Romania", "Poland", "Greece", "Italy", "Lithuania", "Hungary", "Spain",
                   "Netherlands", "Germany", "France", "Sweden", "Finland", "Denmark")
comparison <- comparison[match(figure1_order, comparison$country), ]
rownames(comparison) <- NULL
stopifnot(nrow(comparison) == 13, !anyNA(comparison),
          all(comparison$ra_rating_1_7 %in% 1:7))
spearman_ra_theta <- cor(comparison$ra_rating_1_7, comparison$theta, method = "spearman")

# This installed package exposes no convergence flag or iteration count.
# Finite estimates and absent warnings are useful checks, not proof of convergence.
convergence_status <- paste0("Not exposed by quanteda.textmodels ", packageVersion("quanteda.textmodels"),
                             "; formal convergence is not certified")
diagnostics <- data.frame(
  item = c("input_file", "input_md5", "profile_set", "run_utc", "R", "quanteda", "quanteda.textmodels", "ggplot2",
           "documents", "features_before_rare_term_removal", "features_retained", "tokens_retained",
           "min_document_frequency", "matrix", "stemming", "sign_anchors", "dispersion", "priors",
           "tolerances", "absolute_error_convergence", "finite_estimates", "fit_warning_count", "fit_warnings",
           "convergence_status", "uncertainty", "interpretation",
           "ra_midrank_order", "wordfish_rank_order", "spearman_ra_theta", "comparison_interpretation"),
  value = c(file.path("results", unname(input_files[PROFILE_SET])), input_md5, PROFILE_SET,
            format(Sys.time(), tz = "UTC", usetz = TRUE), R.version.string,
            as.character(packageVersion("quanteda")), as.character(packageVersion("quanteda.textmodels")),
            as.character(packageVersion("ggplot2")), ndoc(counts), nfeat(clean_counts), nfeat(counts),
            sum(counts), 2, "Unweighted integer token counts; no TF-IDF", "None",
            "Romania < Denmark; arbitrary orientation, not substantive anchors", "poisson", "Inf, Inf, 3, 1",
            "1e-6, 1e-8", "TRUE", finite_estimates, length(fit_warnings),
            if (length(fit_warnings)) paste(fit_warnings, collapse = " | ") else "None reported",
            convergence_status, "theta +/- 1.96 * model SE; conditional on this Poisson model, not population intervals",
            "Exploratory lexical axis among thirteen short model-generated texts; not EU willingness or a validated population measure",
            "Descending RA rating; highest = 1; average tied ranks",
            "Descending theta; highest = 1; arbitrary sign",
            spearman_ra_theta,
            "Descriptive association of two readings of the same texts; not accuracy or independent validation. Reversing theta reverses rho.")
)
if (PROFILE_SET == "policy") {
  diagnostics <- rbind(diagnostics, data.frame(
    item = c("display_rescaling", "display_theta_min", "display_theta_max", "display_factor",
             "display_uncertainty", "display_interpretation", "comparison_figure"),
    value = c("7 * (theta - min(theta)) / (max(theta) - min(theta)); automatic within this 13-text fit",
              theta_min, max(positions$theta), display_factor,
              "SE multiplied by 7/range(theta); CIs transformed without clipping, including values outside 0–7",
              "Relative positions among these thirteen texts; not willingness scores; values change with the fitted text set",
              "Point estimates only on a common 0–7 display range; RA remains a 1–7 rubric; uncertainty is retained in CSVs")
  ))
}
write.csv(positions, file.path(results_dir, paste0(output_prefix, "-positions.csv")), row.names = FALSE)
write.csv(terms, file.path(results_dir, paste0(output_prefix, "-terms.csv")), row.names = FALSE)
write.csv(preparation, file.path(results_dir, paste0(output_prefix, "-preparation.csv")), row.names = FALSE)
write.csv(diagnostics, file.path(results_dir, paste0(output_prefix, "-diagnostics.csv")), row.names = FALSE)

# 4. We display the two readings on separate scales.
if (PROFILE_SET == "policy") {
  write.csv(comparison, file.path(results_dir, paste0(output_prefix, "-comparison.csv")), row.names = FALSE)
  ra <- data.frame(country = comparison$country, value = comparison$ra_rating_1_7,
                   lower = comparison$ra_rating_1_7, upper = comparison$ra_rating_1_7,
                   measure = "RA willingness rating (1–7)")
  wf <- data.frame(country = comparison$country, value = comparison$wordfish_0_7,
                   lower = comparison$interval_low_0_7, upper = comparison$interval_high_0_7,
                   measure = "Wordfish position (rescaled 0–7)")
  paired <- rbind(ra, wf)
  panel_order <- c("RA willingness rating (1–7)", "Wordfish position (rescaled 0–7)")
  paired$country <- factor(paired$country, levels = rev(figure1_order))
  paired$measure <- factor(paired$measure, levels = panel_order)
  bounds <- data.frame(country = factor(rep(figure1_order[1], 2), levels = rev(figure1_order)),
                       value = c(0, 7),
                       measure = factor(rep(panel_order[1], 2), levels = panel_order))
  comparison_plot <- ggplot(paired, aes(x = value, y = country)) +
    geom_blank(data = bounds) +
    geom_point(aes(colour = measure), size = 3.1) +
    facet_grid(. ~ measure) +
    scale_colour_manual(values = c("#247BAF", "#315858"), guide = "none") +
    scale_x_continuous(limits = c(0, 7), breaks = 0:7) +
    scale_y_discrete(limits = rev(figure1_order)) +
    labs(title = "Same MAS texts: RA ratings and Wordfish",
         subtitle = paste("13 statements |", nfeat(counts), "terms | common 0–7 display range; different meanings"),
         x = NULL, y = NULL,
         caption = "RA rubric: 1–7 (0 is unused). Wordfish: relative positions among these 13 texts, not willingness scores.\nPoint estimates only; raw and rescaled uncertainty remain in the Lab CSVs.") +
    theme_minimal(base_size = 15) +
    theme(panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
          strip.text = element_text(face = "bold", size = 16), panel.spacing = grid::unit(1.2, "lines"),
          plot.title = element_text(face = "bold", size = 20),
          plot.subtitle = element_text(size = 13), plot.caption = element_text(hjust = 0, size = 11),
          axis.text.y = element_text(size = 18), axis.text.x = element_text(size = 15),
          plot.margin = margin(12, 14, 10, 10))
  ggsave(file.path(figure_dir, "wordfish-policy-comparison.png"), comparison_plot,
         width = 14, height = 5.5, dpi = 180, bg = "white")
} else {
# Archived mode keeps the original single-axis plotting method.
plot_data <- positions
plot_data$country <- factor(plot_data$country, levels = positions$country[order(positions$theta)])
p <- ggplot(plot_data, aes(x = theta, y = country)) +
  geom_vline(xintercept = 0, linewidth = 0.35, colour = "grey75") +
  geom_errorbar(aes(xmin = interval_low, xmax = interval_high), orientation = "y",
                width = 0.18, linewidth = 0.65, colour = "#6B8E8A") +
  geom_point(size = 2.8, colour = "#315858") +
  labs(title = "Wordfish: generated statements",
       subtitle = paste(ndoc(counts), "texts |", nfeat(counts), "terms | arbitrary sign"),
       x = "Wordfish position (theta)", y = NULL,
       caption = "Bars: theta +/- 1.96 x model SE (Poisson model).\nExploratory lexical axis; no formal convergence flag.") +
  theme_minimal(base_size = 14) +
  theme(panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 18),
        plot.subtitle = element_text(size = 12), plot.caption = element_text(hjust = 0, size = 11),
        axis.text.y = element_text(size = 18), axis.text.x = element_text(size = 15),
        axis.title.x = element_text(size = 15), plot.margin = margin(12, 14, 10, 10))
ggsave(file.path(figure_dir, "wordfish-generated-statements.png"), p,
       width = 10, height = 7.5, dpi = 180, bg = "white")
}
stopifnot(identical(input_md5, unname(tools::md5sum(input_path))))

cat("Documents:", ndoc(counts), "| Retained features:", nfeat(counts), "| Retained tokens:", sum(counts), "\n")
print(positions, row.names = FALSE, digits = 4)
cat("\nStrongest negative-beta terms:\n")
print(head(terms, 10), row.names = FALSE, digits = 4)
cat("\nStrongest positive-beta terms:\n")
print(head(terms[order(-terms$beta, terms$feature), ], 10), row.names = FALSE, digits = 4)
cat("\nWordfish warnings:", if (length(fit_warnings)) paste(fit_warnings, collapse = " | ") else "None reported", "\n")
cat(convergence_status, "\n")

cat("Descriptive Spearman association (RA rating versus theta):", spearman_ra_theta, "\n")
cat("Theta sign is arbitrary; reversing it reverses this association. This is not accuracy.\n")
print(comparison, row.names = FALSE, digits = 4)
