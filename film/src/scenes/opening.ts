/**
 * Shots 1 to 3: the worked example (site/core/section1.ts, δ = 0.06), pressed once, pressed again
 * with the gap measured, and the exact P landing in register. Each is a pure function of its frame.
 *
 * What an impression is in time here:
 * - a flat form arrives whole, in one frame, on the beat: the platen meets the sheet (a pass from
 *   the left was tried in the first cut and read as a video wipe, not as printing);
 * - a press is the core's t moving under a falling platen (quadratic ease-in), so the impression
 *   lands hardest on the beat;
 * - words arrive in one frame, on the beat, as a stamp.
 */
import type { BallSlot } from '../lib/ball.ts';
import type { Line, Sheet } from '../lib/sheet.ts';
import { beats, falling, settling, span } from '../lib/grid.ts';
import { DEFAULT_POINT } from '../../../site/core/section1.ts';
import { WORKED_DELTA, chooseStretch, press } from '../../../site/core/press.ts';
import { WORDS } from '../data/words.ts';

const STATE = { delta: WORKED_DELTA, point: DEFAULT_POINT };
const P = press(WORKED_DELTA);
const K = chooseStretch(WORKED_DELTA);

export const TEXT_X = 110;
export const LINE_SIZE = 56;

const words = (n: number) => WORDS[n - 1].lines;

/** Shot 1: the ball is printed (cyan, in one frame on the beat), then pressed flat by Φ (a fall onto the beat). */
export const S1 = { beats: 12, BALL: beats(1), PRESS: [beats(3.4), beats(5)], WORDS: beats(6) };
export function shot1(f: number): Sheet {
  const t = 0.5 * falling(span(f, S1.PRESS[0], S1.PRESS[1]));
  const ball: BallSlot = {
    key: 'ball', state: STATE, view: 'true-scale', t, box: { x: 1044, y: 152, s: 1.8 },
    reveal: f >= S1.BALL ? 1 : 0,
  };
  const lines: Line[] = [];
  if (f >= S1.WORDS) lines.push({ key: 'once', text: words(1)[0], x: TEXT_X, y: 520, size: LINE_SIZE, face: 'text', ink: 'ink' });
  return { id: 's1', shot: 1, balls: [ball], placed: [], lines, holders: [], eta: null };
}

/** Shot 2: the second impression lands; the gap at the pole is η, measured by the bracket and the crosses. */
export const S2 = { beats: 14, PRESS: [beats(2.2), beats(3)], WORDS: beats(4), MEASURE: beats(6) };
/** Shot 3: P lands; the crosses' second impression slides into register. */
export const S3 = { beats: 10, REGISTER: [beats(1), beats(3)], WORDS: beats(4) };

/** Placement of the magnified view (MAG_BOX of site/core is 420 × 426 sheet units). */
const MAG = { x: 1090, y: 150, s: 1.68 };

function pressed(f: number, shot: 2 | 3): Sheet {
  const second = shot === 3 ? 1 : falling(span(f, S2.PRESS[0], S2.PRESS[1]));
  const t = 0.5 + 0.5 * second;
  const landed = shot === 3 || f >= S2.PRESS[1];
  const measured = shot === 3 || f >= S2.MEASURE;
  const exact = shot === 3;
  const hide = exact ? [] : ['exact', 'exact-image'];
  const blank: BallSlot['blank'] = [];
  if (!landed) blank.push('twice');
  if (!measured) blank.push('bracket');
  if (!exact) blank.push('exact', 'pDisc');
  const mag: BallSlot = { key: 'mag', state: STATE, view: 'magnified', t, box: { x: MAG.x, y: MAG.y, s: MAG.s }, hide, blank };
  const small: BallSlot = { key: 'small', state: STATE, view: 'true-scale', t, box: { x: TEXT_X - 20, y: 600, s: 0.6 }, hide: [...hide, 'label'], blank };
  const lines: Line[] = [
    // the magnification is stated, as the grammar asks (template `magTitle` of 01-twice.md: "heights ×{K}")
    { key: 'mag-title', text: `heights ×${K}`, x: MAG.x + 390 * MAG.s, y: MAG.y + 20 * MAG.s, size: 22, face: 'text', ink: 'muted', anchor: 'end' },
    { key: 'scale-title', text: 'to scale', x: TEXT_X + 106, y: 594, size: 22, face: 'text', ink: 'muted', anchor: 'middle' },
  ];
  if (shot === 3 || f >= S2.WORDS) lines.push({ key: 'twice', text: words(2)[0], x: TEXT_X, y: 300, size: LINE_SIZE, face: 'text', ink: 'ink' });
  if (measured) lines.push({ key: 'eta', text: words(2)[1], x: TEXT_X, y: 380, size: LINE_SIZE, face: 'num', ink: 'pink' });
  let eta: number | null = landed ? P.eta : null;
  if (exact) {
    // P is exactly idempotent: its two impressions register. The crosses' pink impression comes to rest on the ink one.
    eta = P.eta * (1 - settling(span(f, S3.REGISTER[0], S3.REGISTER[1])));
    if (f >= S3.WORDS) lines.push({ key: 'exact', text: words(3)[0], x: TEXT_X, y: 470, size: LINE_SIZE, face: 'text', ink: 'green' });
  }
  return { id: 's2', shot, balls: [small, mag], placed: [], lines, holders: [], eta };
}

export const shot2 = (f: number): Sheet => pressed(f, 2);
export const shot3 = (f: number): Sheet => pressed(f, 3);
