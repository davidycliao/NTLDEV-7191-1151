# W13 · Large Language Models and Multi-Agent Systems

Text as Data · National Taiwan University · Fall 2026 (115-1)

## Student materials

- [Slides HTML](slide/week13.html) · [Slides PDF](slide/week13.pdf) · [Source ZIP](download/week13-student-source.zip)
- [Lab handout](lab/Lab_Session_W13.html) · [Lab QMD](lab/Lab_Session_W13.qmd) · [LM Studio setup](lab/birmingham/LM_Studio_Setup.html)
- [Readings](reading/README.md) · [Downloads and supplementary materials](download/README.md)

The **73-slide deck** contains eight studies, followed by five tool introductions, a guided Lab and three reference slides. Cases are grouped by what the LLM does: measure text, simulate respondents, or serve as the subject of research. Case 4 follows an open-ended response through coding and DAG summaries.

The Lab runs all thirteen country roles with one local Mistral v0.3 model. Romania, Hungary and Germany illustrate persona prompts: instructions shape how a role speaks, while the multi-agent route determines which messages it receives. Students follow the installation steps, read the prompts, pass statements between agents, and ask a research assistant to apply a **1–7 willingness-to-help rubric**. They check scoring against the text and role fidelity against the prompt.

The recorded statements were generated at 17:12 Taipei on December 3, 2026, then rerated later that day without regenerating the texts. The survey comparison uses the original Figure 1 row order and keeps its 0–10 human-survey item distinct from the Lab's 1–7 scores.

| Section | Slides |
|---|---|
| Course connections and global role map | 2–4 |
| **A · LLMs as annotators and measurement tools** | **5** |
| Case 1 · LLMs as text annotators | 6–8 |
| Case 2 · Cross-lingual stance detection | 9–11 |
| Case 3 · Policy-position measurement | 12–14 |
| **Case 4 · How Citizens Explain Partisan Conflict: Causal Accounts and Political Attitudes** | **15–23** |
| The Respondent’s Words | 16 |
| Coding the Causal Links | 17 |
| From Specific Causes to 15 Factors · Three definition tables | 18–20 |
| Human / AI coding and the individual DAG | 21–22 |
| Graph Summaries: Democratic Accounts | 23 |
| **B · LLMs as simulated respondents** | **24** |
| Case 5 · AI simulations grounded in rich self-reports | 25–27 |
| Case 6 · Survey-grounded respondents and a human experiment | 28–30 |
| Multi-agent roles | 31 |
| Case 7 · Multi-agent synthetic survey in Taiwan | 32–34 |
| **C · LLMs as research subjects** | **35** |
| Case 8 · State media and model responses | 36–38 |
| Cross-role comparison | 39 |
| **Practical tools · Run models and coordinate workflows** | **40** |
| Ollama · Local model service | 41 |
| LM Studio · Desktop model interface | 42 |
| Microsoft AutoGen · Historical agent workflow | 43 |
| Microsoft Agent Framework · Coordinated workflows | 44 |
| LangGraph · Explicit state and routes | 45 |
| Choosing tools for a research task | 46 |
| **Lab · Local model and country roles** | **47–70** |
| Setup, model connection and role profiles | 48–51 |
| Agents and one shared model | 52 |
| Personas, roleplaying and multi-agent coordination | 53–56 |
| Message route, country turns and generated statements | 57–59 |
| Research-assistant ratings and text checks | 60–64 |
| Compare the survey article with the Lab | 65–67 |
| Saved files and human review | 68–70 |
| References | 71–73 |

Use the left and right arrow keys to follow the reading cues.

## Compile the student slides

Install Quarto, then run this command from the repository root or extracted Source ZIP:

```bash
quarto render W13/slide/week13.qmd
```

The source uses `execute: eval: false`. Keep the included `assets/` folder in place; rendering the slides does not run models.

## Compile the Lab handout

```bash
quarto render W13/lab/Lab_Session_W13.qmd --to html
```

The HTML handout displays recorded outputs. Run the notebook in `lab/birmingham/` to generate new ones.

## Folder layout

- `slide/`: student QMD, HTML and PDF.
- `assets/`: required styles, reading cues, logo, case images and official tool screenshots.
- `reading/`: case-study reading links and version notes.
- `lab/`: handout, executable notebook, installation guide and recorded outputs.
- `download/`: student Source ZIP and supplementary links.
