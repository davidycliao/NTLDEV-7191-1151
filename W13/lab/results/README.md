# Recorded MAS outputs and analysis

## Fictional policy-role run

We display the opening software coordinator as **Moderator**. The raw December 4 logs retain their legacy opening ID for audit. This display change makes no new model calls and leaves all generated statements and ratings unchanged.

The main notebook loads [mas_policy_personas.csv](../notebooks/data/mas_policy_personas.csv). Each fictional policy role has a priority, acceptable compromises and a reason to withhold agreement. We use a common task, **temperature 0.2**, a fixed message route and a **1–7 willingness rubric**. No persona supplies a target score or a target survey rank.

- [All thirteen statements and ratings](mas-policy-results.csv)
- [Country and research-assistant conversations](mas-policy-chat-results.json)
- [Unmodified rating response](mas-policy-ratings-raw.txt)
- [Model, settings and run provenance](mas-policy-run-info.json)
- [Survey-order comparison](mas-policy-ranking-comparison.csv)
- [Ratings chart](../../assets/lab/mas-policy-ratings.png)

The completed run started on **4 December 2026 at 07:06:58 Asia/Taipei** and was rated at **07:09:08**. All thirteen delegation identities passed the check. Its ratings span **3–7**, with five distinct values:

| Rating | Country statements |
|---:|---:|
| 3 | 2 |
| 4 | 2 |
| 5 | 3 |
| 6 | 3 |
| 7 | 3 |

Our first complete attempt exposed an identity error: Finland called itself Germany and Denmark called itself Italy. We added each role's own delegation name, kept its policy clauses and the common protocol fixed, and reran the complete workflow. These published files contain that fresh run; no statements or ratings were selected or edited to widen the range. The [run record](mas-policy-run-info.json) documents the correction.

We read every score beside the generated wording and check whether the role retained its conditions. A score describes that statement, rather than the preferences of an actual government or its citizens. These are classroom policy roles, not nationally representative personas. A single model run does not establish stable national behavior.

## Comparison with the survey figure

The [comparison CSV](mas-policy-ranking-comparison.csv) follows Figure 1 of Cicchi et al. (2020) from top to bottom. `figure1_display_order` records a row location, not a statistically distinct survey rank. `lab_midrank` gives the average position occupied by tied scores among thirteen statements; it is not another 1–7 score.

The human survey asks a 0–10 question, shown on a zoomed 4.5–7.0 axis. Our assistant's 1–7 judgments describe generated text. We keep their questions, participants and units separate. [Supplied survey reading](../../reading/eu-solidarity-in-times-covid-19.pdf).

## Persona survey exercise · 0–10 answers

The exercise uses [survey personas](../notebooks/data/survey_personas.csv) to answer the survey item directly. Each call starts fresh, without the MAS message chain or a research-assistant rating stage. The prepared exercise retains **130 replies: ten for each of thirteen personas**. We inspect their means under the recorded model settings.

- [Saved responses](survey-persona-responses.csv) · [Country summaries](survey-persona-summary.csv) · [Comparison figure](../../assets/lab/survey-persona-comparison.png)
- [Raw requests and responses](survey-persona-attempts.json) · [Run settings](survey-persona-run-info.json)
- [Executable notebook](../notebooks/survey-personas.ipynb) · [Survey personas](../notebooks/data/survey_personas.csv)
- [Approximate Figure 1 means](../notebooks/data/survey_figure1_reference_approx.csv) · [Reference-reading method](../notebooks/data/survey_figure1_reference_approx.metadata.json)

The reference means were read from Figure 1 and rounded to 0.05, rather than recovered from survey microdata. The personas were written with reference to that human survey pattern, so agreement with it is not independent validation. Repeated model replies are not independently sampled residents or human survey confidence intervals.
