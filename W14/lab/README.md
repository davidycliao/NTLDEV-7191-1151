# Week 14 Lab: four measurement questions

[Lab HTML](Lab_Session_W14.html) · [QMD](Lab_Session_W14.qmd) · [RStudio project](../W14_lab.Rproj) · [Complete R workflow](../classroom/W14_Slide_Code.R)

We follow the four lecture cases in one R session. The handout explains each step and shows recorded outputs. The complete R workflow includes the counting, model-fitting and plotting calls.

| Case | Inputs | Output checkpoint |
|---|---|---|
| **1 · POS and TextRank** | Fourteen Irish budget speeches and prepared POS labels | Three unigram speech rankings, then a separate 2–5-word phrase fit and word–phrase feature plots. |
| **2 · Taiwan hate speech** | Original comments, human reference labels and prepared Chinese words | Keyness, same-comment co-occurrence and original-text checks (H01–H05). |
| **3 · Named entities** | Irish NER spans and reviewed aliases; saved CKIP predictions for Taiwan comments | Person and LOC counts, then predicted-name rates using all comments in each reference group (HN01–HN07). |
| **4 · flaiR + conText** | Congressional Record texts and matching FastText inputs | Word, context and coefficient matrix shapes; the inputs passed to `dem()` and `conText()` (E01–E04). |

## Start in RStudio or Positron

1. Extract the Lab ZIP and keep its `W14` folder intact.
2. Open `W14_lab.Rproj`. The working directory should be `W14`.
3. Install the eight core R packages listed at the start of the handout.
4. Open `classroom/W14_Slide_Code.R` and follow its sections in order. We can instead copy the handout's code blocks into one R session.
5. Inspect each printed output before continuing. Figures appear in the Plots pane and are saved under `output/`.

Later blocks use objects created earlier. Prepared POS labels, Chinese segmentation, NER spans, reviewed aliases and small FastText tables are included. The main route needs **no Python session, model download or API key**. Case 4 uses inputs prepared through flaiR; its model-loading walkthrough is optional preparation.

## Read the output and return to the text

- **Case 1:** We compare raw-count Wordfish fits. TextRank scores select vocabulary; they are not Wordfish input counts or political stance scores. Clearer phrase labels do not establish a better political scale.
- **Case 2:** We compare words under the supplied human labels and read the complete comments. Co-occurrence describes shared comments, not agreement or grammatical relationships.
- **Case 3:** We review aliases before combining names. In the Taiwan comparison, each exact string counts once per comment and each rate uses all comments in its human-label group. NER identifies names and types; it does not assign the hate-speech label.
- **Case 4:** We pass the same word-vector matrix and matching transformation to both functions. `dem()` receives a context DFM; `conText()` receives the prepared tokenized corpus. We check object structure without interpreting party differences.

Full explanations, code and saved outputs are in the handout. Linked companions in `lab/source/` allow us to run individual cases.

## Optional extensions

The handout's optional appendix retains the earlier POS-phrase comparison, English/German contexts, term networks, people co-mentions, actor relationships and a causal-account DAG. We follow each extension's own setup and source checks. Fresh model inference is separate optional preparation; large model weights are not included.

The older `classroom/W14.R` is an extended reference script. Its `W14_OPTIONAL_NETWORK` and `W14_OPTIONAL_DIAGNOSTICS` switches apply to that script, not to the main four-case companion.

## Compile the handout

From the repository root or the parent of the extracted `W14` folder:

```bash
quarto render W14/lab/Lab_Session_W14.qmd --to html
```

Compilation displays the code and saved outputs without executing R, installing R packages or downloading models. Keep `lab.css` and the supplied assets with the QMD. The student materials contain no Lab answer file.
