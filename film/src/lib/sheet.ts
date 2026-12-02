/**
 * What one frame of the film prints: a sheet. Plain data, a pure function of the frame, read by the
 * picture (src/Film.tsx, through render.ts and the ball slot) and by the score (tools/score.ts).
 *
 * The rule the film teaches without words: everything is printed twice. The first impression lands
 * on a beat in ink; the second lands a beat later, in pink and offset by the defect of the thing
 * shown, or in green and dead on where the thing is exact (a green hairline exactly on the ink
 * shows as an even rim, so exactness stays visible).
 */
import type { DisplayList, Item, TextInk } from '../../../site/core/display.ts';
import { REG_SCALE } from '../../../site/core/svg.ts';
import type { BallSlot } from './ball.ts';
import { CROSS_TEXT, KEY_TEXT } from '../data/words.ts';
import { SLUG } from '../data/slug.ts';

/** The second impression of a mark: pink offset by η, or green in register (η = 0). */
export type Second = { ink: 'pink' | 'green'; eta: number };

/** A line of words, stamped in one frame on a beat. */
export type Line = {
  key: string;
  text: string;
  x: number;
  y: number;
  /** Size in frame pixels. */
  size: number;
  face: 'text' | 'title';
  ink: TextInk;
  anchor?: 'start' | 'middle' | 'end';
  weight?: number;
  second?: Second;
  /** A part of the words printed over yellow (grammar: yellow under ink = inside the theorem's range). */
  highlight?: string;
  /** A part of the words in another ink; ink null keeps its place but does not print it yet. */
  tint?: { sub: string; ink: TextInk | null };
};

/** A core display list placed on the frame (x, y: top-left; s: scale of sheet units). */
export type Placed = { key: string; list: DisplayList; x: number; y: number; s: number; second?: Second };

/** A key line, set where an ink first appears: a swatch and the ink's one meaning. */
export type KeyLine = { id: KeyId2; text: string };
export type KeyId2 = 'ink' | 'pink' | 'green' | 'cyan' | 'yellow' | 'pink-over-cyan' | 'crosses';

export type Sheet = {
  id: string;
  shot: number;
  balls: BallSlot[];
  placed: Placed[];
  lines: Line[];
  /** η of the registration crosses' second impression; null: only the ink impression is printed. */
  eta: number | null;
  key: KeyLine[];
  /** Print the slug line (commit, axioms, date of the check) at a legible size. */
  slug?: boolean;
};

/** Crosses at the corners of the frame (frame pixels), and their scale. */
export const CROSSES: [number, number][] = [[46, 46], [1874, 46], [46, 1034], [1874, 1034]];
export const CROSS_SCALE = 2.6;

/** The offset of a second impression, in frame pixels per axis, for a given η (the crosses' rule). */
export function offsetPx(eta: number): number {
  return (eta * REG_SCALE * CROSS_SCALE) / Math.SQRT2;
}

/** The registration crosses as a core display list in units of CROSS_SCALE frame pixels. */
export function crosses(eta: number | null): DisplayList {
  const items: Item[] = CROSSES.map(([x, y]) => ({ kind: 'regcross', x: x / CROSS_SCALE, y: y / CROSS_SCALE, eta }));
  return { width: 1920 / CROSS_SCALE, height: 1080 / CROSS_SCALE, items, alt: 'registration crosses' };
}

// ---- the key, from the Key paragraph of site/content/01-twice.md ----------------------------------------
const NAME_TO_ID: Record<string, KeyId2> = {
  'near-black': 'ink', pink: 'pink', green: 'green', cyan: 'cyan', 'pink over cyan': 'pink-over-cyan', yellow: 'yellow',
};
/** Each entry: the ink and its meaning, as the page's key states it. */
export const KEY: Record<string, string> = Object.fromEntries(KEY_TEXT.split('; ').flatMap((part) => {
  const i = part.indexOf(', ');
  const id = NAME_TO_ID[part.slice(0, i)];
  if (!id) return [];
  let rest = part.slice(i + 2).replace(/\.$/, "");
  const cut = rest.indexOf(', a hairline');
  if (cut > 0) rest = rest.slice(0, cut);
  return [[id, rest]];
}).concat([['crosses', CROSS_TEXT]]));
export const key = (id: KeyId2): KeyLine => {
  if (!KEY[id]) throw new Error(`the page's key has no entry for ${id}`);
  return { id, text: KEY[id] };
};

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const day = (iso: string) => { const [y, m, d] = iso.split('-').map(Number); return `${d} ${MONTHS[m - 1]} ${y}`; };

/** The slug line, word for word as the page prints it (site/web/src/lib/components/Slug.svelte). */
export const SLUG_TEXT = `built from ${SLUG.commit} · Lean check recorded ${day(SLUG.checked)}, ${SLUG.checkedAt} · ${SLUG.axioms.join(', ')}`;

/** Frame layout. */
export const M = { left: 128, right: 1792, top: 120, bottom: 960 };
/** One size for every line of words that carries a claim (beat 12 is set at this size too). */
export const LINE = 72;
export const TITLE = 150;
