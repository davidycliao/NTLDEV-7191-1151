# W14 data and annotation

## Original texts

`irish_budget2010.csv` is the same fourteen original Irish budget speeches used in Week 8. The debate took place on **9 December 2009** and concerned the **2010 budget**. Each row is a complete speech. We preserve the source text and keep `doc_id`, `speaker`, `party`, `budget_year` and `source_document` as metadata.

The CSV comes from `quanteda.textmodels::data_corpus_irishbudget2010`, package version 0.9.10. Source study: Will Lowe and Kenneth Benoit (2013), “Validating Estimates of Latent Traits from Textual Data Using Human Judgment as a Benchmark,” *Political Analysis*, 21(3), 298–313. [Article](https://doi.org/10.1093/pan/mpt002). [Original Dáil debate](https://www.oireachtas.ie/en/debates/debate/dail/2009-12-09/33/).

## Supplied UDPipe annotation

`irish_budget2010_udpipe.csv` contains the **new annotation generated for W14 on 9 December 2026**, using the original fourteen speeches. It is a saved model output, not human coding. The English model is `english-ewt-ud-2.5-191206.udpipe`, from [`jwijffels/udpipe.models.ud.2.5`](https://github.com/jwijffels/udpipe.models.ud.2.5), used through `udpipe` 0.8.16. We keep the default tokenizer and tagger and set `parser = "none"`. Dependency parsing is outside the core exercise.

The table has one row per annotated token, including `doc_id`, `paragraph_id`, `sentence_id`, `token_id`, `token`, `lemma` and `upos`. Token and sentence identifiers must be interpreted within their original document and paragraph. The `sentence` field repeats the original sentence so we can trace a selected term or network edge back to its context.

The annotation is supplied so we can run the core Lab without downloading a model during class. The optional handout shows the standard `udpipe_download_model()`, `udpipe_load_model()` and `udpipe_annotate()` calls for changed texts. The core script reads the supplied CSV directly. Model binaries are not part of the student bundle.

## Case 1: POS and TextRank keyword scaling

The primary **11 December 2026** classroom run uses the fourteen original speeches and their saved UDPipe annotation. It keeps candidate occurrences tagged **NOUN, VERB or ADJ**, excludes English stopwords and nonalphabetic terms, and uses lowercased lemmas with token fallback for missing lemmas.

We preserve the full original sequence when forming the TextRank input. Each document/paragraph/sentence key defines a group, followed by a missing-value boundary and an ineligible flag. This prevents graph links from crossing original sentence boundaries. The graph ranks eligible content-word terms; the selection is pooled across the corpus so every speech uses **one shared vocabulary**.

`textrank::textrank_keywords()` uses its standard top-one-third selection: **705 selected terms from 2,115 graph terms**. The primary features are the individual words in `textrank_result$terms`. We count eligible occurrences separately in each speech, retain features found in at least two speeches, and fit Wordfish to **raw counts**, never PageRank weights. A term's keyword importance and its fitted Wordfish discrimination are different quantities.

| Matrix | Speeches | Features used | Retained counts | Minimum counts per speech |
|---|---:|---:|---:|---:|
| Original W8 word-form recipe | 14 | 4,885 | 48,900 | 919 |
| POS content-word recipe | 14 | 1,560 | 18,387 | 368 |
| Shared TextRank vocabulary | 14 | 586 | 13,792 | 214 |

The original W8 recipe lowercases surface word forms and removes punctuation, symbols and numbers. It keeps stopwords, does not lemmatize and applies no frequency threshold. The other two recipes use candidate lemmas without English stopwords and the common two-speech threshold. Thus original → POS changes several preparation choices together, not POS alone.

All three Wordfish models use the same anchor order, **Bruton below Lenihan**, and the Poisson count setting. The original model retains W8's seed 7197; the two newer fits retain seed 71914. Spearman rank correlations are **0.8021978** for original–POS, **0.8197802** for original–TextRank and **0.9912088** for POS–TextRank. This reports how the orderings change across the three preparation recipes. The selected-vocabulary positions include Lenihan **2.262659**, Cowen **1.918589**, Gormley about **0.890**, and Higgins about **−1.115**. Signs and distances remain relative model units.

`quanteda.textplots::textplot_scale1d()` plots document positions with approximate intervals based on the model's standard errors. These do not include uncertainty over the selected vocabulary. Party appears only in the labels; it is not a training label. The complete input/import/fit/plot code is supplied in `lab/source/Irish_Budget_Keywords_W14.R`.

| Record in `lab/results/` | Contents |
|---|---|
| `keyword-matrix-sizes.csv` | Actual POS-baseline and selected-vocabulary dimensions and retained counts. |
| `keyword-textrank-terms.csv` | Graph terms and their TextRank scores. |
| `keyword-selected-vocabulary.csv` | The pooled selected word vocabulary before the document-frequency rule. |
| `keyword-positions.csv`, `keyword-three-way-positions.csv` | Original, POS and TextRank Wordfish positions and within-model ranks for the same fourteen speeches. |
| `keyword-three-way-correlations.csv` | The three pairwise Spearman rank correlations. |
| `keyword-word-weights.csv` | The selected model's feature weights and term frequencies. |
| `keyword-three-way-word-weights.csv` | All three models' word parameters: `model`, `term`, `beta`, `psi`, `frequency` and `documents`. |
| `keyword-interpretation-words.csv` | Eighteen display labels with those fields and `role` (lower, higher or shared), selected without changing the models. |
| `keywords-summary.json` | The declared POS/selection/counting rules, run date, model settings and sensitivity result. |

The shared-row comparison is `assets/results/keyword-three-way-ranks.png` (with an SVG version). Its three panels show within-model ranks, not shared theta units, and include no uncertainty intervals. The separate continuous-position and feature figures are `assets/results/keyword-wordfish.png` and `keyword-feature-weights.png` (with SVG versions). The main word-parameter comparison is `assets/results/keyword-three-way-interpretation.png` (and SVG). It retains all **7,031 feature points** on common numeric plot limits. For each model, the display labels the two lowest-beta and two highest-beta words among terms with at least **20 occurrences in at least three speeches**, plus shared *tax* and *government*. The rule changes labels only. It does not refit, reselect or remove any model features.

| Recipe | Lower-beta labels | Higher-beta labels |
|---|---|---|
| Original W8 | bank; taoiseach | reductions; review |
| POS filter | alternative; speak | review; level |
| POS + TextRank | alternative; carer | review; detail |

The question is whether these examples make a policy or rhetorical contrast easier to name. The original already includes recognizable banking and leadership references; reducing the vocabulary does not necessarily make both sides more coherent. Here TextRank's compact vocabulary adds little obvious substantive clarity over POS: *carer* is a concrete welfare term, but *speak*, *level*, *review* and *detail* remain broad. Source sentences should guide the interpretation. Common plot limits help visual comparison; beta and psi remain parameters of separately estimated scales. Beta is not word valence, and psi is not a raw count.

The earlier `assets/results/keyword-three-way-features.png` (and SVG) remains an optional shared-word view with free axes and labels tax, welfare, government, alternative, innovation and original-only not. It helps distinguish TextRank centrality from Wordfish discrimination. TextRank also returns adjacent runs through `$keywords` and `$keywords_by_ngram`, including *public-service*, *social-welfare* and *child-benefit*. These are optional phrase illustrations and are **not** the primary scaling features. Neither that output nor the POS phrase pattern below is a dependency-based compound-noun analysis: the supplied UDPipe annotation used `parser = "none"`.

## Case 2: Taiwan hate-speech reference comments

We reuse the Week 6 [Taiwan political comments and source notes](taiwan-hate/README.md). The unchanged `reference.csv` contains **1,968 comments**, with **209 HateSpeech** and **1,759 NonHateSpeech** final human reference labels. The earlier preparation removed repeated texts and conflicting duplicates. The `source` values BERT and Lexicon identify the original validation files. They are not predicted labels.

The companion prepared-token file retains a row for each comment and its source ID. It uses saved Chinese word segmentation with a documented supplementary political-name vocabulary. The classroom analysis reads these words directly, so no new language model or tokenizer installation is required. We preserve the original Chinese text and human labels for checking.

`lab/source/Taiwan_Hate_Speech_W14.R` calculates signed log-likelihood keyness on raw word counts, rates per 1,000 words and Boolean **whole-comment** co-occurrence around *Taiwan*. Counts and complete tables remain in `lab/results/hate-*`. A shared exploratory display compares the same neighbours in both groups. A co-occurrence records joint presence in a comment, which may contain several sentences. It does not establish endorsement, a local grammatical relationship or a causal effect.

These are selected validation materials, rather than a random sample of Taiwan political discussion. Their label balance does not estimate population prevalence. The analysis describes language under the supplied reference labels. It does not train or evaluate a classifier. Source hashes and preparation details are in [provenance.json](taiwan-hate/provenance.json).

## Optional illustration: ordered POS phrase features

The following **9 December 2026** representation comparison remains optional reference. Its phrase records and older `wordfish-*` plots are separate from the primary **11 December POS/TextRank** results above.

We extract short phrase candidates from the original UDPipe sequence within each `doc_id`, `paragraph_id` and `sentence_id`. The pattern is **`ADJ* NOUN+`**, with **two to four contiguous original tokens**. Other tags, including `PROPN`, mark boundaries. We choose the longest available match at the earliest start, then continue after it without overlap. We preserve punctuation and other intervening tokens while locating candidates, so that filtering does not create false adjacency.

The helper `lab/source/POS_Phrases_W14.R` uses `udpipe::keywords_phrases()` and validates original token positions. It implements a bounded surface POS pattern, rather than a full noun-phrase parser. See the [official phrase example](https://bnosac.github.io/udpipe/docs/doc7.html) and [function reference](https://search.r-project.org/CRAN/refmans/udpipe/html/keywords_phrases.html).

For example, **main political parties** occurs at original tokens **8–10** of Lenihan's paragraph 2, sentence 3. Its predicted tags are **ADJ ADJ NOUN**, and its lemma feature is **`main_political_party`**. The underscore joins the whole phrase into one count feature. The component representation keeps `main`, `political` and `party` separately from those same selected occurrences.

The extraction retains **3,564 phrase occurrences**, containing **7,786 component-token occurrences**, and **2,525 distinct phrase strings before trimming**.

| Record | Contents |
|---|---|
| `lab/results/phrase-occurrences.csv` | One row per selected phrase, including document/sentence keys, original start/end positions, surface form, lemma phrase, feature term and source sentence. |
| `lab/results/phrase-token-spans.csv` | The original token rows inside the selected spans, with `phrase_id`, source row, token position, lemma and POS. |
| `lab/results/phrase-examples.csv` | A small view of selected phrases and their original contexts. |
| `lab/results/phrase-frequency.csv` | Phrase occurrence counts and number of speeches containing each phrase, before the model's document-frequency filter. |
| `lab/results/phrase-validation.csv` | Checks for length, overlap, token coverage, document coverage and nonempty count rows. |
| `lab/results/phrase-boundary-checks.txt` | Constructed checks of the extraction rule, rather than accuracy scores on human phrase annotations. |
| `lab/results/phrase-case-summary.json` | The rule, actual counts, matrix sizes, rank comparison and examples used by the teaching materials. |

### What changes between the Wordfish fits?

All three fits use the same fourteen documents, UDPipe annotation, lowercased lemmas, raw-count model and direction (**Bruton below Lenihan**):

| Version | Feature unit | Features after minimum document frequency 2 | Retained counts |
|---|---|---:|---:|
| `all` | Individual word lemmas from the broad vocabulary. | 1,893 | 46,611 |
| `component` | Individual lemmas from exactly the selected phrase spans. | 760 | 6,724 |
| `phrase` | Each complete selected lemma phrase as one feature. | 309 | 1,204 |

The broad vocabulary removes punctuation, symbols, numbers and `X` tags and retains terms containing a letter. The component and phrase versions use exactly the same selected span occurrences before trimming. This optional comparison asks what happens when those words become whole phrase features. The common requirement that a feature occur in at least two speeches can retain different feature combinations, so the comparison includes grouping and resulting sparsity.

These are the earlier 9 December classroom estimates. The component-versus-phrase Spearman rank correlation is **0.662**. OCaolain moves from **rank 11 to rank 4**. Such differences show sensitivity to representation and feature selection. They do not by themselves validate a budget-support or ideological interpretation, and theta values from separate fits do not share established political measurement units.

### Check the model tags and source wording

Excluding `PROPN`-tagged rows does not guarantee that all personal names disappear. The tagger assigns **NOUN NOUN NOUN** to **Deputy Ó Caoláin** in one original passage, allowing it into the phrase set. We inspect questionable source examples and keep POS errors distinct from the extraction-rule checks.

## Case 3: named entities in the Irish speeches

The `ner-*` and `ner-case-*` records retain the actual flaiR predictions, their original sentences and the saved R-only aggregation. The six-sentence frequency sample contains sixteen spans and twelve distinct entity strings. It remains separate from the full-corpus politician review, which retains seventy mentions of thirty-three politicians.

The full-corpus records include the proposed PER spans, explicit alias decisions and reviewed mentions used by the frequency table. A speech's author stays metadata. A mention count does not measure approval, cooperation or influence. Python is needed only to regenerate flaiR predictions; the saved-case aggregation uses R.

## Case 3: LOC geographical-name candidates

N02 reuses `lab/results/people-ner-all-spans.csv`, the saved `flair/ner-english-fast` output from **9 December 2026**. It selects LOC rows without applying a new model, confidence cutoff or geocoder. The **11 December** R count run has **226 span rows**, **96 exact written forms**, **148 source sentences** and candidates in **13 speeches**. Each `doc_id` identifies a source sentence; its prefix before `_p` identifies the original speech.

`loc-counts.csv` keeps `location`, `mentions`, `sentences` and `speeches`. It counts exact strings, with separate distinct-sentence and distinct-speech coverage. Repeated spans inside one source sentence remain separate mentions. The `loc-mentions.png` figure displays the ten highest counts, with alphabetical ordering for ties. All rows remain model candidates awaiting the review appropriate to the research question.

The worked `loc-examples.csv` retains original wording and explains three contextual readings. Ireland is a country reference; Sainsburys can identify a physical shop in Newry; Lisbon can refer to the treaty in that sentence. Countries, cities and named venues represent different geographical levels. We retain the shop as a LOC candidate under the broad label. A country/city-only measure would need an explicit category definition and review. The candidate totals should not be presented as a validated list of distinct geocoded places.

| Record in `lab/results/` | Contents |
|---|---|
| `loc-candidate-spans.csv` | All 226 saved LOC span rows, including original source text and derived speech ID. |
| `loc-counts.csv` | All 96 exact strings with mention totals and distinct sentence/speech coverage. |
| `loc-source-examples.csv`, `loc-examples.csv` | Three selected original contexts; the latter includes worked readings. |
| `loc-summary.json` | Source model/date, count date, selection rule, totals and declared limits. |

`lab/source/Geographical_Terms_W14.R` uses standard R counting/merge calls and `ggplot2`. It recalculates the chart from the supplied span file. `classroom/W14_Slide_Code.R` and `lab/source/Slide_Case34_W14.R` contain the matching visible classroom blocks.

## Case 4: immigration with flaiR + conText

The main embedding regression case follows the [flaiR tutorial](https://davidycliao.github.io/flaiR/articles/tutorial.html#extending-contexts-embedding-regression), using the English Congressional Record sample supplied with `conText`. Small FastText word vectors are extracted through flaiR before class; the classroom route reads these prepared CSVs and fits the regression in R.

See [immigration/README.md](immigration/README.md) and [provenance.json](immigration/provenance.json) for source objects, model version, hashes, dimensions and preparation details. The supplied inputs are `congress-sample.csv`, `fasttext-subset.csv` and `fasttext-transform.csv`. They are inputs, not fitted party differences. The core code extracts the target contexts, fits `immigration ~ party + gender`, computes adjusted party profiles at the same reference gender, and calculates nearby-word similarities and a comparison plot. The main results are descriptive point estimates; no p-value is claimed.

The earlier bilingual coal-context analysis below remains optional and uses a different corpus, embedding representation and statistical model. Its speaker-profile vectors cannot replace a word-level FastText matrix.

## Optional extension: English/German coal-context embedding regression

This case introduces a **different corpus** from Cases 1 and 3. We use the English and German versions of European Parliament coal-subsidy debate texts from the **Benoit et al. (2016) crowdsourcing replication archive**, retained in the instructor's research materials. The source filenames, preparation details and checksums are documented in [`coal-provenance.json`](coal-provenance.json). We do not use old cached research estimates as classroom results. The vectors and regression are newly computed for W14 on **9 December 2026**.

### Source, target contexts and speaker units

| File | Contents |
|---|---|
| `coal-source-sentences.csv` | 975 original EN/DE source sentence units, with language, speech ID, source-unit ID and text. |
| `coal-speaker-benchmark.csv` | Source speech-to-speaker mapping and external English EN1 human subsidy scores. |
| `coal-target-dictionary.csv` | Declared whole-word English `coal` rule and German word-contains-`kohle` rule, excluding `kohlenwasserstoff*` hydrocarbon forms. |
| `coal-target-review.csv` | The included/excluded target decisions before the paired-cohort filter. |
| `coal-target-windows.csv` | 252 retained ±6-word windows with source sentences, speaker/language IDs, target, token boundaries and original character positions. |
| `coal-pairing-review.csv` | Eligibility of each source contribution: targets must occur in both its EN and DE versions. |
| `coal-cohort.csv` | Included/excluded speakers, language-specific context counts, retained contribution IDs and aggregated human score. |

We encode the English text once and the German text once. The archive's duplicate English coding jobs EN1/EN2 do not become additional language observations. The external score still comes specifically from EN1.

The target window counts Unicode letter/number tokens, includes up to six on either side of the target, and stays within the original source unit. We preserve the original substring, including punctuation, function words and negation between its endpoints. IDs and human scores do not enter the encoded text. The retained windows total **125 English and 127 German**, from **97 English and 101 German source units**. One hydrocarbon occurrence is excluded by the declared rule.

We pair **original contributions first**: a contribution enters only when both its EN and DE versions have eligible target contexts. We then aggregate retained contributions by actual speaker. The final analysis contains **30 matched contribution IDs**, **29 actual speakers** and **58 speaker-by-language profiles**. Joaquín Almunia's two contributions share one speaker ID. The cohort file records exclusions explicitly. The 100 unlabelled source units with speech ID 0 do not enter a named-speaker profile.

### External human score

The source `coal-debate-position.csv` variable **`subsidyMean`** matches the original **EN1 human coding job** to numerical precision. It is not the combined-English-job mean or the separate textual position label. The source preparation code averages coder ratings, using **−1 against continuing/extended subsidies, 0 neutral and +1 for continuing/extended subsidies**. Higher scores mean greater coded support for subsidies.

For an actual speaker with several retained contributions, we average the speech-level scores with equal contribution weight. Almunia's scores for speeches 2 and 29 are combined. Rapkay's contribution 30 has an eligible German target context but none in English. It is excluded by the pairing rule, and its score does not enter his benchmark aggregation; his paired contribution 1 remains. Included speaker scores range from **−0.608696 to 0.923077**. They are speech-level human summaries, not gold labels for each context window.

### Shared encoder and cache

The official encoder is **`sentence-transformers/distiluse-base-multilingual-cased-v2`**, pinned to revision **`03a0532331151aeb3e1d2e602ffad62bb212a38d`**. Its complete trained pipeline uses DistilBERT, mean token pooling, and the learned Dense transformation from 768 to **512 dimensions** with Tanh. We do not replace that trained Dense layer with a new random projection. Both languages use the same encoder.

Each window vector is normalized. We average window vectors within each source unit first, then give source units equal weight within each speaker-language profile and normalize that profile. A source unit with several target occurrences does not receive extra weight because it has extra windows. The recorded run truncated **zero** windows.

| Record in `lab/results/` | Contents |
|---|---|
| `embedding-window-vectors.csv` | The 252 fresh window vectors and their IDs, with 512 numerical coordinates. |
| `embedding-encoded-inputs.csv` | Exact window IDs and text strings supplied to the encoder; required for cache validation. |
| `embedding-sentence-vectors.csv` | Averaged source-unit vectors and original text/metadata. |
| `embedding-profiles.csv`, `embedding-profile-vectors.csv` | The 58 paired profiles, source counts, external scores and final response vectors. |
| `embedding-model-metadata.json` | Official model revision, module/weight hashes, context checksum, versions and truncation checks. |

The optional C01 block reads the saved profile and vector CSVs directly, matches their profile IDs, and creates the numeric response matrix. It also compares parsed UTF-8 context strings by window ID against the saved encoder-input record. C04 refits the regression with `model.matrix()` and `lm.fit()`; C05 reads the saved permutation result separately. The longer `run_embedding_regression()` preparation helper remains optional technical reference. A changed input is rejected before fitting. Reordered CSV rows or Windows line endings do not invalidate identical text; the original byte hashes remain provenance. The student materials do not contain the large encoder weights. Optional fresh inference needs a separately prepared Python environment and complete local pinned model. No API key or target-task fine-tuning is used.

### Regression and diagnostics

We fit the **512-coordinate context vector as the response**, using centered continuous human score and a German-language indicator as predictors. This is a base-R multivariate ordinary least-squares classroom adaptation. It does not predict human labels from embeddings, reproduce the original research estimates or implement the `conText` à la carte transformation pipeline. The human-score coefficient length is **0.275407** and the language coefficient length is **0.224099**. A vector length has no positive/negative political direction.

The 999-draw permutation moves human scores among **whole speakers**, keeping both language versions together. The recorded p-value is **0.069** under the score-exchangeability null. It does not cross 0.05 and does not establish a causal effect. Whole-speaker leave-one-out coefficient lengths range from **0.2693 to 0.3102**; that is sensitivity, not a confidence interval.

Same-speaker top-match retrieval is **23/29 (79.3%) EN→DE** and **26/29 (89.7%) DE→EN**, with median same-speaker rank 1 in each direction. The simple chance top-match reference is **1/29 (3.45%)**. These are shared-space diagnostics, not political-stance prediction accuracy.

| Record in `lab/results/` | Contents |
|---|---|
| `embedding-coefficients.csv`, `embedding-coefficient-vectors.csv` | Actual coefficient norms and all coordinate estimates. |
| `embedding-permutations.csv` | All 999 whole-speaker shuffled-score coefficient lengths. |
| `embedding-leave-one-speaker.csv` | Refits omitting each speaker and both language profiles. |
| `embedding-interaction-diagnostic.csv` | An additional human-score-by-language consistency fit. |
| `embedding-retrieval.csv`, `embedding-retrieval-summary.csv` | Every paired retrieval rank and its direction-level summary. |
| `embedding-source-examples.csv`, `embedding-bilingual-example.csv` | Original in-sample passages selected near fitted centroids, with source IDs and human-score metadata. |
| `embedding-summary.json` | Declared method, counts, actual diagnostics and limitations. |

This is a small, selected translated corpus. Language differences can reflect translation, context selection and encoder behavior. The source human score is not a sentence-level gold label, and the selected source examples are in-sample illustrations. We inspect original wording and appropriate external evidence before making a substantive or generalizable claim.

## Optional term-network comparison

This optional network uses individual noun/adjective lemmas from the original corpus. Its vocabulary is separate from the primary Case 1 TextRank-selected scaling features. We count whether each pair occurs in the same original sentence, grouped by `doc_id`, `paragraph_id` and `sentence_id`. A repeated term inside one sentence contributes one presence. `network-edges.csv` keeps all pairs. The figure shows the twenty-five strongest pairs among terms present in at least five speeches. Edge width encodes the number of shared sentences.

The graph describes term co-occurrence, rather than support, causal effects or interaction between people. The optional `dyad-*` and `dag-teaching-*` records use separately defined relationship and causal-belief coding rules.

New model outputs, package versions, CSV checksums, execution time and settings are in `lab/results/`. Model binaries remain outside the student bundle.
