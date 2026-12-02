/**
 * The figures of section 1, "Doing it twice": the ball from the side at true scale, the magnified
 * band, the six small states, and the δ strip. Each is a pure function (state, t) → DisplayList.
 *
 * Meaning of t (build-up progress for the film; the page always draws t = 1, the complete still):
 * - ball and magnified band: t ∈ [0, ½] is the first impression, the press: the image outline goes
 *   from the ball (height 1) down to Φ's image (height δ), through the images of the intermediate
 *   maps diag(1, 1, 1 − s(1 − δ)). t ∈ [½, 1] is the second impression landing: the pink outline
 *   goes from height δ to δ², and the pink error region is what lies between it and the first.
 *   P (green) and the ring markers are printed from t = 0.9.
 * - six states: t staggers the same build-up across the panels, left to right.
 * - strip: a control, t is ignored.
 */
import type { DisplayList, Form, Item, Label, Outline, Pt, Ring, SubPath, TextInk } from './display.ts';
import { ellipse, lerp, phase, poly } from './display.ts';
import { at, ballInWindow, discInsideEllipse, discOutsideEllipse, errorForm, fmt, holeGrid, imageEllipse, sideAxes } from './geometry.ts';
import type { Frame } from './geometry.ts';
import { WORKED_DELTA, chooseStretch, press, qubitModel, thresholdDeltas } from './press.ts';
import type { Press } from './press.ts';
import type { Mat3 } from '../engine/index.ts';
import { mat3Diag } from '../engine/index.ts';

/** A point of the ball in the side view: Bloch (x, z), y = 0. */
export type BlochPt = [number, number];

/** A point of the ball: Bloch (x, y, z). */
export type BlochPt3 = [number, number, number];

export type Section1State = {
  delta: number;
  /** The dragged point, Bloch (x, y, z) with x² + y² + z² ≤ 1. */
  point: BlochPt3;
  /**
   * The map by its Bloch matrix (a preset such as symmetrisation); when given, δ is ignored. The
   * side views assume T is diagonal; the 3D view (ball3d.ts) draws any T.
   */
  T?: Mat3;
  /** The vertical axis of the side views: 2 (z, the default) or 1 (y, for maps acting on y). */
  axis?: 1 | 2;
  /** Stretch of the magnified view; by default chooseStretch(δ). */
  stretch?: number;
  /** How the side views print the ball's rows (default ROW_STYLE). */
  rows?: RowStyle;
};

/**
 * How far Φ² moves the dot v from where Φ put it, in the side view's Bloch coordinates (across,
 * vertical), and the largest such move over the ball (at the pole for the worked example: η).
 */
export function rowMove(T: Mat3, T2: Mat3, v: number[], axis: 1 | 2): number {
  return Math.hypot((T[0][0] - T2[0][0]) * v[0], (T[2][2] - T2[2][2]) * v[axis]);
}
export function largestMove(T: Mat3, T2: Mat3): number {
  return Math.max(Math.abs(T[0][0] - T2[0][0]), Math.abs(T[2][2] - T2[2][2]));
}

/**
 * The error printed on the rows. 'discs': at each front dot's once-position a pink disc whose area
 * is proportional to how far Φ² moves that dot. A disc of radius `pole` stands for a move of `ref`:
 * the state's own largest move η when `size.perState` is set (the magnified view and the fallback, so
 * the screen stays a screen at every δ and never merges into a slab), and MOVE_REF (the worked
 * example's η, 0.0564) otherwise (the six small pictures, which are compared with one another). The
 * largest discs are at the poles, where the move is η; a dot on the green line, which Φ² does not move, gets none. Each disc
 * prints in one layer of pink (their union), so where discs overlap the ink does not stack. A small ink dot marks the once-position, and
 * the twice-positions get small pink dots where their rows stay apart. 'strokes': an ink dot at the
 * once-position and a pink stroke to the twice-position, the move itself.
 */
function errorMarks(fr: Frame, T: Mat3, T2: Mat3, axis: 1 | 2, style: 'discs' | 'strokes', halfH: number, second: number, size: MarkSize): Item[] {
  const once = rowImages(fr, T, axis), twice = rowImages(fr, T2, axis);
  const inWin = (p: Pt) => Math.abs(p[1] - fr.cy) <= halfH;
  const big = largestMove(T, T2);
  const out: Item[] = [];
  const centres: SubPath[] = [], marks: SubPath[] = [], tw: SubPath[] = [];
  once.forEach((row, k) => row.dots.forEach((p, i) => {
    if (!inWin(p)) return;
    if (size.dot > 0) centres.push(ellipse(p[0], p[1], size.dot, size.dot));
    if (second <= 0 || big < 1e-15) return;
    const q = twice[k].dots[i];
    if (style === 'discs') {
      const r = discRadius(rowMove(T, T2, row.vs[i], axis), size.pole ?? 7, size.perState ? big : MOVE_REF);
      if (r > 0.05) marks.push(ellipse(p[0], p[1], r, r));
    } else if (Math.hypot(q[0] - p[0], q[1] - p[1]) > 0.2) {
      marks.push(poly([p, inWin(q) ? q : [q[0], fr.cy + Math.sign(q[1] - fr.cy) * halfH]]));
    }
  }));
  // the second impression's own dots, where its rows are at least two dots apart
  const gap2 = Math.abs(fr.V * T2[2][2] * ROW_DZ);
  if (second > 0 && style === 'discs' && size.dotPink > 0 && gap2 >= 4 * size.dotPink) twice.forEach((row) => row.dots.filter(inWin).forEach((q) => tw.push(ellipse(q[0], q[1], size.dotPink, size.dotPink))));
  if (style === 'discs' && marks.length) out.push({ kind: 'form', ink: 'pink', coverage: 'a-pink', role: 'move-discs', paths: marks, fillRule: 'nonzero' });
  else if (marks.length) out.push({ kind: 'outline', ink: 'pink', weight: size.hair, role: 'move-strokes', paths: marks });
  if (tw.length) out.push({ kind: 'form', ink: 'pink', coverage: 1, role: 'twice-rows', paths: tw });
  if (centres.length) out.push({ kind: 'form', ink: 'ink', coverage: 1, role: 'once-rows', paths: centres });
  return out;
}

/** The move that a disc of radius `pole` stands for: the worked example's η = 0.06 · 0.94. */
export const MOVE_REF = WORKED_DELTA * (1 - WORKED_DELTA);

/** Radius of the pink disc for a move: area proportional to the move, radius `pole` at the move `ref`. */
export function discRadius(move: number, pole: number, ref = MOVE_REF): number {
  return pole * Math.sqrt(move / ref);
}

/** Mark sizes: ink dot, pink dot, hairline or stroke weight, pole disc radius, and the disc scale. */
export type MarkSize = { dot: number; dotPink: number; hair: number; pole?: number; perState?: boolean };

/** The default printing of the rows in the side views. */
export const ROW_STYLE: RowStyle = 'discs';

const STYLE_OF = (s: RowStyle | undefined): RowStyle => s ?? ROW_STYLE;

/** Mark sizes (sheet units) per style: ink dot, pink dot, hairline or stroke weight, pole disc radius. */
export const SIZES_MAG: Record<RowStyle, MarkSize> = {
  dots: { dot: 1.6, dotPink: 1.6, hair: 0.6 },
  chords: { dot: 1.6, dotPink: 1.6, hair: 0.6 },
  discs: { dot: 1.3, dotPink: 1.3, hair: 0, pole: 7, perState: true },
  strokes: { dot: 1.9, dotPink: 1.3, hair: 1.5 },
};
export const SIZES_SMALL: Record<RowStyle, MarkSize> = {
  dots: { dot: 0.7, dotPink: 0.7, hair: 0.35 },
  chords: { dot: 0.7, dotPink: 0.7, hair: 0.35 },
  discs: { dot: 0.5, dotPink: 0.5, hair: 0, pole: 3 },
  strokes: { dot: 0.7, dotPink: 0.5, hair: 0.7 },
};

/** Coverage of the light pink tint where once and twice disagree, under the rows. */
export const TINT = 0.14;

/**
 * The rows printed twice: ink where Φ puts them (row k at height up·z_k), pink where Φ² puts them,
 * so each pink row sits below its ink row by (up₁ − up₂)·z_k, which is η·z_k for the worked example.
 * In the 'chords' style the pink rows are hairlines only, and the ink rows carry their dots.
 */
function rowsTwice(fr: Frame, T: Mat3, T2: Mat3, axis: 1 | 2, style: RowStyle, halfH: number, second: number, size: { dot: number; dotPink: number; hair: number; pole?: number }): Item[] {
  const out: Item[] = [];
  if (style === 'discs' || style === 'strokes') return errorMarks(fr, T, T2, axis, style, halfH, second, size);
  if (style === 'dots') {
    out.push(...rowsLayer(fr, T, axis, 'ink', 'dots', halfH, size.dot, 0, 'once-rows'));
    if (second > 0) out.push(...rowsLayer(fr, T2, axis, 'pink', 'dots', halfH, size.dotPink, 0, 'twice-rows'));
  } else {
    out.push(...rowsLayer(fr, T, axis, 'ink', 'chords', halfH, 0, size.hair, 'once-rows'));
    out.push(...rowsLayer(fr, T, axis, 'ink', 'dots', halfH, size.dot, 0, 'once-dots'));
    if (second > 0) out.push(...rowsLayer(fr, T2, axis, 'pink', 'chords', halfH, 0, size.hair, 'twice-rows'));
  }
  return out;
}

export const DEFAULT_POINT: BlochPt3 = [0.4, 0.45, 0.6];

/** The model of the state's map, from the engine. */
export function modelOf(st: Section1State): Press {
  return st.T ? qubitModel(st.T) : press(st.delta);
}

/**
 * The model reduced to the side view: Bloch matrices diag(T₀₀, 1, Tₐₐ) with a the view's vertical
 * axis, so that the side figures read the across factor at [0][0] and the height factor at [2][2].
 */
export function sideModel(st: Section1State): Press {
  const p = modelOf(st), a = st.axis ?? 2;
  const red = (M: Mat3) => mat3Diag([M[0][0], 1, M[a][a]]);
  return { ...p, T: red(p.T), T2: red(p.T2), TP: p.TP && red(p.TP) };
}

/** The point in the side view: (x, its coordinate on the vertical axis). */
export function sidePoint(st: Section1State): BlochPt {
  return [st.point[0], st.point[st.axis ?? 2]];
}

/** Ring sizes (sheet units): outer radius and ring width. One size for the point and P, one for the images. */
const RING_BIG = { r: 9.4, width: 3.9 };
const RING_SMALL = { r: 6.4, width: 2.8 };

/** Hairline weights in sheet units. */
const W_ONCE = 1.1, W_TWICE = 0.9, W_EXACT = 1.5, W_FRAME = 1.2, W_LEADER = 0.6;

/** Fraction of an hole pitch used as hole radius. */
const HOLE_R = 0.145;

/** The partial press at progress s ∈ [0, 1]: diag(1, 1, 1 − s(1 − δ)), and the second impression. */
function impressions(st: Section1State, t: number): { T: Mat3; T2: Mat3; first: number; second: number } {
  const p = sideModel(st);
  const first = phase(t, 0, 0.5), second = phase(t, 0.5, 1);
  if (first < 1) {
    const M = mat3Diag([lerp(1, p.T[0][0], first), 1, lerp(1, p.T[2][2], first)]);
    return { T: M, T2: M, first, second };
  }
  const z2 = lerp(p.T[2][2], p.T2[2][2], second);
  return { T: p.T, T2: mat3Diag([p.T2[0][0], 1, z2]), first, second };
}

function ring(ink: Ring['ink'], [x, y]: [number, number], size: { r: number; width: number }, role: string): Ring {
  return { kind: 'ring', ink, x, y, r: size.r, width: size.width, role };
}

function label(x: number, y: number, text: string, ink: TextInk = 'ink', anchor: Label['anchor'] = 'start', size: Label['size'] = 'label'): Label {
  return { kind: 'label', x, y, text, ink, anchor, face: 'text', size };
}

/** The image of the ball under P, as a green outline: a segment when P flattens the ball. */
function exactOutline(fr: Frame, TP: Mat3, clipHalfH?: number): Outline {
  const [a, c] = sideAxes(TP);
  if (c === 0) {
    return { kind: 'outline', ink: 'green', weight: W_EXACT, role: 'exact', paths: [poly([[fr.cx - fr.U * a, fr.cy], [fr.cx + fr.U * a, fr.cy]])] };
  }
  const path = clipHalfH !== undefined && fr.V * c > clipHalfH ? ballInWindow(fr, clipHalfH) : imageEllipse(fr, TP);
  return { kind: 'outline', ink: 'green', weight: W_EXACT, role: 'exact', paths: [path] };
}

/** The labels of the true-scale view; the page may pass its own words. */
export const BALL_WORDS = {
  ball: 'the ball',
  point: 'a point',
  pDisc: 'P: the disc',
  pIdentity: 'P: all of the ball',
  window: (K: number) => `window shown ×${K}`,
};

/** Geometry of the true-scale view. */
export const BALL_BOX = { width: 420, height: 400, cx: 210, cy: 200, R: 180 };

/** Geometry of the magnified view: U sheet units per Bloch unit across, window half-height in units. */
export const MAG_BOX = { width: 420, height: 426, cx: 210, cy: 220, U: 180, halfH: 170 };

/** The magnified view's box at stretch K: at K = 1 the window holds the whole ball. */
export function magBox(K: number): typeof MAG_BOX {
  return K === 1 ? { ...MAG_BOX, halfH: MAG_BOX.U } : MAG_BOX;
}

/** The hole pitch of the error band in the magnified view and the six states: 0.1 Bloch units. */
export const HOLE_STEP = 0.1;

/**
 * The rows of dots printed on the ball (the 3D view's surface screen, ball3d.ts SCREENS.rows): rows at
 * the heights z_k = (k + ½)·ROW_DZ, k = −10 … 9, each a circle of radius ρ_k = √(1 − z_k²) carrying
 * n_k = round(2πρ_k / ROW_DS) dots at the angles 2πj/n_k.
 */
export const ROW_DZ = 0.1, ROW_DS = 0.1;

export type BallRow = { z: number; rho: number; n: number };

export function ballRows(): BallRow[] {
  const out: BallRow[] = [];
  for (let k = -Math.round(1 / ROW_DZ); k < Math.round(1 / ROW_DZ); k++) {
    const z = (k + 0.5) * ROW_DZ, rho = Math.sqrt(1 - z * z);
    out.push({ z, rho, n: Math.max(1, Math.round((2 * Math.PI * rho) / ROW_DS)) });
  }
  return out;
}

/**
 * How the side views print the rows: 'dots' (both impressions as dots), 'chords' (hairlines),
 * 'discs' (at each dot's once-position a pink disc whose area is how far Φ² moves that dot),
 * 'strokes' (from each dot's once-position a pink stroke to its twice-position).
 */
export type RowStyle = 'dots' | 'chords' | 'discs' | 'strokes';

/**
 * The ball's rows under a diagonal side matrix D = diag(across, 1, up) (sideModel), seen from the
 * side with vertical axis a: every dot (ρ cos φ, ρ sin φ, z) goes to (across·x, up·(its a-coordinate)).
 * Returns, per row, its image as sheet points (the dots, duplicates seen through the ball merged)
 * and the closed or open polyline of the whole row circle (the chord).
 */
function rowImages(fr: Frame, D: Mat3, axis: 1 | 2): { z: number; dots: Pt[]; vs: number[][]; chord: Pt[] }[] {
  // the coordinate towards the viewer: y in the view with z up, z in the view with y up
  const depth = axis === 2 ? 1 : 2;
  return ballRows().map(({ z, rho, n }) => {
    const seen = new Set<string>();
    const dots: Pt[] = [], vs: number[][] = [];
    const vec = (phi: number) => [rho * Math.cos(phi), rho * Math.sin(phi), z];
    const pt = (phi: number): Pt => {
      const v = vec(phi);
      return [fr.cx + fr.U * D[0][0] * v[0], fr.cy - fr.V * D[2][2] * v[axis]];
    };
    for (let j = 0; j < n; j++) {
      const phi = (2 * Math.PI * j) / n, v = vec(phi);
      if (v[depth] < -1e-12) continue; // front hemisphere only
      const q = pt(phi);
      const key = `${Math.round(q[0] * 100)},${Math.round(q[1] * 100)}`;
      if (!seen.has(key)) { seen.add(key); dots.push(q); vs.push(v); }
    }
    const chord: Pt[] = [];
    for (let j = 0; j <= 96; j++) chord.push(pt((2 * Math.PI * j) / 96));
    return { z, dots, vs, chord };
  });
}

/**
 * One impression of the rows: dots (a form of small discs) or chords (hairlines), in one ink,
 * clipped to the window |y − cy| ≤ halfH. `role` names it for tests ('once-rows', 'twice-rows').
 */
function rowsLayer(fr: Frame, D: Mat3, axis: 1 | 2, ink: 'ink' | 'pink', style: RowStyle, halfH: number, dotR: number, weight: number, role: string): Item[] {
  const rows = rowImages(fr, D, axis);
  const inWin = (p: Pt) => Math.abs(p[1] - fr.cy) <= halfH;
  if (style === 'dots') {
    const paths = rows.flatMap((r) => r.dots.filter(inWin).map((p) => ellipse(p[0], p[1], dotR, dotR)));
    return paths.length ? [{ kind: 'form', ink, coverage: 1, role, paths }] : [];
  }
  const paths = rows.map((r) => r.chord.filter(inWin)).filter((c) => c.length > 1).map((c) => poly(c));
  return paths.length ? [{ kind: 'outline', ink, weight, role, paths }] : [];
}

/**
 * The ball from the side, at true scale. A flat cyan disc perforated at 0.1 (the ruler of the
 * figure; holes only where they lie wholly inside the ball and outside Φ's image), the ink outline
 * of Φ's image, the pink error region, the pink hairline of Φ²'s image, P in green, the point's
 * ring with its leader to Φ(point), and the outline of the window that the magnified view shows.
 */
export function ballFigure(st: Section1State, t = 1, words = BALL_WORDS): DisplayList {
  const B = BALL_BOX;
  const fr: Frame = { cx: B.cx, cy: B.cy, U: B.R, V: B.R };
  const p = sideModel(st);
  const im = impressions(st, t);
  const K = st.stretch ?? chooseStretch(st.T ? Math.abs(sideModel(st).T[2][2]) : st.delta);
  const items: Item[] = [];
  const pitch = HOLE_STEP * B.R, hr = HOLE_R * pitch;
  const [a1, c1] = sideAxes(im.T);
  const holes = holeGrid(B.cx, B.cy, pitch, pitch, [B.R, B.R], (x, y) =>
    discInsideEllipse(x, y, hr, B.R, B.R) && discOutsideEllipse(x, y, hr, B.R * a1, B.R * c1));
  items.push({
    kind: 'form', ink: 'cyan', coverage: 'a-cyan', role: 'ball', paths: [ellipse(B.cx, B.cy, B.R, B.R)],
    holes: { pitch: [pitch, pitch], measures: [HOLE_STEP, HOLE_STEP], r: hr, centres: holes },
  });
  // the window of the magnified view, as the part of the ball inside it, at true scale
  const winFr: Frame = { cx: B.cx, cy: B.cy, U: B.R, V: B.R };
  const zw = magBox(K).halfH / (MAG_BOX.U * K);
  if (K > 1) items.push({ kind: 'outline', ink: 'cyan', weight: W_FRAME, role: 'window', paths: [ballInWindow(winFr, zw * B.R)] });
  // the error as on the magnified view: a pink disc at each front dot's once-position, area as the move
  items.push(...errorMarks(fr, im.T, im.T2, st.axis ?? 2, 'discs', B.R, im.second, { dot: 0, dotPink: 0, hair: 0, pole: 4, perState: true }));
  items.push({ kind: 'outline', ink: 'ink', weight: W_ONCE, role: 'once', paths: [imageEllipse(fr, im.T)] });
  if (im.second > 0) items.push({ kind: 'outline', ink: 'pink', weight: W_TWICE, role: 'twice', paths: [imageEllipse(fr, im.T2)] });
  const showLate = t >= 0.9;
  if (showLate && p.TP) items.push(exactOutline(fr, p.TP));
  const [x, z] = sidePoint(st);
  const P0 = at(fr, x, z), P1 = at(fr, x, im.T[2][2] * z);
  if (Math.abs(P1[1] - P0[1]) > RING_BIG.r) {
    items.push({ kind: 'outline', ink: 'ink', weight: W_LEADER, dash: [1.5, 3], role: 'leader', paths: [poly([[P0[0], P0[1] + Math.sign(P1[1] - P0[1]) * RING_BIG.r], P1])] });
  }
  items.push(ring('cyan', P0, RING_BIG, 'point'));
  items.push(label(P0[0] + 14, P0[1] + 5, words.point));
  items.push(label(B.cx - B.R * 0.72, B.cy - B.R * 0.78, words.ball));
  if (showLate && p.TP) {
    const flat = p.TP[2][2] === 0;
    // above the window's frame (or just above the disc when there is no frame), at the left edge
    const yP = K > 1 ? B.cy - zw * B.R - 6 : B.cy - 10;
    items.push(label(B.cx - B.R * 0.97, yP, flat ? words.pDisc : words.pIdentity, 'green'));
  }
  if (K > 1) items.push(label(B.cx + B.R, B.cy - zw * B.R - 6, words.window(K), 'muted', 'end'));
  const alt = `The ball from the side at true scale: Φ takes it to height ${fmt(Math.abs(p.T[2][2]), 3)}, twice to ${fmt(Math.abs(p.T2[2][2]), 4)}.`;
  return { width: B.width, height: B.height, items, alt };
}

/** The labels of the magnified view. */
export const MAG_WORDS = {
  once: (h: string) => `once: height ${h}`,
  twice: (h: string) => `twice: height ${h}`,
  exact: (h: string) => `P: height ${h}, exact`,
  bracket: (eta: string) => `bracket: gap at the pole = η = ${eta}`,
};

/**
 * The same side view with heights stretched K times and widths not. The window is outlined in cyan
 * hairline as the part of the ball it contains, so the pink stays bright. The pink error region is
 * perforated: holes 0.1 apart across and 0.1/K apart in height. A bracket at the pole measures the
 * gap between once and twice there, which is η. Rings mark the point's images: once (ink), twice
 * (pink), P (green), and the point itself (cyan) if it lies in the window.
 */
export function magnifiedFigure(st: Section1State, t = 1, words = MAG_WORDS): DisplayList {
  const K = st.stretch ?? chooseStretch(st.T ? Math.abs(sideModel(st).T[2][2]) : st.delta);
  const M = magBox(K);
  const fr: Frame = { cx: M.cx, cy: M.cy, U: M.U, V: M.U * K };
  const p = sideModel(st);
  const im = impressions(st, t);
  const items: Item[] = [];
  items.push({ kind: 'outline', ink: 'cyan', weight: W_FRAME, role: 'window', paths: [ballInWindow(fr, M.halfH)] });
  const style = STYLE_OF(st.rows);
  if (im.second > 0 && (style === 'dots' || style === 'chords')) {
    const e = errorForm(fr, im.T, im.T2, undefined, TINT);
    if (e) items.push(e);
  }
  const showLate = t >= 0.9;
  if (showLate && p.TP) items.push(exactOutline(fr, p.TP, M.halfH));
  items.push(...rowsTwice(fr, im.T, im.T2, st.axis ?? 2, style, M.halfH, im.second, SIZES_MAG[style]));
  items.push({ kind: 'outline', ink: 'ink', weight: W_ONCE, role: 'once', paths: [imageEllipse(fr, im.T)] });
  if (im.second > 0) items.push({ kind: 'outline', ink: 'pink', weight: W_TWICE, role: 'twice', paths: [imageEllipse(fr, im.T2)] });
  const yTop = M.cy - fr.V * im.T[2][2], yBot = M.cy - fr.V * im.T2[2][2];
  if (im.second > 0 && Math.abs(yBot - yTop) > 0.5) {
    // from the pole's image once to its image twice: its length is |T₂₂ − (T²)₂₂|, which is η
    items.push({ kind: 'outline', ink: 'ink', weight: 1, role: 'bracket', paths: [poly([[M.cx - 8, yTop], [M.cx + 8, yTop]]), poly([[M.cx, yTop], [M.cx, yBot]]), poly([[M.cx - 8, yBot], [M.cx + 8, yBot]])] });
  }
  const [x, z] = sidePoint(st);
  if (showLate) {
    if (p.TP) {
      const pz = p.TP[2][2] * z;
      if (Math.abs(fr.V * pz) <= M.halfH) items.push(ring('green', at(fr, x, pz), RING_BIG, 'exact-image'));
    }
    if (Math.abs(fr.V * z) <= M.halfH) items.push(ring('cyan', at(fr, x, z), RING_BIG, 'point'));
    items.push(ring('ink', at(fr, x, im.T[2][2] * z), RING_SMALL, 'once-image'));
    if (im.second > 0) items.push(ring('pink', at(fr, x, im.T2[2][2] * z), RING_SMALL, 'twice-image'));
  }
  const top = M.cy - M.halfH, bot = M.cy + M.halfH;
  items.push(label(M.cx - M.U, top - 8, words.once(fmt(Math.abs(p.T[2][2]), 3))));
  if (p.eta > 0) items.push(label(M.cx - M.U, top - 30, words.bracket(fmt(p.eta, 4))));
  items.push(label(M.cx - M.U, bot + 22, words.twice(fmt(Math.abs(p.T2[2][2]), 4)), 'pink'));
  if (p.TP) items.push(label(M.cx + M.U, bot + 22, words.exact(fmt(p.TP[2][2], 0)), 'green', 'end'));
  const alt = `The same view with heights stretched ${K} times: the pink band between once and twice is ${fmt(p.eta, 4)} high at the pole.`;
  return { width: M.width, height: M.height, items, alt };
}

/** The six small states: these δ, one common stretch. The fourth is where η = 1/16 exactly. */
export function sixDeltas(): number[] {
  return [0.02, 0.04, WORKED_DELTA, thresholdDeltas()[0], 0.08, 0.1];
}

export const SMALL_BOX = { width: 140, height: 74, cx: 70, cy: 37, U: 64, halfH: 35 };

/** The common stretch of the six states: the largest that fits the largest δ. */
export function sixStretch(deltas = sixDeltas()): number {
  return chooseStretch(Math.max(...deltas), 0.55);
}

/**
 * One of the six small states: the band at the common stretch K, holes 0.1 apart across and
 * 0.1/K in height, the window outlined as the part of the ball inside it, P in green.
 */
export function smallStateFigure(delta: number, K: number, t = 1, style: RowStyle = ROW_STYLE): DisplayList {
  const S = SMALL_BOX;
  const fr: Frame = { cx: S.cx, cy: S.cy, U: S.U, V: S.U * K };
  const p = press(delta);
  const im = impressions({ delta, point: DEFAULT_POINT }, t);
  const items: Item[] = [];
  items.push({ kind: 'outline', ink: 'cyan', weight: 1, role: 'window', paths: [ballInWindow(fr, S.halfH, 16)] });
  if (im.second > 0 && (style === 'dots' || style === 'chords')) {
    const e = errorForm(fr, im.T, im.T2, undefined, TINT);
    if (e) items.push(e);
  }
  if (t >= 0.9 && p.TP) items.push(exactOutline(fr, p.TP, S.halfH));
  items.push(...rowsTwice(fr, im.T, im.T2, 2, style, S.halfH, im.second, SIZES_SMALL[style]));
  items.push({ kind: 'outline', ink: 'ink', weight: 0.9, role: 'once', paths: [imageEllipse(fr, im.T)] });
  if (im.second > 0) items.push({ kind: 'outline', ink: 'pink', weight: 0.7, role: 'twice', paths: [imageEllipse(fr, im.T2)] });
  return { width: S.width, height: S.height, items, alt: `δ = ${fmt(delta, 3)}, η = ${fmt(p.eta, 4)}, heights ×${K}` };
}

/** The six states at progress t, staggered left to right. */
export function sixStates(t = 1, style: RowStyle = ROW_STYLE): { delta: number; list: DisplayList }[] {
  const ds = sixDeltas(), K = sixStretch(ds);
  return ds.map((d, i) => ({ delta: d, list: smallStateFigure(d, K, phase(t, i / 12, 0.5 + i / 12), style) }));
}

export const STRIP_BOX = { width: 340, height: 46, x0: 12, x1: 328, cy: 23, halfH: 9 };

/** The δ strip's hole step: one hole every 0.05 of δ. */
export const STRIP_STEP = 0.05;

/** Sheet x of a value of δ on the strip. */
export function stripX(delta: number): number {
  return STRIP_BOX.x0 + delta * (STRIP_BOX.x1 - STRIP_BOX.x0);
}

/** The δ of a sheet x on the strip, clamped to [0, 1]. */
export function stripDelta(x: number): number {
  return Math.min(1, Math.max(0, (x - STRIP_BOX.x0) / (STRIP_BOX.x1 - STRIP_BOX.x0)));
}

/**
 * The δ control as a form: an ink strip perforated every 0.05, yellow under it where the theorem
 * applies (η ≤ 1/16, so the yellow shows through the holes there), and an ink ring with a paper
 * hole at the current δ.
 */
export function stripFigure(delta: number | null): DisplayList {
  const S = STRIP_BOX;
  const [lo, hi] = thresholdDeltas();
  const items: Item[] = [];
  const top = S.cy - 19, h = 38;
  items.push({ kind: 'form', ink: 'yellow', coverage: 1, role: 'applies', paths: [poly([[0, top], [stripX(lo), top], [stripX(lo), top + h], [0, top + h]], true)] });
  items.push({ kind: 'form', ink: 'yellow', coverage: 1, role: 'applies', paths: [poly([[stripX(hi), top], [S.width, top], [S.width, top + h], [stripX(hi), top + h]], true)] });
  const r = S.halfH, pts: [number, number][] = [];
  for (let k = 0; k <= 16; k++) { const a = -Math.PI / 2 + (Math.PI * k) / 16; pts.push([S.x1 + r * Math.cos(a), S.cy + r * Math.sin(a)]); }
  for (let k = 0; k <= 16; k++) { const a = Math.PI / 2 + (Math.PI * k) / 16; pts.push([S.x0 + r * Math.cos(a), S.cy + r * Math.sin(a)]); }
  const n = Math.round(1 / STRIP_STEP), pitch = stripX(STRIP_STEP) - stripX(0);
  const centres: [number, number][] = [];
  for (let i = 0; i <= n; i++) centres.push([stripX(i * STRIP_STEP), S.cy]);
  const strip: Form = { kind: 'form', ink: 'ink', coverage: 1, role: 'strip', paths: [poly(pts, true)], holes: { pitch: [pitch, 0], measures: [STRIP_STEP, 0], r: 2.6, centres } };
  items.push(strip);
  // no ring when the map shown is not on the strip (a preset given by its Bloch matrix)
  if (delta === null) return { width: S.width, height: S.height, items, alt: 'δ: the map shown is not on this strip' };
  const x = stripX(delta);
  items.push({ kind: 'ring', ink: 'ink', x, y: S.cy, r: 15.25, width: 4.5, knockout: true, role: 'value' });
  items.push({ kind: 'form', ink: 'ink', coverage: 1, role: 'value-dot', paths: [ellipse(x, S.cy, 3.2, 3.2)] });
  return { width: S.width, height: S.height, items, alt: `δ = ${fmt(delta, 3)}` };
}
