/**
 * Shots 1 to 3: the worked example (Φ multiplies the Bloch vector by (1, 1, δ), δ = 0.06), as the
 * real 3D ball of site/core/ball3d.ts with the page's default screen (dots in rows on the surface).
 * Every view is a true orthographic view of the true object at true scale; nothing is stretched.
 * Each shot is a pure function of its frame.
 *
 * - Shot 1: the ball lands; Φ presses it (three-quarter view, slowly turning).
 * - Shot 2: the camera turns to the side as the second impression lands, so the gap is seen edge
 *   on; the crosses' pink lands offset by η. Then δ moves, as the page's strip does: up to 0.2
 *   and back to 0.06, so the two impressions separate and close; the crosses (and the tones)
 *   follow η = δ(1 − δ) of the state shown, and δ is printed. Back at 0.06, η = 0.0564 lands.
 * - Shot 3: P lands (green, edge on). δ slides from 0.06 to 0, the page's preset for P: at δ = 0 the
 *   map is P itself, so its two impressions coincide, the pink closes, and the crosses register as
 *   η = δ(1 − δ) falls to 0, all seen edge on. Then the camera rises to look from above.
 */
import type { BallSlot } from '../lib/ball.ts';
import type { KeyLine, Line, Sheet } from '../lib/sheet.ts';
import { LINE, M, key } from '../lib/sheet.ts';
import { beats, falling, mix, span, turning } from '../lib/grid.ts';
import { DEFAULT_POINT } from '../../../site/core/section1.ts';
import { DEFAULT_VIEW } from '../../../site/core/ball3d.ts';
import type { View } from '../../../site/core/ball3d.ts';
import { WORKED_DELTA, press } from '../../../site/core/press.ts';
import { WORDS } from '../data/words.ts';

const STATE = { delta: WORKED_DELTA, point: DEFAULT_POINT };
const P = press(WORKED_DELTA);
const words = (n: number) => WORDS[n - 1].lines;

/** Views: three-quarter (the page's default), the side (x across, z up), from above. */
const Q0: View = { azimuth: DEFAULT_VIEW.azimuth - 0.35, elevation: DEFAULT_VIEW.elevation };
const Q1: View = DEFAULT_VIEW;
const SIDE: View = { azimuth: -Math.PI / 2, elevation: 0 };
const ABOVE: View = { azimuth: -Math.PI / 2, elevation: Math.PI / 2 - 1e-6 };
const between = (a: View, b: View, s: number): View => ({ azimuth: mix(a.azimuth, b.azimuth, s), elevation: mix(a.elevation, b.elevation, s) });

/** The ball's place: box 420 × 400 sheet units at scale 2.45, the ball's centre right of the frame's middle. */
const BALL = { x: 1920 - 420 * 2.45 - 40, y: 540 - 200 * 2.45, s: 2.45 };
const ball = (view: View, t: number, hide: string[] = [], blank: BallSlot['blank'] = [], delta = WORKED_DELTA): BallSlot =>
  ({ key: 'ball', state: { ...STATE, delta }, view, t, box: BALL, hide, blank });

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
/** δ moves up to UP and back, as on the page's strip; its η = δ(1 − δ) drives the crosses. */
const UP = 0.2;
export const S2 = { beats: 14, TURN: [0, beats(2)], PRESS: [beats(2), beats(3)], WORDS: beats(4), WORDS2: beats(5), RISE: [beats(6), beats(8)], FALL: [beats(8.5), beats(10.5)], MEASURE: beats(11), MEASURE2: beats(12) };
export function shot2(f: number): Sheet {
  const second = falling(span(f, S2.PRESS[0], S2.PRESS[1]));
  const t = 0.5 + 0.5 * second;
  const landed = f >= S2.PRESS[1];
  const delta = f < S2.FALL[0]
    ? mix(WORKED_DELTA, UP, turning(span(f, S2.RISE[0], S2.RISE[1])))
    : mix(UP, WORKED_DELTA, turning(span(f, S2.FALL[0], S2.FALL[1])));
  const eta = landed ? press(delta).eta : null;
  const lines: Line[] = [];
  if (f >= S2.WORDS) lines.push(text('twice', words(2)[0], 420, 'ink', f >= S2.WORDS2 ? { ink: 'pink', eta: P.eta } : undefined));
  // while δ moves, its value is printed (two decimals, the strip's precision)
  if (f >= S2.RISE[0] && f < S2.MEASURE) lines.push({ key: 'delta', text: `δ = ${delta.toFixed(2)}`, x: M.left, y: 640, size: 56, face: 'text', ink: 'muted' });
  if (f >= S2.MEASURE) lines.push(text('eta', words(2)[1], 520, 'ink', f >= S2.MEASURE2 ? { ink: 'pink', eta: P.eta } : undefined));
  const view = between(Q1, SIDE, turning(span(f, S2.TURN[0], S2.TURN[1])));
  const balls = [ball(view, t, ['exact'], ['pDisc'], delta)];
  const keyl: KeyLine[] = landed ? [key('pink'), key('crosses')] : [];
  return { id: 's1', shot: 2, balls, placed: [], lines, eta, key: keyl };
}

// ---- shot 3 -------------------------------------------------------------------------------------------
export const S3 = { beats: 16, P: beats(1), SLIDE: [beats(2), beats(5)], RISE: [beats(5), beats(8)], WORDS: beats(8), WORDS2: beats(9) };
export function shot3(f: number): Sheet {
  const hide = f >= S3.P ? [] : ['exact'];
  const blank: BallSlot['blank'] = f >= S3.P ? [] : ['pDisc'];
  const view = between(SIDE, ABOVE, turning(span(f, S3.RISE[0], S3.RISE[1])));
  // δ → 0: Φ at δ = 0 is P (diag(1, 1, 0)), exactly idempotent; the crosses follow its η = δ(1 − δ)
  const delta = mix(WORKED_DELTA, 0, turning(span(f, S3.SLIDE[0], S3.SLIDE[1])));
  const balls = [ball(view, 1, hide, blank, delta)];
  const eta = press(delta).eta;
  const lines: Line[] = [];
  if (f >= S3.SLIDE[0] && f < S3.WORDS) lines.push({ key: 'delta', text: `δ = ${delta.toFixed(2)}`, x: M.left, y: 640, size: 56, face: 'text', ink: 'muted' });
  if (f >= S3.WORDS) lines.push(text('exact', words(3)[0], 520, 'green', f >= S3.WORDS2 ? { ink: 'green', eta: 0 } : undefined));
  const keyl: KeyLine[] = f >= S3.P ? [key('green')] : [];
  return { id: 's1', shot: 3, balls, placed: [], lines, eta, key: keyl };
}
