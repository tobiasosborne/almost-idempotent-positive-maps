/**
 * Shots 5, 6, 7, 9, 10 and 11: the figures of sheets 3, 4, 6, 7 and 8 of the page, played by their
 * own build-up parameter t on the beat grid. Thin adapters: each places the core's display lists and
 * maps frames to t; nothing is redrawn. Sheets 3 and 7 may be redrawn after a critique; their
 * adapters only call `matrixFigure`, `rowFigure`, `headFigure` and `axisFigure` and read their sizes.
 */
import type { DisplayList } from '../../../site/core/display.ts';
import type { Line, Placed, Sheet } from '../lib/sheet.ts';
import { LINE, M } from '../lib/sheet.ts';
import { beats, falling, mix, span, turning } from '../lib/grid.ts';
import { PRESET_GENERAL, PRESET_XY, matrixFigure } from '../../../site/core/section3.ts';
import { PLATE, memberFigure, dimension } from '../../../site/core/section4.ts';
import type { Member } from '../../../site/core/section4.ts';
import { WORKED_ETA, rulerFigure } from '../../../site/core/section6.ts';
import { WIDE, axisFigure, headFigure, rowFigure } from '../../../site/core/section7.ts';
import type { SpinRow } from '../../../site/core/section7.ts';
import { THEOREMS, proofMapFigure } from '../../../site/core/section8.ts';
import spinFamily from '../../../site/data/spin-family.json' with { type: 'json' };
import { PLATE_WORDS, WORDS } from '../data/words.ts';

const words = (n: number) => WORDS[n - 1].lines;
export const HEAD = 96;

const head = (k: string, s: string, y: number, ink: Line['ink'] = 'ink', second?: Line['second'], x = M.left): Line =>
  ({ key: k, text: s, x, y, size: HEAD, face: 'text', ink, second });
const line = (k: string, s: string, y: number, ink: Line['ink'] = 'ink', second?: Line['second'], x = M.left): Line =>
  ({ key: k, text: s, x, y, size: LINE, face: 'text', ink, second });

// ---- shots 5 and 6: sheet 3, ab and ba as two impressions --------------------------------------------
/**
 * The matrix figure of sheet 3: ab and ba printed over each other, cell by cell. Core t: [0, ½] the
 * near-black impression ab alone; [½, 1] the pink impression slides from ab to ba (every
 * intermediate print a true matrix); green (a∘b, where they agree) from t = 0.9.
 */
function jordanSheet(n: 5 | 6, f: number, pair: { a: [number, number]; b: [number, number] }): Sheet {
  const S = { INK: [beats(1), beats(2)], SLIDE: [beats(3), beats(6)], GREEN: beats(7), W1: beats(8), W2: beats(9) };
  let t = 0.5 * falling(span(f, S.INK[0], S.INK[1]));
  if (f >= S.SLIDE[0]) t = 0.5 + 0.39 * turning(span(f, S.SLIDE[0], S.SLIDE[1]));
  if (f >= S.GREEN) t = 1;
  const list = matrixFigure({ a: pair.a, b: pair.b, transpose: false }, Math.max(t, 1e-3));
  // as large as the frame allows, on the right; the words on the left
  const s = 1000 / list.height;
  const placed: Placed[] = f >= S.INK[0] ? [{ key: 'matrix', list, x: 1880 - list.width * s, y: 40, s }] : [];
  const ws = words(n);
  const lines: Line[] = [];
  // a long formula breaks after its equals sign
  const l1 = ws[0].length > 12 ? ws[0].replace(' = ', ' =\n') : ws[0];
  if (f >= S.W1) lines.push(head('l1', l1, 470, 'ink', n === 6 && f >= S.W2 ? { ink: 'green', eta: 0 } : undefined));
  if (ws[1] && f >= S.W2) lines.push(line('l2', ws[1], 580, 'ink'));
  return { id: `s${n}`, shot: n, balls: [], placed, lines, eta: null, key: [] };
}
export const shot5 = (f: number) => jordanSheet(5, f, PRESET_XY);
export const shot6 = (f: number) => jordanSheet(6, f, PRESET_GENERAL);

// ---- shot 7: sheet 4, the plate ---------------------------------------------------------------------
/**
 * The members shown and their places: hermitian matrices with real, complex and quaternion entries
 * for n = 1 … 4, spin factors for m = 2 … 9, each row named in the page's words; the exceptional
 * algebra (octonions, n = 3) large on the right.
 */
type PlateItem = { m: Member; x: number; y: number; s: number; row: string };
const PLATE_S = 1.1, ROW_Y = { R: 86, C: 328, H: 570, spin: 812 } as const;
const PLATE_LAYOUT: PlateItem[] = (() => {
  const out: PlateItem[] = [];
  const row = (id: keyof typeof ROW_Y, members: Member[]) => {
    let x = M.left;
    for (const m of members) { out.push({ m, x, y: ROW_Y[id], s: PLATE_S, row: id }); x += memberFigure(m).width * PLATE_S + 26; }
  };
  for (const r of PLATE.rows) if (r.id !== 'O') row(r.id as 'R' | 'C' | 'H', r.members.filter((m) => m.kind === 'matrix' && m.n <= 4));
  row('spin', PLATE.spin.filter((m) => m.kind === 'spin' && m.m <= 9));
  out.push({ m: PLATE.rows.find((r) => r.id === 'O')!.members[0], x: 1250, y: 100, s: 3.6, row: 'O' });
  return out;
})();
const PLATE_TOTAL = PLATE_LAYOUT.reduce((a, p) => a + dimension(p.m), 0);

export function shot7(f: number): Sheet {
  // strokes are struck member after member from beat 1, the 27 of the exceptional algebra last and
  // slower (beats 8.5 to 11); each row's name lands with its first member
  const placed: Placed[] = [];
  const lines: Line[] = [];
  const n = PLATE_LAYOUT.length;
  const named = new Set<string>();
  PLATE_LAYOUT.forEach((p, i) => {
    const last = i === n - 1;
    const a = last ? beats(8.5) : beats(1) + (beats(7.5) * i) / (n - 1);
    const b = last ? beats(11) : beats(1) + (beats(7.5) * (i + 1)) / (n - 1);
    if (f >= Math.max(a, beats(1))) {
      placed.push({ key: `m${i}`, list: memberFigure(p.m, span(f, a, b)), x: p.x, y: p.y, s: p.s });
      if (!named.has(p.row)) {
        named.add(p.row);
        const text = p.row === 'O' ? `${PLATE_WORDS.O} · ${PLATE_WORDS.exceptional}` : PLATE_WORDS[p.row as 'R' | 'C' | 'H' | 'spin'];
        lines.push({ key: `row-${p.row}`, text, x: p.x, y: p.y - 18, size: 34, face: 'text', ink: 'ink' });
      }
    }
  });
  const ws = words(7);
  if (f >= beats(11)) lines.push(line('l2', ws[1], 1010, 'ink'));
  return { id: 's7', shot: 7, balls: [], placed, lines, eta: null, key: [] };
}
export { PLATE_TOTAL };

// ---- shot 9: sheet 6, the ruler of 1,111 decades ----------------------------------------------------
/**
 * The tape is laid row by row (core t ∈ [0, 0.8]) while the camera, starting close on 485 at the
 * top left, pulls back to show all 1,111 holes; the theorems' ranges in yellow from t = 0.8. The
 * reader's ring and the pink bounds (t ≥ 0.9) are not printed: they would show the worked example's
 * η, and the bounds at that η, which the film never puts into a bound.
 */
export const S9 = { beats: 18, LAY: [beats(1), beats(12)], YELLOW: beats(13), W1: beats(14), W2: beats(15), W3: beats(16.5) };
export function shot9(f: number): Sheet {
  const t = f < S9.LAY[0] ? 0.001 : f < S9.YELLOW ? 0.8 * span(f, S9.LAY[0], S9.LAY[1]) : 0.86;
  const list = rulerFigure(WORKED_ETA, 100, t);
  // camera: scale from 3.4 to 1.3 (exponentially, so the pull-back keeps one speed), anchored on
  // the top-left of the tape at first and on the whole ruler at the end
  const z = turning(span(f, S9.LAY[0], S9.LAY[1] + beats(1)));
  const END = 1.0;
  const s = 3.4 * Math.pow(END / 3.4, z);
  const x = mix(M.left - 94 * 3.4 + 150, M.left, z), y = mix(150 - 58 * 3.4 + 40, 50, z);
  const ws = words(9);
  const lines: Line[] = [];
  const below = 50 + list.height * END;
  if (f >= S9.W1) lines.push(head('l1', ws[0], 420, 'ink', undefined, M.left + list.width * END + 60));
  if (f >= S9.W2) lines.push(line('l2', ws[1], below + 100, 'ink'));
  if (f >= S9.W3) lines.push(line('l3', ws[2].replace(' errors ', ' errors\n'), below + 100 + LINE * 1.25, 'ink'));
  return { id: 's9', shot: 9, balls: [], placed: [{ key: 'ruler', list, x, y, s }], lines, eta: null, key: [] };
}

// ---- shot 10: sheet 7, the spin family -------------------------------------------------------------
const ROWS = (spinFamily as { spin: SpinRow[] }).spin;
const THIRD = ROWS[0].distanceBound.value;
export const S10 = { beats: 16, ROW: [beats(1), beats(4), beats(7)], ROWLEN: beats(3), W1: beats(10.5), W2: beats(12) };
export function shot10(f: number): Sheet {
  const headList = headFigure(WIDE, THIRD, { label: '' });
  const H = headList.height + ROWS.reduce((a, r) => a + rowFigure(r, WIDE, 1).height + 6, 6) + axisFigure(WIDE, THIRD).height;
  // cropped on the left: the figure's words are not printed, so its empty left margin is cut
  const LEFT = 110;
  const s = Math.min((1860 - 60) / (WIDE.width - LEFT), 760 / H);
  const x = 60 - LEFT * s;
  const placed: Placed[] = [];
  let y = 60 + (760 - H * s) / 2;
  placed.push({ key: 'head', list: headList, x, y, s });
  y += headList.height * s + 6;
  let eta: number | null = null;
  ROWS.forEach((r, i) => {
    const a = S10.ROW[i];
    if (f >= a) {
      const t = span(f, a, a + S10.ROWLEN);
      placed.push({ key: `row${r.k}`, list: rowFigure(r, WIDE, Math.max(t, 1e-3)), x, y, s });
      // the crosses step by the offset the row's pink prints: the exact defect on hermitian inputs
      if (t >= 0.8) eta = r.defectHermitian.value;
    }
    y += rowFigure(r, WIDE, 1).height * s + 6;
  });
  placed.push({ key: 'axis', list: axisFigure(WIDE, THIRD), x, y, s });
  const ws = words(10);
  const lines: Line[] = [];
  if (f >= S10.W1) lines.push(head('l1', ws[0], 905, 'ink'));
  if (f >= S10.W2) lines.push(line('l2', ws[1], 1000, 'green'));
  return { id: 's10', shot: 10, balls: [], placed, lines, eta, key: [] };
}

// ---- shot 11: sheet 8, the proof map ----------------------------------------------------------------
/** The proof map: t ∈ [0, 0.6] prints the ink layer by layer; t ∈ [0.6, 1] lands the green impression. */
export const S11 = { beats: 14, INK: [beats(0.5), beats(6)], GREEN: [beats(6), beats(9)], REGISTER: [beats(6), beats(7)], W1: beats(9), W2: beats(10), SLUG: beats(11) };
export function shot11(f: number): Sheet {
  const t = f < S11.GREEN[0] ? 0.6 * span(f, S11.INK[0], S11.INK[1]) : 0.6 + 0.4 * span(f, S11.GREEN[0], S11.GREEN[1]);
  const full: DisplayList = proofMapFigure({ selected: null }, Math.max(t, 1e-3));
  // the lemma layer is texture: its labels (about 10 px on the frame) are left out; the eight
  // theorems stated in Lean keep their names, set at a size that can be read
  const NAMES = new Set(THEOREMS.map((th) => th.name.replace(/^AlmostIdempotent\./, '')));
  const names = full.items.filter((it): it is Extract<typeof it, { kind: 'label' }> => it.kind === 'label' && it.face === 'text' && NAMES.has(it.text));
  const map: DisplayList = { ...full, items: full.items.filter((it) => it.kind !== 'label') };
  // camera: close (the map's full width) and travelling down the bands while the ink is laid,
  // then pulling back to the whole map, top right, as the green impression lands
  const CLOSE = 1880 / map.width, FAR = 780 / map.height;
  const pan = turning(span(f, S11.INK[0], S11.INK[1]));
  const z = turning(span(f, S11.GREEN[0], S11.GREEN[1]));
  const s = CLOSE * Math.pow(FAR / CLOSE, z);
  // (at the end the names need about 320 px right of the squares' column)
  const x = mix(20, 1890 - 330 - 1062.5 * FAR, z);
  const y = mix(mix(10, 1070 - map.height * CLOSE, pan), 30, z);
  const ws = words(11);
  const lines: Line[] = [];
  for (const it of names) lines.push({ key: `thm-${it.text}`, text: it.text, x: x + it.x * s + 4, y: y + it.y * s + 4, size: 26, face: 'text', ink: 'ink' });
  if (f >= S11.W1) lines.push(head('l1', ws[0], 895, 'green', f >= S11.W2 ? { ink: 'green', eta: 0 } : undefined));
  if (f >= S11.W2) lines.push(line('l2', ws[1], 985, 'ink'));
  // the crosses: the last offset shown (the spin family's defect at n = 63) slides into register as the
  // green impression of the checked theorems lands
  const last = ROWS[ROWS.length - 1].defectHermitian.value;
  const eta = f < S11.REGISTER[0] ? last : last * (1 - turning(span(f, S11.REGISTER[0], S11.REGISTER[1])));
  return { id: 's11', shot: 11, balls: [], placed: [{ key: 'map', list: map, x, y, s }], lines, eta, key: [], slug: f >= S11.SLUG };
}
