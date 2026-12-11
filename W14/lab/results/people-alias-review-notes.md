# Politician names and co-mention links

These are worked teaching decisions prepared for class and open to instructor/student review. They are not an independently coded validation set.

## Input and model

- The fourteen original W8 speeches concern the 2010 Irish budget, debated in December 2009.
- The exercise takes 2,501 sentence units from the existing UDPipe annotation. Each unit retains its speech ID, paragraph ID, sentence ID and speaker metadata.
- A new CPU run on 9 December 2026 applies `flair/ner-english-fast` through flaiR to every unit. It returns 232 PER spans representing 88 distinct strings.
- `people-runtime.json` records the actual model/backend versions and inference time. The offline prerequisite warning did not prevent cached-model inference.

## What the alias review does

The file `people-alias-review.csv` records a decision and source contexts for every distinct PER string. Full names in the text or original source-document metadata support the obvious surname mappings. Where the text identifies a Deputy only by surname, the display label keeps that surname rather than inventing a given name.

We retain seventy mentions representing thirty-three politicians. Exclusions mix several reasons: political parties, office titles, fictional or mythological references, actual people outside the politician codebook, and unresolved or incomplete names. **The excluded count is not a count of NER mistakes.** For example, Bill Gates is a person, but falls outside this graph's politician definition.

We exclude party-name spans such as Fianna Fáil and Fine Gael, and the office title Taoiseach. We do not automatically resolve an office title or the speaker metadata to a person. We leave the surname Kennedy unresolved because the corpus refers to Senator Ted Kennedy, President John F Kennedy and the Kennedy family.

Automatic sentence boundaries can fail. The UDPipe output splits the full name John F Kennedy into separate units in one passage. The incomplete `John F` candidate is excluded, rather than presented as a newly identified politician. These limitations affect coverage and should be checked before using this procedure for research.

## Edge rule and actual result

An undirected edge records two different reviewed politicians explicitly named in the same sentence unit. We deduplicate repeated mentions within a unit. The edge weight counts distinct shared units.

Seven pairs occur across four units. Ahern–Cowen has weight two. All six other pairs have weight one. Eight politicians have at least one edge. The figure displays those eight connected nodes and discloses that choice. The full node table retains all thirty-three politicians, including twenty-five isolates under this procedure.

Every edge has a traceable sentence in `people-edge-sentences.csv`. The four sentences contributing edges were checked against the original speech text. The observed small graph reflects the rule, corpus and extraction/review decisions. It does not show a complete political relationship network.

The speaker remains metadata. A speaker-to-mentioned-person graph would use another edge definition. A shared mention also supplies no cooperation/opposition label. The separate dyadic exercise reads the actor, target, issue and evidence explicitly.
