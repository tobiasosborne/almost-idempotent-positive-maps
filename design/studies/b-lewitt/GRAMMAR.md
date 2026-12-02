# Grammar — Sol LeWitt (study B)

## What I could actually look at (13:37, 2 Dec 2026)
Eight photographs from Wikimedia Commons, saved in `refs/` (contact sheet `refs/contact.jpg`):

| file | work | source |
|---|---|---|
| w1, w5 | wall drawing of bands in four directions, Spoleto (late colour work, gouache/acrylic) | https://commons.wikimedia.org/wiki/File:Wall_drawing_Sol_LeWitt._Spoleto_2.jpg , https://commons.wikimedia.org/wiki/File:Wall_drawing_Sol_LeWitt._Spoleto.jpg |
| w2, w3, w4, w6, w7 | Wall Drawing #831 (Geometric Forms), Guggenheim Bilbao, incl. the wall label (w3) | https://commons.wikimedia.org/wiki/File:Bilbao_-_Museo_Guggenheim_-_Wall_Drawing_831_(Geometric_Forms),_de_Sol_LeWitt_11.JPG (and _8, _10, _6, _7) |
| w8 | white lines on black wall, Centre Pompidou-Metz retrospective: straight, dashed, and "not straight" lines crossing | https://commons.wikimedia.org/wiki/File:Lexposition_Sol_Lewitt,_une_r%C3%A9ussite_du_centre_Pompidou_Metz_(7879504772).jpg |

Honest limit: I did NOT get to see the early pencil works (Wall Drawing #1, "Lines in four
directions", the arcs-from-corners drawings) or a certificate/diagram. Time ran out (hard stop
13:53). Traits below about pencil hairlines are from the Metz photo only; the rest is what is
visible above. Next session: fetch MoMA / Yale (MASS MoCA) images of pencil wall drawings and a
certificate, and revise.

## Observable traits
1. **One mark type per system.** Spoleto: parallel bands of equal width, nothing else. Metz:
   one line type per system (solid, dashed, wavy). Each system is a single rule repeated.
2. **Direction is the variable.** Spoleto turns the same bands to vertical, horizontal and two
   diagonals; walls meet along a seam where the direction changes. The rule stays, the direction
   changes.
3. **Superimposition and crossing, not occlusion.** Metz: lines cross and touch freely; none
   is hidden behind another.
4. **Equal weight, even rhythm.** Bands and lines have constant width and constant spacing; no
   emphasis, no hierarchy within a system.
5. **Colour from a fixed, small set, applied by rule.** Spoleto cycles a fixed palette
   (red, yellow, blue, green, grey, purple, orange) in order; #831 uses flat fields of a few
   colours. Colour is assigned, never chosen per mark.
6. **The architecture is the format.** Drawings run to the edges of the wall, wrap the corner,
   respect the cornice and skirting. The drawing fills its given field.
7. **The text sits apart and small.** The wall label (w3) is a small block, low on a neutral
   wall: title, date, materials, a paragraph. The words are a separate object beside the work.
8. **Dry tone.** No gesture, no signature in the field; the work is the rule made visible.

## Translation
1. One mark type per system → each object (the ball, Φ once, Φ twice, P) is drawn by one fixed
   rule: parallels and meridians at fixed 10° steps. Nothing is drawn freehand.
2. Direction as variable → the gap Φx − Φ²x is its own line system, all in one direction
   (vertical, along z): short strokes from once to twice. Its length is the data.
3. Superimposition → once, twice and P are drawn on top of each other with `multiply`; nothing
   is hidden, where they agree the inks darken.
4. Equal weight → all hairlines one weight; emphasis only by ink, never by thickness.
5. Fixed colour by rule → three inks only, each with one meaning: near-black (Φ, text), madder
   (the second application and every error), viridian (P, exact).
6. The field → the drawing gets a full square "wall" with a hairline frame; it fills it.
7. Text apart → the instruction is typeset beside the drawing as its title/label, in a mono
   face, as LeWitt's instructions are typed; the readout is a "certificate" below it.
8. Dry tone → short sentences, no adjectives, numbers in full.

## Session 2 (13:43–13:46): second look
Wikimedia Commons search and category API mostly failed (off-topic results, then a non-JSON
reply, probably rate-limited). Seen, in `refs/contact2.jpg`:

| file | work | source |
|---|---|---|
| w12, w14 | "Lines in Four Directions", facade, 10 West Jackson Blvd, Chicago (HABS/LoC photographs) | https://commons.wikimedia.org/wiki/File:Sculpture_%22Lines_in_Four_Directions%22_at_10_West_Jackson_Boulevard,_Chicago,_Illinois_LCCN2010719977.tif (and …976) |
| w11, w13, w15 | "Tall irregular" (stacked dark stone) and its inscribed ground plaque, Barcelona | https://commons.wikimedia.org/wiki/File:331_Tall_irregular,_de_Sol_LeWitt.jpg , …333…placa.jpg , …334…placa.jpg |

Still NOT seen: the early pencil wall drawings (#1, #46, #51, #65, #118, #260), a certificate,
a diagram, handwritten or typed instructions, pages of the artist's books. Do this first next
time (try MoMA collection, MASS MoCA, Yale Art Gallery, Tate, Dia; press images of the books).
Nothing below about lettering is from looking; it is marked "to verify".

### New traits from what I saw
9. **The square cut into four equal squares, one direction per square.** The Chicago facade is
   a near-square field split into a 2×2 grid; each quarter holds one line system only:
   vertical, horizontal, diagonal left, diagonal right. Fine, even, closely spaced lines; the
   quarter's edge is made by the change of direction, not by a drawn border.
10. **Density makes tone.** Seen from a distance the closely spaced lines read as four greys of
   different value; the direction alone separates the fields. Dense, large, filling.
11. **Text cut into the ground, set in spaced capitals, one line** (the Barcelona plaque). A
   plain sans, widely letterspaced, sits flush in the paving, not on a label.

### Translation of 9–11
- 9 → The page's main figure is a square split 2×2, one quarter per instruction, each in its
  own line direction: the ball (meridians, vertical), Φ once (parallels, horizontal, near-black),
  Φ twice (diagonal, madder), P (the other diagonal, viridian). A fifth, large, superimposed
  drawing is optional; the 2×2 IS the LeWitt structure.
- 10 → Hatch densely, not as a wireframe. The flattened ball becomes a band filled with
  closely spaced lines; tone comes from density.
- 11 → Labels set in spaced capitals in a plain sans, directly on the drawing (where the
  location pieces put words), not in a sidebar.

## Session 3 (14:44): the 14 Art Institute of Chicago works (`../_refs/lewitt/`, see its INDEX.md)
Looked at all 14 (contact sheets, plus full views of #63 and *Lines of One Inch, Four
Directions, Four Colors*).

12. **The grid of all combinations, with the instruction as the last cell.** *Lines of One Inch,
    Four Directions, Four Colors* (AIC 37037): a 4×4 grid of square cells with gutters on an
    off-white sheet; four single directions, then pairs, triples, all four. The sixteenth cell
    holds the instruction, typeset in a small plain sans (Helvetica-like), loosely leaded,
    ragged right, numbered "1) Yellow / vertical 2) Black / horizontal 3) Red / diagonal, left to
    right 4) Blue / diagonal, right to left". Text is a cell of the grid, the same size as a
    drawing. Signature tiny, bottom right; edition number tiny, bottom left. Huge margins.
13. **Colour tied to direction, one to one.** Each colour has exactly one direction. Lines are
    short (one inch), fine, randomly placed, so density builds tone; superimposed cells darken.
14. **Pencil so fine the wall nearly disappears** (#63, AIC 105023): from across the room the
    drawing is four grey bands; tone is only density.
15. **Black on black, direction alone** (#821): four quarters of bands, flat vs gloss; the
    quarters differ only by direction.
16. **Location pieces** (#274): outline figures placed on a white wall, with faint construction
    lines from the edges — the location instruction left visible.
17. **Serial grids in 3D** (Modular cube, ABCD 5, Floor-Wall Grid): open white lattices, the
    system shown in full, every step of the series side by side.
18. **Words linked by coloured lines** (*All "Ands" connected with red lines / all "Thes" with
    blue*): ballpoint lines drawn over printed text; colour = which word.
19. **Washes** (#574): flat ink-wash bands, colours superimposed in combinations; matt and soft.

### What this changes
- The figure becomes a sheet in the manner of AIC 37037: cells with gutters on off-white, the
  instruction typeset as a cell. Not a 3D wireframe: LeWitt works flat. The ball is drawn in
  side section (x–z plane); since Φ does not touch x and y and is symmetric about z, the
  section shows all of it — said in the caption.
- Each layer is filled with lines in its OWN direction, colour tied to direction:
  ball = graphite / vertical; Φ once = black / horizontal; Φ twice and every gap = red /
  diagonal left to right; P = green / the line itself (it is flat: a segment, drawn exactly).
- A series row (#63 / the serial grids): δ = 1, ½, ¼, 0.06, 0, side by side; at both ends twice
  equals once exactly.
- Type: a Helvetica-like grotesque, small, loosely leaded, numbered instruction exactly in his
  format "1) Black / horizontal". Inter (OFL) — the closest OFL neo-grotesque with Greek and
  ‖ ≤ ²; ∘ falls back to Noto Sans Math (OFL). Title in the same face, not large: like the
  title line of a print. Risk: Inter is a common web face; mitigated by setting it as LeWitt
  sets Helvetica (small, loose, in the grid), never as a big UI headline.
- Ground: off-white sheet (#f5f4ef) with a wide margin, not cream paper.

### Decisions after session 3 (confirmed by the build)
- Four-square layout: CHANGED to the sheet of AIC 37037: a 4-column grid of cells with
  gutters, no borders; the big drawing takes 2×2 cells, the instruction and the readout are
  cells of the same grid, the series takes the last row. Closer to what LeWitt does than the
  four quarters of the Chicago facade.
- One line direction per layer: KEPT and made exact, colour tied to direction as in 37037:
  graphite / diagonal R→L = the ball; black / horizontal = Φ once; red / diagonal L→R = Φ
  twice; red / vertical = the error strokes (vertical because the error is along z); green /
  one line = P (flat, so a single line, drawn heavier).
- Type: (superseded: IBM Plex Sans, see PROGRESS) Inter (OFL), small, loose (line-height 1.7–1.75), numbered "1) Black / horizontal"
  exactly in his format; title in letterspaced capitals at 12 px like the title line of a
  print; claim sentence at 24 px light. Noto Sans Math (OFL) supplies ∘ (not in Inter).
- Ground: off-white sheet #f5f4ef (the lithograph paper), not cream. Wide margins (120 px).
- Inks: near-black #151515; graphite #8f8e88; red #c4372c (his "Red", slightly cooled);
  green #17735d (the family's exact ink; LeWitt's blue and yellow are left out because each
  colour may only have one meaning here).
