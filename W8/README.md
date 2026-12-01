# W8 · Scaling Political Texts

Wordscores and Wordfish estimate positions in political texts. The lecture connects the models to research applications and validation; the Lab compares estimates for fourteen speeches in the 2010 Irish budget debate.

## Student materials

- [Slides HTML](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/3807d4fb0ce9559577e80be4fa4f9ec6d6e6d3c9/W8/slide/week8.html) · [Slides PDF](slide/week8.pdf) · [Slide QMD](slide/week8.qmd) · [Source ZIP](download/week8-student-source.zip)
- [Lab HTML](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/3807d4fb0ce9559577e80be4fa4f9ec6d6e6d3c9/W8/lab/Lab_Session_W8.html) · [Lab QMD](lab/source/Lab_Session_W8.qmd) · [Lab ZIP](download/week8-lab.zip) · [Instructions](lab/README.md)
- [Student R script](classroom/W8.R) · [CSV texts and metadata](lab/data/irish_budget2010.csv) · [Data notes](lab/data/README.md)

Open `W8_lab.Rproj` in RStudio, then `classroom/W8.R`. Run S01–S08b, including the lettered substeps, in one R session. The script loads the package corpus; the CSV copy supports reading and reuse. Compare estimates, read disagreements and check reference sensitivity before making a substantive interpretation.

## Compile

Install Quarto, R, knitr, rmarkdown, quanteda, quanteda.textmodels, quanteda.textplots and ggplot2. From the repository root or extracted Source ZIP, run:

```bash
quarto render W8/slide/week8.qmd
quarto render W8/lab/source/Lab_Session_W8.qmd
```

The slides display recorded classroom results. Compiling the Lab executes its nineteen checkpoints and refits the models. The included settings place the Lab HTML directly in `W8/lab/`.

## Folder layout

- `slide/`: student QMD, HTML and PDF.
- `lab/`: current handout, editable source and compile settings; `lab/data/` holds one CSV copy and data notes.
- `classroom/W8.R`: the student R program.
- `assets/`: only the images, SVG, styles and logo required by the deck.
- `download/`: Source ZIP and Lab ZIP.
