# Taiwanese political comments

This case reuses the human-reference data supplied for Week 6. The related study is Chih-Chien Wang, Min-Yuh Day and Chun-Lian Wu (2022), [“Political Hate Speech Detection and Lexicon Building: A Study in Taiwan”](https://doi.org/10.1109/ACCESS.2022.3160712), *IEEE Access* 10: 44337–44346.

`reference.csv` is a byte-identical copy of `W6/lab/Data/hate_speech_reference.csv`. It contains **1,968 comments: 209 `HateSpeech` and 1,759 `NonHateSpeech`**. We retain the original Chinese text, document IDs and final human-reference labels. The earlier Week 6 preparation removed eight rows with conflicting labels and 24 duplicate rows from the 2,000-row reference export.

`source` identifies the original validation spreadsheet channel (`BERT`, `Lexicon`, or their combination). It does **not** contain a model prediction. This selected reference sample does not estimate hate-speech prevalence in Taiwan. The descriptive exercise fits no classifier and reports no prediction accuracy.

## Prepared word boundaries

`tokens.csv` has two columns: `doc_id` and `tokens`. The latter contains words separated by spaces. Joining by document ID preserves the reference row alignment. We prepare these boundaries once with `jiebaR` and the supplied `user-dictionary.txt`, which protects selected Taiwanese names, party names and political terms. The class reads the saved tokens and needs no additional segmentation package or model download.

Segmentation remains automatic. We review tokens against the original text before interpreting them. Written forms remain distinct: `台灣`, `臺灣` and `台灣人` do not automatically merge. The cooccurrence exercise uses the **exact token `台灣`**, found in **26 hate-reference and 195 non-hate-reference comments**. It therefore has fewer matches than a substring search for these two characters.

`prepare_tokens.R` records the optional preparation step. Run it from the supplied W14 folder if reproducing segmentation. The main class script, `lab/source/Taiwan_Hate_Speech_W14.R`, uses the supplied CSVs directly.

## Reading the comparison

Keyness compares full raw word counts and reports rates per 1,000 retained word tokens. Its chart displays six words in each direction, after requiring at least ten comments of support and removing documented display stopwords. The display filter does not alter the full matrix or group denominators. Negation and pronouns remain available for reading.

Cooccurrence records whether a neighbour appears anywhere in the same complete comment as `台灣`. Repetition within a comment still counts once. Both groups share the same neighbour list. The chart highlights observed percentage-point gaps among words with at least ten pooled pair-comments. This selection is exploratory.

The comments containing `台灣` average **103.27 words in the hate-reference group and 40.04 in the non-hate-reference group**. Longer comments give more opportunities for shared mention. These percentages therefore describe the selected comments and cannot by themselves identify a hostile relationship. We return to the original wording and its reference label before interpreting the target or meaning of a claim.

Exact file hashes and preparation details are in [provenance.json](provenance.json). Counts, denominators and the run record are supplied in `lab/results/hate-*`.

The PNG-saving calls use the standard R Cairo device (`device = grDevices::png, type = "cairo"`) to render Chinese labels. No font package is required for the class route.
