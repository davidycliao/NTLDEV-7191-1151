# W13 downloads and supplementary materials

- [Lab ZIP](week13-lab.zip): handout and editable QMD, setup guide, multi-agent notebook/script with current and original profile sets, archived survey-item calibration, Wordfish R analysis, inputs, recorded outputs, required figures and survey reading.
- [Student Source ZIP](week13-student-source.zip): student slides and the Lab, with their required compilation files.
- [Slides](../slide/week13.html) · [PDF](../slide/week13.pdf) · [Readings](../reading/README.md).
- [Lab HTML](../lab/Lab_Session_W13.html) · [Instructions](../lab/README.md).
- [Park et al.: current arXiv version 4](https://arxiv.org/abs/2411.10109v4): read *AI Simulations Grounded in Rich Self-Reports Increase Accuracy and Reduce Distortion* alongside Case 5.
- [Waight et al.: interactive companion](https://state-media-influence-llm.github.io/): explore the training-data and model-response evidence alongside Case 9.

We extract the Source ZIP and run `quarto render W13/slide/week13.qmd` from its `week13-student-source/` folder. The archive contains the **84-slide deck**, ten studies, five tools, **twenty-eight Lab slides**, **four reference slides**, and the required compilation files. The studies are organized around text measurement, simulated behavior and models as research subjects. Tool documentation and manuscript-version notes appear in the reading index.

Case 2 reads the supplied prompting-workflow figure. Case 4 follows original words through coding and graph summaries. Case 8 adds formal bargaining choices; Cases 9–10 examine political tone and governance values. Unpublished studies appear as selected excerpts, with their draft status identified.

For the standalone Lab, we extract `week13-lab.zip` and open `Lab_Session_W13.html`. We keep the guide, setup QMD/HTML, `notebooks/`, `results/`, `assets/lab/` and `reading/` together. We run the notebooks with `notebooks/` as the Python working directory and follow the package README to recompile either guide.

The main Lab runs all thirteen countries with local Mistral v0.3 and defaults to `PROFILE_SET = "policy"`. The fictional policy profiles give each role concrete priorities and conditions for cooperation. The common task, temperature **0.2**, message route and **1–7 willingness rubric** stay fixed. The recorded December 4 MAS run spans **3–7, with five distinct scores**. We inspect its statements and ratings beside the original December 3 baseline, where nine statements scored 6 and four scored 5. We check role fidelity separately from willingness expressed in the text. Country labels are teaching roles, and no target scores are supplied. Model weights and Python environments are downloaded or created on each computer.

The original profiles and results remain available through `PROFILE_SET = "original"` and the saved-output archive. The separate **0–10 survey-item calibration** uses independent conversations: ten draws per country and condition, **260 recorded calls on December 4, 2026**. Its mean absolute gap from approximate Figure 1 readings falls from approximately **2.235 to 0.535**. The survey pattern informed those profiles, so this is calibration, not independent validation or a national population estimate. It does not replace the main MAS comparison.

The current Wordfish step reads the thirteen policy-profile statements in R and compares their fitted text positions with the research assistant's **1–7 ratings of those same texts**. The plot keeps the two scales separate; Wordfish has no preset willingness meaning. We find the result on [Slide 80](../slide/week13.html#/lab-wordfish-results) and the R code and outputs in [Lab Section 14](../lab/Lab_Session_W13.html#wordfish-generated-statements). This analysis needs no new model calls. The original-statement Wordfish fit remains archived. Packages contain the required student files and selected excerpts, without teacher notes or full unpublished papers.
