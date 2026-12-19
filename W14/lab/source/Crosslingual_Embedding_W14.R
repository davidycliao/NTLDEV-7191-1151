# Optional English/German coal-context example. Run from W14.
library(ggplot2)

# Lab extension: Read and align the saved vectors
profiles <- read.csv(
  "lab/results/embedding-profiles.csv")
profile_vectors <- read.csv(
  "lab/results/embedding-profile-vectors.csv")

# Lab extension: Read and align the saved vectors
profile_vectors <- profile_vectors[
  match(profiles$profile_id,
        profile_vectors$profile_id), ]
stopifnot(identical(profiles$profile_id,
                    profile_vectors$profile_id))
Y <- as.matrix(profile_vectors[-1])
dim(Y)
# [1] 58 512

# Lab extension: Build the predictors and fit the regression
profiles$stance_centered <- profiles$human_stance -
  mean(profiles$human_stance)
profiles$language_DE <- as.integer(
  profiles$language == "DE")
X <- model.matrix(
  ~ stance_centered + language_DE, data = profiles)

# Lab extension: Build the predictors and fit the regression
embedding_fit <- lm.fit(x = X, y = Y)
coefficient_lengths <- sqrt(
  rowSums(embedding_fit$coefficients^2))
round(coefficient_lengths[
  c("stance_centered", "language_DE")], 3)
# stance_centered  language_DE
#           0.275        0.224

# Lab extension: Recompute the check from saved shuffles
permutations <- read.csv(
  "lab/results/embedding-permutations.csv")
observed_norm <- unname(
  coefficient_lengths["stance_centered"])
permutation_p <- (1 + sum(
  permutations$stance_norm >= observed_norm)) /
  (1 + nrow(permutations))
permutation_p
# [1] 0.069

# Lab extension: Recompute the check from saved shuffles
hist(permutations$stance_norm, breaks = 30,
  col = "grey80", border = "white",
  xlab = "Coefficient length after shuffling attitudes",
  main = "Current result versus saved shuffles")
abline(v = observed_norm, col = "firebrick", lwd = 2)

# Lab extension: Return to the two source-language versions
bilingual_examples <- read.csv(
  "lab/results/embedding-bilingual-example.csv")
bilingual_examples[c("speaker", "language", "text")]

# Lab extension: Return to the two source-language versions
nrow(profiles)
# [1] 58
length(unique(profiles$speaker_id))
# [1] 29
table(profiles$language)
# DE EN
# 29 29
