# W10 · Word Embeddings and Political Language

This week introduces word embeddings through four research cases, then a Flair and conText Lab. The deck has **112 slides**: **1–94** for the main class and **95–112** for the supplement.

## Student materials

- [Slides HTML](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/eb8db54a51fda8bf0187e43bfe243b541cb3fbad/W10/slide/week10.html) · [Slides PDF](slide/week10.pdf) · [Student source ZIP](download/week10-student-source.zip)
- [Lab HTML](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/eb8db54a51fda8bf0187e43bfe243b541cb3fbad/W10/lab/Lab_Session_W10.html) · [Lab ZIP](download/week10-lab.zip) · [Lab instructions](lab/README.md)
- [conText classroom R script](classroom/W10-conText.R) · [Flair R steps](lab/flair/flair_steps.R) · [Flair Python steps](lab/flair/flair_steps.py)
- [Readings and DOI links](download/README.md)

Use the HTML slides for Code/Output tabs and step-by-step highlights. The current Lab contains runnable code, saved results and the full PCA calculation.

## Class route

| Section | Slides | Question |
|---|---|---|
| Concepts and research map | 1–16 | What does a vector represent, and how is it learned? |
| Case 1 · Rheault & Cochrane | 17–26 | How can parliamentary language help locate parties? |
| Case 2 · Rodman | 27–36 | How can word associations reveal conceptual change? |
| Case 3 · Müller & Proksch | 37–46 | How do neighbours help build and validate a nostalgia measure? |
| Case 4 · Embedding regression | 47–71 | How can we compare uses of the same word across groups? |
| Multilingual resources and applications | 72–76 | Where else is this method used? |
| Lab guide and break | 77–80 | What will we compare in the Lab? |
| Flair and PCA | 81–85 | Load GloVe, obtain vectors, compare security and read the projection. |
| conText | 86–91 | Build context vectors, read neighbours and passages, then adjust the party comparison for gender. |
| Research design and references | 92–94 | What evidence would support our own comparison? |
| Supplement | 95–112 | Additional concepts, emotion measurement, evaluation and readability. |

## Lab plan

The guide on slides **77–79** precedes the five-minute break. The practical Lab runs **17:40–18:10**:

- **17:40–17:55:** the original 2024 word-vector exercise, adapted for Flair, static GloVe, security and same-run PCA figures. E06 checks the matrix units and identical security vectors.
- **17:55–18:10:** the [conText Quick Start](https://github.com/prodriguezsosa/conText/blob/master/vignettes/quickstart.md). E04 connects one occurrence, neighbour/context evidence and a party coefficient holding gender fixed.

Prepare the packages and cached model before class. If the R connection to Flair is unavailable, use the Python route in the Lab or follow the saved outputs. Flair uses 100-dimensional GloVe; the conText example has its own 300-dimensional vectors and matched ALC transformation.

## Compile the student materials

With Quarto installed, run these commands from the repository root or extracted Source ZIP:

```bash
quarto render W10/slide/week10.qmd
quarto render W10/lab/source/Lab_Session_W10.qmd
```

The slide theme, logo and figures are in `assets/`. The current Lab uses `lab/flair/` and `classroom/W10-conText.R`; conText supplies its example data through the package.
