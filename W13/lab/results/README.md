# Recorded thirteen-country run

The thirteen country statements were generated on **3 December 2026, 17:12 Asia/Taipei**. A separate inference pass at **18:16 Asia/Taipei** on the same date rated those fixed statements with the new **1–7 willingness-to-help rubric**. The country replies are unchanged; the ratings are newly generated judgments, not an arithmetic rescaling.

- [All thirteen statements and ratings](thirteen-country-results.csv)
- [Country and research-assistant conversations](thirteen-country-chat-results.json)
- [Unmodified rating response](thirteen-country-ratings-raw.txt)
- [Model, settings and package versions](thirteen-country-run-info.json)

The exercise uses **Mistral-7B-Instruct-v0.3 Q4_K_M** in LM Studio, with an 8192-token context window. All thirteen country turns finished before rating. The new scoring pass receives the complete fixed transcript and returns one integer from 1 to 7 for each country.

These are saved inference outputs. They are not human reference labels or measurements of actual governments' preferences. Read each score beside its generated statement. Check role fidelity separately: for example, Italy's supplied prompt stresses independence and inefficient funds, while its generated reply emphasizes collective aid. A score can describe cooperative wording without establishing that the persona was followed.

The classroom figures are redrawn from the saved route and new ratings with larger labels. The notebook and classroom rating charts show willingness to help from highest to lowest, preserving country-turn order within ties. Redrawing does not alter the saved statements or the new 1–7 scores.

## Comparison with the survey figure

[Country-order comparison CSV](eu-solidarity-ranking-comparison.csv) aligns the thirteen new Lab scores with Figure 1 of Cicchi et al. (2020). Its rows follow the original figure's country labels from top to bottom. `figure1_display_order` means **Figure 1 row (top = 1)**, not a statistically distinct survey rank. This original rank-order CSV does not contain digitized survey means. The separate persona extension below uses an approximate figure reference.

`lab_midrank` is calculated after sorting the new scores from highest to lowest, assigning average positions to ties. Lower midranks are closer to the top. A midrank is an ordering among thirteen statements, **not another 1–7 score**. The original human survey uses a 0–10 item, shown on a zoomed 4.5–7.0 axis; its country means and the Lab's 1–7 judgments measure different answers from different units.


## Independent 0–10 persona comparison

On **4 December 2026, 06:25–06:32 Taipei time**, we ran 260 fresh survey-item calls: thirteen countries × two prompt conditions × ten draws. We use the same local model, question and generation protocol in both conditions, without the message chain or a research-assistant rating stage.

- [All 260 responses](persona-calibration-responses.csv) · [Country summaries](persona-calibration-summary.csv)
- [Every raw request and response](persona-calibration-attempts.json) · [Run settings](persona-calibration-run-info.json)
- [Development pilots and their replies](persona-calibration-pilots.json)
- [Executed notebook](../notebooks/persona-calibration.ipynb) · [Constructed profiles](../notebooks/data/survey_calibrated_personas.csv)
- [Approximate Figure 1 means](../notebooks/data/survey_figure1_reference_approx.csv) · [Reference-reading method](../notebooks/data/survey_figure1_reference_approx.metadata.json)

The equal-country mean absolute gap from the approximate reference falls from **2.235 to 0.535** on the 0–10 scale. We read country means from Figure 1 and rounded them to 0.05, rather than recovering exact microdata estimates. The observed survey pattern informed the revised profiles: this is calibration, not independent validation. Ten model draws per fixed prototype are not ten sampled residents. We keep the original 1–7 MAS outputs unchanged.

## Wordfish of the original generated statements

We fit Wordfish to the **thirteen original full generated statements**, without using either numerical response scale as input. After our declared preprocessing, the count matrix has **92 retained features and 377 token occurrences**. The fit returned finite estimates and no Wordfish warnings. This installed package exposes no formal convergence flag; we record that limitation.

- [R script](../notebooks/wordfish_generated_statements.R)
- [Positions and model standard errors](wordfish-generated-statements-positions.csv)
- [Feature coefficients and document locations](wordfish-generated-statements-terms.csv)
- [Preparation counts](wordfish-generated-statements-preparation.csv) · [Diagnostics and software versions](wordfish-generated-statements-diagnostics.csv)
- [Result figure](../../assets/lab/wordfish-generated-statements.png)

The sign is arbitrary. We read the associated words before interpreting this exploratory lexical axis; it is not a validated measure of national willingness or public opinion. The Birmingham source uses `emIRT::poisIRT()`. This is a new `quanteda.textmodels` implementation, not a reproduction of its original numerical estimates.
