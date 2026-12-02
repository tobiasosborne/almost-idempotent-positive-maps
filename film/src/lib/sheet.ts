/**
 * What one frame of the film prints: a sheet. Plain data, a pure function of the frame, read by the
 * picture (src/Film.tsx, through render.ts and the ball slot) and by the score (tools/score.ts).
 *
 * The furniture of the proof sheet is laid out in the page's own units (a 1280 × 720 sheet scaled
 * 1.5 times onto the 1920 × 1080 frame), so the registration crosses, labels and the colour bar
 * have the page's proportions: one sheet unit = 1 CSS px on the page.
 */
import type { DisplayList, Item, TextInk } from '../../../site/core/display.ts';
import { rect } from '../../../site/core/display.ts';
import { REG_SCALE } from '../../../site/core/svg.ts';
import type { KeyId } from '../../../site/core/furniture.ts';
import type { BallSlot } from './ball.ts';
import { SHEET_NAME, KEY_TEXT } from '../data/words.ts';
import { SLUG } from '../data/slug.ts';

/** Scale of the furniture: sheet units to frame pixels. */
export const FURN = 1.5;

/** A line of words: printed in one frame, as a stamp. */
export type Line = {
  key: string;
  text: string;
  x: number;
  y: number;
  /** Size in frame pixels. */
  size: number;
  face: 'text' | 'num' | 'title';
  ink: TextInk;
  anchor?: 'start' | 'middle' | 'end';
  /**
   * A second impression of the same words in pink, offset on the diagonal by η × REG_SCALE sheet
   * units (the registration crosses' rule), printed when present.
   */
  second?: { eta: number };
  /**
   * A part of the words printed over yellow: the value lies in the theorem's range (grammar: yellow
   * under ink). The yellow is a flat form fitted to the set words by the picture (Film.tsx).
   */
  highlight?: string;
  /** A part of the words in another text ink; ink null keeps its place on the line but does not print it yet. */
  tint?: { sub: string; ink: TextInk | null };
};

/** A core display list placed on the frame. */
export type Placed = { key: string; list: DisplayList; x: number; y: number; s: number; reveal?: number };

/** A plain holding frame where a figure will go (furniture: carries no data). */
export type Holder = { x: number; y: number; w: number; h: number; note: string };

export type Sheet = {
  /** The physical sheet: a new id is a new sheet (a cut). */
  id: string;
  shot: number;
  balls: BallSlot[];
  placed: Placed[];
  lines: Line[];
  holders: Holder[];
  /**
   * η of what is on screen: the second (pink) impression of the registration crosses is offset by
   * η × REG_SCALE sheet units. null: nothing to measure yet, only the ink impression is printed.
   */
  eta: number | null;
};

export const SHOTS_TOTAL = 13;

/** Positions of the four registration crosses, in sheet units. */
export const CROSSES: [number, number][] = [[37, 37], [1243, 37], [37, 683], [1243, 683]];

/** The offset of a second impression, in frame pixels, for a given η (per axis). */
export function offsetPx(eta: number): number {
  return (eta * REG_SCALE * FURN) / Math.SQRT2;
}

// ---- the key ------------------------------------------------------------------------------------------
const NAME_TO_ID: Record<string, KeyId> = {
  'near-black': 'ink', pink: 'pink', green: 'green', cyan: 'cyan', 'pink over cyan': 'pink-over-cyan', yellow: 'yellow',
};

/** The key's entries in the page's order, each with its one meaning, from 01-twice.md's Key. */
export const KEY: { id: KeyId; meaning: string }[] = KEY_TEXT.split('; ').flatMap((part) => {
  const i = part.indexOf(', ');
  const id = NAME_TO_ID[part.slice(0, i)];
  if (!id) return [];
  const rest = part.slice(i + 2);
  const j = rest.indexOf(', ');
  return [{ id, meaning: j < 0 ? rest : rest.slice(0, j) }];
});

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const day = (iso: string) => { const [y, m, d] = iso.split('-').map(Number); return `${d} ${MONTHS[m - 1]} ${y}`; };

/** The slug line: commit · axioms of the Lean check · date of the check. */
export const SLUG_TEXT = `${SLUG.branch} ${SLUG.commit} · ${SLUG.axioms.join(', ')} · checked ${day(SLUG.checked)}`;

/**
 * The furniture as a core display list in sheet units (1280 × 720): the registration crosses, the
 * header, the colour bar with the entries printed so far, the slug line.
 */
export function furniture(sheet: Sheet, key: Set<KeyId>): DisplayList {
  const items: Item[] = [];
  for (const [x, y] of CROSSES) items.push({ kind: 'regcross', x, y, eta: sheet.eta });
  const L = 73, R = 1207;
  const label = (x: number, y: number, text: string, ink: TextInk = 'ink', anchor: 'start' | 'end' = 'start'): Item =>
    ({ kind: 'label', x, y, text, ink, anchor, face: 'text', size: 'label' });
  items.push(label(L, 55, SHEET_NAME));
  items.push(label(R, 55, `shot ${sheet.shot} of ${SHOTS_TOTAL}`, 'ink', 'end'));
  items.push({ kind: 'outline', ink: 'ink', weight: 0.5, role: 'rule', paths: [rect(L, 62, R - L, 0)] });
  // colour bar: fixed slots, an entry printed from the frame its ink first prints in the film
  items.push({ kind: 'outline', ink: 'ink', weight: 0.5, role: 'rule', paths: [rect(L, 598, R - L, 0)] });
  let x = L;
  for (const e of KEY) {
    if (key.has(e.id)) {
      const sw = (ink: 'ink' | 'pink' | 'green' | 'cyan' | 'yellow', cov: 'a-cyan' | 'a-pink' | number): Item =>
        ({ kind: 'form', ink, coverage: cov, role: 'key', paths: [rect(x, 607, 16, 8)] });
      if (e.id === 'pink-over-cyan') { items.push(sw('cyan', 'a-cyan')); items.push(sw('pink', 'a-pink')); }
      else if (e.id === 'cyan') items.push(sw('cyan', 'a-cyan'));
      else if (e.id === 'pink') items.push(sw('pink', 'a-pink'));
      else items.push(sw(e.id, 1));
      items.push(label(x + 22, 615, e.meaning));
    }
    x += 22 + e.meaning.length * 6.3 + 26;
  }
  items.push(label(L, 640, SLUG_TEXT, 'muted'));
  return { width: 1280, height: 720, items, alt: 'sheet furniture' };
}
