# Grammar — Anni Albers (study C, THE WEAVE)

Time allowed for looking: ~3 minutes. I could only obtain the works on Wikimedia Commons
(fetched 2 Dec 2026, 13:36). Viewed with my own eyes: four works.
Not seen: the "On Weaving" diagrams, the knot drawings, "Meander", "Line Involvement". Their
traits are NOT in this grammar; looking at them is the first job on resume.

Seen:
- Design for a Jacquard Weaving, 1926 (gouache on squared paper) — refs/jacquard1926.jpg
  https://commons.wikimedia.org/wiki/File:Anni_Albers_(1899%E2%80%931994),_Design_for_a_Jacquard_Weaving,_1926.jpg
- Design for Wall Hanging, 1925 — refs/wallhanging1925.jpg
  https://commons.wikimedia.org/wiki/File:Anni_Albers_(1899%E2%80%931994),_Design_for_Wall_Hanging,_1925.jpg
- Design for a Rug, 1927 (not executed) — refs/rug1927.jpg
  https://commons.wikimedia.org/wiki/File:Anni_Albers_(1899%E2%80%931994),_Design_for_a_Rug,_1927.jpg
- Tapestry, 1948, handwoven linen — refs/tapestry1948.jpg
  https://commons.wikimedia.org/wiki/File:Anni_Albers,_Tapestry,_1948._Handwoven_linen_and.jpg
- Design for a silk tapestry ("3 ply weave"), 1926 — refs/silktapestry1926.jpg
  https://commons.wikimedia.org/wiki/File:Anni_Albers_(1899%E2%80%931994),_Design_for_a_Silk_Tapestry,_1926.jpg
- Exhibition photo, Tate Modern 2018: six framed linen/jute panels (late work) — refs/tate2018.jpg
  https://commons.wikimedia.org/wiki/File:The_Anni_Albers_show_at_Tate_Modern_is_astonishing.jpg

## Round 2 (2 Dec, 13:43–13:46): what I tried and could NOT see
- Wikimedia Commons searches for drafts, knots, On Weaving, Black White Gray: nothing by her
  (her later work is in copyright, so it is not on Commons).
- Met collection API: 91 objects incl. "Line Involvements" (1964, lithograph, Met 711637) and
  textile samples, all with no public image.
- Albers Foundation site: page HTML loads, but the image server returned empty files to curl.
So: On Weaving plates (threading/tie-up/treadling), knot drawings, Meander, Line Involvement,
Triadic, and her book typography remain UNSEEN. Nothing below claims anything about them.
Next try (rebuild): the foundation images with a browser (playwright) instead of curl; MoMA and
Harvard collection pages; the Tate 2018 exhibition guide.

## Traits (what is on the paper)
1. **Squared paper under everything.** The hairline grid shows through the paint; every bar
   starts and stops on a grid line. The grid is the loom: discrete picks and ends.
2. **The mark is a bar of one cell's height** — a pick. Horizontals (weft) dominate; verticals
   (warp) appear where blocks change. Where both run, a checker of over/under appears.
3. **Colour is sparse and functional.** Jacquard: black, grey, flesh, and ONE red used in small
   repeated bars. The red is an accent that recurs, never a field.
4. **A key strip under the draft.** Jacquard 1926 has a single row of colour cells set apart
   below the field: the thread order, i.e. the "how to read". Same width as the draft.
5. **Typed label slip, bottom left.** Name, date (Roman month: "III.1926"), title, in typewriter,
   on a pasted slip. Lower case, small, plain. No display type at all.
6. **Field set high in a wide margin of bare paper;** proportion close to 4:5; blocks butt
   against each other with no gutters.
7. **Threads bend** (Rug 1927): fans of coloured hairlines turn through a quarter circle inside
   a cell, keeping their order and spacing. A thread's path is shown, not just its position.
8. **The woven thing is irregular where the draft is exact** (Tapestry 1948): open linen, warp
   visible between picks, floats of different length. Exactness lives in the draft.

## Translation
1. Grid → the page sits on a faint squared ground; the drawing's coordinates snap to it: one
   cell = 0.05 in Bloch units. Numbers are read off the grid.
2. Pick → the Bloch ball is drawn as its weft: one horizontal thread per height z (a chord of
   the ball). Φ is the weaver's beater: it packs each pick from height z to δz without
   changing its width. Twice packs it again, to δ²z.
3. Sparse colour → near-black for Φ and text; ONE warm thread ink (madder, a brick red close
   to the jacquard red) for the second pick and every gap; verdigris for P, the fell line z = 0
   where the cloth is exact.
4. Key strip → the "how to read" key is a draft strip under the figure, same width, one cell
   per ink, set apart like Albers' thread order.
5. Label slip → the title and date go on a typed slip, small, JuliaMono. No huge title.
6. Margin → the figure is set high on bare paper, text to the side in a narrow column.
7. Bending threads → each pick's path from z to δz to δ²z is drawn as a thread (later: bend).
8. Exact/irregular → the drawn picks are exact; the gap is the only "irregularity", in red.

## Added from round 2 (silk tapestry 1926, Tate photo)
9. **A draft is a grid of blocks, each block one decision**: solid, or striped at one pick per
   ruled line, with stripes alternating with a second colour (black/cream, grey/sage). Blocks of
   equal width, a few double-height; the eye reads columns AND rows — warp and weft both present.
10. **Palette, as seen**: black, warm and cool greys, undyed cream, a pale sage green, a pale
   yellow (1926 silk); black, grey, flesh and ONE vermilion (1926 jacquard); yellow, teal green,
   grey-violet (1925). Always a lot of undyed or black, then one or two colours.
11. **The label slip is lowercase typewriter** ("annelise albers 8. 25. gobelin … besitz:
   nationalmuseum münchen"; "Anni Albers II. 1926 tapestry, silk, 48" wide 3 ply weave").
   It gives material, size, structure ("3 ply weave"): a spec, not a title. Pencil notes beside it
   ("gouache", sizes) in handwriting.
12. **Late linen panels (Tate photo)**: undyed linen/jute ground, the field a band in the middle
   third, top and bottom thirds plain weave; marks are short floats (dashes) of black and white
   thread in a field of natural — density changes, not colour.

## Round 3 (2 Dec, 14:44): thirteen works from the Art Institute of Chicago, all opened
Folder `design/studies/_refs/albers/` (INDEX.md there gives title, date, technique, URL
https://www.artic.edu/artworks/<id>). `aic-33935.jpg` is an empty file; not seen.
Seen: Black-White-Red (88985, designed 1926/27, double cloth); Development in Rose II (33939,
1952); Northwesterly (33944, 1957); Eclat (225809, 1974, printed); and nine samples (33957,
225006, 225007, 179731, 179726, 179734, 225003, 179727, 179729).

13. **The specimen on a mount.** Eight of the samples are photographed as small swatches set
    high-centre on a large field of unbleached cotton (muslin, flecked, warm pink-cream). The
    swatch is perhaps a fifth of the mount's width. The emptiness is part of the presentation.
14. **Plain weave is legible as floats.** Development in Rose II and the copper sample (179729):
    the weft shows as rows of short dashes, one dash per warp end it passes over, offset by one
    end on the next row. Black floats sit on an open linen ground like tally marks.
15. **Discontinuous wefts make shapes.** Northwesterly and Development in Rose: a weft that
    stops and starts inside the cloth draws a figure by where it is present, not by an outline.
16. **Beating changes the cloth.** Open gauze and loosely beaten linen (225003, 179731, 225006,
    225007) show the warp between picks; weft-faced bands (Northwesterly) are packed so tight
    the warp disappears. Density, not colour, carries the difference.
17. **Warp ends run past the weave**: fringes (Northwesterly), loose ends at top and bottom
    (179727, 225003). The warp is longer than the cloth.
18. **Palette, as seen**: undyed linen and cotton everywhere; black; ONE strong colour per piece
    — vermilion (Black-White-Red, the red sample 179727), orange (179734), teal with olive
    (Northwesterly), copper (179729), navy (Eclat). Rarely more than one hue plus black.
19. **Black-White-Red**: blocks of solid black, solid cream, and stripes alternating one red pick
    with one cream pick; hairline single threads cross the solid blocks as a grid. The red is a
    flat orange-vermilion (about #e8532b), the black is warm.

## How round 3 changed the study
- The figure is now cloth: undyed warp ends run the full height (17); the ball is the set of
  picks inside it, a discontinuous weft (15), each pick shown as floats over every other end
  (14). Every float is computed: pick k at height z_k = k/19, end j at x_j, float present iff
  (j + k) is even and |x_j| ≤ √(1 − z_k²).
- The map Φ is the beater (16). At true scale one beat packs the picks into a weft-faced black
  band; that closed-up band is the honest look of δ = 0.06, not a smear. The stretched panel
  (×1/δ) re-opens it: there the once-picks are the ball again, and the twice-picks are a
  vermilion band packed exactly as the black one was. Stretched, the second beat looks like the
  first — true, since δ²z / δ = δz.
- Ground: the muslin mount (13), #ebe4d7, not draft paper. The swatches sit on it unframed.
- Inks (18, 19): warm black #1d1715 = Φ and text; vermilion #c9441f (text #b23a19 for contrast)
  = Φ², every gap, every error; teal #17666b, from Northwesterly, = P and everything exact.
  Undyed linen #a3936f/#7d6c4c = the material before any map (warp, and the ball as given);
  it carries no claim.
- Type: the only lettering seen around her work is the lowercase typewriter slip (traits 5, 11),
  so the title and every figure label is a typewriter slip in Libertinus Mono (OFL), lowercase,
  25 px, not a display face. Running text in Commissioner (OFL), a quiet flared grotesk, so the
  page is not one more serif; it has Greek and tabular figures. ‖ ∘ ≤ Δ − come from Libertinus
  Math via unicode-range. Not seen: her book typography; this choice does not claim to copy it.
