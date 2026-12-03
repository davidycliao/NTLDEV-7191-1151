# Week 13 Lab · A local multi-agent simulation

- [Lab handout](Lab_Session_W13.html) · [QMD source](Lab_Session_W13.qmd)
- [LM Studio installation in the Lab](Lab_Session_W13.html#install-lm-studio) · [Separate setup guide](LM_Studio_Setup.html) · [Setup QMD](LM_Studio_Setup.qmd)
- [Run the notebook](notebooks/code-task.ipynb) · [Python script](notebooks/code-task.py)
- [Persona-adjustment notebook](notebooks/persona-calibration.ipynb)
- [Packages](notebooks/requirements.txt) · [Current policy profiles](notebooks/data/mas_policy_personas.csv) · [Original profiles](notebooks/data/agent_profiles.csv)
- [Shared stylesheet](lab.css)
- [Recorded MAS runs and comparisons](results/README.md)

## 1 · Our multi-agent workflow

We run all thirteen countries in one notebook session. Each country role uses the same local Mistral v0.3 model with a different prompt. The notebook defaults to `PROFILE_SET = "policy"`, which loads [fictional policy profiles](notebooks/data/mas_policy_personas.csv). Each supplies a concrete priority, acceptable terms for cooperation and a reason to disagree. The country labels organize teaching roles; they do not describe actual governments or representative citizens.

The research assistant reads all completed statements, assigns **1–7 willingness-to-help scores**, and returns them together for review. These scores describe the generated wording. We separately check whether each role kept its assigned conditions instead of drifting toward a general call for solidarity. The profiles contain no target scores.

The handout includes LM Studio installation, model download/loading and server setup before the Python workflow. We open the notebook from `notebooks/` and select its `.venv` Python kernel. Its default is `N_COUNTRIES = 13`. New runs create a timestamped folder under `notebooks/outputs/`.

The revised run keeps the original common task, **temperature 0.2**, message route and **1–7 rating rubric**. The recorded December 4 run spans **3–7, with five distinct scores**. We inspect its [statements, scores and comparison](results/README.md) beside the December 3 baseline, where nine statements scored 6 and four scored 5. We read the text before deciding whether any score difference reflects a meaningful policy trade-off. For a deliberate return to the supplied historical profiles, we set `PROFILE_SET = "original"` before starting a separate run.

For a new profile set, country prompt, common question or set of statements, we restart the kernel and run from the settings through every following cell. Existing country replies are not overwritten. When we repeat only the rating stage on completed statements, we rerun validation before exporting. Repeating an export of the same validated run is safe and does not duplicate conversations. We follow the [rerun instructions](Lab_Session_W13.html#rerun-workflow).

For the terminal script, we work inside `notebooks/` and run `.venv/bin/python code-task.py` on macOS/Linux or `.\.venv\Scripts\python.exe code-task.py` on Windows. It saves `message-route.png` and `ratings.png` in the new output folder printed at the start, without opening figure windows. We use the notebook for inline figures.

We compare our statements with [Figure 1 in Cicchi et al. (2020)](../reading/eu-solidarity-in-times-covid-19.pdf). The table follows the original top-to-bottom country order; the MAS score chart is sorted by willingness. The human-survey item runs from **0 to 10**, while Figure 1 zooms to **4.5–7.0**. The MAS assistant rates text on **1–7**. Midrank records position among thirteen statements, not another rating scale or a national public-opinion estimate.

## 2 · Our archived comparisons

The original statements were generated on **3 December 2026 at 17:12 Taipei time**. Later that day, the assistant rerated those unchanged texts with the 1–7 rubric. That separate inference pass changed the ratings without regenerating the country statements or arithmetically rescaling earlier scores. We keep these records as the MAS baseline.

A separate [persona-calibration.ipynb](notebooks/persona-calibration.ipynb) compares original profiles with adjusted teaching prototypes on the **0–10 survey question**, using fresh conversations without the MAS message chain. Its December 4 comparison contains **ten draws per country and condition: 260 model calls**. The mean absolute gap from approximate Figure 1 readings falls from approximately **2.235 to 0.535**. Reference values are approximate figure readings at 0.05-point increments. Because the survey pattern informed those profiles, this demonstrates calibration rather than independent validation or a representative human sample. It does not substitute for changing and checking the main MAS roles.

[Recorded survey-item means](results/persona-calibration-summary.csv) · [All 260 responses](results/persona-calibration-responses.csv) · [Model settings and provenance](results/persona-calibration-run-info.json).

## 3 · Our Wordfish comparison in R

We open [Lab Section 14](Lab_Session_W13.html#wordfish-generated-statements) and [wordfish_generated_statements.R](notebooks/wordfish_generated_statements.R) in RStudio, with `notebooks/` as our working directory. The script defaults to the **thirteen current policy-profile statements** in [mas-policy-results.csv](results/mas-policy-results.csv). It uses `quanteda`, `quanteda.textmodels` and `ggplot2`; this step needs no new model calls.

Wordfish fits text positions from word counts without reading the assistant's scores. We then join those positions to the **1–7 willingness ratings of the same thirteen statements**. The plot uses a shared **0–7 display range**. We rescale Wordfish from its observed minimum and maximum; the assistant keeps its **1–7 rubric**. Wordfish's 0 and 7 mark relative extremes among these thirteen texts, not willingness anchors. We inspect the vocabulary and rubric before interpreting agreement or disagreement.

[Slide 80](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/main/W13/slide/week13.html#/lab-wordfish-results) shows the comparison without R code. [Comparison CSV](results/wordfish-policy-statements-comparison.csv) · [Estimated positions](results/wordfish-policy-statements-positions.csv) · [Term estimates](results/wordfish-policy-statements-terms.csv) · [Preparation counts](results/wordfish-policy-statements-preparation.csv) · [Diagnostics](results/wordfish-policy-statements-diagnostics.csv) · [Comparison plot](../assets/lab/wordfish-policy-comparison.png).

The original-statement fit remains in [our results archive](results/README.md#archive--wordfish-of-the-original-generated-statements). The script's original-profile option uses those earlier texts; we keep their saved outputs separate from the current comparison.

## Rendering our handout

We keep `lab.css` beside `Lab_Session_W13.qmd` and `LM_Studio_Setup.qmd` when copying or rendering the guides.

We run these commands from `W13/lab/` in the repository. After extracting the Lab ZIP, we run them from the extracted `week13-lab/` folder.

```bash
quarto render Lab_Session_W13.qmd --to html
quarto render LM_Studio_Setup.qmd --to html
```

Rendering displays code and recorded outputs. To run the model, we use the notebook or Python script with LM Studio's local server running.

