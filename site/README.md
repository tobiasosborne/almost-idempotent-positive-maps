# site/

The web page "Twice is almost once" (later also the PDF and the film), built from one drawing
core. Plan: `design/PLAN.md`; visual rules: `site/design/GRAMMAR.md`.

## Layout

| path | what | owner |
|---|---|---|
| `engine/` | the maths engine (plain TypeScript, no dependencies) | done; not changed here |
| `core/` | the drawing core: display lists, the one SVG renderer, the figures | this build |
| `web/` | the page: SvelteKit, static adapter, Svelte 5, Vite 8 | this build |
| `content/` | the words of the page, one Markdown file per section | prose writers |
| `design/` | tokens, fonts, grammar | design |
| `data/`, `tools/` | generated data and the tools that make it | other agents |

## Install, test, build, serve

```sh
node --test 'site/core/*.test.ts' 'site/engine/*.test.ts'   # from the repository root, Node 24
cd site/web
npm install
npm run build      # writes src/lib/slug.json from git and lean/STATUS.md, then builds to web/build/
npm run preview    # serves web/build/ on http://localhost:4173
npm run dev        # development server
```

A state can be linked: `/#delta=0.94&point=0.3,0.2,0.5&view=-0.6,0.38&screen=rows`, or
`/#map=symmetrisation` and `/#map=transpose` for the two maps off the strip. `view` is azimuth,
elevation in radians; `screen` is `rows` (default), `lattice`, `halftone`, `perforation` or `flat`.

## The contract of a figure

A figure is a pure function `(state, t) → DisplayList` in `core/` (see `core/display.ts`):

- **state** holds the parameters only (δ, the dragged point, the stretch). No DOM, no clock, no
  randomness. Every number comes from `engine/` through `core/press.ts`.
- **t ∈ [0, 1]** is build-up progress for the film; the page always draws t = 1, the complete
  still. Each figure documents what t means (section 1: t ≤ ½ the press, from the ball to Φ's
  image; t ∈ [½, 1] the second impression landing; P and the rings from t = 0.9).
- **A display list** is plain data: flat forms (closed paths, an ink id, a coverage token, optional
  perforation with its pitch and what one step measures), outlines (ink id, hairline weight),
  rings with a paper hole, direct labels, and registration crosses printed twice.
- **Units** are sheet units: 1 unit = 1 CSS px at the figure's nominal width (0.2646 mm in print at
  96 px per inch). The page scales a figure uniformly to its column.
- **Inks are ids** (`ink`, `pink`, `green`, `cyan`, `yellow`), never colours. The one renderer,
  `core/svg.ts`, writes `var(--pink)`, `var(--a-cyan)`, … and `mix-blend-mode: multiply` on every
  mark, so `design/tokens.css` stays the only source of colour. Faces and label sizes come from
  `core/marks.css`. The SVG renderer is the only renderer of display lists: page, print and film use
  the same SVG. The one exception is the 3D ball below.
- Tests check geometry against the engine (pink height at the pole = η × stretch; hole pitch =
  what the caption states; no pink at δ = 0 and δ = 1; P is the identity for δ > ½ and undefined at
  δ = ½; the threshold states are inside the range; token geometry of the registration cross).

## Text

All words come from `content/00-front.md` and `content/01-twice.md`, read at build time by
`web/src/lib/content.ts` (headings, paragraphs, and lists of templates with `{placeholders}`).
Figure labels and readout names are templates there too. `web/src/lib/s1.ts` joins templates and
engine numbers; components hold no prose.

Number setting: inline in prose, numbers use the text face (Commissioner) with tabular lining
figures (class `.n`, coloured by meaning); Cutive Mono is kept for the readout line, the δ value
of the strip and the six-state labels.

## Not done

- Sections 2 to 8 are empty sheets (header, number, title).
- Print is a stub (`@media print` in `web/src/lib/page.css`): controls hidden, the six states as
  small multiples; no Paged.js, no PDF build.
- No film renderer; `t` is defined and tested but nothing plays it.
- The content's presets for symmetrisation and the transpose (in `01-twice.md`) are not shown: the
  δ strip only reaches the family diag(1, 1, δ). The presets shown are the worked example, P itself
  (δ = 0) and the identity (δ = 1).
- No type checker is run (`svelte-check` is not installed); Vite strips types without checking.

## Registration crosses (every sheet)

`RegMarks.svelte` prints the four corner crosses of a sheet from `cornerCrosses(eta, width)` in
`core/furniture.ts`: an ink cross, and the whole pink plate shifted right by η × 140 px (the same
factor on every sheet). The crosses live in a margin band (the sheet's 72 px top and bottom
padding) that holds nothing else, so the pink never lands on content; the right-hand pinks run off
the sheet's edge. One label under the top-left pair states the offset (`regLabel`): "pink offset =
η × 140 px; η = …", or "in register: η = 0, exact". Props: `eta` (null: ink only), optional
`symbol` (the sheet's quantity, default η) and `value` (the number as printed, for a quantity a
double cannot hold).

## The 3D ball (sheet 1)

The ball of sheet 1 is drawn in three dimensions. The scene is pure data from `core/ball3d.ts`:
`ball3d(press, point, view, screen, t)` returns the solids (each a Bloch matrix M applied to the
unit ball, with an ink, a coverage and a screen) and an SVG overlay (contours computed
analytically as hairlines, rings, labels). `web/src/lib/three/ballRenderer.ts` is the thin three.js
renderer (three 0.186.1, pinned, loaded lazily by `Ball3D.svelte`):

- Inks are read from the CSS tokens at run time and passed as uniforms; the shaders hold no colour.
- Every solid multiplies the framebuffer (blend dst · src), front faces only, so each solid prints
  once per pixel and no depth sorting is needed; the canvas is composited onto the paper with
  `mix-blend-mode: multiply`. Pink prints only in once minus twice, through the stencil buffer.
- No lighting. The cyan carries a screen that encodes a stated number. The default, `rows`, is a
  dot screen on the surface itself: rows of dots at heights 0.1 apart, dots 0.1 apart along each
  row, so the pattern foreshortens towards the limb and a still reads as a ball. `lattice` puts
  dots on circles of latitude with dot area = |z|; `halftone` is the screen-space version (dot area
  = |z| in fixed screen cells); then `perforation` and `flat`. With a surface screen the image
  under Φ² is printed again in pink with the same dots, carried by the map. Studies:
  `design/renders/ball3d/surface/`.
- Rendering is on demand (only when the scene or the size changes), deterministic, with the pixel
  ratio capped at 2. `Ball3D.svelte` exports `exportStill(pxWidth)` for a still at a given width.
- Without WebGL, while three.js loads, and in print, the SVG side view (`ballFigure`) is shown with
  its own caption.

Drag the ball to turn it, drag the point's ring to move the point; arrow keys turn, Shift with arrow
keys moves the point. There is no idle motion. Renders of the studies and states are in
`design/renders/ball3d/`.

Headless capture with WebGL: Chrome's DevTools-pipe headless mode (the design skill's
`perceive.py page URL --widths 1440,390 --wait 2500`) renders WebGL with no extra flags; wait about
2.5 s for three.js to load.
