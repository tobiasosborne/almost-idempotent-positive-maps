# Design brief: Twice is almost once (web page, PDF, launch film)

medium: web
ambition: one long page with live demos computed in the page from the real maps; a designed PDF
from the same source; a 90 s film drawn by the same figures. One drawing core, three renderers
(`design/PLAN.md`, section 8).

## Claim
A positive unital map Φ on matrices with ‖Φ² − Φ‖ ≤ η ≤ 1/16 lies within 4η of an exactly
idempotent map, and what that map keeps multiplies like a Jordan algebra up to 485η; all of it
is checked by Lean on three standard axioms.

## Material
The worked example (one qubit, Bloch vector multiplied by (1, 1, δ), δ = 0.06, η = 0.0564); the
spectral idempotent and its iteration; ordinary against Jordan product on 2×2 hermitian matrices;
the family of Jordan algebras; the Peirce decomposition; the constants (485, 4, 1/16, 10⁻¹¹⁰⁸,
6·10⁸²); the counterexample family (defect 2/n, distance at least 1/3); the lemma graph `dag.md`
and its Lean counterparts; `lean/AlmostIdempotent/Main.lean`. Source of truth:
`summary/summary.tex`. Computed by `site/engine/`.

## Situation
Mathematical physicists and curious programmers, on a laptop or phone, a few minutes to half an
hour; the film is watched once, with sound, in about 90 seconds.

## Directions offered
1. inspiration: Karel Martens (overprinted letterpress monoprints)  tone: playful, exact, warm
   translation: the press proof. Everything is printed twice; the offset between the two
   impressions is the defect η; exact things register perfectly.
2. inspiration: Sol LeWitt (wall drawings from written instructions)  tone: dry, exact, quiet
   translation: the theorem as a numbered instruction executed by a pen, one line direction per
   layer.
3. inspiration: Anni Albers (weavings and weave drafts)  tone: tactile, exact, warm
   translation: the ball as cloth that Φ beats together; ab + ba as over-and-under.

## Choice
chosen: Karel Martens
why: the owner, 2 Dec 2026: "i agree with your rec, a with fixes. indeed drop the pretend found
card too skeuomorphic". The recommendation was: the only study both colourful and carrying the
idea in its form (the misregistration is η).
rejected: LeWitt (grey and quiet, half legend; its numbered-instruction device may be borrowed
for the film); Albers (most unusual, most muted; the reader must learn weaving words first).

## Grammar
Full grammar, with the traits observed in the real work: `design/studies/a-martens/GRAMMAR.md`;
the rules for builders: `site/design/GRAMMAR.md`.
- Large flat transparent forms that overprint; an overlap makes a third colour on purpose.
- The page is an honest press proof sheet, not a pretend found object: registration crosses
  printed twice and offset by η, a colour bar as the key, a slug line with the commit, the three
  axioms and the date.
- Perforation pitch as a built-in ruler (the δ control); ring markers with a paper hole.
- Rule over whim: every mark is computed.
colour: near-black = Φ applied once, and text; cyan = the ball before the map; pink = Φ² and
every error; green = exact things (P, the Jordan algebra, what Lean checked); yellow = where the
theorem applies.
type: Jost (title, letterspaced capitals, modest size); Commissioner (text); Cutive Mono
(numbers); Noto Sans Math as glyph fallback only.
idea: twice is almost once, shown as a print whose second impression is off by exactly η.

## Checks
Round 1 (13:40): the three studies were too alike (same paper, same faces, three inks); rebuilt
with real reference images of each artist. Round 2 (14:55): shown side by side; A chosen with
fixes (no wireframe ball, three typefaces, no found card, less flat pink).
Worked example checked by hand against the first theorem: P = diag(1, 1, 0) on Bloch vectors,
‖P − Φ‖ = 0.06 ≤ 4η = 0.2256; range span{1, X, Y}, X∘Y = 0, XY = iZ. At this η the bound 485η =
27.35 says nothing; the true defect of the example is 0. The page must say so.

## Taste notes
- "I want a coherent playful, elegant, tasteful uniform design language, something slightly
  unusual, but along the lines explored by picogpt and bennett-workspace."
- Of the first studies: "i agree with your criticisms, i want more diversity in typeface, etc."
- Of study A: "drop the pretend found card too skeuomorphic".
- Of the first built sheet: "I think the ball should use a three.js 3d render (it *is* a ball),
  find a fitting shader"; "the older version had the wall-of-text problem. once the text
  stabilises use a gemini neon subagent to find the minimal content that carries everything." 
- Of the magnified side view on sheet 1: "the pink from the side pic is flat and not interesting".
- Of the PDF: "the pdf edition should definitely feature the human readable versions of the main results". Of the film sound: "i like how the audio comes in phase in the video as the registration marks get closer. could you make the backing track more sci fi synth, and less annoying scratchy noises for the builds".
- Of the side view after two redraws: "honestly, the side view is not working for me; the slider already gives you all the info. please remove the side view altogether." Removed, with the six small side pictures.
