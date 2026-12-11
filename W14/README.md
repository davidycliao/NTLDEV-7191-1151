# Week 14: Poster Workshop and Course Wrap-Up

Our shared question is **how to turn text into a measure we can explain and check**. Four cases ask one question each: **how can POS and TextRank vocabulary selection feed a text scale; how do Taiwan comments with different hate-speech reference labels differ in wording and context; how can we count people consistently and inspect geographical-name candidates; and how do flaiR word vectors connect to conText?** Each case uses a simple method flow, complete copyable R code and recorded outputs. Cases 1–3 interpret analysis results; Case 4 checks the compatible inputs and object structures linking two packages. Prepared inputs keep the classroom work focused. A 20-minute poster workshop follows, and class ends at **17:50**. Cross-lingual analysis, full term/actor networks and DAGs are optional appendix material after the required workshop and wrap-up.

- **Slides:** [HTML](slide/week14.html) · [PDF](slide/week14.pdf) · [QMD](slide/week14.qmd) · [Source ZIP](download/week14-student-source.zip)
- **Lab:** [HTML](lab/Lab_Session_W14.html) · [QMD](lab/Lab_Session_W14.qmd) · [Lab ZIP](download/week14-lab.zip)
- **Run in RStudio or Positron:** open [W14_lab.Rproj](W14_lab.Rproj), then [classroom/W14_Slide_Code.R](classroom/W14_Slide_Code.R).
- **Data:** [Irish speeches](lab/data/irish_budget2010.csv) · [Taiwan comments and reference labels](lab/data/taiwan-hate/README.md) · [Immigration sample and FastText vectors](lab/data/immigration/README.md) · [Data/model notes](lab/data/README.md)

| Time | Required activity |
|---|---|
| 16:30–16:35 | Opening and R setup (P00–P01) |
| 16:35–16:50 | Case 1: POS → TextRank → raw counts → Wordfish + textplot |
| 16:50–17:05 | Case 2: human labels → keyness → same-comment co-occurrence → source text |
| 17:05–17:15 | Case 3: PER alias review → LOC counts → source checks |
| 17:15–17:25 | Case 4: flaiR word matrix → matching transformation → dem() and conText() inputs |
| 17:25–17:45 | Poster workshop: 3 + 8 + 5 + 4 minutes |
| 17:45–17:50 | Wrap-up and deadlines; finish at 17:50 |


## Start the Lab

The Lab handout contains the four methods cases and optional extensions. Poster practice, individual poster comments and template guidance are in the slides.

Keep the extracted `W14` folder intact and open `W14_lab.Rproj`. Install the eight core packages on the preparation slide before class. In one R session, copy and run the **74 required classroom blocks** in slide order. The two Case 4 pages labelled **Optional preparation walkthrough** explain how the inputs were made; their model-loading code needs a separately prepared Flair Python environment and is outside this classroom route. Cases 1–3 include the data transformations, analysis and plotting calls for their displayed results. Case 4 ends with input and object-structure checks.

[classroom/W14_Slide_Code.R](classroom/W14_Slide_Code.R) is generated from those same required blocks and provides a catch-up route. The separate per-case companions are [Case 1](lab/source/Slide_Case1_W14.R), [Case 2](lab/source/Slide_Case2_W14.R) and [Cases 3–4](lab/source/Slide_Case34_W14.R). Generated Wordfish, hate-speech and LOC charts are saved in `output/`; these plots also appear in RStudio's Plots pane.

The supplied Chinese word segmentation, POS labels, NER spans, manual alias review and small FastText vector/transform tables are prepared inputs. The pasted code calculates the counts, Wordfish fits, chart data and charts for Cases 1–3. Case 4 builds context vectors and checks how the matched numerical inputs enter `dem()` and `conText()`, stopping at dimensions, metadata and coefficient labels. FastText vectors were prepared through flaiR before class; the classroom route needs R packages only and makes no model or API requests. `classroom/W14.R` remains an optional extended preparation/audit script; it is not needed before copying the slides. Network and DAG extensions remain optional.

Case 1 records a **new 11 December 2026 run** comparing the same fourteen speeches under the original Week 8 word-form recipe (4,885 features), POS filtering (1,560) and TextRank selection (586 retained features from 705 selected terms). A shared-row three-panel figure compares within-model ranks; original–POS, original–TextRank and POS–TextRank correlations are 0.802, 0.820 and 0.991. An optional three-panel word-feature reference uses supported low/high word examples on common plot limits. In this run, the shorter TextRank vocabulary adds little obvious clarity over POS: general words such as speak, level, review and detail still need contextual explanation. The shared-word/free-axis plot also remains optional reference. Beta is association with the fitted dimension; psi is model baseline usage. Original → POS also changes lemmatization, stopword removal and the frequency rule, so the differences do not isolate a POS effect. The [standalone Case 1 R script](lab/source/Irish_Budget_Keywords_W14.R) includes the package imports, provided CSV inputs, model fits and text plots. Case 3 retains its **9 December 2026** NER predictions. Cases 1 and 3 reuse fourteen speeches about the 2010 Irish budget delivered on **9 December 2009**. Case 3 keeps its six-sentence model-label sample separate from the full-corpus alias review. Source IDs, coding decisions and fuller support code remain supplied.

A **separate TextRank words-versus-phrases comparison** keeps the same selected word vocabulary, then counts contiguous phrases of **2–5 adjacent eligible lemmas in their original token positions**, preserving sentence boundaries and gaps at ineligible words. We fit Wordfish to raw phrase counts and compare the fitted **beta/psi feature plots** for **586 word features and 425 phrase features**. Shared display limits help us read the plots; the parameters still belong to different fitted models. The phrase matrix contains 1,807 counts, with as few as 17 in one speech; its document-rank correlation with the word model is 0.464. More concrete labels do not establish a more accurate political scale. The [complete phrase-comparison R script](lab/source/TextRank_Phrase_Comparison_W14.R) contains the preparation, model fits and plot code.

Case 4 follows the [flaiR + conText immigration tutorial](https://davidycliao.github.io/flaiR/articles/tutorial.html#extending-contexts-embedding-regression) to explain the package connection. During preparation, flaiR exports FastText vectors as an R matrix with word row names, and `compute_transform()` learns the matching transformation from the corpus co-occurrence matrix and those same vectors. In class, we read the prepared pair and inspect how `dem()` takes a context DFM while `conText()` takes the tokenized corpus. Both receive the same `pre_trained` and `transform_matrix` inputs. Printed dimensions, attached metadata and coefficient labels check the handoff. The [standalone R script](lab/source/Immigration_Embedding_W14.R) follows this classroom route; the [input notes](lab/data/immigration/README.md) document the prepared matrices. The optional [preparation script](lab/source/Immigration_Preparation_W14.R) requires a working Flair Python environment. The original English/German coal-context analysis remains an optional extension in the Lab and slides.

Case 2 reuses **1,968 Taiwan political comments: 209 HateSpeech and 1,759 NonHateSpeech**, using the supplied final human reference labels. We read prepared Chinese words, calculate descriptive keyness and compare the neighbours of *Taiwan* within whole comments. The same word can appear under either label, so we return to the original text before interpreting it. The [standalone R script](lab/source/Taiwan_Hate_Speech_W14.R), [source notes](lab/data/taiwan-hate/README.md) and [run record](lab/results/hate-run-metadata.json) are supplied. These selected validation comments describe our sample rather than the prevalence of hate speech in Taiwan.

Case 3 also counts **226 predicted LOC spans with 96 exact written forms**, found in 148 source sentences across 13 of the fourteen speeches. We plot the ten most frequent strings, calculate separate sentence/speech coverage and return to three source examples. *Ireland* has 73 mentions in 73 sentences and 11 speeches; *Border* has eight mentions in seven sentences. These are model-candidate counts, with exact forms preserved rather than unique geocoded places. Sainsburys can be a physical shop in Newry, while Lisbon can refer to the treaty in context. We define the geographical level and inspect the wording before interpreting the measure. The [LOC script](lab/source/Geographical_Terms_W14.R), [full counts](lab/results/loc-counts.csv) and [source checks](lab/results/loc-examples.csv) are supplied. No model download or new API call is needed.

## Poster workshop

Start with the links classmates have supplied in the [**7191 poster list — Title/ Link to Poster**](https://docs.google.com/spreadsheets/d/1SZbuA_OnR-8TjLe1Thq-KH-H6GMLJ38uQwvlQfaY27A/edit?gid=1227171734#gid=1227171734). Choose an available linked title, or have a partner open their current PDF if it is not linked. Identify the analysis unit, the measurement rule and one check supporting the main figure before the author explains it. The **20-minute workshop (17:25–17:45)** covers opening/reading a classmate poster (3), practising and exchanging specific positive and constructive feedback (8), paired one-minute openings (5), and two author-selected edits plus contact/link/export checks (4).

Useful feedback names a **specific strength and why it helps**, asks an **honest reader question**, and offers **one actionable suggestion kindly**. The slides use seven class posters for feedback practice, including Stanley Lai’s supplied design poster. Its response-scale close-up suggests LLM-assisted coding with quoted evidence and human validation. We also consider moving long reference lists to a linked page and replacing dense methods text with a flowchart for the spoken presentation.

Authors should put their **personal website and email** on the poster. **If a full paper is available to share**, add a **QR code and labelled clickable Full paper link** to the same paper or a public project page where it is clearly available. Test a phone scan and the exported PDF link without logging in. If there is no paper available, label an available destination **Project page**; this does not require making a private paper public or changing the final-paper Overleaf policy.

Use [Horiuchi's poster guide](https://yhoriuchi.github.io/academic-poster-guide/) and the course template: [Source](https://github.com/davidycliao/NTLDEV-7191-1151/tree/main/resource/poster-template) · [Preview](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/main/resource/poster-template/poster-template-preview.pdf) · [ZIP](https://github.com/davidycliao/NTLDEV-7191-1151/raw/refs/heads/main/resource/poster-template/poster-template.zip). If using the template, upload the complete ZIP to Overleaf, select `poster-template.tex` as the main file and choose **XeLaTeX**. Replace its example content, footer, QR image and contact details. The full template walkthrough remains optional reference.

**Poster printing:** add a downloadable final PDF link to the **Title/ Link to Poster** column of the [7191 information sheet](https://docs.google.com/spreadsheets/d/1SZbuA_OnR-8TjLe1Thq-KH-H6GMLJ38uQwvlQfaY27A/edit?gid=1227171734#gid=1227171734) by **12 December 2026, 23:59 Taipei time (UTC+8)**.

**Poster session:** **18 December 2026, 12:30, Room 401, GIND Building**. Prepare an approximately five-minute presentation.

**Final paper and bonus claims:** **2 January 2027, 16:00 Taipei time (UTC+8)**. Revise the final paper in the **existing Overleaf project already shared with the instructor**, retaining editing access. Contact the instructor before the deadline about writing/compilation problems; an extension requires a formal application through the official university system.

## Compile the student materials

From the repository root or the parent directory of an extracted W14 folder:

```bash
quarto render W14/slide/week14.qmd
quarto render W14/lab/Lab_Session_W14.qmd --to html
```

Rendering displays code and saved records without installing packages or running inference. Student bundles include source texts, annotations, cached vectors and input records, and exclude teacher notes and large model weights.
