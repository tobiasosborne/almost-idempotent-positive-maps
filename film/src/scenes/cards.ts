/**
 * The cards: the title (shot 4), the poster frame (shot 8), authorship (shot 12), the end card
 * (shot 13). Each is a pure function of its frame. Words land in ink on a beat; their second
 * impression lands a beat later (pink, offset by η, where the thing has a defect).
 */
import type { KeyLine, Line, Sheet } from '../lib/sheet.ts';
import { LINE, M, TITLE, key } from '../lib/sheet.ts';
import { beats } from '../lib/grid.ts';
import { WORKED_DELTA, press } from '../../../site/core/press.ts';
import { WORDS } from '../data/words.ts';

const words = (n: number) => WORDS[n - 1].lines;
const ETA = press(WORKED_DELTA).eta;

/** The title in three short lines, as the page sets it (two words, then one, then one). */
function titleLines(text: string): string {
  const w = text.split(' ');
  return [w.slice(0, 2).join(' '), ...w.slice(2)].join('\n');
}

/**
 * The title, printed twice: in ink, then a pink hairline impression offset by the worked
 * example's η (the crosses' rule), so the title is itself twice almost once.
 */
function title(f: number, n: number, second: number, y: number, size = TITLE): Line {
  return {
    key: 'title', text: titleLines(words(n)[0]), x: M.left, y, size, face: 'title', ink: 'ink',
    second: f >= second ? { ink: 'pink', eta: ETA } : undefined,
  };
}

export const S4 = { beats: 10, INK: beats(1), SECOND: beats(3) };
export function shot4(f: number): Sheet {
  const lines = f >= S4.INK ? [title(f, 4, S4.SECOND, 400)] : [];
  return { id: 's4', shot: 4, balls: [], placed: [], lines, eta: f >= S4.SECOND ? ETA : null, key: [] };
}

/**
 * Shot 8, the poster frame: the first theorem's bound as the symbol 485 η, no number substituted
 * (at the example's η it would say nothing). The constant lands in ink; its η, the error term, a beat
 * later in pink. Yellow under the range: where the theorem applies.
 */
export const S8 = { beats: 16, NUM: beats(1), ETA: beats(2), LINE1: beats(5), LINE2: beats(7), YELLOW: beats(8) };
export function shot8(f: number): Sheet {
  const [l1, l2] = words(8);
  const m = l1.match(/(\d+) η/);
  if (!m) throw new Error('shot 8: the first line no longer contains "<constant> η"');
  const lines: Line[] = [];
  if (f >= S8.NUM) lines.push({ key: 'const', text: m[0], x: M.left - 18, y: 600, size: 590, face: 'text', ink: 'ink', weight: 300, tint: { sub: 'η', ink: f >= S8.ETA ? 'pink' : null } });
  if (f >= S8.LINE1) lines.push({ key: 'l1', text: l1, x: M.left, y: 790, size: LINE, face: 'text', ink: 'ink' });
  if (f >= S8.LINE2) {
    const hl = l2.match(/η ≤ [^,]+/)?.[0];
    lines.push({ key: 'l2', text: l2, x: M.left, y: 880, size: LINE, face: 'text', ink: 'ink', highlight: f >= S8.YELLOW ? hl : undefined });
  }
  const keyl: KeyLine[] = [];
  return { id: 's8', shot: 8, balls: [], placed: [], lines, eta: null, key: keyl };
}

/** Wrap words into lines of at most `chars` characters (the text face averages about half an em). */
export function wrap(s: string, chars: number): string {
  const out: string[] = [];
  let cur = '';
  for (const w of s.split(' ')) {
    if (cur && (cur + ' ' + w).length > chars) { out.push(cur); cur = w; } else cur = cur ? cur + ' ' + w : w;
  }
  if (cur) out.push(cur);
  return out.join('\n');
}

/** Shot 12: authorship, at the size of every other line. */
export const S12 = { beats: 12, LINE1: beats(1), LINE2: beats(4) };
export function shot12(f: number): Sheet {
  const [l1, l2] = words(12);
  const lines: Line[] = [];
  const w1 = wrap(l1, 44);
  if (f >= S12.LINE1) lines.push({ key: 'l1', text: w1, x: M.left, y: 360, size: LINE, face: 'text', ink: 'ink' });
  const y2 = 360 + (w1.split('\n').length) * LINE * 1.12 + 60;
  if (f >= S12.LINE2) lines.push({ key: 'l2', text: wrap(l2, 44), x: M.left, y: y2, size: LINE, face: 'text', ink: 'ink' });
  return { id: 's12', shot: 12, balls: [], placed: [], lines, eta: null, key: [] };
}

/** Shot 13: the end card, the title printed twice again, the credit, the address and the slug. */
export const S13 = { beats: 14, INK: 0, SECOND: beats(2), LINE1: beats(5), LINE2: beats(6) };
export function shot13(f: number): Sheet {
  const [, l1, l2] = words(13);
  const lines: Line[] = [title(f, 13, S13.SECOND, 300, 130)];
  if (f >= S13.LINE1) lines.push({ key: 'l1', text: l1, x: M.left, y: 720, size: 48, face: 'text', ink: 'ink' });
  if (f >= S13.LINE2) lines.push({ key: 'l2', text: l2, x: M.left, y: 790, size: 48, face: 'text', ink: 'ink' });
  return { id: 's13', shot: 13, balls: [], placed: [], lines, eta: f >= S13.SECOND ? ETA : null, key: [], slug: f >= S13.LINE2 };
}
