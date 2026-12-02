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

A state can be linked: `/#delta=0.94&point=0.3,0.5`.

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
  `core/marks.css`. There is deliberately no second renderer: page, print and film use the same SVG.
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
