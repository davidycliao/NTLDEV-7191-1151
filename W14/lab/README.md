# Week 14 Lab: four measurement questions

[Handout](Lab_Session_W14.html) · [QMD](Lab_Session_W14.qmd) · [RStudio project](../W14_lab.Rproj) · [Exact slide code](../classroom/W14_Slide_Code.R)

We ask how to build a text measure we can explain and check. We follow each case as **question → method flow → standard R code → result or object check** in one R session, with 15 minutes each for Cases 1 and 2, and ten minutes each for NER and the flaiR-to-conText connection. Setup is **16:30–16:35** (P00–P01).

| Case | Time | One focus and matching script blocks |
|---|---|---|
| 1 | 16:35–16:50 · 15 min | Review unigram baselines (P02–P09), then count 2–5-word TextRank phrases, fit their own Wordfish model and compare feature plots (Q01–Q08). |
| 2 | 16:50–17:05 · 15 min | Compare Taiwan comments by human hate-speech reference label using keyness and co-occurrence; H01–H05. |
| 3 | 17:05–17:15 · 10 min | Review person aliases, then count and inspect predicted LOC strings; N01–N02. |
| 4 | 17:15–17:25 · 10 min | Connect flaiR word vectors to `dem()` and `conText()` inputs; E01–E04. |

We check source text and ask questions within each case. Case 4 ends at **17:25**.

Cases 1 and 3 use the fourteen Week 8 Irish budget speeches. Case 2 reuses the Week 6 human-reference Taiwan political comments. Case 4 uses an English Congressional Record immigration sample with small FastText tables prepared through flaiR. The original English/German coal-context exercise, full term/actor networks and DAGs remain optional appendix material; fuller technical explanations are collapsed there.

## Run the core cases

Keep the `W14` folder intact and open `W14_lab.Rproj`. Install the eight core packages on the preparation slide before class. Copy and run the classroom blocks in order, from top to bottom, in the same R session. Code on later pages uses the objects created on earlier pages. Optional preparation examples explain how inputs were produced; we run them only when separately regenerating those inputs.

The [exact slide-code file](../classroom/W14_Slide_Code.R) contains those same blocks, with slide headings. Use it to catch up if a block was missed. All data/counting transformations, model fits and plotting calls are visible in the slides. Figures appear in RStudio's Plots pane; Wordfish, hate-speech and LOC PNGs are saved to `output/`.

Prepared Chinese word segmentation, POS labels, NER spans, manual alias decisions and small FastText vector/transform tables are supplied. We calculate the counts, Wordfish models, graph data and plots in Cases 1–3. Case 4 constructs the conText objects from the supplied FastText inputs and checks their structure. No language-model download or API call is needed. The separate Case 1, Case 2 and Case 3–4 slide-code companions are in `lab/source/`. Older helper-based code remains optional preparation reference. The optional cross-lingual code is in [Crosslingual_Embedding_W14.R](source/Crosslingual_Embedding_W14.R).

Case 1's **new 11 December run** uses NOUN/VERB/ADJ candidates without English stopwords. The default TextRank rule selects 705 terms from 2,115 graph terms. One shared vocabulary yields 586 count features after a two-speech frequency rule; the POS-only recipe has 1,560. The original Week 8 word-form recipe keeps stopwords and uses no frequency trim, giving 4,885 features. All three fits keep the same fourteen speeches. The three-panel figure compares within-model ranks on identical speaker rows, without intervals. Original–POS, original–TextRank and POS–TextRank rank correlations are 0.802, 0.820 and 0.991. Original → POS also changes lemmas, stopwords and the frequency rule; the differences compare whole preparation recipes rather than isolate a POS effect. **Wordfish receives raw counts, not TextRank scores.**

The main feature plot now compares **TextRank words** with **TextRank phrases of two to five words**, using two actual fitted Wordfish models. The word model has **586 features**; the phrase model has **425 features and 1,807 retained occurrences**, with a minimum of **17 retained phrase occurrences in one speech**. We form phrases within original sentences, keep ineligible POS occurrences as gaps, count overlapping 2–5-token sequences and retain phrases found in at least two speeches. Both fits use the same fourteen speeches and anchor order. **The word–phrase rank correlation is about 0.464.**

All **1,011 feature points** remain visible. Six word examples and all seven phrases occurring at least twenty times across at least three speeches receive blue labels. Examples include *child benefit*, *social welfare* and *public service*, alongside *next year*. Clear topic labels need not strongly discriminate: child benefit and social welfare lie near beta zero in this phrase fit. The sparse counts, overlapping features and changed document ordering make this a sensitivity comparison, rather than evidence that the phrase scale is automatically better. We return to the original passages and would use an independent benchmark to evaluate a political interpretation.

Beta describes association with each fitted dimension; psi is a model baseline-usage parameter. Common display limits aid visual comparison, while the coefficients remain model-specific. The earlier three-unigram word-parameter figure and shared-word/free-axis plot remain **collapsed optional reference**. The three baseline rank comparison above is preserved.

The [unigram Case 1 script](source/Irish_Budget_Keywords_W14.R) retains the original/POS/TextRank models and their rank plots. The new [word–phrase comparison script](source/TextRank_Phrase_Comparison_W14.R) includes setup and the full Q01–Q08 counting, fitting and plotting route. See the [new comparison figure](../assets/results/textrank-phrase-comparison.png), [phrase vocabulary](results/textrank-phrase-vocabulary.csv), [fitted parameters](results/textrank-phrase-word-parameters.csv) and [run record](results/textrank-phrase-summary.json). The earlier whole-POS-phrase exercise remains separate optional material. Neither adjacent n-grams nor the supplied `parser = "none"` annotation constitute dependency-based compound-noun extraction.

Case 2 reuses **1,968 Taiwan political comments: 209 HateSpeech and 1,759 NonHateSpeech**, using the supplied final human reference labels. We read prepared Chinese words, calculate descriptive keyness and compare the neighbours of *Taiwan* within whole comments. The same word can appear under either label, so we return to the original text before interpreting it. The [standalone R script](source/Taiwan_Hate_Speech_W14.R), [source notes](data/taiwan-hate/README.md) and [run record](results/hate-run-metadata.json) are supplied. These selected validation comments describe our sample rather than the prevalence of hate speech in Taiwan.

Case 3 maps `Ahern` (one mention) and `Bertie Ahern` (four) to `bertie_ahern`, using the source contexts in the worked review. The full fourteen-speech review retains 70 mentions of 33 politicians; the six-sentence NER demonstration is a separate sample. Counts describe attention, not approval or influence.

Case 3 also counts **226 predicted LOC spans with 96 exact written forms**, found in 148 source sentences across 13 of the fourteen speeches. We plot the ten most frequent strings, calculate separate sentence/speech coverage and return to three source examples. *Ireland* has 73 mentions in 73 sentences and 11 speeches; *Border* has eight mentions in seven sentences. These are model-candidate counts, with exact forms preserved rather than unique geocoded places. Sainsburys can be a physical shop in Newry, while Lisbon can refer to the treaty in context. We define the geographical level and inspect the wording before interpreting the measure. The [LOC script](source/Geographical_Terms_W14.R), [full counts](results/loc-counts.csv) and [source checks](results/loc-examples.csv) are supplied. No model download or new API call is needed.

Case 4 adapts the [flaiR + conText immigration tutorial](https://davidycliao.github.io/flaiR/articles/tutorial.html#extending-contexts-embedding-regression), *Extending conText's Embedding Regression*. We focus on the package connection: **produce word vectors through flaiR → estimate a matching transformation → build a context matrix → pass the same inputs to conText**. The optional preparation walkthrough shows `Sentence`, `WordEmbeddings("en-news")`, `$embed()` and `process_embeddings()`. This turns Flair's token embeddings into a numerical R matrix with word row names. `compute_transform()` prepares a transformation from the same corpus and vectors.

In the guided R route, we read the two prepared CSVs and supply the same `pre_trained = fasttext` and `transform_matrix = ft_transform` pair to `dem()` and `conText()`. `dem()` takes the extracted context DFM; `conText()` takes the full prepared tokenized corpus in `data = toks_clean` and constructs contexts internally. We inspect word rows, context rows, coordinate dimensions and retained party/gender fields. No model download or Python session is needed for this route. The broader model-family overview is optional reference. See the [integration workflow script](source/Immigration_Embedding_W14.R), [optional preparation script](source/Immigration_Preparation_W14.R) and [input/provenance notes](data/immigration/README.md).

The original 30-contribution, 29-speaker English/German coal-context example is **optional**. Its 58 paired profiles, 512-coordinate vectors and saved whole-speaker permutation check remain in the collapsed cross-lingual appendix. That sentence-context pilot remains separate from the main conText à la carte example.

The core cases use standard functions directly. The following teaching-specific preparation helpers are **optional technical reference**, outside the classroom copy-and-run route:

```r
source("lab/source/NER_Case_Study_W14.R")
ner_case <- run_w14_ner_case()
source("lab/source/Embedding_Regression_W14.R")
embedding <- run_embedding_regression()
```

## Optional extensions and fresh inference

The complete support code and saved outputs remain supplied. For later practice, opt in to term co-occurrence:

```r
# Optional graph packages only:
# install.packages(c("igraph", "ggraph"))
Sys.setenv(W14_OPTIONAL_NETWORK = "true")
source("classroom/W14.R", echo = TRUE)
Sys.unsetenv("W14_OPTIONAL_NETWORK")
```

Other opt-in graph exercises use the supplied records:

```r
source("lab/source/People_Network_W14.R")
people <- run_people_network("saved")
source("lab/source/Political_Relations_W14.R", echo = TRUE)
source("lab/source/Analyse_Dyads_W14.R", echo = TRUE)
source("lab/source/DAG_Supplement_W14.R", echo = TRUE)
```

Term edges count same-sentence co-occurrence; people edges count two reviewed politicians named in one sentence unit. Neither implies cooperation. The separate political-dyad exercise uses five manual passage annotations, retains unclear cases and distinguishes 177 unreviewed directions. The DAG checks the structure of selected stated causal beliefs, not whether those beliefs are true.

Fresh annotation and rebuilding the POS phrase tables are optional preparation steps documented in the handout. The core classroom script reads the supplied files directly. Fresh Flair predictions or multilingual encoding require separately prepared Python environments; large model weights are not bundled. The handout retains the full instructions. To print additional saved-vector diagnostics, set `W14_OPTIONAL_DIAGNOSTICS=true` before sourcing the script.

## Render the handout

From the repository root:

```bash
quarto render W14/lab/Lab_Session_W14.qmd --to html
```

Rendering displays the code and recorded outputs without running analysis, installing packages or downloading models.
