# W13 downloads and supplementary materials

- [Lab ZIP](week13-lab.zip): handout and editable QMD, setup guide, original multi-agent notebook/script, persona-adjustment notebook, Wordfish R analysis, inputs, recorded outputs, required figures and survey reading.
- [Student Source ZIP](week13-student-source.zip): student slides and the Lab, with their required compilation files.
- [Slides](../slide/week13.html) · [PDF](../slide/week13.pdf) · [Readings](../reading/README.md).
- [Lab HTML](../lab/Lab_Session_W13.html) · [Instructions](../lab/README.md).
- [Park et al.: current arXiv version 4](https://arxiv.org/abs/2411.10109v4): read *AI Simulations Grounded in Rich Self-Reports Increase Accuracy and Reduce Distortion* alongside Case 5.
- [Waight et al.: interactive companion](https://state-media-influence-llm.github.io/): explore the training-data and model-response evidence alongside Case 9.

We extract the Source ZIP and run `quarto render W13/slide/week13.qmd` from its `week13-student-source/` folder. The archive contains the **84-slide deck**, ten studies, five tools, **twenty-eight Lab slides**, **four reference slides**, and the required compilation files. The studies are organized around text measurement, simulated behavior and models as research subjects. Tool documentation and manuscript-version notes appear in the reading index.

Case 2 reads the supplied prompting-workflow figure. Case 4 follows original words through coding and graph summaries. Case 8 adds formal bargaining choices; Cases 9–10 examine political tone and governance values. Unpublished studies appear as selected excerpts, with their draft status identified.

For the standalone Lab, we extract `week13-lab.zip` and open `Lab_Session_W13.html`. We keep the guide, setup QMD/HTML, `notebooks/`, `results/`, `assets/lab/` and `reading/` together. We run the notebooks with `notebooks/` as the Python working directory and follow the package README to recompile either guide.

The original Lab runs all thirteen countries with local Mistral v0.3. Persona examples from Romania, Hungary and Germany distinguish role instructions from the message route. Its December 3 statements and later **1–7 ratings** remain intact. We check role fidelity separately from willingness expressed in the generated text. Model weights and Python environments are downloaded or created on each computer.

The added persona experiment asks the original **0–10 survey question** independently under original and adjusted profiles: ten draws per country and condition, **260 recorded calls on December 4, 2026**. The mean absolute gap from approximate Figure 1 readings falls from approximately **2.235 to 0.535**, with adjusted means of **5.0–7.7**. Those reference values are approximate figure readings at 0.05-point increments, and the profiles were calibrated using the survey pattern; this is not an independent validation or a human population estimate.

The Wordfish step reads the thirteen saved full statements in R, with no new model calls. Its estimated text coordinate has no preset willingness meaning. The lecture shows the results; the executable R code stays in the Lab. Packages contain the required student files and selected excerpts, without teacher notes or full unpublished papers.
