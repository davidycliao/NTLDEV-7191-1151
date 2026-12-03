# Week 13 Lab · A local multi-agent simulation

- [Lab handout](Lab_Session_W13.html) · [QMD source](Lab_Session_W13.qmd)
- [LM Studio installation in the Lab](Lab_Session_W13.html#install-lm-studio) · [Separate setup guide](LM_Studio_Setup.html) · [Setup QMD](LM_Studio_Setup.qmd)
- [Run the notebook](notebooks/code-task.ipynb) · [Python script](notebooks/code-task.py)
- [Packages](notebooks/requirements.txt) · [Role profiles](notebooks/data/agent_profiles.csv)
- [Shared stylesheet](lab.css)
- [Recorded thirteen-country run](results/README.md)

We run all thirteen countries in one notebook session. Each country uses the same local Mistral v0.3 model with a different role prompt. The research assistant reads all completed statements, assigns **1–7 willingness-to-help scores**, and returns them together for review. Scores describe the generated wording; following the assigned persona requires a separate check against the prompt.

The handout includes LM Studio installation, model download/loading and server setup before the Python workflow. We open the notebook from `notebooks/` and select its `.venv` Python kernel. Its default is `N_COUNTRIES = 13`. New runs create a timestamped folder under `notebooks/outputs/`.

For a new country prompt, common question or set of statements, we restart the kernel and run from the settings through every following cell. Existing country replies are not overwritten. When we repeat only the rating stage on completed statements, we rerun validation before exporting. Repeating an export of the same validated run is safe and does not duplicate conversations. We follow the [rerun instructions](Lab_Session_W13.html#rerun-workflow).

For the terminal script, we work inside `notebooks/` and run `.venv/bin/python code-task.py` on macOS/Linux or `.\.venv\Scripts\python.exe code-task.py` on Windows. It saves `message-route.png` and `ratings.png` in the new output folder printed at the start, without opening figure windows. Use the notebook for inline figures.

The recorded statements were generated on **3 December 2026 at 17:12 Taipei time**. Later that day, the assistant rerates those unchanged texts with the new 1–7 rubric. This is a new rating inference, not a new set of country statements or an arithmetic rescaling. The profiles are supplied teaching personas drawn from different periods; the statements are not quotations from the named political figures.

## Rendering our handout

We keep `lab.css` beside `Lab_Session_W13.qmd` and `LM_Studio_Setup.qmd` when copying or rendering the guides.

We run these commands from `W13/lab/` in the repository. After extracting the Lab ZIP, we run them from the extracted `week13-lab/` folder.

```bash
quarto render Lab_Session_W13.qmd --to html
quarto render LM_Studio_Setup.qmd --to html
```

Rendering displays code and recorded outputs. To run the model, we use the notebook or Python script with LM Studio's local server running.

The handout also compares these results with [Figure 1 in Cicchi et al. (2020)](../reading/eu-solidarity-in-times-covid-19.pdf). The comparison table follows the figure's top-to-bottom country-label order; the main Lab chart remains sorted by willingness. The original survey uses a **0–10 item**, with Figure 1's axis zoomed to **4.5–7.0**. Those values are not the Lab's 1–7 scores. Lab midranks describe positions among thirteen statements, not another rating scale.
