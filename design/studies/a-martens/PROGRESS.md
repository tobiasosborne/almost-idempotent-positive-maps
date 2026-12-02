# Study A (Karel Martens / the press proof): progress

## v3, the chosen direction (2 Dec 2026, 15:06 to 15:13). CURRENT
The owner chose this direction: "a with fixes. indeed drop the pretend found card too
skeuomorphic". v2 is kept as `study-v2.html` and `renders/v2-w1440.png`.

What changed in v3:
1. **The card is gone.** The page is the press proof sheet. It has a sheet header (project name;
   "proof sheet 1 of 8"), a readout line of the real numbers (δ, δ², η, the range η ≤ 1/16 with
   a yellow highlight when inside, ‖Φ − P‖ = δ ≤ 4η, 485η, error on the disc 0), the colour bar
   as the key, and the slug line `main f44e62a · propext, Classical.choice, Quot.sound · 2 Dec
   2026`. The registration crosses sit at the sheet's four corners, in ink and then in pink
   offset by η.
2. **The wireframe sphere is gone.** The true-scale side view shows the ball as a flat cyan disc.
   Once is an ink outline; the error band (inside once, outside twice) is pink, which over cyan
   prints a mauve (#ab6a8c, shown in the key). P is the green line. The point is dragged in this
   view, with y = 0, which is honest because Φ ignores y.
3. **The magnified band is structured.** It is perforated on a fixed pitch: holes 0.1 apart
   across and 0.1/K apart in height, so the holes are a ruler and the caption states the pitch.
   The magnified window has a cyan hairline frame (it lies wholly inside the ball) instead of a
   cyan fill, so the pink stays bright. The six-state row uses the same perforation at ×5, and
   the η of the four states inside the range sits on yellow.
4. **Three faces:** Jost (title), Commissioner (text), Cutive Mono (numbers). Allerta Stencil has
   been removed. Noto Sans Math is a unicode-range fallback only.
5. **Wording checked against summary/summary.tex,** first theorem (lines 26–28 and 126–129):
   if ‖Φ² − Φ‖ ≤ η ≤ 1/16, the hermitian matrices almost fixed by Φ, with the product
   P(a∘b), satisfy the JB-algebra rules up to 485η, where P is an exact idempotent built from Φ
   within 4η of it. The page now says exactly this. In the example, ‖Φ − P‖ = δ, which is at
   most 4η = 4δ(1 − δ) when δ ≤ 3/4; the readout prints "≤" or ">" live. The honest sentence is
   kept: 485η = 27.35 says nothing at this η; the disc (span of 1, X, Y) is closed under a∘b, so
   the true error is 0; the bound bites only when η is far below 1/485.
6. **The layout breaks the old skeleton.** The header and readout run across the sheet. Below
   them are three columns: text, true scale, magnified. The six states run under both figures,
   and the colour bar and slug line sit at the foot.

Extracted for reuse: `site/design/tokens.css`, `site/design/fonts/` (with OFL licences) and
`site/design/GRAMMAR.md` (the rules). The study page loads the local copy `tokens.css`, which is
identical to the site copy.

Renders: `renders/final-w1440.png`, `renders/final-w390.png`, `renders/final-w390-full.png` and
`renders/film-1920.png`. The film frame is the same sheet at 1920: readout, title, the band at
×5 as one large perforated form, and the ball to scale below the title.

### Still weak (v3)
- The text column runs to three paragraphs at 1440. The last one is set small; it could move into
  the readout as a footnote.
- In the true-scale view the once, twice and exact rings of the point overlap. That is true to
  the numbers, but it reads as a blob.
- The film frame leaves some empty paper at the lower left. In the film, the ball would be drawn
  there before the band appears.
- The δ readout in prose uses Cutive Mono inline, which spaces wide inside sentences.
- `site/design/tokens.css` has no dark mode. The sheet is paper by definition, so this may stay.

---

# Study A (Karel Martens / the press proof): progress

## State after session 3 (rebuild, 2 Dec 2026, 14:46 to about 15:15)
- Looked at the 31 collected reference images: the contact sheet, plus web-01, web-06, web-13,
  web-19, web-24 and web-25 at full size. GRAMMAR.md has been rewritten from them (ten traits,
  each with its translation).
- `study.html` is rebuilt in its own voice (below). Renders: `renders/final-w1440.png`,
  `renders/final-w390.png` (first screen) and `renders/final-w390-full.png` (phone, the card).
- Film still: see the end of this file.

## Decisions and reasons
**Ground.** The page is a cool off-white (#efeee9), the table the card lies on, as in the
*Small Prints* pages and the postcard photographs. The demo is printed on a found **ledger
card** (#f5efdb, warm and yellowed) with faint printed rules in a grey-blue form ink (#93a3b5).
The ink is the card's own printing, not data. The card's printed header columns hold the real
numbers as typed entries: kaart no., δ, δ², η, the range η ≤ 1/16, the bound 485η, and the
defect of the disc. This follows the "expo kaart" print (web-01), whose typed entries stay
legible under the ink.

**Inks.** Five hues, one meaning each, all printed with multiply:
- **near-black #1c1b1a**: Φ applied once, and all text.
- **cyan #3fb2dc**: the ball before the map (the input). This is his process cyan.
- **pink #ec4a7b**: the second application Φ², and every error (the band where once and twice
  disagree, η, the second impression of each registration cross). This is his warm pink. Pink
  text uses a darkened tint, #b5214f, to keep the contrast up.
- **green #2aa65a**: exact (P, the disc, the line z = 0, "0, exact"). This is his grass green,
  in place of the family's verdigris. Text uses #17713b.
- **yellow #f6d21a**: where the theorem applies (η ≤ 1/16): the yellow under the δ strip, which
  shows through its perforations, and the highlight on "inside".

Overlaps mean something. Green over cyan gives teal: the disc lies inside the ball. Pink appears
only where once and twice disagree. The pairs follow his cards: pink and green (web-19), cyan
and black (the TT card), yellow alone.

**Type.** Every face is OFL and stored in `fonts/`, with its licence in `fonts/licenses/`.
- **Jost**, weight 560, caps, letterspaced 0.13em: the title, after the OASE #81 cover (a
  geometric sans in bold, letterspaced caps). Its size is held at 46 px, and it is not broken
  into syllables, because of the vetoes on clunky display type and on a huge name.
- **Commissioner**: prose and the card's small bold printed headings. A plain grotesque, like
  the small text blocks on the OASE covers and the headings on the found forms. It covers Greek
  (Φ η δ).
- **Cutive Mono**: the typed entries on the card. Typewriter, as on his ledger cards. Its
  entries are digits and Latin only.
- **Allerta Stencil**: η, knocked out of a pink block in paper colour, after the stencil
  numerals of the numerals print (web-24).
- **Noto Sans Math**: a fallback restricted to ‖ ∘ − ≤ Φ δ η, because Commissioner lacks ‖
  and ∘.
- Coverage was checked with fc-query: Commissioner has Φ η δ ² ≤ −, and Noto Sans Math has
  ‖ ∘ ≤ −.

**Forms.** The δ control is a perforated (Meccano) strip with a hole every 0.05, an ink ring for
δ, and yellow under the strip where δ(1−δ) ≤ 1/16, that is δ ≤ 0.067 or δ ≥ 0.933. A native
range input sits transparent on top, for the keyboard and screen readers. The point and its
images are rings with a paper hole, one per ink. The registration crosses are kept: an ink cross
at each corner of the card, and a pink one offset by η × 140 px.

**Magnified band.** A side view with heights stretched ×K, where K is chosen from 1, 2, 5, 10,
20, … so that the lens fits; at δ = 0.06, K = 10. The factor is stated in the figure title, and
a 0.01-of-height scale bar is printed. The gap at the pole is drawn as a bracket labelled η,
because δ − δ² = η exactly.

**Bound statement (corrected).** "That is at most 1/16, so the first theorem applies … The disc
(the span of 1, X, Y) is an exact Jordan algebra; its defect is 0. The theorem's bound, 485η =
27.35, says nothing here. It bites only when η is far below 1/485."

**Series (added last).** Under the card is a row of six small cards, after his postcard grids:
the band seen from the side at δ = 0.02, 0.04, 0.06, 0.067 (where η = 1/16 exactly), 0.08 and
0.10, all at the same ×5 stretch so they compare. Yellow is under η on the four inside the
range. Pressing one sets δ; the current one is outlined in ink. On a phone they wrap three to a
row.

## Weak points and next steps
1. The pink band in the side view is a large flat field. It reads clearly, but it is the loudest
   thing on the page. One could try a lighter tint, or print it in his perforated manner.
2. Fixed: the series fills the space below the card, and the page is now 911 px tall at 1440.
   The bound paragraph in the left column is still the longest text block.
3. The title is plain. The idea of printing "once" a second time, offset by η, was tried and
   dropped: it read as a drop shadow.
4. On a phone the SVG labels are about 12 px. They are legible, but the figures have spare
   vertical room.
5. Not yet checked against `summary/summary.tex`: the phrase "the first theorem" and whether the
   bound 485η is on the Jordan defect as stated. Confirm before showing.
6. Film still: DONE. `film-still.html` renders to `renders/film-1920.png` (1920×1080) with
   headless Chromium (`--window-size=1920,1080 --screenshot`), because perceive.py captures only
   900 px of height. It is the title moment: the whole frame is one ledger card. The header
   columns are typed; the title is in Jost caps; the side view of the band is the large form, at
   heights ×5. The key and slug line are on the card, and the four registration crosses are each
   printed twice, offset by η.
7. Also rendered: `renders/state-delta-0.5-w1440.png`, the page at δ = 0.5 (outside the range).
   There the band is visible in the main ball view, the registration crosses are visibly
   misregistered, and the yellow "inside" highlight is gone.
