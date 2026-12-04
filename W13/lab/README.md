# Week 13 Lab · A local multi-agent simulation

- [Lab handout](Lab_Session_W13.html) · [QMD source](Lab_Session_W13.qmd)
- [LM Studio installation in the Lab](Lab_Session_W13.html#install-lm-studio) · [Separate setup guide](LM_Studio_Setup.html) · [Setup QMD](LM_Studio_Setup.qmd)
- [Run the notebook](notebooks/code-task.ipynb) · [Python script](notebooks/code-task.py)
- [Persona survey notebook](notebooks/survey-personas.ipynb)
- [Packages](notebooks/requirements.txt) · [Policy personas](notebooks/data/mas_policy_personas.csv)
- [Shared stylesheet](lab.css)
- [Recorded MAS outputs and analysis](results/README.md)

## 1 · Our multi-agent workflow

We run all thirteen countries in one notebook session. Each country role uses the same local Mistral v0.3 model with a different prompt. The notebook loads [fictional policy personas](notebooks/data/mas_policy_personas.csv). Each supplies a concrete priority, acceptable terms for cooperation and a reason to disagree. The country labels organize teaching roles; they do not describe actual governments or representative citizens.

The research assistant reads all completed statements, assigns **1–7 willingness-to-help scores**, and returns them together for review. These scores describe the generated wording. We separately check whether each role kept its assigned conditions instead of drifting toward a general call for solidarity. The personas contain no target scores.

The handout includes LM Studio installation, model download/loading and server setup before the Python workflow. We open the notebook from `notebooks/` and select its `.venv` Python kernel. Its default is `N_COUNTRIES = 13`. New runs create a timestamped folder under `notebooks/outputs/`.

We use a common task, **temperature 0.2**, a fixed message route and a **1–7 rating rubric**. The recorded December 4 run spans **3–7, with five distinct scores**. We inspect its [statements and scores](results/README.md), reading the text before deciding whether a score captures a meaningful policy trade-off.

For a new country prompt, common question or set of statements, we restart the kernel and run from the settings through every following cell. Existing country replies are not overwritten. When we repeat only the rating stage on completed statements, we rerun validation before exporting. Repeating an export of the same validated run is safe and does not duplicate conversations. We follow the [rerun instructions](Lab_Session_W13.html#rerun-workflow).

For the terminal script, we work inside `notebooks/` and run `.venv/bin/python code-task.py` on macOS/Linux or `.\.venv\Scripts\python.exe code-task.py` on Windows. It saves `message-route.png` and `ratings.png` in the new output folder printed at the start, without opening figure windows. We use the notebook for inline figures.

We compare our statements with [Figure 1 in Cicchi et al. (2020)](../reading/eu-solidarity-in-times-covid-19.pdf). The table follows the original top-to-bottom country order; the MAS score chart is sorted by willingness. The human-survey item runs from **0 to 10**, while Figure 1 zooms to **4.5–7.0**. The MAS assistant rates text on **1–7**. Midrank records position among thirteen statements, not another rating scale or a national public-opinion estimate.

## 2 · Our persona survey exercise

In [survey-personas.ipynb](notebooks/survey-personas.ipynb), we use [survey personas](notebooks/data/survey_personas.csv) to answer the **0–10 survey question** directly. Each call starts fresh, without the MAS message chain or a research assistant scoring a statement. We inspect repeated answers from each persona and their country means.

The reference values are approximate Figure 1 readings at 0.05-point increments. The personas were written with reference to that human survey pattern. Agreement with the same pattern is not independent validation, and repeated model replies are not a representative human sample. These direct survey answers remain separate from the main MAS text ratings.

[Recorded survey-item means](results/survey-persona-summary.csv) · [Saved responses](results/survey-persona-responses.csv) · [Model settings and provenance](results/survey-persona-run-info.json).

## Rendering our handout

We keep `lab.css` beside `Lab_Session_W13.qmd` and `LM_Studio_Setup.qmd` when copying or rendering the guides.

We run these commands from `W13/lab/` in the repository. After extracting the Lab ZIP, we run them from the extracted `week13-lab/` folder.

```bash
quarto render Lab_Session_W13.qmd --to html
quarto render LM_Studio_Setup.qmd --to html
```

Rendering displays code and recorded outputs. To run the model, we use the notebook or Python script with LM Studio's local server running.

