# Study B (Sol LeWitt) — progress

Session 1: 13:36–13:40, 2 Dec 2026. Stopped early and cleanly before the 13:55 recording.
No processes left running.

## Done
- `GRAMMAR.md`: 8 photos looked at (Wikimedia Commons; URLs in the file; images in `refs/`,
  contact sheet `refs/contact.jpg`), 8 traits, translation. LIMIT: only late colour works
  (Spoleto bands, WD #831) and the Metz white-line wall; no early pencil drawings, no
  certificate or diagram seen yet.
- `study.html` (+ `Literata-var.woff2`, `JuliaMono-Regular.woff2`, licences in
  `fonts-licences/`): title, claim sentence, the live ball demo. Large tilted drawing: faint
  ball (parallels + meridians every 10°), Φ once in black, Φ² in madder, P (disc) in viridian,
  every grid crossing joined once→twice by a vertical madder stroke (the gap as its own line
  system). δ slider 0–1; drag in the drawing to move a marked point x → Φx → ΦΦx. Beside it, the
  "wall label": the instruction as 4 numbered typed steps, a how-to-read key, the certificate
  table (once, twice, η = δ(1−δ), inside/outside 1/16, 485η, the marked point's gap) and one
  sentence in words. Below the drawing a serial row of four small side views (ball, once,
  twice, P), LeWitt-style.
- `renders/w1440.png`, `w1024.png`, `w390.png` (before the last one-word caption edit).

## Decisions
- Inks: paper #f3efe6; ink #1c1b19 (Φ, text); madder #b5462e (second application, every error
  term: a warm transparent red, nearest to LeWitt's red but dulled to sit with pencil);
  viridian #2c7a68 (P, exact). Nothing else coloured.
- Type: Literata (serif, titles and prose), JuliaMono (the instruction, readouts — LeWitt's
  instructions are typed). Title at 34px, not huge.
- Removed an unverified claim "‖Φ − P‖ = δ" — not checked against the nodes; do not reinstate
  without checking which norm the theorem uses.

## Next (when resumed)
1. Look at early pencil wall drawings, a certificate and a diagram (MoMA, Yale/MASS MoCA,
   Dia Beacon); revise GRAMMAR.md, especially line quality and how LeWitt sets the instruction.
2. Strengthen the LeWitt personality: consider each layer as its own line direction (e.g. P in
   radial lines only, once in parallels, twice in meridians) as in "lines in four directions";
   consider a typed "certificate" block with the date and the Lean check.
3. Fix: marked-point labels Φx / ΦΦx collide at small δ; the instruction heading "Wall drawing Φ"
   might become the title of a numbered series.
4. Optional: pen-order reveal of the drawing on slider release (motion only where something
   happens), still state kept.
5. Re-render at 1440 and 390 and look.

## Session 2 (13:43–13:47): looking and deciding. No code changed.
Seen: "Lines in Four Directions" (Chicago facade, 2×2 squares, one line direction each) and a
plaque in spaced capitals. Early pencil works, certificates, books NOT found yet (Commons API
gave off-topic results, then failed). See GRAMMAR.md session 2.

### Decisions for the rebuild (provisional until the pencil works are seen)
- **Ground:** wall white, slightly cool (#f7f7f4), not cream. Pencil-grey hairlines for the
  untouched ball (graphite #8a8a86), near-black #161616 for Φ and text.
- **Inks (LeWitt's four line colours were red, yellow, blue, black; verify):** second ink =
  a LeWitt red, flatter and cooler than madder (#c8322a, to test under multiply); exact ink =
  a deep blue-green kept as the family's "exact" green (#1f6f63). No yellow, no blue: red and
  green already have their meanings.
- **Structure:** the square split 2×2, one instruction per quarter, each quarter one line
  direction (see GRAMMAR trait 9). The typed instruction sits under the square as its title,
  numbered to match the quarters. Then the magnified band and the readout.
- **Type (to verify coverage of Φ η δ ² ‖ ≤ ∘ with fontTools after fetching):**
  - text and instruction: a plain grotesque of the books and plaques, OFL. Candidates: Public
    Sans, Work Sans, Inter (Inter has Greek; check ‖ and ∘).
  - labels on the drawing: spaced capitals in the same sans, small, letterspaced ~0.12em; OR a
    single-stroke engraving/plotter face (Relief SingleLine, OFL) — pen-drawn letters suit the
    "executed by a draughtsman" idea. Decide after seeing his handwritten diagrams.
  - maths: if the sans lacks a glyph, set maths in STIX Two (OFL) at matched x-height.
  - Literata and JuliaMono are dropped.
  - Title: same sans, regular weight, spaced capitals, modest size, set like a work title:
    "TWICE IS ALMOST ONCE", then the date-line style "Wall drawing Φ, δ = 0.06".

### Corrections required in the rebuild
1. **Magnified band.** At δ = 0.06 the gap once→twice is invisible. Add a view of the band
   (the thin slab |z| ≤ δ) magnified vertically by a stated factor (e.g. "vertical × 10"),
   true to the numbers, with the madder gap strokes readable.
2. **Replace the row "bound on the Jordan defect, 485η = 27.35".** Say drily: η = 0.0564 ≤ 1/16,
   so the theorem applies. Its bound, 485η = 27.35, says nothing here. In this example the range
   of P (span of 1, X, Y: the disc) is an exact Jordan algebra; its defect is 0. The bound only
   bites when η is far below 1/485 ≈ 0.0021.
3. Keep: removed claim ‖Φ − P‖ = δ stays out until checked.

### Next, in order
1. Look at early pencil wall drawings, a certificate, a diagram, typed/handwritten
   instructions, artist's-book pages; confirm or change the type and colour decisions above.
2. Fetch the chosen OFL faces into this directory; check glyph coverage with fontTools.
3. Rebuild study.html: 2×2 square of line directions, dense hatching, magnified band,
   corrected readout, new type and ground; render at 1440 and 390 and look.

## Session 3 (14:44–): full rebuild
- Looked at the 14 AIC works; GRAMMAR.md session 3 (traits 12–19). Key: *Lines of One Inch,
  Four Directions, Four Colors* — grid of cells, colour tied to direction, instruction typeset
  as a cell in a small plain sans.
- study.html rebuilt (14:47): side section of the ball (Φ only touches z, so it shows all);
  graphite/diagonal R→L = ball, black/horizontal = Φ once, red/diagonal L→R = Φ twice,
  red/vertical = error strokes once→twice, green line = P. Magnified band (×m, m chosen from
  1,2,5,10,… and stated) with construction lines in the big view showing where the band is.
  Instruction cell in LeWitt's own format "1) Graphite / diagonal…", readout cell with δ slider,
  η, the honest bound text. Series row δ = 1, ½, ¼, 0. Fonts: Inter (OFL) + Noto Sans Math for ∘ and ‖.
  Ground #f5f4ef, ink #151515, graphite #8f8e88, red #c4372c, green #17735d.
- Renders: renders/page-study-*.png, round3-w1440-full.png.
- Next: second magnification for the twice band (×50), fix "row above from left to right"
  wording on mobile, final renders, then film-still.html if time.

### Session 3 state at ~14:52 (rebuild done; see GRAMMAR "Decisions after session 3")
Files: study.html, film-still.html, fonts/ (Inter.ttf, NotoSansMath.ttf + OFL texts),
renders/final-w1440.png, final-w390.png, final-w1440-full.png, final-w390-full.png,
film-1920.png; session1-*.png are the old first study. Literata/JuliaMono removed.
Done in the rebuild:
- Two magnified strips: Φ's band (×m1, m1 from 1,2,5,10,…, stated) and the band of the second
  application (×m2, e.g. ×50), dotted construction lines showing where each strip comes from.
- Hatching is done in screen space (spacing in px) over regions computed exactly.
- Honest bound text: theorem applies (η ≤ 1/16); 485η = 27.35 says nothing; true defect 0;
  bound only bites far below 1/485. When η > 1/16 it says the theorem does not apply.
- Numbers of the instruction placed ON the drawing (1), 2), 5) P) as in the location pieces.
- Film still: drawing mid-execution (instruction 2 being drawn, pen circle at the line end),
  title in spaced capitals, the instruction list with done/now/later states.
Weak / next:
- The full-size ball is quiet (a grey disc and a thin band); the interest sits in the strips.
  Consider a darker, denser ball hatch or an 8-cell series.
- Series δ = ½, ¼ are both outside the theorem; an in-range companion (e.g. 0.03) might help.
- Inter is a common web face; it is set the LeWitt way, but a less familiar OFL grotesque
  with Greek (e.g. Instrument Sans? check coverage) is worth trying.
- Marked-point labels Φx / ΦΦx can still touch the centre line in the ×5 strip.

### Session 3 close (~14:54)
- Added after the notes above: series is now δ = 1, ½, 0.06, 0 (one case inside the theorem);
  ball hatch denser (2.6 px); tiny numbers shown as 9.00 × 10⁻⁶ instead of 0.0000; Φx label
  hidden where it would sit on x; renders of five other δ states in
  renders/states-d0-0003-02-05-1.png (no console errors reported).
- Final renders: renders/final-w1440.png, final-w390.png, final-*-full.png; film still
  renders/film-1920.png (film-still.html).
- Known weak points: see "Weak / next" above. Also: at δ ≥ ~0.3 the magnified strips are ×1
  and add little; at δ = 0 they read ×5000 over nothing — could hide the strips there.

### Type changed at ~14:55: IBM Plex Sans replaces Inter
Specimen of five OFL grotesques with Greek (Inter, Commissioner, Geologica, IBM Plex Sans,
Roboto Flex; Golos and Instrument Sans lack Greek). Chosen: IBM Plex Sans (OFL, fonts/
IBMPlexSans.ttf + OFL text). Why: dry and technical, reads like an instruction sheet or a
certificate; Inter reads as generic interface type (the "AI-lab look" risk); Commissioner is
too warm; Geologica too heavy. ‖ and ∘ come from Noto Sans Math (Plex lacks them). Family name
kept as "IBM Plex Sans" (the font has Reserved Font Name "Plex"; it is not modified).
Inter removed from fonts/. Final renders redone with Plex.
- ~14:56: drawing labels get a paper-coloured halo (legible over hatching). Final renders and
  film still re-rendered with Plex. Nothing running. Study in a finished state for review.

## If resumed again, in order
1. Owner's verdict first. If the direction is chosen: lift hatchS/drawing into the shared
   drawing core (state → strokes), they are already pure functions of (δ, point, scale).
2. Fix the remaining weak points listed above (quiet full-size ball; strips at δ ≥ 0.3 and δ = 0).
3. Film still: show the pen drawing the red layer in the ×50 strip, a second frame.
