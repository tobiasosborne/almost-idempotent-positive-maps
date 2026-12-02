# Critique 2: Twice is almost once (page, PDF, film)

Made on 2026-12-02 by a critic who wrote none of it. I took my own view first and wrote it down
before I read `design/DESIGN-BRIEF.md`, `site/design/GRAMMAR.md` or `critique-1/REPORT.md`.

**What I looked at.**
- **Page:** the built site `site/web/build`, served by me on port 4347 (the copy on 4319 was also
  answering, but I used the build directory itself). I used `perceive.py page` at 1440 and 390,
  full height. At 390 the capture stops at Chrome's 16,384 px limit inside sheet 7, so I took
  sheets 1 to 8 one by one with my own Playwright script at 390 with touch on.
- **Page states:** `#delta=0.5`, `#delta=0.9` and `#screen=halftone`. By pointer: sheet 1 "the
  transpose", a touch drag of the δ strip at 390 and a mouse drag on the ball; sheet 2 "slanted
  eigenvectors"; sheet 3 "apply the transpose"; sheet 4 "quaternions"; sheet 6 "10⁻¹¹⁰⁸".
- **PDF:** all 38 pages at 80 dpi, read in order, with pages 15, 21, 22, 23, 30 and 31 also at
  160 dpi; `pdftotext` on pages 1, 6, 31 and 36; `pdffonts`.
- **Film:** a frame every 2 s from both versions. The picture streams are identical (same MD5).
  Full-resolution frames at 41, 71 and 75 s. Sound: loudness, a spectrogram, an
  envelope-modulation (beat-rate) map, and fine FFT peak tracking (4 s windows, 0.06 Hz bins)
  around 220, 330 and 440 Hz, for both versions.

**What I could not check.**
- **I cannot hear.** Everything about sound below is measurement. I cannot say whether the beating
  is pleasant, whether the "builds" still scratch, or whether "sequence" or "pad" is better music.
- **Motion between my 2 s samples** in the film.
- **Other modes:** keyboard-only use, reduced motion, dark mode, a real phone (I used an emulated
  390 px touch viewport), and paper output from a real printer.
- **The exact size of the pink offset:** I did not check that it equals η × scale to the pixel.

Render files cited below are in this folder, numbered `01` to `25`.

---

## 1. What is there, and the tone

**The page.** Eight "proof sheets" on warm paper. Each has:
- registration crosses at the corners, printed twice (ink, and pink offset by η);
- a corner line in typewriter type that says how far off the pink is printed;
- a running head and a strip of live readouts in Cutive Mono;
- a short lead in Commissioner, one figure, a caption, two text columns, a colour key and a slug
  line.

The figures are computed:
- a dotted cyan ball (about 1,500 dots) pressed onto a disc, with pink dots where twice differs
  from once;
- an iteration that drives eigenvalues to 0 and 1, row by row, on a linear and a log ruler;
- ab and ba printed over each other as 2×2 matrices;
- tally plates for the Jordan algebras;
- a 3×3 Peirce cut;
- a ruler of 1,111 decades down to 10⁻¹¹⁰⁸;
- the counterexample strips;
- a 56-node proof map with the Lean statements.

**The PDF** is a 38-page book: cover, title, contents, the exact statements with margin notes
(pages 5 to 11), the eight sheets (12 to 30), an appendix of constants, Lean listings, checks
and colophon (31 to 37), and a perforated green back cover.

**The film** runs 90 s at 1920×1080:
- the ball is pressed and P² = P lands in green (0 to 20 s);
- the title (22 s);
- the ab/ba overprint (26 to 36 s), the tally plates (38 to 44 s), "485 η" (46 to 52 s);
- the ruler and "Φ ≈ ΔY" (54 to 60 s), the counterexample strips (62 to 68 s);
- the proof map and "checked by Lean 4" (70 to 76 s), the authorship line (78 to 82 s) and the
  title with credits (84 to 90 s).

**Tone.** Tone I saw: exact, printerly, cool. Tone in the brief: playful, exact, warm. Match:
partly. The page is exact everywhere. It is playful where a control moves a print: the δ strip
with yellow through its holes, the per-row crosses on sheet 2, and the "pink is off by too little
to see" line at 10⁻¹¹⁰⁸. It is not warm where it turns into a document: sheet 6's statements,
sheet 8's code columns, and the PDF appendix. Against the owner's words ("coherent, playful,
elegant, tasteful, uniform, slightly unusual"):
- **Coherent, uniform, slightly unusual:** yes.
- **Tasteful:** yes, apart from the flat fills listed under W2.
- **Elegant:** not yet in the PDF, where half-empty pages and collisions spoil it.
- **No AI-lab look, no LaTeX defaults, no skeuomorphism:** I found none of these looks on any of
  the three.

## 2. Where each one pulls, and where it loses you

**Page.**
- **Pulls:**
  - The sheet 1 ball at the worked example (`01`). The pink dots sit inside the dark disc
    outline, with the cyan rows still visible through them. It is a real overprint and the eye
    stays.
  - The sheet 2 snap (`02`). A pink ring runs right along the log ruler, row by row, while the
    crosses at the row ends close up until the green P row registers. This is the best single
    figure in all three artefacts.
  - The sheet 3 overprint (`13`). ab in black and ba in pink register on a∘b in green, and
    pressing the transpose moves black circles onto bᵀaᵀ.
  - Sheet 6 at 10⁻¹¹⁰⁸. The corner line reads "the pink is off by too little to see": dry and
    funny.
- **Loses you:**
  - Sheet 4: four pale green plates of identical tiles (`09`, and `01` to `04` at 1440). Nothing
    overprints and nothing moves until you press.
  - Sheet 8: three columns of typewriter code and `#print axioms` output.
  - The text columns, still 400 to 1,000 words per sheet (finding W3).
  - At 390: the furniture. The first phone screen of each sheet is crosses, a typewriter line,
    and four to eight readout rows before the lead.

**PDF.**
- **Pulls:** the cover, where the ball bleeds off the page and the title is printed twice
  (`15`, p1). The statement pages, with yellow "applies" chips and a margin of constant,
  Lean name and plain words (`15`, p6 to p9), are the most useful pages in the project. The back
  cover is a real count (one hole for every 20 lines of Lean).
- **Loses you:**
  - The sheets are laid out as a browser print, not composed for the page. Pages 12, 14, 16, 24
    and 25 are half or three-quarters empty (`15`).
  - Four pages carry collisions (B2, B3, B9, B10).
  - The cover and colophon print the placeholder `{author}` (B1).

**Film.**
- **Pulls:**
  - **0 to 20 s.** The pink lens flattens into the disc and "P² = P, exactly" lands in green.
    The soundtrack does the same thing in sound. At 6 to 14 s there are two tones, 440.0 Hz and
    443.4 Hz, only 2 to 3 dB apart, so they beat at about 3.4 Hz. At 14 to 22 s only 440.0 Hz
    remains (`24`, top panel; peak table below).
  - **62 to 76 s.** The same happens again: 443.7 Hz falls to 440.9 Hz, then unison from 72 s,
    under "η → 0" and "checked by Lean 4".
  - **"485 η".** Huge numerals with a pink η (46 to 52 s) are a confident full-frame hold.
- **Loses you:**
  - **54 to 60 s and 70 to 76 s.** These show the ruler and the proof map at sizes where every
    label is about 10 px in a 1080p frame (`23`). This is texture, not information.
  - **The ℝℂℍ𝕆 plate (38 to 44 s).** It is pale and small, and it names spin factors that are
    not on screen (W8).

## 3. Findings, ranked by improvement per fix

### Broken: clipped, overlapping, unreadable or misleading

**B1. The PDF prints `{author}` on the cover and in the colophon.**
- **Where:** PDF p1 below the subtitle; p36 under "Author".
- **Evidence:** `16` (p1). `pdftotext -f 36` returns "Author / {author}".
- **Why it matters:** this is the first thing anyone forwarded the PDF will see, and it reads as
  unfinished.
- **Fix:** fill in the name, or delete both lines. Cost: trivial.

**B2. On PDF p21 (sheet 4), the octonion column is printed over the n = 5 column.**
- **Evidence:** `17`.
  - The label "octonions / k = 8 / the exceptional one" and the 3×3 octonion tiles sit on top of
    the n = 5 complex tiles.
  - The labels "25 n=5" and "27 n=3" overprint each other.
  - The black divider rule runs through the n = 5 tiles.
- **Why it matters:** the plate is a count you check by eye, and here it cannot be counted.
- **Fix:** in print, place the octonion plate under the three triangles, as the 390 px layout
  already does (`09`). Cost: small.

**B3. On PDF p22 and p23 (sheet 5), the matrix entries run into each other.**
- **Evidence:** `18`. "−0.55 + 0.23i−0.50 + 0.15i", "−0.08 − 0.09i0.23 − 0.34i",
  "−0.50 − 0.15i−0.41 − 0.26i". Three matrices are affected.
- **Why it matters:** these are the numbers the figure exists to show.
- **Fix:** set the cell width from the widest entry, or put one matrix per row on the page.
  Cost: small.

**B4. At 390 px (sheet 1), the ball's left label is cut off at the screen edge.**
- **Evidence:** `06` reads "the disc" (the 1440 render says "P: the disc"). `07`, after a touch
  drag to δ = 0.554, reads "f the ball".
- **Why it matters:** the green label names P, the main object, on a phone.
- **Fix:** at widths under 600 px, place the label above or below the ball, inside the 16 px
  gutter. Cost: small. (Critique 1 already listed this as a lesser finding.)

**B5. At 390 px (sheet 7), the corner line overprints the running head.**
- **Evidence:** `08`. "pink printed off by hermitian defect = 0.0622 (1 = 140 px)" wraps, and
  its second line, "140 px)", sits on "Almost idempotent positive maps".
- **Fix:** use a shorter wording at narrow widths ("pink off by 0.0622"), or let the furniture
  row grow in height. Cost: small.

**B6. On the web, the ½ in the first theorem's formula drops below the baseline.**
- **Where:** sheet 6, "The exact statements", P = ½[…].
- **Evidence:** `05`. The 1 and 2 are stacked below the line, like a subscript. The PDF sets the
  same formula correctly (`15`, p6).
- **Fix:** use the PDF's fraction markup on the page. Cost: small.

**B7. The `#screen=halftone` state of the ball has no second impression, but its key still
lists pink.**
- **Where:** page, sheet 1, 1440.
- **Evidence:** `11`. I counted the pink pixels (r > 180, g < 120, b < 150) in the ball region
  and found 0 of 34,285 coloured pixels. The disc outline is there and the key still reads "Φ
  applied twice".
- **Why it matters:** this state cannot show the defect, and its key says it does.
- **Fix:** draw the pink set difference in this state too, or take pink out of its key and
  caption. Cost: small to medium.

**B8. The film was built from an older commit than the page and the PDF.**
- **Where:** film 76 s and 86 to 90 s.
- **Evidence:** the slug in the frame reads `main 1031ba4 · … · checked 2 Dec 2026` (`22`, 86 s).
  The page and the PDF read `built from ab31d02 · Lean check recorded 2 Dec 2026, 52dcdcc` (`01`
  foot, `15`). In `git log`, 1031ba4 (16:54) comes before ab31d02 and 7a0c994 (the "truth check"
  corrections).
- **Why it matters:** the film may lack corrections that were made after it was built. I did not
  audit every film line against the current text.
- **Fix:** render the film again from the current commit, with the same slug format.
  Cost: medium (render time).

**B9. On PDF p15 (sheet 2), the defect crosses print over the defect values.**
- **Evidence:** `19`. The crosses at the row ends sit on the exponents of "3.2·10⁻⁴",
  "3.1·10⁻⁷" and "2.8·10⁻¹³".
- **Fix:** end the labels 8 px before the cross column, or move that column right.
  Cost: small.

**B10. On PDF p30, the labels of the three small proof maps collide and are cut off.**
- **Evidence:** `20`. "first theorem" and "third theorem" overprint each other, and "side result"
  is cut to "side re" in all three panels.
- **Fix:** in the small panels, label the columns 1 to 8 as on p29, or print two panels per row.
  Cost: small.

**B11. Text copied out of the PDF gives wrong mathematics.**
- **Evidence:**
  - `pdftotext -f 6` gives "P = 12 [I + (2Φ − I)(I − 4(Φ − Φ2))−1/2]": ½ becomes "12" and Φ²
    becomes "Φ2".
  - The margin note "η ≤ 1/16" comes out as "1 / η ≤ 16".
  - The cover title comes out as "TTW WIICCEE IISS AALLM…", because the two impressions are
    both real text and their letters interleave.
- **Why it matters:** a reader who copies a formula, a search, or a screen reader gets a wrong
  statement. That is the project's one real failure mode ("a confident, plausible, wrong
  claim").
- **Fix:** make the pink impression non-text (outlines, or an artifact tag), and give stacked
  fractions an `/ActualText`. Cost: medium.

### Weak: works, but below the standard

**W1. The book is mostly a browser print.**
- **Evidence:** `15`. p12 is about 70% empty, p14 half, p16 about 60%, p24 about 75%. On p25
  the 1,111-decade ruler is squeezed into a third of the width and the rest of the page is empty.
  p26 has three lines and a rule.
- **Why it matters:** the owner asked for a designed book. Elsewhere the page proves this design
  language can fill a sheet.
- **Fix:** compose each sheet as a spread (text on the left page, the figure at full measure on
  the right), and run the ruler at full width as on the web (`03`). Cost: medium.

**W2. Large flat fills of one ink, which the owner has said they dislike.** [taste, in part]
- **Evidence:**
  - The back cover is one solid green field, about 85% of the page (`21`).
  - On sheet 7, the green band "1/3 or further" is a flat tint (`04` top; film 62 to 68 s).
  - On sheet 6, yellow runs under all 11 ruler rows, about 1,200 px each (`03`).
  - At δ = 0.5, the ball carries a solid pink belt (`10`).
- **Why it matters:** each of these carries a number, so none is decoration. But the back cover
  and the sheet 6 yellow read as fields, not as marks.
- **Fix:** give yellow the treatment the grammar already gives the δ strip: seen only through
  the holes. On the back cover, show the holes on paper with green only as the rim of each file
  block. Cost: small to medium.

**W3. The text is still long.**
- **Evidence:** words per sheet now, measured from the page's own rendered text at 1440:

  | Sheet | Words | Note |
  |---|---|---|
  | 1 | 523 | |
  | 2 | 451 | |
  | 3 | 348 | |
  | 4 | 413 | |
  | 5 | 408 | |
  | 6 | 934 | 531 of them in the statements block |
  | 7 | 410 | |
  | 8 | 1,046 | 294 of them in a collapsed block |

  Critique 1 asked for about 200 per sheet. The sheets were cut by about 25 to 40%; sheet 8 grew.
- **Fix:** on each sheet, keep the lead, the live sentence and the caption, and fold the two body
  columns into one. Move the Lean listing on sheet 8 to the PDF only. Cost: medium.

**W4. The tap targets on a phone are small.**
- **Evidence:** measured on the page at 390:
  - the preset buttons are 26 px tall ("b = a" is 29×26);
  - the sheet 4 algebra buttons are 23 px wide;
  - all 56 proof-map marks are 18×18 px.

  The usual minimum is 44 px. The δ strip is fine (358×48), and a touch drag on it works (`07`).
- **Fix:** add invisible 44 px hit areas and leave the drawing as it is. Cost: small.

**W5. The δ strip does not write its value to the address.**
- **Evidence:** after the drag to δ = 0.554, the hash has no `delta` key, although `#delta=0.5`
  is read on load. Every other sheet writes its own keys (`s2.map`, `s3.T`, `s6.eta`, …).
- **Fix:** write `delta` as the other sheets do. Cost: trivial.

**W6. The film's proof-map shots are unreadable at any viewing size.**
- **Evidence:** `23` (75 s). The node labels are about 10 px tall in a 1080p frame. The frames at
  70 to 72 s crop the map in the middle of its labels (`22`).
- **Fix:** hold on what can be read (the eight green squares and their names), and let the lemma
  layer be texture without labels. Cost: small.

**W7. The sound is dark and bass-heavy for the devices named in the brief.** (measured, not
heard)
- **Evidence:** energy above 4 kHz is 0.0% of the total; 24% (sequence) and 27% (pad) is below
  100 Hz, carried by tones at 42 to 56 Hz. The spectrogram shows almost nothing above 2 kHz
  except short sweeps (`25`). The brief's audience is "on a laptop or phone", where speakers
  roll off below about 150 Hz, so most of that bass will not be heard.
- **Fix:** double the bass line an octave or two up, or add harmonics to it. Cost: small.
  Someone must listen before changing this.

**W8. Typefaces differ without a reason.**
- **Evidence:**
  - Code is set in "S8 Code" on the page (the page report, 8% of declared text) and in Noto Sans
    Mono in the PDF (`pdffonts`; also the colophon on p37).
  - The film labels the plates with blackboard-bold ℝℂℍ𝕆 (38 to 44 s, `22`). GRAMMAR §4 says
    Noto Sans Math "is never chosen for its own sake".
- **Fix:** one code face everywhere. In the film, use the words "real, complex, quaternion,
  octonion". Cost: small.

**W9. Two values are printed in an ink with a different meaning.**
- **Evidence:**
  - On sheet 1 at δ = 0.5, "error of what P keeps: no P" is printed in green (`10`). Green
    means exact.
  - In the sheet 6 readout, "no claim" is printed in pink (`03`). Pink means Φ² or an error.
- **Fix:** print both in ink. Cost: trivial.

**W10. The PDF numbers the theorems in two orders.**
- **Evidence:** the statements (p5) number the second theorem 2 and the third 3. The proof-map
  legend on p29 (and on the web at 390, `14`) numbers "2. third theorem" and "5. second
  theorem".
- **Fix:** number the squares in the order of the statements. Cost: small.

## 4. Coherence across the three

The three read as one thing:
- the same paper, inks, crosses, readout strip and slug;
- the same figures (the PDF and the film are drawn by the page's own code);
- the same dry voice, with the honest caveat kept at full size ("No human mathematician has
  checked … yet" is on sheet 8, PDF p28 and film 80 s).

Every place where they disagree:

1. **Commit and slug.** The film says `main 1031ba4 · axioms · checked 2 Dec 2026`. The page and
   the PDF say `built from ab31d02 · Lean check recorded 2 Dec 2026, 52dcdcc · axioms`. They
   differ in both commit and format (B8).
2. **The order of the axioms.** The film (76 s) says "propext, Quot.sound, Classical.choice".
   The page, the PDF and the grammar say "propext, Classical.choice, Quot.sound".
3. **The title impression.** The PDF cover and the film title are printed twice in pink. The web
   title on sheet 1 is printed once, in ink only (`01`). At the worked example η is 0.0564, so
   the web title should be off too, if the rule "everything is printed twice" holds.
4. **Code typeface.** "S8 Code" on the page, Noto Sans Mono in the PDF (W8).
5. **Display glyphs.** ℝℂℍ𝕆 in the film; words ("real numbers k = 1" …) on the page and in the
   PDF.
6. **Theorem numbering.** In the PDF, the statements order (first, second, third) differs from
   the proof-map order (first, third, lower bounds, second, side results), on both p29 and the
   web at 390 (W10).
7. **Green and pink off-meaning.** Green "no P" on sheet 1 at δ = 0.5, and pink "no claim" on
   sheet 6 (W9). The film keeps the inks clean.
8. **The first theorem in three wordings:**
   - page sheet 1: "multiplies like a Jordan algebra (sheet 3) up to 485η";
   - PDF p6 margin: "obeys each rule of a JB-algebra up to an error of 485η";
   - film 48 s: "Jordan rules hold to within 485 η for η ≤ 1/16, in any dimension".

   None is wrong. Only the film carries "in any dimension", which is the point of the theorem;
   the page's lead and sheet 1 do not say it until sheet 6.
9. **The third-theorem constant.** The page and the PDF say "C = 3·10⁶⁹·(5 + 485·4096·10⁷),
   about 6·10⁸²". The film (60 s) says "all three errors ≤ 6·10⁸² η". This is consistent as a
   bound (C ≈ 5.96·10⁸²), but it reads as a different constant.
10. **Spin factors.** The film (44 s) names "spin factors" over a plate that shows no spin
    factors. The page and the PDF draw them.
11. **The scale in the corner line.** "1 = 140 px" on the web, "1 = 37 mm" in the PDF. This is
    right for each medium and needs no change.

## 5. Status of the findings of critique 1

| # | Critique 1 finding | Status | Evidence now |
|---|---|---|---|
| 1 | Every fact said three to five times; 513 to 1,042 words per sheet | **Partly fixed** | 348 to 1,046 words per sheet (W3); sheet 3 went from about 560 to 348; sheet 8 went up |
| 2 | Sheet 2 body in four 120 px columns | **Fixed** | `02` y 940 to 1090: two columns of normal measure |
| 3 | The overprint idea lives only in 24 px corner marks | **Partly fixed** | The double print is now inside the figures: pink dots on the ball (`01`), crosses per row (`02`), ab/ba overprint (`13`), pink outline copy on sheet 7 (`04`), doubled title on the PDF cover and in the film. Crosses no longer land on text at η = 2 (`12`, `13`: pink crosses stay in the top margin). Still: the corner crosses are small, and the web title is not doubled (coherence item 3) |
| 4 | Sheet 3 is four small coefficient charts | **Fixed** | `13`: one large overprint of ab (black) and ba (pink), registering on a∘b (green); the transpose state adds bᵀaᵀ circles |
| 5 | The print path is broken | **Partly fixed** | A designed 38-page book with statements, appendix and covers (`15`), and no right-edge clipping found. New defects: B1, B2, B3, B9, B10, B11, W1 |
| 6 | Sheet 7: solid pink slab, unlabelled green field | **Mostly fixed** | `04`: the pink copy is now an outline, the green rule at 1/3 is labelled ("exact positive unital idempotents: 1/3 or further"). The flat green band remains (W2) |
| 7 | Ball halftone in screen space; drag selects text | **Fixed** | In the default state the dots sit in surface rows 0.1 apart (`01`). After a mouse drag on the ball the text selection is empty. The screen-space halftone survives as `#screen=halftone`, which has lost its pink (B7) |
| lesser | "the disc" clipped at 390 | **Still there** | `06`, `07` (B4) |
| lesser | phone ruler label "…down" clipped | **Fixed** | Sheet 6 at 390 shows "third theorem, from 10⁻¹¹⁰⁸ down" in full |
| lesser | stale η in the sheet 1 body | **Fixed** | `10`: "At δ = 0.500, η = 1/4: the eigenvalue δ is as close to 1 as to 0, and P is not defined" |
| lesser | 13 font sizes | **Partly fixed** | 11 sizes at 1440 and 12 at 390 (page report) |
| flag | "‖Φ − P‖ at most 4η" without "hermitian" | **Fixed** | `01` readout: "‖Φ − P‖ on hermitian inputs; at most 4η when η ≤ 1/16" |
| phone | preset tap targets about 16 px | **Partly fixed** | Now 26 px tall; proof-map marks 18 px (W4) |

## 6. The first three changes, and what to leave alone

**The three changes I would make first:**

1. **Fix the five broken PDF pages and the placeholder** (B1, B2, B3, B9, B10, and the
   text-layer part of B11). The book is the artefact that gets forwarded, and today it opens on
   `{author}` and has four pages that collide. All of these are small, local fixes.
2. **Render the film again from the current commit,** with the page's slug and axiom order (B8,
   coherence 1 and 2). While doing so, use words instead of ℝℂℍ𝕆 and put the spin factors on
   screen (W8, coherence 10).
3. **Repair the phone edges:** the clipped P label on sheet 1 (B4), the sheet 7 corner-line
   collision (B5), 44 px hit areas (W4), and `delta` in the URL (W5). Together these are under a
   day of work, and the phone is half of the brief's audience.

**What I would leave alone:**
- the five inks and their meanings;
- the δ strip with yellow seen through its holes;
- the sheet 2 snap with its closing crosses;
- the sheet 3 overprint;
- the 1,111-decade ruler as an idea (fix only its print layout and its yellow);
- the statement pages of the PDF with their margins;
- the dry voice and the "no human mathematician" line;
- the beat-to-unison sound idea, which the measurements show landing where the picture
  registers (6 to 22 s and 62 to 76 s);
- the film's pacing, and its full-frame "485 η".

## Appendix: sound measurements (both versions; I could not listen)

| | sequence (`twice-is-almost-once.mp4`) | pad (`…-pad.mp4`) |
|---|---|---|
| Integrated loudness | −16.0 LUFS | −15.9 LUFS |
| Loudness range | 4.4 LU | 3.9 LU |
| True peak | −4.8 dBTP | −5.0 dBTP |
| Onsets (spectral flux) | 276 (3.1 per second) | 102 (1.1 per second) |
| First 20 ms peak | 0.037 (starts on a sound, a possible click) | 0.000 |
| Energy above 4 kHz / below 100 Hz | 0.0% / 24% | 0.0% / 27% |
| L/R correlation | 0.58 | 0.55 |
| RMS dips | 45 to 54 s and 78 to 84 s (−22 to −23 dB) | the same |

**Beats and unison.** The pitch track around 440 Hz is the same in both versions, so the beats
and the unisons fall at the same times:
- **0 to 8 s:** peaks at 438.1, 440.0 and 441.9 Hz. These are evenly spaced sidebands, which
  points to amplitude pulsing at about 1.9 Hz rather than two separate tones.
- **6 to 14 s:** 440.0 Hz with a second tone at 443.4 Hz, 2 to 3 dB down: a beat at about
  3.4 Hz.
- **14 to 22 s:** 440.0 Hz alone, in unison, under "P² = P, exactly".
- **26 to 46 s:** the centre moves to 436.5 Hz, with sidebands at ±1.9 Hz.
- **62 to 72 s:** 440.0 Hz with 443.7 Hz, which falls to 441.75 and then 440.9 Hz: the beat
  slows from about 3.7 Hz to about 0.9 Hz.
- **72 to 76 s:** 440.0 Hz alone, in unison, under "checked by Lean 4".
- **84 to 88 s:** the 443.4 Hz partner returns, 1 dB down, so the film ends beating at about
  3.4 Hz under the final title.

**What the measurements cannot tell me:**
- whether the 220 Hz and 330 Hz bands carry beats too (their ±0.9 Hz and ±1.4 Hz sidebands are
  steady from start to end, which looks like a rhythmic pulse, not two tones);
- whether the ending is meant to beat ("almost once") or should come into unison;
- whether either version sounds "sci-fi synth";
- whether the builds still sound scratchy. The full spectrogram (`25`) shows short broadband
  rises at about 3, 7, 40 to 44, 56 to 60 and 72 to 76 s, which may be those builds.
