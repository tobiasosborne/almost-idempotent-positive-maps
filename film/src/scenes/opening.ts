/**
 * Shots 1 to 3: the worked example (Φ multiplies the Bloch vector by (1, 1, δ), δ = 0.06), as the
 * real 3D ball of site/core/ball3d.ts and, for the gap, the side view magnified ×10 of
 * site/core/section1.ts. Every view is a true orthographic view of the true object; the camera
 * turns only on the beat grid. Each shot is a pure function of its frame.
 *
 * - Shot 1: the ball lands; Φ presses it (three-quarter view, slowly turning).
 * - Shot 2: the camera turns to the side as the second impression lands, so the gap is seen edge
 *   on; the crosses' pink lands offset by η; then the same view magnified, and the gap measured.
 * - Shot 3: P lands (green, edge on); the camera rises to look from above, where P's disc, Φ's
 *   image and the ball share one outline and the pink vanishes; the crosses slide into register.
 */
import type { BallSlot } from '../lib/ball.ts';
import type { KeyLine, Line, Sheet } from '../lib/sheet.ts';
import { LINE, M, key } from '../lib/sheet.ts';
import { beats, falling, mix, settling, span, turning } from '../lib/grid.ts';
import { DEFAULT_POINT } from '../../../site/core/section1.ts';
import { DEFAULT_VIEW } from '../../../site/core/ball3d.ts';
import type { View } from '../../../site/core/ball3d.ts';
import { WORKED_DELTA, chooseStretch, press } from '../../../site/core/press.ts';
import { WORDS } from '../data/words.ts';

const STATE = { delta: WORKED_DELTA, point: DEFAULT_POINT };
const P = press(WORKED_DELTA);
const K = chooseStretch(WORKED_DELTA);
const words = (n: number) => WORDS[n - 1].lines;

/** Views: three-quarter (the page's default), the side (x across, z up), from above. */
const Q0: View = { azimuth: DEFAULT_VIEW.azimuth - 0.35, elevation: DEFAULT_VIEW.elevation };
const Q1: View = DEFAULT_VIEW;
const SIDE: View = { azimuth: -Math.PI / 2, elevation: 0 };
const ABOVE: View = { azimuth: -Math.PI / 2, elevation: Math.PI / 2 - 1e-6 };
const between = (a: View, b: View, s: number): View => ({ azimuth: mix(a.azimuth, b.azimuth, s), elevation: mix(a.elevation, b.elevation, s) });

/** The ball's place: box 420 × 400 sheet units at scale 2.45, the ball's centre right of the frame's middle. */
const BALL = { x: 1920 - 420 * 2.45 - 40, y: 540 - 200 * 2.45, s: 2.45 };
const ball = (view: View, t: number, hide: string[] = [], blank: BallSlot['blank'] = []): BallSlot =>
  ({ key: 'ball', state: STATE, view, t, box: BALL, hide, blank });

const text = (k: string, s: string, y: number, ink: Line['ink'] = 'ink', second?: Line['second']): Line =>
  ({ key: k, text: s, x: M.left, y, size: LINE, face: 'text', ink, second });

// ---- shot 1 -------------------------------------------------------------------------------------------
export const S1 = { beats: 12, BALL: beats(1), PRESS: [beats(3.4), beats(5)], WORDS: beats(6) };
export function shot1(f: number): Sheet {
  const t = 0.5 * falling(span(f, S1.PRESS[0], S1.PRESS[1]));
  const view = between(Q0, Q1, turning(span(f, S1.BALL, beats(12))));
  const balls = f >= S1.BALL ? [ball(view, t, ['exact'], ['pDisc'])] : [];
  const lines: Line[] = [];
  if (f >= S1.WORDS) lines.push(text('once', words(1)[0], 520));
  const keyl: KeyLine[] = [];
  if (f >= S1.BALL) keyl.push(key('cyan'));
  if (f >= S1.PRESS[1]) keyl.push(key('ink'));
  return { id: 's1', shot: 1, balls, placed: [], lines, eta: null, key: keyl };
}

// ---- shot 2 -------------------------------------------------------------------------------------------
export const S2 = { beats: 14, TURN: [0, beats(2)], PRESS: [beats(2), beats(3)], WORDS: beats(4), WORDS2: beats(5), MAG: beats(7), MEASURE: beats(9), MEASURE2: beats(10) };
const MAGBOX = { x: 1920 - 420 * 2.0 - 60, y: 70, s: 2.0 };
export function shot2(f: number): Sheet {
  const second = falling(span(f, S2.PRESS[0], S2.PRESS[1]));
  const t = 0.5 + 0.5 * second;
  const landed = f >= S2.PRESS[1];
  const eta = landed ? P.eta : null;
  const lines: Line[] = [];
  if (f >= S2.WORDS) lines.push(text('twice', words(2)[0], 420, 'ink', f >= S2.WORDS2 ? { ink: 'pink', eta: P.eta } : undefined));
  let balls: BallSlot[];
  if (f < S2.MAG) {
    balls = [ball(between(Q1, SIDE, turning(span(f, S2.TURN[0], S2.TURN[1]))), t, ['exact'], ['pDisc'])];
  } else {
    const blank: BallSlot['blank'] = ['exact', 'pDisc'];
    if (f < S2.MEASURE) blank.push('bracket');
    balls = [{ key: 'mag', state: STATE, view: 'magnified', t: 1, box: MAGBOX, hide: ['exact', 'exact-image'], blank }];
    // the magnification is stated (template `magTitle` of 01-twice.md: "heights ×{K}")
    lines.push({ key: 'mag', text: `heights ×${K}`, x: MAGBOX.x + 390 * MAGBOX.s, y: MAGBOX.y - 6, size: 34, face: 'text', ink: 'muted', anchor: 'end' });
    if (f >= S2.MEASURE) lines.push(text('eta', words(2)[1], 520, 'ink', f >= S2.MEASURE2 ? { ink: 'pink', eta: P.eta } : undefined));
  }
  const keyl: KeyLine[] = landed ? [key('pink'), key('crosses')] : [];
  return { id: 's1', shot: 2, balls, placed: [], lines, eta, key: keyl };
}

// ---- shot 3 -------------------------------------------------------------------------------------------
export const S3 = { beats: 16, P: beats(1), RISE: [beats(2), beats(6)], REGISTER: [beats(6), beats(7)], WORDS: beats(8), WORDS2: beats(9) };
export function shot3(f: number): Sheet {
  const hide = f >= S3.P ? [] : ['exact'];
  const blank: BallSlot['blank'] = f >= S3.P ? [] : ['pDisc'];
  const view = between(SIDE, ABOVE, turning(span(f, S3.RISE[0], S3.RISE[1])));
  const balls = [ball(view, 1, hide, blank)];
  // P is exactly idempotent: its two impressions register. The crosses' pink comes to rest on the ink.
  const eta = P.eta * (1 - settling(span(f, S3.REGISTER[0], S3.REGISTER[1])));
  const lines: Line[] = [];
  if (f >= S3.WORDS) lines.push(text('exact', words(3)[0], 520, 'green', f >= S3.WORDS2 ? { ink: 'green', eta: 0 } : undefined));
  const keyl: KeyLine[] = f >= S3.P ? [key('green')] : [];
  return { id: 's1', shot: 3, balls, placed: [], lines, eta, key: keyl };
}
