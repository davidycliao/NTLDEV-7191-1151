# Recorded MAS runs and comparisons

## Current run · Fictional policy profiles

We display the opening software coordinator as **Moderator**. The raw December 4 logs retain their legacy opening ID for audit. This display change makes no new model calls and leaves all generated statements and ratings unchanged.

The main notebook defaults to `PROFILE_SET = "policy"`, loading [mas_policy_personas.csv](../notebooks/data/mas_policy_personas.csv). Each fictional role has a policy priority, acceptable compromises and a reason to withhold agreement. We keep the common task, **temperature 0.2**, message route and **1–7 willingness rubric** unchanged. No profile supplies a target score or a target survey rank.

- [All thirteen statements and ratings](mas-policy-results.csv)
- [Country and research-assistant conversations](mas-policy-chat-results.json)
- [Unmodified rating response](mas-policy-ratings-raw.txt)
- [Model, settings and run provenance](mas-policy-run-info.json)
- [Survey-order comparison](mas-policy-ranking-comparison.csv)
- [Current ratings](../../assets/lab/mas-policy-ratings.png) · [Before-and-after scores](../../assets/lab/mas-policy-before-after.png)

The completed run started on **4 December 2026 at 07:06:58 Asia/Taipei** and was rated at **07:09:08**. All thirteen delegation identities passed the check. Its ratings span **3–7**, with five distinct values, compared with the baseline's **5–6**:

| Rating | December 3 baseline | Current policy profiles |
|---:|---:|---:|
| 3 | 0 | 2 |
| 4 | 0 | 2 |
| 5 | 4 | 3 |
| 6 | 9 | 3 |
| 7 | 0 | 3 |

Our first complete attempt exposed an identity error: Finland called itself Germany and Denmark called itself Italy. We added each role's own delegation name, kept its policy clauses and the common protocol fixed, and reran the complete workflow. These published files contain that fresh run; no statements or ratings were selected or edited to widen the range. The [run record](mas-policy-run-info.json) documents the correction.


We read every score beside the generated wording and check whether the role retained its conditions. A score describes that statement, rather than the preferences of an actual government or its citizens. The revised inputs are classroom policy roles, not nationally representative personas. Any before-and-after difference comes from a model run under the recorded setup; we do not treat one run as a stable causal estimate.

## Current comparison · Wordfish and assistant ratings

We fit Wordfish to the **same thirteen policy-profile statements** in [mas-policy-results.csv](mas-policy-results.csv), using word counts rather than assistant ratings as input. We then join the fitted text positions to the existing **1–7 willingness scores**. The plot uses a shared **0–7 display range**. Wordfish positions are rescaled from their observed minimum and maximum; the assistant keeps its **1–7 rubric**. Wordfish's 0 and 7 mark relative extremes among these thirteen texts, not willingness anchors. A shared display range does not make the two measurements equivalent.

- [Comparison plot](../../assets/lab/wordfish-policy-comparison.png) · [Joined comparison data](wordfish-policy-statements-comparison.csv)
- [Positions and model standard errors](wordfish-policy-statements-positions.csv)
- [Feature coefficients and document locations](wordfish-policy-statements-terms.csv)
- [Preparation counts](wordfish-policy-statements-preparation.csv) · [Diagnostics and software versions](wordfish-policy-statements-diagnostics.csv)
- [R script](../notebooks/wordfish_generated_statements.R) · [Lab Section 14](../Lab_Session_W13.html#wordfish-generated-statements) · [Slide 80](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/main/W13/slide/week13.html#/lab-wordfish-results)

We inspect the words and complete statements to understand any agreement or disagreement. The plot shows point estimates. Raw positions and raw/rescaled standard errors and intervals remain in the CSV outputs and Lab. The Wordfish sign is arbitrary, and its uncertainty belongs to the fitted text model rather than a sample of citizens. The R script defaults to the policy-profile texts; its original-profile option retains the archived analysis below.

## Archived baseline · Supplied historical profiles

The thirteen original country statements were generated on **3 December 2026, 17:12 Asia/Taipei**. A separate inference pass at **18:16 Asia/Taipei** on the same date rated those fixed statements with the new **1–7 willingness-to-help rubric**. The country replies are unchanged; the ratings are newly generated judgments, not an arithmetic rescaling. Nine statements received 6 and four received 5. We retain these files as the comparison baseline; `PROFILE_SET = "original"` loads the associated profiles for a new run.

- [All thirteen statements and ratings](thirteen-country-results.csv)
- [Country and research-assistant conversations](thirteen-country-chat-results.json)
- [Unmodified rating response](thirteen-country-ratings-raw.txt)
- [Model, settings and package versions](thirteen-country-run-info.json)
- [Original baseline rating chart](../../assets/lab/thirteen-country-ratings.png)

The exercise uses **Mistral-7B-Instruct-v0.3 Q4_K_M** in LM Studio, with an 8192-token context window. All thirteen country turns finished before rating. The rerating pass received the complete fixed transcript and returned one integer from 1 to 7 for each country.

These are saved inference outputs. They are not human reference labels or measurements of actual governments' preferences. Read each score beside its generated statement. Check role fidelity separately: for example, Italy's supplied prompt stresses independence and inefficient funds, while its generated reply emphasizes collective aid. A score can describe cooperative wording without establishing that the persona was followed.

The archived baseline chart is redrawn from the saved ratings with larger labels. It orders willingness from highest to lowest, preserving country-turn order within ties. Redrawing does not alter the saved statements or the 1–7 scores.

### Baseline comparison with the survey figure

[Country-order comparison CSV](eu-solidarity-ranking-comparison.csv) aligns the thirteen archived baseline scores with Figure 1 of Cicchi et al. (2020). Its rows follow the original figure's country labels from top to bottom. `figure1_display_order` means **Figure 1 row (top = 1)**, not a statistically distinct survey rank. This original rank-order CSV does not contain digitized survey means. The separate persona extension below uses an approximate figure reference.

`lab_midrank` is calculated after sorting the baseline scores from highest to lowest, assigning average positions to ties. Lower midranks are closer to the top. A midrank is an ordering among thirteen statements, **not another 1–7 score**. The original human survey uses a 0–10 item, shown on a zoomed 4.5–7.0 axis; its country means and the Lab's 1–7 judgments measure different answers from different units.


## Archive · Separate 0–10 survey-item calibration

On **4 December 2026, 06:25–06:32 Taipei time**, we ran 260 fresh survey-item calls: thirteen countries × two prompt conditions × ten draws. We use the same local model, question and generation protocol in both conditions, without the message chain or a research-assistant rating stage.

- [All 260 responses](persona-calibration-responses.csv) · [Country summaries](persona-calibration-summary.csv)
- [Every raw request and response](persona-calibration-attempts.json) · [Run settings](persona-calibration-run-info.json)
- [Development pilots and their replies](persona-calibration-pilots.json)
- [Executed notebook](../notebooks/persona-calibration.ipynb) · [Constructed profiles](../notebooks/data/survey_calibrated_personas.csv)
- [Approximate Figure 1 means](../notebooks/data/survey_figure1_reference_approx.csv) · [Reference-reading method](../notebooks/data/survey_figure1_reference_approx.metadata.json)

The equal-country mean absolute gap from the approximate reference falls from **2.235 to 0.535** on the 0–10 scale. We read country means from Figure 1 and rounded them to 0.05, rather than recovering exact microdata estimates. The observed survey pattern informed the revised profiles: this is calibration, not independent validation. Ten model draws per fixed prototype are not ten sampled residents. We keep the original 1–7 MAS outputs unchanged.

## Archive · Wordfish of the original generated statements

We fit Wordfish to the **thirteen original full generated statements**, without using either numerical response scale as input. This saved analysis does not use the revised policy-profile run. After our declared preprocessing, the count matrix has **92 retained features and 377 token occurrences**. The fit returned finite estimates and no Wordfish warnings. This installed package exposes no formal convergence flag; we record that limitation.

- [R script](../notebooks/wordfish_generated_statements.R)
- [Positions and model standard errors](wordfish-generated-statements-positions.csv)
- [Feature coefficients and document locations](wordfish-generated-statements-terms.csv)
- [Preparation counts](wordfish-generated-statements-preparation.csv) · [Diagnostics and software versions](wordfish-generated-statements-diagnostics.csv)
- [Result figure](../../assets/lab/wordfish-generated-statements.png)

The sign is arbitrary. We read the associated words before interpreting this exploratory lexical axis; it is not a validated measure of national willingness or public opinion. The Birmingham source uses `emIRT::poisIRT()`. This is a new `quanteda.textmodels` implementation, not a reproduction of its original numerical estimates.
