/**
 * The cards: the title (shot 4), the poster frame (shot 8), authorship (shot 12), the end card
 * (shot 13); and the plain holding shots (5, 6, 7, 9, 10, 11) whose figures are being built as
 * sheets 2 to 8 of the page. Each is a pure function of its frame.
 */
import type { Line, Sheet } from '../lib/sheet.ts';
import { beats } from '../lib/grid.ts';
import { WORKED_DELTA, press } from '../../../site/core/press.ts';
import { SIDE_SPIN_DEFECT_NUMERATOR } from '../../../site/engine/constants.ts';
import { WORDS } from '../data/words.ts';
import { LINE_SIZE, TEXT_X } from './opening.ts';

const words = (n: number) => WORDS[n - 1].lines;
const ETA = press(WORKED_DELTA).eta;

const TITLE_SIZE = 92;

/** The title set in three short lines, as the page sets it (two words, then one, then one). */
function titleLines(text: string): string {
  const w = text.split(' ');
  return [w.slice(0, 2).join(' '), ...w.slice(2)].join('\n');
}

/**
 * The title, printed twice: in ink, then a second impression in pink, offset on the diagonal by the
 * worked example's η (the crosses' rule), so that twice is almost once on the sheet itself.
 */
function title(f: number, n: number, second: number, y: number): Line {
  return {
    key: 'title', text: titleLines(words(n)[0]), x: TEXT_X, y, size: TITLE_SIZE, face: 'title', ink: 'ink',
    second: f >= second ? { eta: ETA } : undefined,
  };
}

export const S4 = { beats: 10, INK: beats(1), SECOND: beats(3) };
export function shot4(f: number): Sheet {
  const lines = f >= S4.INK ? [title(f, 4, S4.SECOND, 400)] : [];
  return { id: 's4', shot: 4, balls: [], placed: [], lines, holders: [], eta: f >= S4.SECOND ? ETA : null };
}

/**
 * Shot 8, the poster frame: the first theorem's bound as the symbol 485 η, no number substituted
 * (at the example's η it would say nothing). Yellow under the range: where the theorem applies.
 */
export const S8 = { beats: 16, NUM: beats(1), ETA: beats(2), LINE1: beats(5), LINE2: beats(7), YELLOW: beats(8) };
export function shot8(f: number): Sheet {
  const [l1, l2] = words(8);
  const m = l1.match(/(\d+) η/);
  if (!m) throw new Error('shot 8: the first line no longer contains "<constant> η"');
  const big = 250, x = TEXT_X - 8, y = 470;
  const lines: Line[] = [];
  // the constant in ink; its η, the error term, lands one beat later in pink
  if (f >= S8.NUM) lines.push({ key: 'const', text: m[0], x, y, size: big, face: 'num', ink: 'ink', tint: { sub: 'η', ink: f >= S8.ETA ? 'pink' : null } });
  if (f >= S8.LINE1) lines.push({ key: 'l1', text: l1, x: TEXT_X, y: 640, size: LINE_SIZE, face: 'text', ink: 'ink' });
  if (f >= S8.LINE2) {
    const hl = l2.match(/η ≤ [^,]+/)?.[0];
    lines.push({ key: 'l2', text: l2, x: TEXT_X, y: 730, size: LINE_SIZE, face: 'text', ink: 'ink', highlight: f >= S8.YELLOW ? hl : undefined });
  }
  return { id: 's8', shot: 8, balls: [], placed: [], lines, holders: [], eta: null };
}

/** Shot 12: authorship, at the same size as every other line. */
export const S12 = { beats: 12, LINE1: beats(1), LINE2: beats(3) };
export function shot12(f: number): Sheet {
  const [l1, l2] = words(12);
  const lines: Line[] = [];
  if (f >= S12.LINE1) lines.push({ key: 'l1', text: l1, x: TEXT_X, y: 470, size: LINE_SIZE, face: 'text', ink: 'ink' });
  if (f >= S12.LINE2) lines.push({ key: 'l2', text: l2, x: TEXT_X, y: 560, size: LINE_SIZE, face: 'text', ink: 'ink' });
  return { id: 's12', shot: 12, balls: [], placed: [], lines, holders: [], eta: null };
}

/** Shot 13: the end card, the title printed twice again, the credit and the address. */
export const S13 = { beats: 16, INK: 0, SECOND: beats(2), LINE1: beats(5), LINE2: beats(7) };
export function shot13(f: number): Sheet {
  const [, l1, l2] = words(13);
  const lines: Line[] = [title(f, 13, S13.SECOND, 330)];
  if (f >= S13.LINE1) lines.push({ key: 'l1', text: l1, x: TEXT_X, y: 700, size: 36, face: 'text', ink: 'ink' });
  if (f >= S13.LINE2) lines.push({ key: 'l2', text: l2, x: TEXT_X, y: 756, size: 36, face: 'text', ink: 'ink' });
  return { id: 's13', shot: 13, balls: [], placed: [], lines, holders: [], eta: f >= S13.SECOND ? ETA : null };
}

// ---- holding shots ---------------------------------------------------------------------------------------
/** Which sheet of the page will supply each holding shot's figure. */
const FROM_SHEET: Record<number, number> = { 5: 3, 6: 3, 7: 4, 9: 6, 10: 7, 11: 8 };

export const HOLD = { LINE1: beats(1), LINE2: beats(3) };

/** η of the registration crosses in a holding shot, where its words state one. */
function holdEta(n: number, f: number): number | null {
  if (n === 10) {
    // the counterexample family k = 4, 5, 6 (n = 2^k − 1): the crosses step down by the proved bound 2/n
    // on the defect (side_spin), not a measured defect; they never register, since the distance stays ≥ 1/3
    const ks = [4, 5, 6], at = [beats(4), beats(6), beats(8)];
    let eta: number | null = null;
    ks.forEach((k, i) => { if (f >= at[i]) eta = SIDE_SPIN_DEFECT_NUMERATOR / (2 ** k - 1); });
    return eta;
  }
  if (n === 11) return f >= beats(2) ? 0 : null; // what Lean checked registers exactly
  return null;
}

export function holding(n: number, beatsLong: number) {
  return {
    beats: beatsLong,
    sheet(f: number): Sheet {
      const ws = words(n);
      const lines: Line[] = [];
      const green = n === 11;
      if (f >= HOLD.LINE1) lines.push({ key: 'l1', text: ws[0], x: TEXT_X, y: 740, size: LINE_SIZE, face: 'text', ink: green ? 'green' : 'ink' });
      if (ws[1] && f >= HOLD.LINE2) lines.push({ key: 'l2', text: ws[1], x: TEXT_X, y: 820, size: LINE_SIZE, face: 'text', ink: 'ink' });
      const holders = [{ x: TEXT_X, y: 150, w: 1700, h: 500, note: `placeholder · the figure of sheet ${FROM_SHEET[n]} of the page goes here (being built)` }];
      return { id: `s${n}`, shot: n, balls: [], placed: [], lines, holders, eta: holdEta(n, f) };
    },
  };
}
