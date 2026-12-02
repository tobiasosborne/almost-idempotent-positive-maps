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
| `--cover <study>` | print with that cover (`decls`, `holes`, `map`, `ball`, `twice`) instead of the edition's own (`EDITION.cover`) |
| `--covers` | print the edition five times, once with each cover, to `out/edition/`, with a small picture of each cover and `edition.json` |
| `--release` | also copy the PDF to `site/print/twice-is-almost-once.pdf`, the committed copy. Refuses a dirty tree (the PDF and the cover renders aside) and `--skip-build`: every page says "built from <commit>", so commit the source first, then build, then commit the PDF alone |
| `--skip-build` | reuse `site/web/build` instead of running `npm run build` |
| `--strict` | fail on any warning |
| `--keep-open` | leave Chromium open on the paginated page, for inspection |

## What the build does

1. Runs `npm run build` in `site/web`, serves `site/web/build` on a free local port and opens `/print` in headless Chromium (WebGL through SwiftShader, for the ball).
2. Waits until the page sets `data-print-ready` (fonts loaded, the ball's halftone still rendered).
3. Runs `paginate.js` in the page. Before pagination it: keeps superscript and subscript characters as themselves (those that Commissioner and Cutive Mono lack, ⁻ ᵀ ᵏ ₛ ₙ …, print in Noto Sans Mono by a fallback face in `print.css`, drawn in to the text's width; exponent runs are set a little larger), so that text copied out of the PDF reads as written; removes sentences about dragging, pressing or hovering from captions, and a closing clause that points to a control; sets the text of sheets 1 and 3 on their openers, before their plates; moves each sheet's key to just after the first figure that uses its inks; puts sheet 4's prose on its opener so the Jordan plate, its caption and key take one page; replaces sheet 6's statements plate with a pointer to the statements pages; puts the 3D still of the ball in place of sheet 1's live ball; and scales any block wider than the text block. Paged.js then paginates, and a handler draws the furniture on each page: registration crosses at the four corners (see below), running heads, folios and the slug line. After pagination, SVG labels are raised to 7 pt where their figure is printed small, and a label so raised that it reaches the registration cross at the end of its row is moved left, with its column.
4. Prints to PDF, adds the outline (bookmarks) and metadata with pdf-lib, and checks the result: page size, embedded fonts only (stops if any font is not embedded; warns if a face other than Jost, Commissioner, Cutive Mono, Noto Sans Math or Noto Sans Mono appears), type below 6.5 pt, raster images, content below the text block. The findings go to `out/report.json`.

## The ball

Sheet 1's ball is a WebGL scene. Print uses a still of the same renderer at the worked example (`site/web/src/lib/print/PrintBall.svelte`, the `rows` screen: cyan dots on the surface, pink the same dots after Φ twice), rendered at 3200 px for the sheet (about 630 dpi at 128 mm) and 4600 px for the cover (about 400 dpi at 290 mm), multiplied onto the paper colour so it has no white box. The outlines, rings and labels are the sheet's SVG overlay, kept vector on top. The still replaces the sheet's live ball; the sheet's controls are not printed. If WebGL fails, the build warns and the figure is left out.

## The exact statements

`Statements.svelte`, after the contents and before the sheets (`EDITION.statements`; `'after6'` puts them after sheet 6, where they were first). The setting, the three theorems and the lower bound are the `## Statements` block of `site/content/06-theorems.md` verbatim; the two counterexample families are stated as their Lean statements say, with a guard that fails the build if those change. Sheet 6 keeps its ruler, in its wide form at the full measure, and points to the statements' page.

## The covers

Five studies, each of real data, rendered by `node covers.mjs` to `design/renders/pdf/cover-*.png` and side by side in `cover-studies.png`:

- `decls`: every theorem and lemma name of the Lean development as type;
- `holes`: the Lean development as a perforated green form, one paper hole per 20 non-blank lines (`site/print/data/cover.json`, made by `tools/build-cover-data.ts` with the counting rules of `site/data/counts.json`);
- `map`: the proof map of sheet 8, tall;
- `ball`: the ball of sheet 1 at the worked example, large and bleeding, title and crosses printed twice with the pink off by η = 0.0564 at the page's scale (1 = 140 px = 37 mm);
- `twice`: the family Φ = diag(1, 1, δ) as a press ramp, one row per δ, ink δ and pink δ² beneath it, the pink short by η = δ − δ².

The book uses `ball` on the front and `holes` on the back (`site/web/src/lib/print/edition.ts`).

## Registration crosses

One system per page: the book's four corner crosses, drawn by `paginate.js` from the sheet's own top-left cross (its pink impression shifted right by η × 140 px, as on the page), with the sheet's one label beside the top-left pair, its scale restated in millimetres. The sheets' own crosses and label are not printed.

## Ink

With `--proof`, the build measures the ink on every rendered page (the share of the text block that differs from the paper) and warns about any page other than a cover with almost none.

## Files

| path | what |
|---|---|
| `build.mjs` | the build and its checks |
| `paginate.js` | runs in the page: preparation, Paged.js handlers, furniture, audit |
| `covers.mjs` | renders the three cover studies |
| `tools/build-cover-data.ts` | counts for the cover, from `lean/` |
| `site/web/src/routes/print/` | the print route (and `/print/covers`) |
| `site/web/src/lib/print/` | covers, front matter, statements, appendix, ball still, print stylesheet |

## Five covers

The edition is printed with five covers, each made of the project's own data (`Cover.svelte`). The print route takes the cover from its address (`/print/?cover=map`), and the inside cover says what that cover shows. `--release` prints all five, keeps the edition's own (`EDITION.cover`, the ball) as the committed `twice-is-almost-once.pdf`, and copies the five to `site/web/static/edition/`, which is not committed. The page (`Edition.svelte`) reads `static/edition/edition.json` at build time and deals one of the five at random on each visit; in a fresh clone, before a release build, it offers no PDF.

## The author

The author's name is one value in one place: a `## Author` block in `site/content/00-front.md` (one paragraph per line printed). The cover and the colophon print it when the block is there and print nothing, leaving no gap, while it is absent. No author has been decided, so the block is absent.
