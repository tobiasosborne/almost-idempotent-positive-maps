/**
 * Shots 5, 6, 7, 9, 10 and 11: the figures of sheets 3, 4, 6, 7 and 8 of the page, played by their
 * own build-up parameter t on the beat grid. Thin adapters: each places the core's display lists and
 * maps frames to t; nothing is redrawn. Sheets 3 and 7 may be redrawn after a critique; their
 * adapters only call `columns`, `rowFigure`, `headFigure` and `axisFigure` and read their sizes.
 */
import type { DisplayList } from '../../../site/core/display.ts';
import type { Line, Placed, Sheet } from '../lib/sheet.ts';
import { LINE, M } from '../lib/sheet.ts';
import { beats, mix, span, turning } from '../lib/grid.ts';
import { PRESET_GENERAL, PRESET_XY, columns } from '../../../site/core/section3.ts';
import { PLATE, memberFigure, dimension } from '../../../site/core/section4.ts';
import type { Member } from '../../../site/core/section4.ts';
import { WORKED_ETA, rulerFigure } from '../../../site/core/section6.ts';
import { WIDE, axisFigure, headFigure, rowFigure } from '../../../site/core/section7.ts';
import type { SpinRow } from '../../../site/core/section7.ts';
import { proofMapFigure } from '../../../site/core/section8.ts';
import spinFamily from '../../../site/data/spin-family.json' with { type: 'json' };
import { WORDS } from '../data/words.ts';

const words = (n: number) => WORDS[n - 1].lines;
export const HEAD = 96;

const head = (k: string, s: string, y: number, ink: Line['ink'] = 'ink', second?: Line['second'], x = M.left): Line =>
  ({ key: k, text: s, x, y, size: HEAD, face: 'text', ink, second });
const line = (k: string, s: string, y: number, ink: Line['ink'] = 'ink', second?: Line['second'], x = M.left): Line =>
  ({ key: k, text: s, x, y, size: LINE, face: 'text', ink, second });

// ---- shots 5 and 6: sheet 3, ab and ba as two impressions --------------------------------------------
/**
 * The four columns (coefficients of 1, X, Y, Z) side by side. t ∈ [0, ⅓] the bars of a and b grow;
 * [⅓, ⅔] the two products land together; [⅔, 1] the pink commutator and the green Jordan bar.
 */
function jordanSheet(n: 5 | 6, f: number, pair: { a: number[]; b: number[] }): Sheet {
  const S = { BARS: [beats(1), beats(3)], PRODUCTS: [beats(4), beats(5)], LAST: [beats(6), beats(7)], W1: beats(8), W2: beats(9) };
  let t = 0;
  if (f >= S.BARS[0]) t = (1 / 3) * span(f, S.BARS[0], S.BARS[1]);
  if (f >= S.PRODUCTS[0]) t = 1 / 3 + (1 / 3) * span(f, S.PRODUCTS[0], S.PRODUCTS[1]);
  if (f >= S.LAST[0]) t = 2 / 3 + (1 / 3) * span(f, S.LAST[0], S.LAST[1]);
  const cols = columns({ a: pair.a as never, b: pair.b as never, transpose: false }, t);
  // two by two on the right, as large as the frame allows; the words on the left
  // (cropped: the columns' right margins overlap the next column's empty left, and the frame cuts
  // their unused top and bottom margins)
  const s = 1.45;
  const pitchX = 362 * s, pitchY = 352 * s;
  const x0 = 1890 - 2 * pitchX, y0 = 22 - 12 * s;
  const placed: Placed[] = f >= S.BARS[0] ? cols.map((c, i) => ({ key: `col${i}`, list: c, x: x0 + (i % 2) * pitchX, y: y0 + Math.floor(i / 2) * pitchY, s })) : [];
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
/** The members shown and their places: ℝ, ℂ, ℍ for n = 1 … 4 in rows, spin factors S2 … S7, and 𝕆3 large. */
const PLATE_LAYOUT: { m: Member; x: number; y: number; s: number }[] = (() => {
  const out: { m: Member; x: number; y: number; s: number }[] = [];
  const s = 1.35;
  PLATE.rows.filter((r) => r.id !== 'O').forEach((r, ri) => {
    let x = M.left;
    r.members.filter((m) => m.kind === 'matrix' && m.n <= 4).forEach((m) => {
      out.push({ m, x, y: 170 + ri * 262, s });
      x += memberFigure(m).width * s + 26;
    });
  });
  const O = PLATE.rows.find((r) => r.id === 'O')!.members[0];
  out.push({ m: O, x: 1250, y: 170, s: 3.6 });
  return out;
})();
const PLATE_TOTAL = PLATE_LAYOUT.reduce((a, p) => a + dimension(p.m), 0);

export function shot7(f: number): Sheet {
  // strokes are struck one at a time, member after member, from beat 1 to beat 11, the 27 of the
  // exceptional algebra last and slower (two and a half beats of the ten)
  const placed: Placed[] = [];
  const n = PLATE_LAYOUT.length;
  PLATE_LAYOUT.forEach((p, i) => {
    const last = i === n - 1;
    const a = last ? beats(8.5) : beats(1) + (beats(7.5) * i) / (n - 1);
    const b = last ? beats(11) : beats(1) + (beats(7.5) * (i + 1)) / (n - 1);
    if (f < beats(1) + (last ? beats(7.5) : 0) * 0) {
      // nothing printed before beat 1
    }
    if (f >= beats(1)) placed.push({ key: `m${i}`, list: memberFigure(p.m, span(f, a, b)), x: p.x, y: p.y, s: p.s });
  });
  const ws = words(7);
  const lines: Line[] = [];
  if (f >= beats(0.5)) lines.push(head('l1', ws[0], 112, 'green'));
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
  const map: DisplayList = proofMapFigure({ selected: null }, Math.max(t, 1e-3));
  // camera: close on the first theorem's lemmas while the ink is laid, pulling back to the whole
  // map as the green impression lands
  const z = turning(span(f, S11.INK[0], S11.GREEN[0]));
  const s = 2.0 * Math.pow(1.2 / 2.0, z);
  const x = mix(1920 - map.width * 2.0 + 120, 1920 - map.width * 1.2 - 40, z), y = mix(-40, 30, z);
  const ws = words(11);
  const lines: Line[] = [];
  if (f >= S11.W1) lines.push(head('l1', ws[0], 895, 'green', f >= S11.W2 ? { ink: 'green', eta: 0 } : undefined));
  if (f >= S11.W2) lines.push(line('l2', ws[1], 985, 'ink'));
  // the crosses: the last offset shown (the spin family's defect at n = 63) slides into register as the
  // green impression of the checked theorems lands
  const last = ROWS[ROWS.length - 1].defectHermitian.value;
  const eta = f < S11.REGISTER[0] ? last : last * (1 - turning(span(f, S11.REGISTER[0], S11.REGISTER[1])));
  return { id: 's11', shot: 11, balls: [], placed: [{ key: 'map', list: map, x, y, s }], lines, eta, key: [], slug: f >= S11.SLUG };
}
