# W13 downloads and supplementary materials

- [Lab ZIP](week13-lab.zip): handout and editable QMD, setup guide, multi-agent notebook/script with policy personas, a separate persona survey exercise, inputs, recorded outputs, required figures and survey reading.
- [Student Source ZIP](week13-student-source.zip): student slides and the Lab, with their required compilation files.
- [Slides](../slide/week13.html) · [PDF](../slide/week13.pdf) · [Readings](../reading/README.md).
- [Lab HTML](../lab/Lab_Session_W13.html) · [Instructions](../lab/README.md).
- [Park et al.: current arXiv version 4](https://arxiv.org/abs/2411.10109v4): read *AI Simulations Grounded in Rich Self-Reports Increase Accuracy and Reduce Distortion* alongside Case 5.
- [Waight et al.: interactive companion](https://state-media-influence-llm.github.io/): explore the training-data and model-response evidence alongside Case 9.

We extract the Source ZIP and run `quarto render W13/slide/week13.qmd` from its `week13-student-source/` folder. The archive contains the **86-slide deck**, ten studies, five tools, **twenty-seven Lab slides**, **four reference slides**, and the required compilation files. The studies are organized around text measurement, simulated behavior and models as research subjects. Tool documentation and manuscript-version notes appear in the reading index.

Case 2 reads the supplied prompting-workflow figure. Case 4 follows original words through coding and graph summaries. Case 8, by Zhang and Liao, adds formal bargaining choices and the supplied decision diagram. Case 9 examines political tone; Case 10, by Luo, Liao and Jankin, introduces the model sample before comparing governance values. Unpublished studies appear as selected excerpts, with their draft status identified.

For the standalone Lab, we extract `week13-lab.zip` and open `Lab_Session_W13.html`. We keep the guide, setup QMD/HTML, `notebooks/`, `results/`, `assets/lab/` and `reading/` together. We run the notebooks with `notebooks/` as the Python working directory and follow the package README to recompile either guide.

The main Lab runs all thirteen countries with local Mistral v0.3 and [policy personas](../lab/notebooks/data/mas_policy_personas.csv). These fictional personas give each role concrete priorities and conditions for cooperation. We use a common task, temperature **0.2**, a fixed message route and a **1–7 willingness rubric**. The recorded December 4 MAS run spans **3–7, with five distinct scores**. We read each statement beside its rating and check whether the role followed its assigned policy. Country labels are teaching roles, and no target scores are supplied. Model weights and Python environments are downloaded or created on each computer.

The separate **0–10 persona survey exercise** uses fresh independent conversations. We read repeated answers beside approximate Figure 1 means. These personas were written with reference to the human survey pattern, so agreement with it is not independent validation or a national population estimate. Packages contain the required student files and selected excerpts, without teacher notes or full unpublished papers.
