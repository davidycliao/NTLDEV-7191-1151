# W13 downloads and supplementary materials

- [Lab ZIP](week13-lab.zip): handout and editable QMD, setup guide, runnable notebook and script, role profiles, recorded outputs, required figures and survey reading.
- [Student Source ZIP](week13-student-source.zip): student slides and the Lab, with their required compilation files.
- [Slides](../slide/week13.html) · [PDF](../slide/week13.pdf) · [Readings](../reading/README.md).
- [Lab HTML](../lab/Lab_Session_W13.html) · [Instructions](../lab/README.md).
- [Park et al.: current arXiv version 4](https://arxiv.org/abs/2411.10109v4): read *AI Simulations Grounded in Rich Self-Reports Increase Accuracy and Reduce Distortion* alongside Case 5.
- [Waight et al.: interactive companion](https://state-media-influence-llm.github.io/): explore the training-data and model-response evidence alongside Case 8.

Extract the Source ZIP and run `quarto render W13/slide/week13.qmd` from the extracted `week13-student-source/` folder. The archive contains the 73-slide deck, eight studies, five tool introductions with official screenshots, a twenty-four-slide Lab, three reference slides, and the required compilation files. The studies are organized by the LLM’s research role: annotation and measurement, simulated respondents, and models as research subjects. Tool documentation and project-status notes appear in the reading index.

Case 2 reads the supplied prompting-workflow figure. Case 4 expands the path from original words to named factors, stated links, coding checks and descriptive graph summaries.

For the standalone Lab, extract `week13-lab.zip` and open `Lab_Session_W13.html`. The guide, setup QMD/HTML, `notebooks/`, `results/`, `assets/lab/` and `reading/` are kept together. Run the Python notebook with `notebooks/` as its working directory. Follow the package README to recompile either guide from the extracted folder.

The Lab runs all thirteen countries using local Mistral v0.3; installation steps are included in the handout. Persona examples from Romania, Hungary and Germany distinguish roleplaying instructions from the multi-agent message route. The recorded 17:12 Taipei statements from December 3, 2026 are rerated later that day with a **1–7 willingness-to-help rubric**, without generating new statements or rescaling earlier scores. Role fidelity is checked separately from scoring the generated wording. Model weights and Python environments are downloaded or created on each student’s computer.

The survey comparison follows Figure 1's original country-label order. Its human-survey item remains 0–10, with an axis zoomed to 4.5–7.0; those means are not equivalent to the Lab's 1–7 judgments. Lab midrank records relative position among thirteen statements.
