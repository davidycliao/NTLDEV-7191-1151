# Week 14: Poster Workshop and Course Wrap-Up

We connect four text-analysis methods to research questions, then use the same checking habits in a **20-minute poster workshop**. The slides explain each method flow and its final figure or object check. The Lab supplies the full R code, recorded outputs and source texts. Class finishes at **17:50**.

- **Slides:** [HTML](slide/week14.html) · [PDF](slide/week14.pdf) · [QMD](slide/week14.qmd) · [Source ZIP](download/week14-student-source.zip)
- **Lab:** [HTML](lab/Lab_Session_W14.html) · [QMD](lab/Lab_Session_W14.qmd) · [Complete R workflow](classroom/W14_Slide_Code.R) · [Lab ZIP](download/week14-lab.zip)

## Four cases

| Case | Question | What we read |
|---|---|---|
| **1 · POS and TextRank** | Does word selection change a speech scale? | Wordfish speech ranks and word–phrase feature plots from the fourteen Week 8 Irish budget speeches. |
| **2 · Taiwan hate speech** | How do the human-labelled groups differ in wording? | Keyness, word rates and the context around Taiwan in the Week 6 reference comments. |
| **3 · Named entities** | Who and where are mentioned? | Reviewed Irish names and locations, then Chinese NER mention rates and original Taiwan comments. |
| **4 · flaiR + conText** | How do embedding inputs connect the packages? | Compatible word vectors, a matching transformation and the shapes of the resulting R objects. |

We interpret counts and fitted scales using their original texts. Predicted names do not identify the target of an attack, and mention rates do not validate the human hate-speech labels. Case 4 explains the package connection; it does not interpret party differences. Networks, DAGs and the earlier English/German example remain optional Lab extensions.

## Class route

| Time | Focus |
|---|---|
| 16:30–16:35 | Connect the cases to earlier course topics |
| 16:35–16:45 | Case 1: word choices and speech scales |
| 16:45–16:55 | Case 2: Taiwan hate-speech wording and context |
| 16:55–17:10 | Case 3: Irish names and Taiwan NER |
| 17:10–17:20 | Case 4: flaiR embeddings and conText |
| 17:20–17:25 | Questions and the Lab workflow |
| 17:25–17:45 | Poster workshop |
| 17:45–17:50 | Wrap-up and deadlines |

## Start the Lab

Extract the **Lab ZIP**, keep the `W14` folder intact and open `W14_lab.Rproj` in RStudio or Positron. We follow [classroom/W14_Slide_Code.R](classroom/W14_Slide_Code.R) in one R session, using the [handout](lab/Lab_Session_W14.html) to read the explanations and outputs. [Lab instructions](lab/README.md) list the setup and optional routes.

The supplied inputs include POS labels, Chinese word segmentation, NER predictions, reviewed aliases and a small FastText vector/transformation pair. The main route recalculates counts, fits Wordfish and draws figures, then builds and checks conText objects. It needs R packages, with no Python session, model download or API key.

## Poster workshop

We open a classmate's PDF from the **Title/ Link to Poster** column of the [7191 poster information sheet](https://docs.google.com/spreadsheets/d/1SZbuA_OnR-8TjLe1Thq-KH-H6GMLJ38uQwvlQfaY27A/edit?gid=1227171734#gid=1227171734). If no link is available, the author can open their current PDF. The 20 minutes cover reading (3), specific positive and constructive feedback (8), paired one-minute openings (5), and choosing two edits plus checking contact details and links (4). We discuss **one or two** posters from the slide example bank.

Authors include the **NTU logo, personal website and email**. If a full paper is available to share, we add a labelled **Full paper** hyperlink and QR code to the same destination, then test both in the exported PDF. Otherwise, we label an available destination **Project page**. Long reference lists can move to that linked page; brief citations supporting the poster's claims remain beside them.

Use [Horiuchi's poster guide](https://yhoriuchi.github.io/academic-poster-guide/) and the course template: [Source](https://github.com/davidycliao/NTLDEV-7191-1151/tree/main/resource/poster-template) · [Preview](https://raw.githack.com/davidycliao/NTLDEV-7191-1151/main/resource/poster-template/poster-template-preview.pdf) · [ZIP](https://github.com/davidycliao/NTLDEV-7191-1151/raw/refs/heads/main/resource/poster-template/poster-template.zip). Upload the complete ZIP to Overleaf, select `poster-template.tex` and choose **XeLaTeX**.

- **Poster printing:** submit a downloadable final PDF link in the information sheet by **12 December 2026, 23:59 Taipei time (UTC+8)**.
- **Poster session:** **18 December 2026, 12:30, Room 401, GIND Building**. Prepare an approximately five-minute presentation. [Presentation program](https://docs.google.com/spreadsheets/d/e/2PACX-1vS3mh0EcMunvBMiE-0BLrR-HDO1OyfGR-40Eqj0bzY6J061UckQnFRGMS83yJizp0vAQeoLwishrVSf/pubhtml).
- **Final paper and bonus claims:** **2 January 2027, 16:00 Taipei time (UTC+8)**. Revise the paper in the existing Overleaf project already shared with the instructor. Contact the instructor early about writing or compilation problems; an extension requires a formal application through the official university system.

## Compile the student materials

From the repository root or the parent of an extracted `W14` folder:

```bash
quarto render W14/slide/week14.qmd
quarto render W14/lab/Lab_Session_W14.qmd --to html
```

Rendering displays the code and saved outputs without running the analysis. The Source ZIP contains editable slides and Lab materials; the Lab ZIP contains the Lab and its inputs. Teacher slides, speaker notes, answer files, build scripts and model weights are excluded from both.
