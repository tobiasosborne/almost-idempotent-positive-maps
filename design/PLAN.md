# Communicating the result: plan

Three artefacts, one design language: a web page with live demos, a designed PDF, a launch film
of about 90 seconds. Status (2 Dec 2026): direction chosen by the owner, A (Karel Martens), with
fixes; record in `design/DESIGN-BRIEF.md`; the three studies are in `design/studies/`. Phase 1
has started (`site/engine/`, `site/design/`).

Sources for this plan: two Opus studies (2 Dec 2026) of `~/Projects/PicoGPT.jl` (the web book,
its PDF and its figure system) and of the Bennett CQ-1 launch film
(`~/Projects/bennett-workspace/.work/2026-12-01/launch-video/`), plus the owner's recorded taste
notes. `summary/summary.tex` stays the source of truth for every claim.

## 1. What the two references have in common

They share no code. They share a method, and that method is the family language:

- Paper and near-black ink; overlapping marks darken, as on a press (`multiply`).
- A spot ink with exactly one meaning, kept for the whole piece. Nothing else is coloured.
- Every mark is a number: figures read real data or run the real computation. No decoration.
- Plotter marks: hairlines, hatching, strokes drawn in order. In the film the pen is on screen.
- A "how to read" key where an encoding first appears; direct labels; captions in full sentences.
- Dry, lower-key voice. No hype, no adjectives; the honest caveat is stated at full size.
- Motion only where something happens in time; every animation has a good still state.

What differs: PicoGPT is a print-first book (SvelteKit, SVG figures, Paged.js for the PDF, films
captured from the figures, no sound). Bennett is a film (Remotion, one canvas, a plotter engine,
sound synthesised from the pen's motion, cut to a 120 bpm grid).

## 2. The idea for this project

**Twice is almost once.** The subject is the gap between applying a map once and applying it
twice, and what stays exact when that gap is small.

The form that carries it: **the press proof.** A printer's proof is a trial impression checked
before the run; a mathematical proof is what the project is; a proof checker signed it off. In
this language:

- Everything is printed twice. The offset between the two impressions is the defect η of the
  thing shown: the registration error is data. Exact things (the idempotent P, the Jordan
  algebra J, anything checked by Lean) register perfectly.
- The furniture of a proof sheet does real work: registration crosses measure η, the colour bar
  is the "how to read" key for the inks, the slug line carries the commit, the three axioms and
  the date of the check.
- No ticks or check marks anywhere (a recorded veto). "Checked" is shown by registration.

Proposed inks (hues to be settled in the studies; one meaning each):

| ink | meaning |
|---|---|
| near-black | the map Φ as given; text |
| second-impression ink (transparent warm: madder or ochre) | the second application Φ², every error term, η |
| exact ink (verdigris / viridian) | P, the genuine Jordan algebra, statements checked by Lean |

Both studies independently proposed a green for "exact"; red and indigo are already spent in the
sibling projects with other meanings.

## 3. Directions to show as studies (the owner chooses)

All three stay inside the family language of section 1. Each gets one real screen, one real page
and four film frames, built with the worked example of section 4, shown side by side.

| | central inspiration | what it becomes here | tone |
|---|---|---|---|
| A (recommended) | Karel Martens, overprinted letterpress monoprints | The press proof. Two or three transparent inks; forms overprinted with measured misregistration; colour appears only where impressions disagree. | playful, exact, warm |
| B | Sol LeWitt, wall drawings from written instructions | The theorem as an instruction executed by a pen. Line systems superimposed; drawing the same instruction twice changes nothing when it is idempotent. Closest to the Bennett film. | dry, exact, quiet |
| C | Anni Albers, weavings and weave drafts | ab + ba as over-and-under: the symmetric product is a weave. Jordan algebras as drafts; the Peirce decomposition as a three-block draft. | tactile, exact, warm |

Chosen: A, with these fixes from the owner's review of the studies: no pretend found card (too
skeuomorphic; the page is an honest proof sheet), flat overprinted forms and no wireframe ball,
three typefaces, five inks with one meaning each (near-black Φ and text; cyan the ball before the
map; pink Φ² and every error; green exact things; yellow where the theorem applies). B's numbered
instruction list may be borrowed for the film. B and C are not built.

## 4. The worked example that opens all three artefacts

On one qubit, Φ multiplies the Bloch vector by (1, 1, δ). Checked by hand:

- Φ is positive and unital (it maps the ball into itself) and NOT completely positive
  (1 + δ ≥ 2 fails).
- ‖Φ² − Φ‖ = δ(1 − δ). With δ = 0.06 this is η = 0.0564 ≤ 1/16, inside the range of N1.
- The nearby exact idempotent P flattens the ball to the disc: P = projection onto span{1, X, Y}.
- That range is a Jordan algebra and not an associative one: X∘Y = 0 stays in the disc, while
  XY = iZ leaves it.

So the opening is a true instance of the theorem, not a cartoon. Confirmed by hand and by the
tests of `site/engine/` (2 Dec 2026). Two cautions for the text: the actual Jordan defect of this
example is 0 and 485η = 27.35 says nothing at this η; and the theorem's 4η distance to P is in the
norm over self-adjoint arguments (here both norms give 0.06).

## 5. The web page

One long page, eight sections, each landing one idea. Demos are direct manipulation only, no
autoplay, each with a readout in words and a still state.

1. **Doing it twice.** Demo: the ball. Drag a point, see Φx and ΦΦx; the gap is the second
   impression; η read live. Presets include the symmetrisation X ↦ (X + Xᵀ)/2 (positive, not
   completely positive, exactly idempotent: its range is the real symmetric matrices) and the
   transpose (positive, not completely positive, but an involution: defect 2, far outside the
   theorem).
2. **The exact projection nearby.** Demo: eigenvalues near 0 and 1 snap exactly onto 0 and 1.
3. **Why the product turns Jordan.** Demo: two hermitian 2×2 matrices as arrows; XY against
   a∘b; one toggle applies the transpose, which reverses XY and leaves a∘b alone.
4. **The targets.** A plate, not a demo: spin factors, hermitian matrices over ℝ, ℂ, ℍ with 1,
   2, 4 strokes per cell, and the 27-dimensional algebra with 8.
5. **Cutting along a projection.** Demo: drag a projection in 3×3 matrices; the matrix splits
   into its 1, ½, 0 blocks.
6. **The three theorems, stated plainly**, with the lower bound η/8. Demo: a powers-of-ten ruler
   from 485 down to 10⁻¹¹⁰⁸. The voice is dry about how small the thresholds are.
7. **One dimension short.** Demo: the counterexample family for k = 4, 5, 6; the defect is at
   most 2/n (the proved bound; the computed self-adjoint defect is (n − 1)/n², the full defect is
   only bracketed, precomputed) while the distance stays at least 1/3. The 1/3 and the 2/n are
   labelled as the theorem's bounds, not computations.
8. **How sure we are.** Demo: the proof map (the lemma graph with the Lean counterpart of each
   node), the three axioms, and the sentence that no human mathematician has read the proofs,
   set at the same size as everything else.

Cut on purpose: any animation of the block-merging step of N2, and any "interactive N3". No
honest small computation exists for either (N3 needs η ≤ 10⁻¹¹⁰⁸), and a toy would misrepresent
the theorem.

## 6. The PDF

A designed long read of about 28–36 pages, 189 × 246 mm (the PicoGPT format, so the two sit
together). Same HTML as the page, in print mode; each demo becomes small multiples of its named
states. Appendix: the exact statements, the constants, and excerpts of `lean/.../Main.lean` with
true line numbers. Cover: a real texture from the development (candidates: every theorem name in
the formalisation set as type, weight by how much depends on it; or the import graph). Built
with Paged.js in headless Chromium, not LaTeX: typesetting defaults as the design medium is a
recorded veto. `summary/summary.pdf` remains the plain reference text.

## 7. The film

About 90 s, 1920×1080, 30 fps, cut to a beat grid, no narration, sound synthesised from the
pen's motion. Beats: the ball drawn and flattened; applied again, the gap measured; the exact
disc; title; the ordinary product leaving the page; the two mirrored strokes ab, ba averaged
into one; the family of Jordan algebras as a series; `485 η` as the poster frame; the round trip
Δ, Υ with the lower bound; the exact pen that never comes down (no exact idempotent nearby, on a
picture of the counterexample family, not the ball); the Lean import graph filling in; the
authorship line; end card. A full beat table is in the study report and becomes the film's
truth ledger: one row per shot, with the source of every claim on screen.

Corrections already noted for the storyboard: 485η is the N1 bound, not the N3 error; "the rate
cannot be improved" for N1 is proved on paper but not in Lean, so it stays off the Lean shot; no
line count goes on screen until a counting rule is fixed; the label font needs Greek and
operator glyphs that the Bennett set lacks.

## 8. One drawing core, three renderers

This is what makes the language uniform in fact and not only in appearance.

- `core`: each figure is a pure function (state, t) → strokes with an ink id, in millimetres.
  A small TypeScript linear-algebra engine (complex hermitian matrices, eigenvalues up to 64×64,
  Jordan and spin-factor products, qubit maps, Pauli strings) feeds it.
- Renderers: SVG for the page and for print; canvas for the film; a pen-motion score for sound.
- So a demo on the page, a plate in the PDF and a shot in the film are the same drawing.

Reuse: from PicoGPT the book pipeline (Pandoc, MathML, Paged.js, the figure contract, the
scrubber and key primitives, the print build); from the Bennett film the plotter engine, pen
carriage, hatched display type, beat timeline, sound synthesis and render recipe. New: the core,
the maths engine, a Lean excerpt extractor, the lemma-graph export, the figures, the prose.

## 9. Order of work

| phase | what | who |
|---|---|---|
| 0 | Look at the three inspirations' real work; three studies in parallel, isolated from each other | 3 Opus agents |
| — | Owner chooses a direction | owner |
| 1 | Tokens, type, the drawing core, the maths engine, the worked example end to end in all three renderers | 1–2 Opus agents |
| 2 | The page: prose from the summary, seven demos | 2 Opus agents |
| 3 | The PDF from the same source | 1 Opus agent |
| 4 | The film: scenes, sound, render | 1 Opus agent |
| 5 | Truth check of every sentence and number against the summary and the Lean statements; a critic with fresh eyes on renders; fixes | 1 reviewer, 1 critic |

No Codex quota is needed. Rendering (headless browser, video encode) is the only loud part and
is scheduled around the owner's quiet hours.

## 10. Decisions for the owner

1. The direction, after the studies.
2. The public authorship line (made exact on 2 Dec 2026: the written proofs were produced and
   reviewed by AI models; AI models also wrote the formal proofs of the eight theorems, and Lean
   checked those; no human mathematician has checked either yet). Earlier wording: "written and reviewed by AI models, checked by Lean; no human
   mathematician has read it yet."
3. Whether the very large and very small constants (6·10⁸², 10⁻¹¹⁰⁸) go on screen.
4. Where it lives: in this repository (a `site/` and a `film/` directory) and published from it,
   or private until launch.
5. The name on the cover: "Twice is almost once", `Φ² ≈ Φ`, or something else.
