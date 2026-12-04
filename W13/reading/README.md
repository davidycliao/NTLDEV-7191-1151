# W13 case-study readings

The ten studies are grouped by the role the LLM plays in the research.

The deck ends with four reference pages on slides 84–87: text measurement, simulated behavior, model behavior, and Lab/tools.

## A · LLMs as annotators and measurement tools

| Case | Reading | Journal / status | Access |
|---|---|---|---|
| **1 · Text annotation** | Gilardi, Alizadeh and Kubli (2023), *ChatGPT outperforms crowd workers for text-annotation tasks* | PNAS | [Article](https://doi.org/10.1073/pnas.2305016120) · [Author version](https://arxiv.org/pdf/2303.15056v2) |
| **2 · Cross-lingual stance** | Liao and Müller (2026), *Cross-Lingual Stance Detection in Political Texts: Comparison and Application* | Manuscript | Supplied manuscript excerpts, December 2, 2026 |
| **3 · Policy positions** | Benoit et al. (2026), *Using large language models to analyze political texts through natural language understanding* | American Journal of Political Science | [Article](https://doi.org/10.1111/ajps.70050) · [Author manuscript](https://kenbenoit.net/pdfs/Benoit_etal_2025_AJPS.pdf) |
| **4 · Human and AI coding** | Liao, Tang and Jankin (2026), *How Citizens Explain Partisan Conflict: Causal Accounts and Political Attitudes* | Working draft | Supplied draft excerpts, November 30, 2026 |

## B · Simulated behavior

| Case | Reading | Journal / status | Access |
|---|---|---|---|
| **5 · Rich self-reports and AI simulations** | Park et al. (2026), *AI Simulations Grounded in Rich Self-Reports Increase Accuracy and Reduce Distortion* | arXiv preprint, version 4 | [Current version](https://arxiv.org/abs/2411.10109v4) · [PDF](https://arxiv.org/pdf/2411.10109v4) |
| **6 · Survey simulations** | Liao, Lim and Jankin, *What Can Survey-Grounded LLM Respondents Recover? Benchmarking Against a Human Experiment* | Manuscript | Supplied manuscript excerpts |
| **7 · Multi-agent survey** | Liao, Lim and Jankin (2026), *Multi-Agent LLM Systems for Studying Misinformation: A Synthetic Survey Experiment in Taiwan* | Manuscript | Supplied manuscript excerpts, August 26, 2026 |
| **8 · Formal bargaining choices** | Zhang and Liao (2026), *Game-Theoretic Analysis for International Crisis Negotiations: Multi-Party Agent Simulation with LLMs* | Supplied early draft; CWC/SPSA 2026 | Selected title, design, Figure 2 decision structure and results excerpts |

## C · LLMs as research subjects

| Case | Reading | Journal / status | Access |
|---|---|---|---|
| **9 · Model responses** | Waight et al. (2026), *State media control influences large language models* | Nature | [Article](https://doi.org/10.1038/s41586-026-10506-7) · [Authors’ companion site](https://state-media-influence-llm.github.io/) |
| **10 · Governance values** | Luo, Liao and Jankin (2026), *Governance Values in Open-Weight LLMs: Reliability and Cross-National Differences* | Work in progress, December 3, 2026 | Selected title, instrument, Figure 1 sample and Figure 2 results excerpts |

Case 2’s method slide reads the supplied Figure 1: shared task instructions and outputs, zero-shot, fixed examples, and label-agnostic retrieval of three similar examples. The workflow figure shows prompting conditions, rather than the externally trained encoder baselines.

Case 4 adapts the supplied English teaching slides for the original Democratic response, simplified causal-link diagram, the 15-factor definitions in Appendix Table A.4, and the Democratic graph-summary panels. References use the current working draft’s numbering (Study 1; Figure 2). Table A.4 defines broad factors; it does not provide the complete fine-code crosswalk. The four graph groups summarize 570 valid-link Democratic/leaner accounts. Their rounded shares (44%, 24%, 20%, 13%) are display-group shares, not factor-mention rates. The graphs combine selected links, and the draft documents unresolved root-classification limits.

For each study, identify the research question, input texts, model output, validation comparison and limits of the claim.

The Case 1 article excerpt uses the July 2023 author version. Case 3’s displayed Social and Decentralization panels come from Figure 1 of the July 2025 author manuscript; the journal article was published in 2026. Case 5 uses the current arXiv version 4, with its revised title and findings. The Application 3 opening uses the supplied screenshot of the published Nature article. Case 9’s result is the authors’ original Study 3 figure from the companion site. Read the versions and sources shown in each slide caption.

Cases 2, 4, 6, 7, 8 and 10 use supplied manuscript or working-draft excerpts. The student Source ZIP includes selected article and result excerpts, rather than full unpublished manuscript PDFs. Case 4’s reported coding statistics concern factor presence, not the accuracy of every graph edge or the truth of respondents’ causal claims.

Case 8, by Zhang and Liao, compares 128 designed bargaining scenarios; only 21 reach negotiation. The supplied Figure 2 traces the actors’ decisions before we read the outcome counts. Its title page identifies the CWC/SPSA 2026 meeting, not a fixed date for every part of the draft.

Case 10, by Luo, Liao and Jankin, adds the supplied Figure 1 sample overview: **84 US-origin, 38 China-origin and 16 other models, totaling 138**. That figure lists **20 organizations**, while the working-draft text reports 21; we preserve the supplied figure without inventing a reconciliation. The **122-model China–US comparison** and **108 models reported in Figure 2** are separate analysis samples.

## Practical tools and official documentation

The practical slides introduce five tools for two jobs: running models and coordinating workflows. Software licenses, model licenses and hosting choices are separate. Status and sources were checked on December 2, 2026.

| Tool | Purpose and status | Official sources |
|---|---|---|
| Ollama | MIT model runner; choose a downloaded local model for local inference. Cloud options are separate. | [Quickstart](https://docs.ollama.com/quickstart) · [Code](https://github.com/ollama/ollama) · [App illustration](https://ollama.com/blog/new-app) |
| LM Studio | Desktop model interface with proprietary app terms; the `lms` CLI is MIT. Downloaded-model workflows can run locally. | [GUI guide](https://lmstudio.ai/docs/app/basics) · [App terms](https://lmstudio.ai/app-terms) · [CLI](https://github.com/lmstudio-ai/lms) |
| Microsoft AutoGen | Historical role-based agent framework. The Microsoft repository was archived on November 20, 2026; the slide shows its June 2024 Studio interface. | [Project status](https://github.com/microsoft/autogen) · [Official UI illustration](https://www.microsoft.com/en-us/research/blog/introducing-autogen-studio-a-low-code-interface-for-building-multi-agent-workflows/) |
| Microsoft Agent Framework | MIT framework for agents and explicit workflows; Microsoft's recommended successor for new projects. | [Overview](https://learn.microsoft.com/en-us/agent-framework/overview/) · [Concurrent diagram](https://learn.microsoft.com/en-us/agent-framework/workflows/orchestrations/concurrent) · [Migration](https://learn.microsoft.com/en-us/agent-framework/migration-guide/from-autogen/) |
| LangGraph | MIT orchestration library for state, routes, saved progress and configured human review. | [Overview](https://docs.langchain.com/oss/python/langgraph/overview) · [Workflow diagram](https://docs.langchain.com/oss/python/langgraph/workflows-agents#orchestrator-worker) · [Code](https://github.com/langchain-ai/langgraph) |

The screenshots are official product or documentation illustrations, rather than classroom inference results. The Microsoft Agent Framework and LangGraph images are conceptual workflow diagrams. Microsoft AutoGen's archival status refers to that repository; AG2 is a separate community lineage.

## Lab reading · EU solidarity and the survey comparison

Cicchi, Lorenzo, Philipp Genschel, Anton Hemerijck and Mohamed Nasr (2020), *EU solidarity in times of Covid-19*. [Supplied revised text (PDF)](eu-solidarity-in-times-covid-19.pdf) · [EUI policy-brief record](https://hdl.handle.net/1814/67755).

The Lab uses Figure 1 on page 3 of the supplied text: thirteen EU-country means and 95% confidence intervals from the April 2020 EUI–YouGov survey. The broader survey also included the UK. The original survey item runs from **0 to 10**, while the plotted axis zooms to **4.5–7.0**. Our multi-agent exercise uses a different **1–7 rubric** to score generated statements. We keep the participants, questions, dates and units distinct.

The Lab separates persona instructions from multi-agent coordination. Romania, Hungary and Germany illustrate how role prompts shape country replies; the route determines which messages each role receives. All generated replies come from one local model.

The main policy-profile run generated thirteen new statements on December 4, 2026, with scores spanning 3–7. The December 3 statements and their later 1–7 rerating remain the archived baseline. Scoring the wording and checking whether it follows the persona are separate tasks. The comparison table follows the original Figure 1 country-label order; **Figure 1 row (top = 1)** is a display reference. Lab midranks describe score ordering, not another 1–7 measurement.

The persona-adjustment notebook reuses the original **0–10 question** in fresh conversations, comparing original profiles with survey-informed teaching prototypes. The reference values are approximate figure readings at 0.05-point increments. A closer fit after adjustment is a calibration result: the survey pattern helped construct the personas, so it is not independent validation. Wordfish compares word counts in the same current policy-role statements that the assistant rates. Its 0–7 display endpoints mark relative text extremes, not willingness anchors.
