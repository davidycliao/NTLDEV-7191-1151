# Week 13 Lab · A local multi-agent simulation

- [Lab handout](Lab_Session_W13.html) · [QMD source](Lab_Session_W13.qmd)
- [LM Studio installation in the Lab](Lab_Session_W13.html#install-lm-studio) · [Separate setup guide](LM_Studio_Setup.html) · [Setup QMD](LM_Studio_Setup.qmd)
- [Run the notebook](notebooks/code-task.ipynb) · [Python script](notebooks/code-task.py)
- [Persona-adjustment notebook](notebooks/persona-calibration.ipynb)
- [Packages](notebooks/requirements.txt) · [Role profiles](notebooks/data/agent_profiles.csv)
- [Shared stylesheet](lab.css)
- [Recorded thirteen-country run](results/README.md)

## 1 · Our original multi-agent workflow

We run all thirteen countries in one notebook session. Each country uses the same local Mistral v0.3 model with a different role prompt. The research assistant reads all completed statements, assigns **1–7 willingness-to-help scores**, and returns them together for review. Scores describe the generated wording; following the assigned persona requires a separate check against the prompt.

The handout includes LM Studio installation, model download/loading and server setup before the Python workflow. We open the notebook from `notebooks/` and select its `.venv` Python kernel. Its default is `N_COUNTRIES = 13`. New runs create a timestamped folder under `notebooks/outputs/`.

For a new country prompt, common question or set of statements, we restart the kernel and run from the settings through every following cell. Existing country replies are not overwritten. When we repeat only the rating stage on completed statements, we rerun validation before exporting. Repeating an export of the same validated run is safe and does not duplicate conversations. We follow the [rerun instructions](Lab_Session_W13.html#rerun-workflow).

For the terminal script, we work inside `notebooks/` and run `.venv/bin/python code-task.py` on macOS/Linux or `.\.venv\Scripts\python.exe code-task.py` on Windows. It saves `message-route.png` and `ratings.png` in the new output folder printed at the start, without opening figure windows. We use the notebook for inline figures.

The recorded statements were generated on **3 December 2026 at 17:12 Taipei time**. Later that day, the assistant rerated those unchanged texts with the new 1–7 rubric. This is a new rating inference, not a new set of country statements or an arithmetic rescaling. The profiles are supplied teaching personas drawn from different periods; the statements are not quotations from the named political figures.

We compare these results with [Figure 1 in Cicchi et al. (2020)](../reading/eu-solidarity-in-times-covid-19.pdf). Its table follows the original top-to-bottom country order; our score chart stays sorted by willingness. The human-survey item runs from **0 to 10**, while Figure 1 zooms to **4.5–7.0**. Those means differ from the original exercise's **1–7 ratings**. Lab midrank records position among thirteen statements, not another rating scale.

## 2 · Our persona-adjustment experiment

In [persona-calibration.ipynb](notebooks/persona-calibration.ipynb), we give original profiles and adjusted teaching prototypes the same **0–10 survey question**, using fresh conversations without the multi-agent message chain. We keep the original workflow and its recorded outputs separate.

The December 4, 2026 comparison contains **ten draws for each of thirteen countries in each condition: 260 model calls**. We inspect the response means and the trade-offs written into each persona. The mean absolute gap from approximate Figure 1 readings falls from approximately **2.235 to 0.535**; adjusted-profile means span **5.0–7.7**. Reference values are approximate figure readings at 0.05-point increments. Because the survey pattern informed our persona adjustment, this is a calibration demonstration, not independent validation or a representative human sample.

[Recorded means](results/persona-calibration-summary.csv) · [All 260 responses](results/persona-calibration-responses.csv) · [Model settings and provenance](results/persona-calibration-run-info.json).

## 3 · Our Wordfish analysis in R

We apply [wordfish_generated_statements.R](notebooks/wordfish_generated_statements.R) to the **thirteen original full generated statements** in [the saved CSV](results/thirteen-country-results.csv). We open the script in RStudio with `notebooks/` as our working directory; it uses `quanteda`, `quanteda.textmodels` and `ggplot2`. This step needs no new model calls. We read the fitted text positions alongside their source words; the coordinate has no preset willingness-to-help label.

The handout contains the R code and supporting files. The lecture's Wordfish page shows the result, with no R code on that slide.

[Estimated positions](results/wordfish-generated-statements-positions.csv) · [Term estimates](results/wordfish-generated-statements-terms.csv) · [Preparation counts](results/wordfish-generated-statements-preparation.csv) · [Diagnostics](results/wordfish-generated-statements-diagnostics.csv) · [Result plot](../assets/lab/wordfish-generated-statements.png).

## Rendering our handout

We keep `lab.css` beside `Lab_Session_W13.qmd` and `LM_Studio_Setup.qmd` when copying or rendering the guides.

We run these commands from `W13/lab/` in the repository. After extracting the Lab ZIP, we run them from the extracted `week13-lab/` folder.

```bash
quarto render Lab_Session_W13.qmd --to html
quarto render LM_Studio_Setup.qmd --to html
```

Rendering displays code and recorded outputs. To run the model, we use the notebook or Python script with LM Studio's local server running.

