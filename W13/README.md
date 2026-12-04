# W13 · Large Language Models and Multi-Agent Systems for Social Science Research

Text as Data · National Taiwan University · Fall 2026 (115-1)

## Materials

- [Slides HTML](slide/week13.html) · [Slides PDF](slide/week13.pdf) · [Source ZIP](download/week13-student-source.zip)
- [Lab HTML](lab/Lab_Session_W13.html) · [Lab ZIP](download/week13-lab.zip) · [Instructions](lab/README.md)
- [Case-study readings](reading/README.md) · [Downloads and supplementary materials](download/README.md)

## Teaching sequence

1. **LLMs as text measurement tools:** Case 1 compares annotators; Case 2 studies cross-lingual stance; Case 3 estimates policy positions; Case 4, *How Citizens Explain Partisan Conflict: Causal Accounts and Political Attitudes*, follows citizens' words through human and AI coding to graph summaries.
2. **LLMs in behavioral simulations:** Case 5 predicts answers from rich self-reports, Case 6 compares simulations with a human experiment, Case 7, by Liao, Lim and Jankin, coordinates a multi-agent survey in Taiwan. Case 8, by Zhang and Liao, uses a decision diagram to explain formal bargaining choices.
3. **LLMs as research subjects:** Case 9 examines state media and model responses; Case 10, by Luo, Liao and Jankin, first shows the model sample, then compares reliability and governance choices.
4. **Practical tools:** Ollama, LM Studio, Microsoft AutoGen, Microsoft Agent Framework and LangGraph distinguish running a model from coordinating a workflow.
5. **Lab:** after the [Lab divider](slide/week13.html#/lab-start), we run a thirteen-country multi-agent workflow with explicit fictional policy priorities, inspect its 1–7 ratings beside the archived baseline, then review a separate 0–10 survey-item calibration and compare Wordfish positions with the MAS ratings.

The **87-slide deck** includes ten studies, five tools, twenty-eight Lab slides and four reference slides. We use **← / →** to follow the focus boxes and reading cues. Slides and Lab instructions are in English.

| Section | Slides |
|---|---|
| Course connections and research-role map | 2–4 |
| Cases 1–3 · Annotation, stance and policy positions | 5–14 |
| Case 4 · Citizens' causal accounts, coding and DAGs | 15–23 |
| Cases 5–8 · Simulated behavior, surveys and game choices | 24–39 |
| Cases 9–10 · Model behavior, followed by the cross-role comparison | 40–48 |
| Practical tools and workflow choices | 49–55 |
| Lab · Setup, model connection and role profiles | 56–60 |
| Lab · Agents, personas, route and country statements | 61–68 |
| Lab · Ratings and checks against the generated text | 69–73 |
| Lab · Compare with the survey article | 74–76 |
| Lab · Saved files and human review | 77–79 |
| Lab · Separate survey-item calibration | 80–82 |
| Lab · Wordfish positions beside MAS ratings | 83 |
| References | 84–87 |

## Notebook Lab

We download the [Lab ZIP](download/week13-lab.zip), extract it, and open the [Lab instructions](lab/README.md). The handout includes LM Studio installation, model download/loading and local-server setup. The executable notebook, terminal script, packages and input profiles are in `lab/notebooks/`. We open `notebooks/` as the Python working directory.

All thirteen country roles use one local **Mistral 7B Instruct v0.3, Q4_K_M** model. The notebook defaults to `PROFILE_SET = "policy"`, loading [fictional policy profiles](lab/notebooks/data/mas_policy_personas.csv) with different priorities, acceptable compromises and reasons to withhold agreement. The message route determines which earlier statement each role receives. A research-assistant role rates the completed statements; we check willingness against their wording and role fidelity against the assigned prompt.

The revised MAS run keeps the common task, temperature **0.2**, message route and **1–7 willingness rubric**. The **December 4 recorded run spans 3–7, with five distinct scores**. We compare its statements and ratings with the archived December 3 baseline, where nine statements scored 6 and four scored 5. The profiles contain no target scores and do not describe real governments or nationally representative citizens. `PROFILE_SET = "original"` loads the supplied historical profiles for a separate run. [Saved runs and comparison](lab/results/README.md).

The human-survey comparison follows Figure 1's country order. Its item remains **0–10**, distinct from the MAS assistant's **1–7 text judgments**. Midrank records ordering among thirteen statements, not another response scale. We use the article to discuss differences in measurement rather than treating the MAS scores as estimates of national public opinion.

The archived [persona-calibration.ipynb](lab/notebooks/persona-calibration.ipynb) asks that original 0–10 survey question in fresh, independent conversations. Original and adjusted profiles each receive ten draws for thirteen countries: **260 recorded calls on December 4, 2026**. Their mean absolute gap from approximate Figure 1 readings falls from approximately **2.235 to 0.535**. Because the survey pattern informed those profiles, this demonstrates calibration, not independent validation. This separate exercise does not replace the MAS comparison.

The current **Wordfish comparison** uses the same thirteen policy-profile statements as the research assistant. Wordfish estimates a position from word counts; the assistant applies the **1–7 willingness rubric**. The plot uses a shared **0–7 display range**: Wordfish positions are rescaled from their observed minimum and maximum, while assistant ratings keep their **1–7 rubric**. Wordfish endpoints mark relative extremes among these thirteen texts, not willingness anchors. We inspect the words behind any agreement or disagreement. [Slide 83](slide/week13.html#/lab-wordfish-results) shows the comparison; [Lab Section 14](lab/Lab_Session_W13.html#wordfish-generated-statements) contains the R code and outputs. The original-statement Wordfish fit remains archived.

## Edit and render

From the repository root or extracted Source ZIP root:

```bash
quarto render W13/slide/week13.qmd
quarto render W13/lab/Lab_Session_W13.qmd --to html
quarto render W13/lab/LM_Studio_Setup.qmd --to html
```

The QMD files use `execute: eval: false`. We keep the included folders in place; rendering displays code and saved outputs without running a model. The Lab ZIP has its own instructions for rendering from its extracted folder.
