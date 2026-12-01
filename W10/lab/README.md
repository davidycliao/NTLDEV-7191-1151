# W10 Lab · Flair and conText

[Lab HTML](Lab_Session_W10.html) · [Lab QMD](source/Lab_Session_W10.qmd) · [Lab ZIP](../download/week10-lab.zip) · [Student Lab slides](../slide/week10.html#/work-with-719-parliamentary-speeches)

## Packages and data

Prepare Python 3.10 or 3.11 and the packages in [requirements.txt](flair/requirements.txt). The Flair exercise uses pretrained GloVe with 100 coordinates; follow [F00](Lab_Session_W10.html#f00-prepare-python-and-the-model) to cache the model before class. The R route uses reticulate; the Python route uses the same model directly.

The conText exercise uses R packages conText and quanteda. Its `cr_sample_corpus`, `cr_glove_subset` and `cr_transform` are supplied by conText: 400 texts, 500 × 300 word vectors and a matched 300 × 300 transformation. The complete classroom script is [W10-conText.R](../classroom/W10-conText.R).

## Classroom workflow

- **Flair, 17:40–17:55:** load GloVe, extract eleven word vectors, compare security in three sentences, and read the same-run PCA figures. Use [R preparation](flair/flair_prepare.R) and [R steps](flair/flair_steps.R), or [Python preparation](flair/flair_prepare.py) and [Python steps](flair/flair_steps.py).
- **conText, 17:55–18:10:** represent each occurrence of immigration, inspect neighbours and contexts, then compare parties while holding gender fixed. Keep this in a separate R session.

The Lab contains printed outputs and complete runnable blocks. Saved [word vectors](flair/example-output/word-vectors.csv), [security comparisons](flair/example-output/security-comparison.csv), [2D PCA](flair/example-output/word-pca-2024-2d.png), [3D PCA](flair/example-output/word-pca-2024-3d.html) and the [runtime record](flair/flair_steps_runtime.json) are included.

## Compile the Lab

Run from the repository root or the extracted package:

```bash
quarto render W10/lab/source/Lab_Session_W10.qmd
```

The included settings write `Lab_Session_W10.html` into `W10/lab/` and resolve the figure files. Compilation reads the supplied content without retraining a model.
