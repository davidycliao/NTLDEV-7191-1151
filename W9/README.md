# W9 · Topic Models and Their Variants

Use the same 719 political speeches to build a count table, fit LDA, check topic labels against original texts, then fit STM and compare parties.

## Slides

- [View slides](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/56c1a9a4fc9472b39beb2a100ec2659a3eb983d2/W9/slide/week9.html#/title-slide)
- [Download PDF](slide/week9.pdf)
- [Editable student slides and complete Lab ZIP](https://github.com/davidycliao/NTLDEV-7191-1151/raw/refs/heads/main/W9/download/week9-student-source.zip)

## R Lab

- [View student Lab](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/56c1a9a4fc9472b39beb2a100ec2659a3eb983d2/W9/lab/Lab_Session_W9.html)
- [Download Lab ZIP](https://github.com/davidycliao/NTLDEV-7191-1151/raw/refs/heads/main/W9/download/week9-lab.zip)
- [R script](classroom/W9.R) · [Instructions](lab/README.md)

Download and extract the complete Lab ZIP. Open `W9/W9_lab.Rproj` in RStudio, then `classroom/W9.R`. Install the eight packages listed in the handout before class. Restart R and run one step at a time, keeping the same session and folder structure.

The Lab contains **19 steps and five exercises**, covering LDA and STM. In class, follow R01 → R02 → R03a–R03b and E02 → R05a–R05e and E05. Complete R00 before class; R03c–R04c and the remaining exercises are after-class practice. The supplied alternative models support the optional K check.

The editable source bundle includes the student QMD, its required images and styles, and the Lab. From the extracted folder, run `quarto render W9/slide/week9.qmd` to rebuild the slides. The Lab project settings write the HTML directly into `W9/lab/`. Rebuild both documents from the repository root or extracted Source ZIP:

```bash
quarto render W9/slide/week9.qmd
quarto render W9/lab/source/Lab_Session_W9.qmd
```

The Lab adapts Martijn Schoonvelde's [ESS 2026 quantitative text analysis course](https://essexsummerschool.com/course/ess-2026-course-list/1k/). Keep the document IDs and original speeches when interpreting topic labels. Party comparisons are observational; training perplexity alone cannot validate a political measure.

## Folder layout

- `slide/`: student QMD, HTML and PDF.
- `lab/`: current handout, editable QMD and compile settings; `lab/data/` holds the six supplied RDS files.
- `classroom/W9.R`: the step-by-step student R script.
- `assets/`: required figures, styles and logo.
- `download/`: Source ZIP and Lab ZIP.
