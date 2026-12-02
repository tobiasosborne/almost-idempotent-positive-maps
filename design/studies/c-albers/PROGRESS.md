# Study C — Anni Albers / THE WEAVE — progress

Session 1: 2 Dec 2026, 13:36–13:41 (stopped early, before the 13:55 silence).

## Done
- `GRAMMAR.md`: 8 traits from 4 works actually seen (Wikimedia Commons: Jacquard design 1926,
  Wall hanging design 1925, Rug design 1927, Tapestry 1948). Images in `refs/`.
  NOT seen: "On Weaving" diagrams, knot drawings, Meander, Line Involvement. `refs/silktapestry1926.jpg`
  and `refs/tate2018.jpg` downloaded but not opened.
- `study.html` v1: opening screen. Left column: typed label slip (Albers' pasted typewriter slip,
  Roman-numeral month), title "Twice is almost once" (Literata 40px, not huge), claim sentence (from
  summary.tex N1), two short paragraphs, live readout in words (three paragraphs, ink/thread/verdigris).
  Right: the figure. LEFT PANEL = x–z cross-section of the Bloch ball at true scale, drawn as 33 weft
  threads (chords at z=k/17); Φ = the beater packing each thread to δz (ink), Φ² to δ²z (madder);
  P = the fell line z=0 (verdigris). Draggable point a. RIGHT PANEL = the packed band |z|≤δ stretched
  by 1/δ, so the second pick is visible; red warp ends = the gaps; η marked at the pole.
  KEY STRIP below (Albers' thread-order strip): how-to-read swatches + δ control drawn as a bar row of
  η(δ)=δ(1−δ), one bar per 0.01, bars ≤ 1/16 darker; drag along it to set δ.
- Renders: `renders/w1440-v3.png`, `renders/w1440-v4.png` (current), `renders/w390-v3/v4.png`, `renders/w1024-v3.png`.
- Fonts copied to `fonts/` (Literata, JuliaMono, + licence files if present in the PicoGPT dir).

## Decisions and why
- Inks: paper #eee7d8 (the unbleached sheet of the 1926 drafts); ink #1c1a17; thread = madder
  #b0472a (close to the single recurring red of the 1926 jacquard draft: Albers' one accent);
  exact = verdigris #2e7a6a. One meaning each. Contrast of verdigris on paper is 4.15:1 at small
  sizes (perceive flagged it) — darken to ~#256a5b if kept.
- Metaphor: Φ is the beater (packs the weft toward the fell); twice = beaten again; P = the fell.
  This is the thread-level move the earlier Albers study lacked (no surface texture used).
- Squared paper ground (one cell = 0.1 Bloch units) = Albers' graph-paper drafts.

## Known weaknesses (fix next)
1. Left panel: once/twice bands collapse into a grey/red smear at δ=0.06 (true, but reads as a blob).
   Idea: draw packed threads at 0.3px and let multiply do the work, or show only every 2nd thread.
2. The ab+ba over-and-under idea and the three-block Peirce draft are not in this opening at all;
   they belong to later sections, but a small weave-draft cell grid (threadup/tie-up/treadling) as
   the key would push the Albers grammar further. Consider replacing the swatch key with a true
   4-cell draft.
3. Readout: JuliaMono inline numbers look small/spaced next to Literata; try Literata tabular
   figures instead, keep mono only for the label slip.
4. 390 px: figure goes below the fold (text first). Check the figure at 390 (render only showed
   first screen) — labels at 12px in a scaled viewBox become ~5px: need a narrow layout of the svg.
5. Not checked: dragging interactively in a real browser (code path for drag written, not exercised).
6. Grammar: look at "On Weaving" plates, knot drawings, Meander / Line Involvement prints and
   revise GRAMMAR.md; the bending-thread trait (Rug 1927) is unused — could draw each thread's
   path from z to δz to δ²z as a bend across the gap between the two panels.

## Next on resume
Look at the unseen works (item 6), then fix 1, 4, 5, then decide on 2. Then the plan's other
deliverables for the study: one PDF page and four film frames.

---------------------------------------------------------------------------------------------
# Session 2: 2 Dec 2026, 13:43–13:47 (looking and deciding; no rebuild yet)

Owner verdict on the three screens: too alike, typeface above all (same paper, Literata, a mono,
same inks); the inspiration shows only in the furniture. Mine: the stretched second panel is the
best answer to a shared problem, and the thread idea is right; the page around it is generic and
the figure is far from cloth.

## Looked at
- Opened the silk tapestry design of 1926 and the Tate 2018 photo of the late linen panels; GRAMMAR.md traits 9–12 added.
- Could NOT get the On Weaving plates, knot drawings, Meander, Line Involvement, Triadic or her
  book typography: not on Commons (copyright), Met API has records but no images, the Albers
  Foundation image server gave empty files to curl. GRAMMAR.md says so. Retry with a browser.

## Decided (from what I saw; revisit once On Weaving and the prints are seen)
- **Typographic voice = the label slip, not the poster.** Her own lettering in the drafts is a
  lowercase typewriter spec on a pasted slip (material, width, structure), plus pencil notes.
  So: the TITLE is set on a slip in a typewriter face, lowercase, at text size or a little more
  ("twice is almost once" / "one qubit, positive, not completely positive" / "XII. 2026"),
  never huge, never geometric caps.
  - Label and title face: **Courier Prime** (OFL, typewriter; candidate in `fonts/cand/`, licence
    file there). It LACKS Φ η δ ‖ ∘ — so maths in labels falls back to the text face's Greek and
    to a math font for ‖ and ∘ (XCharter Math is local, OFL). Check visually that the fallback
    sits on the same baseline/weight; if it looks pasted-in, take a typewriter face with Greek
    (search OFL list for one before settling).
  - Text face: **a grotesk**, not a serif — breaks from the rivals and matches the period book
    typography of the Bauhaus without costume. Candidates downloaded to `fonts/cand/`:
    IBM Plex Sans (has Greek; lacks ‖ ∘), Schibsted Grotesk, Hanken Grotesk (Greek unchecked —
    fc-query parse failed on variable fonts). Archivo is already local. Pick the one with Greek
    and the calmest lowercase; avoid Plex if it reads as tech/AI-lab.
  - Kleinschreibung is allowed in labels only; running text stays normal case (legibility).
- **Ground = undyed linen**, not draft paper: a warmer, darker natural (~#ddd2bb), with the warp
  visible as hairlines in the figure. Page text on the same ground.
- **Inks from her palettes**: black (true near-black, Φ and text, she uses black in mass);
  second thread = **vermilion** from the 1926 jacquard (~#c4432a; one accent, as she used it);
  exact = **the teal green of the 1925 wall-hanging design** (~#2f6f62, darker than before for
  contrast ≥ 4.5:1). Greys/cream only as undyed thread, never as a meaning.
- **Proportions**: field set high, about 2:3 (silk tapestry) with a wide bare margin; label slip
  bottom-left of the figure; the key strip under the field, same width (jacquard 1926).
- **Figure becomes a real draft**: warp AND weft both drawn, interlacing computed (plain weave:
  weft over on even warp ends for even picks), so it reads as cloth at arm's length and as
  numbers up close. Warp ends = x positions (cells of 0.05), picks = heights. Blocks of the
  silk-tapestry kind for the stages: as given / once / twice / P.

## Corrections for the rebuild
1. KEEP the stretched panel (×1/δ). FIX the left panel: at δ = 0.06 the packed picks merge into
   a grey smear. Options: draw the packed band as a woven block (picks at the true beat density,
   warp crossing them) so density reads as cloth; or draw only one in two picks there with the
   stretched panel carrying the detail.
2. DONE (text only, not re-rendered): the 485η sentence now reads: the theorem applies (η ≤ 1/16);
   its bound 485η says nothing here and only bites when η is far below 1/485; the true defect in
   this example is 0, since the range of P (span of 1, X, Y, the disc) is exactly a Jordan algebra.
   The η > 1/16 branch of the readout is unchanged.

## Rebuild, first three steps
1. Look at the unseen works with a browser (Albers Foundation images, MoMA/Harvard pages);
   update GRAMMAR.md; confirm or change the type decision above.
2. Settle the faces: verify Greek and ‖ ∘ coverage (install fontTools in a venv, or render a
   glyph test page), convert the chosen faces to woff2 in `fonts/`, delete unused candidates.
3. Rebuild study.html on linen with the slip title and the woven draft figure (warp + weft,
   computed interlacing), keep the stretched panel, fix the left-panel smear; render at 1440 and
   390 and look.

---------------------------------------------------------------------------------------------
# Session 3: 2 Dec 2026, 14:44– (full rebuild; hard stop 15:22)
- Looked at all 13 AIC works (aic-33935 is an empty file). GRAMMAR.md traits 13+ to add.
- Type decided: text = Commissioner (OFL, flared grotesk, has Greek; lacks ‖ ∘), slips/labels
  = Libertinus Mono (OFL, typewriter, has Greek; lacks ≤ Δ), fallback for ‖ ∘ ≤ Δ = Libertinus
  Math (OFL, full). TTFs in fonts/ (no woff2: fontTools not installed). Candidates in fonts/cand/.
- v1 kept as study-v1.html.
- 14:50 study.html rebuilt (v2): muslin mount, two woven swatches (true scale; ×1/δ), woven key,
  δ control as one vermilion thread per δ, typewriter slips. Honest-bound sentence in. Labels
  scale up on narrow screens (fit()); query params ?d=&ax=&az= set a state (for print/film).
  Renders: renders/final-w1440.png, final-w390.png, state-d030-w1440.png (δ = 0.3, the
  out-of-range branch). 0 contrast failures, no horizontal overflow at 390.
- Drag check: no playwright module in python; dragging verified by reasoning (pointer capture on
  the svg, which persists while children are rebuilt) and the δ=0.3 state rendered via a copy
  with changed defaults (renders/_state-d030.html). NOT tried with a real pointer.
- Next: film-still.html (1920×1080), then polish.
- 14:55 STATE AT END OF SESSION 3 (study complete for review)
  Files:
  - study.html — the rebuilt opening (v2). Query params ?d=<δ>&ax=<x>&az=<z> set a state.
  - film-still.html — 1920×1080 title frame: the ball being woven bottom-up (the pick being
    thrown has crossed part of the warp), each woven pick already beaten (black band, true scale)
    and, beside it, the stretched swatch (×1/δ) where the second beat shows in vermilion; title
    slip and one line of text. renders/film-1920.png.
  - study-v1.html — the first version (Literata/JuliaMono, draft paper), kept for comparison;
    its fonts stay in fonts/ only for it. renders/v1-*.png are its screenshots.
  - renders/final-w1440.png, final-w390.png (first screen), final-w390-full-1/2.png (whole
    phone page), state-d030-w1440.png (δ = 0.3, out of the theorem's range; made before the
    last text edits), drag-test-w1440.png + _dragtest.html (synthetic pointer events: δ dragged
    0.06→0.20→0.03, point dragged outside the ball and clamped to the sphere; readout checked
    by hand: 0.03·0.97·0.553 = 0.0161), squint-final-w1440-*.png.
  Checks: perceive at 1440/1024/390 — no horizontal overflow, 0 text below WCAG contrast.
  Layout: two columns above 1180 px; single column (head, figure, body) below; swatches stack
  below 700 px; SVG labels scale up on narrow screens (fit()); the δ strip switches to a
  440-wide viewBox on phones so it is tall enough to drag.
  Wording: claim now says "an exactly idempotent map lies within 4η of it" (N1: P within 4η of
  Φ) and "what it almost fixes multiplies like a Jordan algebra, up to an error of 485η". Honest
  bound sentence in place for η ≤ 1/16; separate sentence for η > 1/16.
  Weak / next:
  1. The text column is competent but plain; the only Albers-specific typography is the slip.
     Try setting the readout as a typed slip too (Libertinus Mono, small), or a narrower measure.
  2. At true scale the second beat of the whole ball is hidden inside the black band (true:
     δ² ≪ δ); only the stretched swatch shows it. Panel A now shows the second beat of the
     point a as a short vermilion step (about 9 px at δ = 0.06), which is visible and true.
  3. The ab + ba over-and-under and the three-block Peirce draft are not in this opening; they
     belong to later sections (plain weave here is only the drawing of the ball).
  4. Not seen at all: On Weaving plates, knot drawings, the prints. Grammar is from 19 works
     (6 Commons, 13 AIC).
  5. Fonts are TTF (Commissioner 729 KB variable); convert to woff2 and subset when fontTools
     is available.
- 14:56 final renders refreshed after the last change (final-w1440, final-w390, final-w390-full-1/2,
  state-d030-w1440). No processes left running. Session ended.
