# Immigration contexts: flaiR and conText

We use **immigration** contexts to show how a word-vector matrix produced through flaiR becomes an input to conText in R. This classroom example follows the [flaiR tutorial](https://davidycliao.github.io/flaiR/articles/tutorial.html#extending-contexts-embedding-regression) and the [conText workflow](https://github.com/prodriguezsosa/conText).

| File | Contents |
|---|---|
| `congress-sample.csv` | 400 supplied Congressional Record texts, original IDs `text1`–`text400`, and the original party, gender and NOMINATE metadata. |
| `fasttext-subset.csv` | 500 words × 300 actual FastText coordinates, extracted through flaiR/Flair. The first column supplies word row names. |
| `fasttext-transform.csv` | Matching 300 × 300 à la carte transformation, estimated from this sample's co-occurrence matrix and the exported FastText vectors. The first column supplies coordinate row names. |
| `provenance.json` | Model identity, extraction route, preparation rules, package versions and SHA-256 checksums. |

The corpus is `conText::cr_sample_corpus` from conText 3.0.0. Its source is the [Stanford Congressional Record collection](https://data.stanford.edu/congress_text), covering the 111th–114th Congresses. The package sample has 100 documents in each D/F, D/M, R/F and R/M combination after an immigration-term selection. Its text is already lowercased and prepared. We export those supplied strings unchanged; this file is not a new transcription of the original speeches. `party` uses D/R; `gender` uses the supplied F/M categories; `nominate_dim1` is retained as metadata and is not a predictor in this exercise.

We take only the **500 word names** from `conText::cr_glove_subset` to keep the download small. We do **not** reuse its GloVe coordinates or `cr_transform`. The actual values come from cached **FastText English news vectors**, Flair alias `en-news`, loaded by `flaiR::flair_embeddings()$WordEmbeddings` and extracted by `flaiR::process_embeddings()`. The complete pretrained model stays outside the student download. No model download, API key or Python session is required for the classroom regression.

FastText vectors are from the [English pretrained model collection](https://fasttext.cc/docs/en/english-vectors.html), distributed under **CC BY-SA 3.0**. Credit: Tomas Mikolov and colleagues, *Advances in Pre-Training Distributed Word Representations* (2018), and the FastText authors. This 500-word numerical subset preserves the original vector values and carries that attribution and license. Model/cache checksums are in the provenance record.

## How the package inputs connect

flaiR supplies `Sentence`, `WordEmbeddings("en-news")` and `process_embeddings()`. The result is a numerical R matrix with **word names as rows** and **300 coordinates as columns**. conText matches those row names to text features through `pre_trained`.

`compute_transform()` estimates the matching transformation from the corpus co-occurrence matrix and these same FastText vectors. Both `dem()` and `conText()` receive `pre_trained = fasttext`, `transform_matrix = ft_transform` and `transform = TRUE`.

The functions have different text inputs: **`dem()` takes the context DFM; `conText()` takes the tokenized corpus directly.** The `dem` object is a separate structural check, rather than the `data` argument for `conText()`.

We preserve gaps from the first stopword removal onward and retain words with at least five corpus occurrences. Both calls use exact **immigration** and a six-position window on each side. We inspect **924 context rows × 300 coordinates**, attached metadata and model row names. The classroom case stops at this package handoff.

The [recorded structural checks](../../results/immigration-integration-output.txt) and [summary](../../results/immigration-integration-summary.json) cover these inputs and object dimensions.

## Reproduce the integration workflow

Open `W14_lab.Rproj` and run [Immigration_Embedding_W14.R](../../source/Immigration_Embedding_W14.R) from the W14 folder. It reads the three CSVs, constructs context vectors, passes the matching pair to conText and prints object structures.

[Immigration_Preparation_W14.R](../../source/Immigration_Preparation_W14.R) is optional pre-class preparation. It shows the actual FastText extraction and matching transformation, plus commented examples for GloVe, Flair character-language-model embeddings and Transformer word embeddings. Those additional models are not executed or downloaded. Changing embedding families requires a matching preparation and transformation; contextual models also require real context.
