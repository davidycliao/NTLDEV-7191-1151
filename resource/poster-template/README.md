# Poster template (LaTeX / Overleaf)

[All course resources](https://github.com/davidycliao/NTLDEV-7191-1151/tree/main/resource)

An editable, three-column research poster using the Gemini theme. The example is **Political Text Analysis with Embedding Regression: From Multilingual to Cross-lingual Application**, by Yen-Chieh Liao, Chen Zeng, Winnie Xia and Slava Jankin, presented at PolMeth XLII (2025).

## Use in Overleaf

1. Download [poster-template.zip](https://github.com/davidycliao/NTLDEV-7191-1151/raw/refs/heads/main/resource/poster-template/poster-template.zip).
2. In Overleaf, choose **New Project → Upload Project** and upload the ZIP.
3. Set **Main document** to `poster-template.tex` and **Compiler** to **XeLaTeX**, then recompile.
4. Replace the title, authors, affiliations, conference logo and footer, research text, tables and figures with your own material. Keep the existing folders so relative file paths continue to work.

[Preview PDF](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/main/resource/poster-template/poster-template-preview.pdf)

## Files and layout

- `poster-template.tex`: main document; landscape size **118.8 × 84 cm** and three columns.
- `beamerthemegemini.sty`, `beamercolorthemeuchicago.sty`: layout, fonts and colours.
- `figure/`: four example figures.
- `poster-files/`: the example conference logo and four table fragments included with `\input{...}`.

This is a worked example, not a required content outline. Replace the research claims and results; retain source attribution for material you reuse. Confirm the required poster dimensions before exporting your final PDF. Adjust `width` and `height` in `\usepackage[...]{beamerposter}` if needed.

## Compile locally

Use a full TeX Live installation with XeLaTeX, `latexmk`, Beamer/Beamerposter, the packages loaded by the main document, and the Raleway and Lato fonts supplied by TeX Live.

```sh
latexmk -xelatex -interaction=nonstopmode -halt-on-error poster-template.tex
```

The two theme files retain the upstream Gemini attribution comments. The ZIP contains only the editable source, required assets and these instructions.
