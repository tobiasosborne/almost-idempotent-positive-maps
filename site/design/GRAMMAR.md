# Grammar: the press proof

The visual language for the web page, the PDF and the film. It derives from Karel Martens's
letterpress monoprints (large flat forms in transparent inks, overprinted so that overlaps make a
third colour; perforated metal strips; type from the OASE covers). Tokens are in `tokens.css`;
fonts and their OFL licences are in `fonts/`. The reference screen is
`design/studies/a-martens/study.html`.

## 1. The sheet
- The page is a **press proof sheet** of itself: plain paper (`--paper`), no texture, no card,
  no shadow, no faux ledger rules, nothing that pretends to be an old object.
- **The sheet furniture does work, or it is not printed:**
  - **Registration crosses** at the four corners of the sheet. Each is printed twice: in ink,
    and again in pink, offset on the diagonal by η × `--reg-scale`. When the thing shown is
    exact (η = 0), the two impressions register perfectly. Misregistration is data.
  - **The sheet header:** one hairline, with the project name on the left and "proof sheet n of
    N" on the right.
  - **The readout line:** the real numbers of the current state, each as a small bold label
    above a value in the number face. For the opening these are δ, δ², η, the range η ≤ 1/16,
    ‖Φ − P‖ ≤ 4η, the bound 485η, and the error on the disc.
  - **The colour bar:** the key to the inks. It is shown wherever an encoding first appears, and
    it includes the overprints that carry meaning.
  - **The slug line:** commit · axioms of the Lean check · date of the check. For example,
    `main f44e62a · propext, Classical.choice, Quot.sound · 2 Dec 2026`.

## 2. Inks: one meaning each, kept everywhere
| ink | token | means | as text use |
|---|---|---|---|
| near-black | `--ink` | Φ applied once; all text | `--ink` |
| pink | `--pink` | Φ², the second application; every error term; η | `--pink-text` |
| green | `--green` | exact: P, its range, anything with error 0 | `--green-text` |
| cyan | `--cyan` | the ball (all states or operators) before any map | never as text |
| yellow | `--yellow` | the theorem's range, where η ≤ 1/16 | only as a highlight behind ink text |

- Every mark is printed with `mix-blend-mode: multiply`, so overlaps darken as on a press.
- **Overprints that mean something:**
  - pink over cyan (#ab6a8c): the error lies inside the ball;
  - yellow under ink: this value is inside the theorem's range;
  - yellow seen through the holes of the δ strip: the theorem applies at these δ.

  Do not create other overlaps by accident.
- Do not add a hue without giving it exactly one meaning, and add it to the colour bar.
- Never use a mark colour for text: use the `-text` versions. They pass 4.5:1 on paper.

## 3. Forms
- **3D objects.** An object that is three-dimensional is drawn in three dimensions (the owner:
  "it *is* a ball"), and it is printed, not lit. Each solid is a flat transparent ink that
  multiplies the paper and every ink beneath it, printed once per pixel (front faces only), with
  no depth sorting, so overprints are commutative exactly as on the flat sheet. No shading of any
  kind: no specular highlight, no Phong or PBR, no light-to-dark gradient, no glow, no environment
  map, no wireframe or latitude and longitude lines. Form may come only from print means: a screen
  (halftone dots or perforations) whose dot size or spacing encodes a computed quantity that the
  caption states (on the ball: dot area = |z| of the surface), a flat silhouette, or a hairline
  contour. Contours are computed analytically from the same matrices as the solids and drawn as
  hairlines in the SVG overlay, never traced from pixels. Pink marks only where two impressions
  disagree, obtained as a set difference, never by translucency. Inks are read from the tokens at
  run time; shaders hold no colour. Rendering is on demand and deterministic: a given state, view
  and t give the same image, nothing moves on its own. Every 3D figure has a 2D SVG equivalent,
  shown without WebGL, while the 3D code loads, and in print, with its own caption.
- **Large flat transparent forms, not meshes or wireframes.**
  - The ball is a flat cyan disc at `--a-cyan` coverage.
  - Once (Φ) is the ink outline of its image.
  - The error is the pink region where once and twice disagree, and only there. It is never
    the whole image of Φ².
  - Twice (Φ²) is a pink hairline outline.
  - Exact (P) is a green line or form.
- **Perforation as a ruler.** A large pink field is printed with paper holes on a fixed pitch:
  0.1 across, and 0.1/K in height at stretch ×K. The holes give the field structure, and
  counting them measures it. State the pitch in the caption.
- **Rings with a paper hole** mark a point and its images, one ring per ink: the point (cyan),
  once (ink), twice (pink), exact (green).
- **Magnification is always stated** in the figure title ("heights ×10"), and a true-scale view
  sits next to any magnified one. A magnified window that lies inside the ball gets a cyan
  hairline frame instead of a cyan fill, so the pink stays bright.
- **Small multiples** (the six states) use one stretch for all panels, so the panels compare.
  Each sets the state when pressed.
- **Controls are forms too.** The δ control is a perforated strip (one hole every 0.05) with an
  ink ring for the current value; yellow lies under it where the theorem applies.

## 4. Type: three faces, with one fallback
- **Jost** (`--f-title`): the title only. Caps, weight 560, letterspaced 0.13em, at most 44 px,
  set in three short lines.
- **Commissioner** (`--f-text`): prose, captions, small bold labels (12 px, weight 600).
- **Cutive Mono** (`--f-num`): every printed number and readout value.
- **Noto Sans Math** is a glyph fallback only (‖ ∘ and similar), restricted by unicode-range.
  It is never chosen for its own sake.

## 5. Voice
Dry, plain, short sentences. Say what is computed. State the honest caveat at the same size as
everything else. Example: "Here that is 27.35 and says nothing. The disc is closed under a∘b,
so the true error is 0."

## 6. Motion
Only where something happens: dragging δ or a point, or pressing a state. No autoplay. Every
state must work as a still. In the film the second impression may be seen landing, offset by η.

## 7. Vetoes (binding)
- No ticks or check marks anywhere: exactness is shown by registration and by green.
- No huge name and no clunky display type.
- No walls of text: at most about three short paragraphs beside a figure.
- No AI-lab look, no gradients, no glow, no stock sphere plot (lit, meshed or wireframe), no
  decorative scatter.
- No skeuomorphism (cards, paper texture, shadows, faux ledgers).
- Legibility at 390 px: labels inside figures render at 12 px or more.
- Every mark is a number: if it is not computed, it is not drawn.
