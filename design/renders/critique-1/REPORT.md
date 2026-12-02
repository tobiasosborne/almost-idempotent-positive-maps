# Critique: Twice is almost once (web page, eight proof sheets)

Renders used: `full/` (1440 and 390), `s1-d094/`, `s1-transpose/`, `s7-k6/`, `print/` (sheet, PDF
of 32 pages). Captured by me, under `/tmp/claude-1000/critique-scratch/`: phone width sheets 5 to
8 (`ph-*.png`, `phm-*.png`; the supplied 390 slices stop inside sheet 5 at 19,200 of 28,680 px, and
slices 11 to 12 are blank below about 380 px); `#delta=0.5` (`s1h-00.png`); `#s3.T=1`
(`st3-00.png`); `#s4.member=H3` (`st4-00.png`); `#s6.eta=0.00001` (`st6c-00.png`); a mouse drag
on the ball (`drag1.png`). Keys that did nothing: `view=side`, `s8.mark=n1`, `s6.eta=-1107`
(decimals work; a log exponent does not). `s2.map` and `s5.*` were not tried.

## What is there
Eight stacked "proof sheets" on warm off-white paper. Each has a running head, a row of 5 to 9
monospace readouts, a small bold section label, a large lead paragraph at left, a figure at
right, a caption, two or three body columns, a colour key and a slug line with the commit.
Registration crosses sit in the corners. The marks: a cyan halftone ball with an ellipse; pink
dotted ellipses; perforated black strips with yellow ends; rows of eigenvalue rings; four small
coefficient plots; about 150 green tally squares; two 3×3 matrices with dials; 11 yellow-and-black
ruler strips; pink and grey rectangles; a graph of about 56 nodes; Lean code. The eye meets the
large spaced title first, then the pink ellipse, then the yellow chips. I wanted to stay with the
eigenvalue rows (sheet 2) and the tally plate (sheet 4). I lost interest in the repeated ruler
rows and in every block of body text. Tone: careful, didactic, wordy. Register: a tasteful
scientific explainer, or an annotated lab notebook.

Tone seen: careful, didactic, wordy. Tone in brief: playful, exact, warm. Match: partly (it is
exact, but not playful and only a little warm).

## Pull
Two places pull. On sheet 2 (`full/...w1440-full-02.png`, top right) one pink ring races right
along a log ruler, row by row, while its registration cross closes up. On sheet 4 (`-04.png`) the
green tally triangles count dimensions you can check by eye. Everywhere else the figures are
smaller than the text around them, and a sheet reads first as a document and only second as a
print. The page is not thin and not generic. It is buried in text.

## Findings, ranked by improvement per fix
1. **Every fact is said three to five times** (Legibility)
   Where: all sheets at 1440. The rendered text has 513 to 1,042 words per sheet (sheet 6: 1,042;
   sheet 8: 916), about 5,400 in all.
   Evidence: sheet 6 says "485η = 27.35 is too large to say anything … 1/485 ≈ 0.002" in the live
   sentence and again, almost word for word, in the body (`-06.png` top right; `-07.png` left
   column). It also appears on sheet 1 (lead, left) and in the readout. On sheet 5, "times 1, ½
   and 0" appears in the lead, the live sentence, the readout, the caption, the body and the key.
   Sheet 4 prints "The exceptional algebra cannot be realised…" twice. With `#s4.member=H3`, the
   readout and the live sentence both give "n=3, k=4, 3 + 4·3 = 15".
   Why it matters: the owner's strongest veto ("wall of text"). PicoGPT puts one idea in about 80
   words on a screen; the Bennett film shows a single number. This page shows about 600 words per
   sheet.
   Change: per sheet, keep the readout, one live sentence and a caption of at most 25 words. Cut
   the body to one paragraph or move it to the PDF. Cut each key entry to 3 to 5 words. Target:
   200 words per sheet, statements excepted. Cost: medium.
2. **Sheet 2 body set in four 120 px columns** (Defects)
   Where: `full/...w1440-full-02.png` y 1240 to `-03.png` y 210; print p6.
   Evidence: the lines hold two to four words each ("An exactly / idempotent / map has no") and run
   about 900 px tall, with an empty column in the middle.
   Change: give the body the two-column grid that sheets 3 and 5 use. Cost: small.
3. **The overprint idea lives in 24 px corner marks** (Lineage)
   Where: page corners, every sheet (zoom at `full/-01.png` 0–80 px).
   Evidence: at the worked example the pink cross is off by about 10 px, outside the content
   frame. It reads as a printing slip until you read the key. When η is large the cross lands in
   the content: over "ALMOST" (`s1-transpose`), over the lead "pro|duct" (`st3-00.png`), and into
   the key text at δ = 0.5 (`s1h-00.png` y 1350). Inside the figures, the idea is only clear on
   sheet 2 (crosses per row) and sheet 7 (the pink copy of the grid).
   Why it matters: Martens' quality is large flat forms overprinting into a third colour
   (`web-00.png`, `web-25.jpg`). Here the overprint is a marginal device.
   Change: make the double impression the figure on every sheet, with the black and pink copies of
   the main form offset by the sheet's number. Clamp the corner crosses to the margin. Cost:
   large.
4. **Sheet 3 is four small charts of abstract coefficients** (Pull)
   Where: `-03.png` x 450–1300.
   Evidence: four 300 px plots. Their axes are named only in the caption ("real across, imaginary
   up"), and the cyan a/b bars float above them.
   Change: redraw it as one overprint. Print ab in black and ba in pink as two large 2×2 matrices
   (or two Bloch arrows) laid over each other. They register on a∘b, drawn in green, and the
   offset is the commutator. Cost: medium.
5. **The print path is broken** (Edges)
   Where: `print/...print.pdf`, 32 pages; contact sheet `print-all.png` (my scratch folder).
   Evidence: sheets break mid-figure. Text and matrices are clipped at the right edge (p11, p17).
   Pages 3, 7 and 20 are half empty. The proof map spans three pages.
   Why it matters: the brief promises "a stunning pdf".
   Change: one sheet per page, with break-inside avoided on figures. Cost: medium.
6. **Sheet 7 figure: a solid pink slab and an unlabelled green field** (Legibility)
   Where: `-08.png` y 310–890.
   Evidence: the pink copy is filled, so it hides the grid it should misregister. The green field
   takes 1/6 of the width, and the 1/3 label is at 9 px.
   Change: draw the pink copy as an outline of the same grid. Run a fixed green rule at 1/3 that
   the shrinking pink never reaches. Cost: small.
7. **Ball halftone in screen space** (Richness) [taste]
   Where: `full/-01.png` x 500–840; `drag1.png`.
   Evidence: the dot size follows |z| on a fixed grid. In a still it reads as a dotted disc with a
   pale band, not a solid. When you drag it, the "x" and "y" labels get selected (blue boxes).
   Change: tie the screen to the surface (dots following latitude lines) and turn off text
   selection on drag. Cost: medium.

Five lesser findings were left out: 13 font sizes; the label "the disc" is clipped at 390; the
phone ruler label "…down" is clipped; the readouts above the phone title; the stale body η on
sheet 1.

## Verdict
Has a direction the build does not yet carry.
The page stands on real computation and on figures you could not move to another subject: the
eigenvalue snap, the tally plate, a ruler of 1,111 decades, a lemma graph checked against Lean.
The one change that matters most is to cut the text to a third, so that the prints lead. After
that, make the double impression the figure on each sheet, not a mark in the corner.

## Worksheet
Scores:
| Dimension | Score | Evidence with location |
|---|---|---|
| Pull | 4 | The sheet 2 snap rows and the sheet 4 tally plate hold the eye (`-02`, `-04`) |
| Richness | 4 | Live numbers everywhere: 7 maps (`-02`), 1,111-hole ruler (`-06/07`), 56-node graph (`-09`) |
| Lineage | 3 | Perforated strips, holes in fills and five inks are present; large overprinting forms are absent (compare `web-00`) |
| Legibility | 2 | 513–1,042 words per sheet; sheet 2 column bug; 34 phone screens |
| Tone | 3 | Sheet 1's yellow chips and strip are playful; the body columns turn it into a textbook |
| Specificity | 4 | The η-offset crosses, 10⁻¹¹⁰⁸ ruler and Jordan tally fail any swap |
| Edges and sequence | 3 | Slug, key and running head are finished; all eight sheets share one rhythm; print is broken |
| Defects | 2 | Sheet 2 columns; print clipping; crosses over text (`s1-transpose`, `st3`); broken ∞ glyph in Lean line 54 (`-09`); drag selects text |

Lineage:
| Quality of the inspiration | Present here? | Where |
|---|---|---|
| Few large flat forms filling the card | absent | Figures fill about 30% of each sheet |
| Overprint making a third colour on purpose | surface only | Mauve "error inside the ball" (`-02` balls); elsewhere colours sit side by side |
| Perforated Meccano strips, punched holes | translated | δ slider, rulers, holes as scale ticks (`-01`, `-06`) |
| The found card's typewriter text as ground, not figure | absent | Here the text is the figure |
| Bright inks, one per meaning | translated | Five inks, consistent across sheets |

Accuracy flags:
| Claim | Why doubtful | Where |
|---|---|---|
| "‖Φ − P‖, at most 4η" | The theorem bounds the hermitian norm (sheet 2 says "on hermitian inputs"); sheet 1's label drops this | `-01` readout |
| "Here η = δ(1−δ); with δ = 0.06, η = 0.0564" | Stays fixed while the readout and left column update | `s1h-00` |
| Pink at ×10 fills the whole once-ellipse | True to the definition, but it reads as a large error | `-01` right panel |

Tells weighed:
| Tell | Where | From inspiration or subject? | Finding |
|---|---|---|---|
| Monospace data labels | readouts | Brief (typewriter of the found cards) | ignored |
| Tracked caps title | sheet 1 | Brief | ignored |
| Verbose "how to read" key on every sheet | every key | Partly (press colour bar), but sentence-long | 1 |
| Tasteful-explainer register (paper, hairlines, captions) | body and captions | Not from Martens | 1, 3 |
| Cream ground near #F4F1EA | page | Press-proof paper | ignored |

Missing renders or modes: phone sheets 6 to 8 in the supplied set (captured by me); touch drag at
390; keyboard-only and reduced-motion states; the ball turning over time; a designed PDF (only
browser print exists); greyscale.

Open questions: Is the sheet 6 statements block meant to live on the page or only in the PDF?
Should the corner crosses scale with η linearly (2 → about 200 px)?

Tells catalogue: verified 2026-11-12; refreshed by search: no (under three months old).
`tells.py` not run: I was told to work from renders only.

---

## Answers to the seven questions

**1. The ten-second read, before any text.**
1. A ball pressed flat, with something pink. The right panel misleads: the ×10 stretch makes the
   pink lens look like a large error.
2. Understood: an iteration drives one eigenvalue to 0 in a few steps, and the pink ring races
   down the decades. The row of seven balls reads as "different squashings".
3. Nothing. Four small plots, with no axes named on the figure.
4. Understood: families of algebras grow as triangles of tallies, and one odd one has 27.
5. A matrix is cut into blocks, and on the right some blocks are halved or emptied. The dials read
   as decoration.
6. An enormous scale, almost all yellow, with a stub at the end. Right in impression; the ten
   identical rows are wallpaper.
7. Partly: pink shrinks with k and green sits far to the right. Without the key you cannot tell
   which is which, and the solid pink slab hides the grid.
8. Understood: many lemmas feed eight green theorems, and some branches are dead ends.

**2. Words per sheet at 1440 (rendered text, readouts and keys included), and what can go.**
| Sheet | Words | Goes without loss | Said twice |
|---|---|---|---|
| 1 | ~680 | Body column 1 (qubit, positivity, CP); citation to the slug | 485η = 27.35 is in the readout, the left column and sheet 6; η = δ(1−δ) is in the body and the caption |
| 2 | ~590 | All four body columns (they repeat the lead and the caption) | "P need not be positive" (body) vs "P is positive" (lead) on one sheet; 4η = 0.2256 is in the readout, lead, figure and body |
| 3 | ~560 | Body columns 2 and 3; half the caption | ab black / ba pink is in the caption and the key; a∘b is in the lead, the live sentence and the body |
| 4 | ~510 | Body column 2 (repeats the plate); caption to one line | The exceptional algebra sentence appears twice; the readout repeats the live line |
| 5 | ~560 | Both body columns; the readout's five residuals down to one | "1, ½, 0" appears five times |
| 6 | ~1,040 | Both body paragraphs; the ruler caption to one line | 485η "too large", 1/485 ≈ 0.002 and 10⁻¹¹⁰⁸ each appear 3–4 times |
| 7 | ~580 | Caption (repeats the body); the second-family line, stated twice | 2/n, 1/3 and 1/64 each appear 3 times |
| 8 | ~920 | Lean files/lines paragraph; the "Nothing is pressed" note (repeats the key) | Axioms appear three times (readout, table, #print output) |

**3. Family.** The frame is shared: running head, readout row, lead left, figure right, caption,
body, key, slug. Where it drifts:
- Sheet 2: the body grid breaks.
- Sheet 4: green only and a full-width plate; the readout describes rather than measures.
- Sheet 6: becomes a paper, with a full theorem block in two columns.
- Sheet 8: becomes documentation, with three mono tables and the most small text.

Colour carries meaning mostly on sheets 1, 2 and 7. Sheets 4 and 5 run on green alone, sheet 6 on
yellow and black. Type is consistent.

**4. Misregistration as the number.** It works without telling on sheet 2: the crosses per row
close up as the defect falls. It works partly on sheet 7 (the pink copy) and in sheet 1's δ = 0.5
state. It is invisible in the corners at η ≈ 0.06 (about 10 px, outside the frame). It turns into
collisions at η = 2 (`s1-transpose`, `st3`). Sheets 4, 5 and 8 sit in register by design; that is
true, but nothing marks it beyond the key.

**5. The ball.** It looks printed: one cyan ink, a dot screen, no gradient or highlight. It
belongs to the sheet. It does not read as 3D in a still, because the screen is fixed to the
viewport and the dot size follows |z|. After a drag it shades differently, but it stays a disc.
It is not pasted on; it is a flat print of a sphere.

**6. Phone, 390.** 28,680 px, about 34 screens.
- Every sheet opens with 4 to 8 rows of readouts before the lead (sheet 1: about 280 px before the
  title).
- Too long: sheet 6 (ruler plus the full statements) and sheet 8 (about 3,500 px, with Lean code
  at 11 px).
- Clipped: "the disc" on sheet 1; "…down" at the ruler foot on sheet 6.
- Sheet 7 loses its labels under the bars.
- The tap targets for the preset links (about 16 px tall) are small.
- Sheet 8's vertical proof map works well.

**7. Ranking, strongest to weakest:** 2, 4, 1, 8, 6, 7, 5, 3.
- **Sheet 3: redraw.** One large overprint of ab (black) and ba (pink), registered on a∘b (green),
  with the commutator as the offset. Remove the four small panels.
- **Sheet 5: cut it down and merge.** Keep only the right-hand matrix (p∘a in green over the
  outline of a), drop the dials and the left copy, and put it as the second figure on sheet 4,
  where the algebras it cuts into are.
- **Sheet 7: redraw.** Draw the pink impression as an outline copy of the grid, offset by the
  defect. Add a fixed green rule at 1/3 that the shrinking pink never reaches, and put the k = 4,
  5, 6 rows on that one axis.
