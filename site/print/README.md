# The print edition

`twice-is-almost-once.pdf` in this folder is the designed PDF of the page: 189 × 246 mm, fonts embedded, figures as vectors. It is built from the page itself. The print route (`site/web/src/routes/print/`) puts the eight sheets on one page in their default state, adds the cover, the front matter, the statements spreads and the appendix, and this folder paginates the result with Paged.js in headless Chromium. Nothing is retyped. When the content files, the data files or the figure code change, run the build again.

## Build

    cd site/print
    npm install                          # once: pagedjs, pdf-lib, playwright
    npx playwright install chromium      # once
    node build.mjs --proof               # about a minute

This writes `out/twice-is-almost-once.pdf`, `out/report.json` and, with `--proof`, the pages at 110 dpi and a contact sheet in `out/proof/`. `out/` is not committed.

| flag | effect |
|---|---|
| `--proof` | render pages and `out/proof/contact-sheet.png` (needs poppler and ImageMagick) |
| `--release` | also copy the PDF to `site/print/twice-is-almost-once.pdf`, the committed copy |
| `--skip-build` | reuse `site/web/build` instead of running `npm run build` |
| `--strict` | fail on any warning |
| `--keep-open` | leave Chromium open on the paginated page, for inspection |

## What the build does

1. Runs `npm run build` in `site/web`, serves `site/web/build` on a free local port and opens `/print` in headless Chromium (WebGL through SwiftShader, for the ball).
2. Waits until the page sets `data-print-ready` (fonts loaded, the ball's halftone still rendered).
3. Runs `paginate.js` in the page. Before pagination it: sets the superscript and subscript characters that none of the edition's faces has (⁻ ᵀ ᵏ, ₗ ₛ ₙ …) as raised or lowered ordinary characters; removes sentences about dragging, pressing or hovering from captions; moves each sheet's key to just after the first figure that uses its inks; puts sheet 4's prose on its opener so the Jordan plate, its caption and key take one page; removes sheet 6's statements plate (the statements spreads carry it); and scales any block wider than the text block. Paged.js then paginates, and a handler draws the furniture on each page: registration crosses at the four corners as each sheet draws its own (the second impression offset by the sheet's η), running heads, folios and the slug line. After pagination, SVG labels are raised to 7 pt where their figure is printed small.
4. Prints to PDF, adds the outline (bookmarks) and metadata with pdf-lib, and checks the result: page size, embedded fonts only (stops if any font is not embedded; warns if a face other than Jost, Commissioner, Cutive Mono, Noto Sans Math or Noto Sans Mono appears), type below 6.5 pt, raster images, content below the text block. The findings go to `out/report.json`.

## The ball

Sheet 1's ball is a WebGL scene. The print edition uses both: on the opener a halftone still of the scene (`site/web/src/lib/print/PrintBall.svelte`, rendered at 2800 px, multiplied onto the paper colour so it has no white box, with the scene's labels and outline as vectors on top), and the sheet's own vector side view. A halftone is a screen by nature, so a raster loses nothing there, and the labels that must stay sharp stay vectors. If WebGL fails, the build warns and the vector view prints alone.

## The cover

Three studies, each drawn from the Lean development (`site/print/data/cover.json`, made by `tools/build-cover-data.ts` with the counting rules of `site/data/counts.json`):

- `decls`: every theorem and lemma name as type, the eight theorems of Main.lean on green;
- `holes`: the development as a perforated green form, one paper hole per 20 non-blank lines of each file;
- `map`: the proof map of sheet 8, tall.

`node covers.mjs` renders them to `design/renders/pdf/cover-*.png` and `cover-studies.png`. The edition uses `holes` (`site/web/src/lib/print/edition.ts`).

## Files

| path | what |
|---|---|
| `build.mjs` | the build and its checks |
| `paginate.js` | runs in the page: preparation, Paged.js handlers, furniture, audit |
| `covers.mjs` | renders the three cover studies |
| `tools/build-cover-data.ts` | counts for the cover, from `lean/` |
| `site/web/src/routes/print/` | the print route (and `/print/covers`) |
| `site/web/src/lib/print/` | cover, front matter, statements spreads, appendix, ball still, print stylesheet |
