# Course syllabus source

This folder contains the editable source for **NTLDEV 7191, Fall 2026 (115-1)**. The canonical main file is `NTLDEV_7191_1151.tex`; [the current PDF](../NTLDEV_7191_1151.pdf) is kept one level above this folder.

The source reflects the typhoon-related schedule changes, the Week 13 local-model Lab, the Week 14 poster workshop and course wrap-up, and the final draft deadline of **January 2, 2027, at 4:00 p.m. (Taipei time, UTC+8)**.

## Compile

Use **XeLaTeX and Biber**. From this folder, run:

```bash
latexmk -xelatex -interaction=nonstopmode -halt-on-error -outdir=_build NTLDEV_7191_1151.tex
```

In Overleaf, upload the main file, `general.tex`, `literature.bib` and the `image/` folder. Select `NTLDEV_7191_1151.tex` as the main document and **XeLaTeX** as the compiler. The bibliography is processed with Biber.

We keep only the required source files here. Build outputs and local revision archives are excluded from GitHub.
