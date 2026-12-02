/**
 * The figures of section 2, "The exact projection nearby": the snap (every iterate of
 * x ↦ 3x² − 2x³ as a further impression, its eigenvalues on a line from 0 to 1 and the distance of the
 * farthest one from 0 or 1 on a ruler of decades, ending in P), the ball seen from the side with Φ's
 * image and P's, the distance ‖Φ − P‖ beside the allowance 4η, and the small maps of the presets.
 * Each is a pure function (state, t) → DisplayList; every number comes from site/core/exact.ts.
 *
 * Meaning of t (build-up progress for the film; the page draws t = 1):
 * - snap: the impressions are printed one after another; row k appears when t ≥ k/(rows + 1),
 *   and the row of P (green) when t ≥ 0.9.
 * - ball: t ∈ [0, ½] presses the ball to Φ's image (the image of the maps (1 − s)·1 + s·T), t ∈ [½, 1]
 *   prints the pink difference; P (green) from t = 0.9.
 * - distance, small maps: t is ignored (stills).
 */
import type { DisplayList, Form, Item, Label, Pt, Ring, SubPath, TextInk } from './display.ts';
import { ellipse, phase, poly, rect } from './display.ts';
import { fmt } from './geometry.ts';
import { exact } from './exact.ts';
import { REG_ARM, REG_SCALE } from './svg.ts';

/** The largest offset a row's cross shows (as in furniture.regCrossFigure): beyond it, capped. */
export const REG_CAP = (REG_ARM * Math.SQRT2) / REG_SCALE;
import type { ExactModel, ExactState } from './exact.ts';
import type { Mat3 } from '../engine/index.ts';

const RING = { r: 6.4, width: 2.8 };
const RING_BIG = { r: 8.4, width: 3.4 };

function ring(ink: Ring['ink'], x: number, y: number, size = RING, role = '', knockout = false): Ring {
  return { kind: 'ring', ink, x, y, r: size.r, width: size.width, role, knockout };
}

function label(x: number, y: number, text: string, ink: TextInk = 'ink', anchor: Label['anchor'] = 'start', face: Label['face'] = 'text'): Label {
  return { kind: 'label', x, y, text, ink, anchor, face, size: 'label' };
}

const SUP: Record<string, string> = { '-': '⁻', '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹' };

/** An integer as superscript characters, e.g. -25 → ⁻²⁵. */
export function sup(n: number): string {
  return String(n).replace('-', '−').split('').map((c) => (c === '−' ? '⁻' : SUP[c] ?? c)).join('');
}

/** A small positive number for a label: decimals down to 10⁻³, else m·10ᵉ with two figures. */
export function sci(x: number): string {
  if (x === 0) return '0';
  if (x >= 1e-3) return fmt(x, x >= 0.1 ? 3 : 4);
  const e = Math.floor(Math.log10(x));
  let m = x / 10 ** e;
  let ee = e;
  if (Number(m.toFixed(1)) >= 10) { m /= 10; ee += 1; }
  return `${m.toFixed(1)}·10${sup(ee)}`;
}

// ---------------------------------------------------------------------------------------------
// The snap

/**
 * Geometry of the snap, in sheet units. It is printed as two figures with the same rows, side by
 * side on a wide page and one above the other on a narrow one: the line (eigenvalues from 0 to 1)
 * and the ruler of decades (with each row's value and registration cross).
 */
export const SNAP = {
  line: { width: 440, x0: 56, x1: 424 },
  dec: { width: 470, x0: 16, pitch: 9, stopX: 16 + 32 * 9 + 30, numX: 362, crossX: 444 },
  stripY: 34,
  rowsTop: 92,
  rowH: 40,
};
export const DECADES = 32;
/** The most rows printed before the middle iterates are elided. */
export const MAX_ROWS = 9;

/** Sheet x of an eigenvalue on the line from 0 to 1. */
export function linX(x: number): number {
  return SNAP.line.x0 + x * (SNAP.line.x1 - SNAP.line.x0);
}

/** The eigenvalue at a sheet x on the line, clamped to [0, 1]. */
export function linValue(x: number): number {
  return Math.min(1, Math.max(0, (x - SNAP.line.x0) / (SNAP.line.x1 - SNAP.line.x0)));
}

/** Sheet x of a distance d on the ruler of decades: 10⁰ at x0, one pitch per decade, clamped at 10⁻³². */
export function decX(d: number): number {
  const k = Math.min(DECADES, Math.max(0, -Math.log10(d)));
  return SNAP.dec.x0 + k * SNAP.dec.pitch;
}

/** Which iterates the snap prints: all if they fit, else the first MAX_ROWS − 2, a gap, and the last. */
export function shownIterates(m: ExactModel): (number | 'gap')[] {
  const n = m.iterates.length;
  if (n <= MAX_ROWS) return [...Array(n).keys()];
  return [...[...Array(MAX_ROWS - 2).keys()], 'gap', n - 1];
}

/** Height of both parts of the snap for a model. */
export function snapHeight(m: ExactModel): number {
  return SNAP.rowsTop + (shownIterates(m).length + 1) * SNAP.rowH + 4;
}

/** Sheet y of the r-th printed row. */
export function snapRowY(r: number): number {
  return SNAP.rowsTop + r * SNAP.rowH + SNAP.rowH / 2;
}

export const SNAP_WORDS = {
  linTitle: 'eigenvalues, on a line from 0 to 1',
  decTitle: 'farthest eigenvalue from 0 or 1, one hole per decade',
  defectTitle: 'defect',
  phi: 'Φ',
  p: 'P',
  gap: (n: number) => `… ${n} more steps …`,
  noLimit: 'no limit: ½ stays at ½',
  exactZero: '0',
};

function strip(x0: number, x1: number, cy: number, halfH: number, holes: Pt[], pitch: number, measures: number, role: string): Form {
  const pts: Pt[] = [];
  for (let k = 0; k <= 12; k++) { const a = -Math.PI / 2 + (Math.PI * k) / 12; pts.push([x1 + halfH * Math.cos(a), cy + halfH * Math.sin(a)]); }
  for (let k = 0; k <= 12; k++) { const a = Math.PI / 2 + (Math.PI * k) / 12; pts.push([x0 + halfH * Math.cos(a), cy + halfH * Math.sin(a)]); }
  return { kind: 'form', ink: 'ink', coverage: 1, role, paths: [poly(pts, true)], holes: { pitch: [pitch, 0], measures: [measures, 0], r: 1.9, centres: holes } };
}

/** The step of the line's holes: one every 0.05. */
export const LIN_STEP = 0.05;

/** Whether row r (of `rows` printed rows, the row of P last) is printed at progress t. */
const rowShown = (r: number, rows: number, t: number, isP: boolean) => (isP ? t >= 0.9 : t >= r / (rows + 1));

/**
 * The snap, part one: the line from 0 to 1 as a perforated ink strip (a hole every 0.05), then one row
 * per impression X₀ = Φ, X₁ = 3Φ² − 2Φ³, …: an ink ring at each eigenvalue (1 on the identity, and the
 * three of the Bloch matrix) with a pink bar to the nearer of 0 and 1. The last row is P, in green,
 * on 0 and 1 exactly. Where the iteration has no limit (an eigenvalue ½), there is no row of P.
 */
export function snapLineFigure(st: ExactState, t = 1, words = SNAP_WORDS): DisplayList {
  const m = exact(st);
  const S = SNAP, L = S.line;
  const items: Item[] = [];
  const shown = shownIterates(m);
  const rows = shown.length + 1;
  items.push(label(L.x0 - 6, 12, words.linTitle));
  const nLin = Math.round(1 / LIN_STEP);
  const holes: Pt[] = [];
  for (let i = 0; i <= nLin; i++) holes.push([linX(i * LIN_STEP), S.stripY]);
  items.push(strip(L.x0, L.x1, S.stripY, 7, holes, linX(LIN_STEP) - linX(0), LIN_STEP, 'line'));
  for (const v of [0, 0.5, 1]) items.push(label(linX(v), S.stripY + 30, v === 0.5 ? '½' : String(v), 'ink', 'middle', 'num'));
  shown.forEach((k, r) => {
    if (!rowShown(r, rows, t, false)) return;
    const y = snapRowY(r);
    if (k === 'gap') { items.push(label(linX(0.5), y + 4, words.gap(m.iterates.length - shown.length + 1), 'muted', 'middle')); return; }
    items.push(label(0, y + 4, k === 0 ? words.phi : String(k), 'ink', 'start', k === 0 ? 'text' : 'num'));
    items.push({ kind: 'outline', ink: 'ink', weight: 0.5, role: 'row', paths: [poly([[L.x0, y], [L.x1, y]])] });
    const lams = m.eigenRows[k];
    for (const l of lams) {
      if (l === 0.5) continue;
      const target = l > 0.5 ? 1 : 0;
      const w = Math.abs(linX(target) - linX(l));
      if (w > 0.3) items.push({ kind: 'form', ink: 'pink', coverage: 'a-pink', role: 'gap', paths: [rect(Math.min(linX(l), linX(target)), y - 3, w, 6)] });
    }
    items.push(ring('ink', linX(1), y, RING, 'identity-eigenvalue'));
    lams.forEach((l, i) => items.push(ring('ink', linX(l), y, RING, `eigenvalue-${i}`)));
  });
  const yP = snapRowY(shown.length);
  if (m.converged && m.pLambdas) {
    if (rowShown(shown.length, rows, t, true)) {
      items.push(label(0, yP + 4, words.p, 'green'));
      items.push({ kind: 'outline', ink: 'green', weight: 0.8, role: 'p-row', paths: [poly([[L.x0, yP], [L.x1, yP]])] });
      items.push(ring('green', linX(1), yP, RING, 'p-identity'));
      m.pLambdas.forEach((l, i) => items.push(ring('green', linX(l), yP, RING, `p-eigenvalue-${i}`)));
    }
  } else items.push(label(L.x0, yP + 4, words.noLimit, 'muted'));
  const alt = `The impressions of x ↦ 3x² − 2x³ applied to Φ: the eigenvalues ${st.lambdas.map((l) => fmt(l, 3)).join(', ')} move to ${m.pLambdas ? m.pLambdas.join(', ') : 'no limit'} in ${m.iterates.length - 1} steps.`;
  return { width: L.width, height: snapHeight(m), items, alt };
}

/**
 * The snap, part two, on the same rows: the ruler of decades as a perforated ink strip (a hole per
 * decade, 10⁰ to 10⁻³²); for each impression a pink ring at the distance of its farthest eigenvalue
 * from 0 or 1 (computed as d ↦ d²(3 − 2d), see `distanceOrbit`), the value, and a registration cross
 * printed twice, offset by the defect ‖Xₖ² − Xₖ‖ of that impression. The row of P: a green ring at
 * the exact 0 past the end of the ruler, and its cross in register.
 */
export function snapDecadesFigure(st: ExactState, t = 1, words = SNAP_WORDS): DisplayList {
  const m = exact(st);
  const S = SNAP, D = S.dec;
  const items: Item[] = [];
  const shown = shownIterates(m);
  const rows = shown.length + 1;
  items.push(label(D.x0 - 6, 12, words.decTitle));
  items.push(label(D.crossX, S.stripY + 30, words.defectTitle, 'ink', 'middle'));
  const holes: Pt[] = [];
  for (let k = 0; k <= DECADES; k++) holes.push([D.x0 + k * D.pitch, S.stripY]);
  items.push(strip(D.x0, D.x0 + DECADES * D.pitch, S.stripY, 7, holes, D.pitch, 1, 'decades'));
  for (let k = 0; k <= DECADES; k += 8) items.push(label(D.x0 + k * D.pitch, S.stripY + 30, `10${sup(-k)}`, 'ink', 'middle'));
  items.push(label(D.stopX, S.stripY + 30, words.exactZero, 'green', 'middle', 'num'));
  shown.forEach((k, r) => {
    if (!rowShown(r, rows, t, false) || k === 'gap') return;
    const y = snapRowY(r);
    items.push({ kind: 'outline', ink: 'ink', weight: 0.5, role: 'row', paths: [poly([[D.x0, y], [D.x0 + DECADES * D.pitch, y]])] });
    const d = m.worst[k];
    if (d === 0) items.push(ring('ink', D.stopX, y, RING, 'worst'));
    else items.push(ring('pink', decX(d), y, RING, 'worst'));
    items.push(label(D.numX, y + 4, sci(d), d === 0 ? 'ink' : 'pink', 'start'));
    items.push({ kind: 'regcross', x: D.crossX, y, eta: Math.min(m.iterateDefects[k], REG_CAP) });
  });
  if (m.converged && m.pLambdas && rowShown(shown.length, rows, t, true)) {
    const y = snapRowY(shown.length);
    items.push(ring('green', D.stopX, y, RING, 'p-worst'));
    items.push(label(D.numX, y + 4, '0', 'green', 'start'));
    items.push({ kind: 'regcross', x: D.crossX, y, eta: 0 });
  }
  const alt = `Distance of the farthest eigenvalue from 0 or 1, step by step: ${shown.filter((k): k is number => k !== 'gap').map((k) => sci(m.worst[k])).join(', ')}${m.converged ? ', then 0 for P' : ''}.`;
  return { width: D.width, height: snapHeight(m), items, alt };
}

// ---------------------------------------------------------------------------------------------
// The ball, from the side

export const BALL2 = { width: 360, height: 340, cx: 180, cy: 170, R: 140 };

/** The 2×2 block of a Bloch matrix on (x, z). */
export function xzBlock(T: Mat3): [[number, number], [number, number]] {
  return [[T[0][0], T[0][2]], [T[2][0], T[2][2]]];
}

type B2 = [[number, number], [number, number]];
const det2 = (B: B2) => B[0][0] * B[1][1] - B[0][1] * B[1][0];
const fro2 = (B: B2) => Math.hypot(B[0][0], B[0][1], B[1][0], B[1][1]);

/** The image of the unit disc under B, as a closed polyline in the sheet frame (z up). */
function discImage(B: B2, cx: number, cy: number, R: number, n = 120): SubPath {
  const pts: Pt[] = [];
  for (let k = 0; k < n; k++) {
    const a = (2 * Math.PI * k) / n, u = Math.cos(a), v = Math.sin(a);
    pts.push([cx + R * (B[0][0] * u + B[0][1] * v), cy - R * (B[1][0] * u + B[1][1] * v)]);
  }
  return poly(pts, true);
}

/** The rank of P's 2×2 block (P is idempotent, so its block's rank is its trace, rounded). */
function rank2(B: B2): number {
  return Math.round(B[0][0] + B[1][1]);
}

/**
 * The end points ±s·e of the image of the unit disc under a rank-one 2×2 block B = s·e fᵀ
 * (s = Frobenius norm = the only singular value; e the direction of B's larger column).
 */
export function segmentEnds(B: B2): [[number, number], [number, number]] {
  const s = fro2(B);
  const c0 = Math.hypot(B[0][0], B[1][0]), c1 = Math.hypot(B[0][1], B[1][1]);
  const e = c0 >= c1 ? [B[0][0] / c0, B[1][0] / c0] : [B[0][1] / c1, B[1][1] / c1];
  return [[s * e[0], s * e[1]], [-s * e[0], -s * e[1]]];
}

export const BALL2_WORDS = {
  phi: 'Φ',
  p: 'P',
  pOut: (by: string) => `P leaves the ball by ${by}`,
  noP: 'no P',
};

/**
 * The ball of qubit states from the side (x across, z up), to scale, holes in the cyan 0.1 apart.
 * The ink outline is the image of the ball under Φ, the green line or circle its image under P, and
 * the pink form is where the two images differ (even-odd fill of both outlines). Where P is not
 * positive its image reaches outside the ball, and the figure shows it doing so.
 */
export function ballFigure2(st: ExactState, t = 1, words = BALL2_WORDS): DisplayList {
  const B = BALL2;
  const m = exact(st);
  const items: Item[] = [];
  const press = phase(t, 0, 0.5);
  const Tb = xzBlock(m.T);
  const Bt: B2 = [[1 - press + press * Tb[0][0], press * Tb[0][1]], [press * Tb[1][0], 1 - press + press * Tb[1][1]]];
  const pitch = 0.1 * B.R, hr = 0.145 * pitch;
  const inv = Math.abs(det2(Bt)) > 1e-9 ? [[Bt[1][1] / det2(Bt), -Bt[0][1] / det2(Bt)], [-Bt[1][0] / det2(Bt), Bt[0][0] / det2(Bt)]] : null;
  const insideImage = (x: number, z: number) => {
    if (!inv) return false;
    const u = inv[0][0] * x + inv[0][1] * z, v = inv[1][0] * x + inv[1][1] * z;
    return u * u + v * v <= 1;
  };
  const centres: Pt[] = [];
  const n = Math.floor(1 / 0.1);
  for (let i = -n; i <= n; i++) for (let j = -n; j < n; j++) {
    const x = i * 0.1, z = (j + 0.5) * 0.1;
    const rr = hr / B.R;
    if (Math.hypot(x, z) + rr > 1) continue;
    let clear = true;
    for (let a = 0; a < 8 && clear; a++) if (insideImage(x + rr * Math.cos(a * Math.PI / 4), z + rr * Math.sin(a * Math.PI / 4))) clear = false;
    if (clear && !insideImage(x, z)) centres.push([B.cx + x * B.R, B.cy - z * B.R]);
  }
  items.push({ kind: 'form', ink: 'cyan', coverage: 'a-cyan', role: 'ball', paths: [ellipse(B.cx, B.cy, B.R, B.R)], holes: { pitch: [pitch, pitch], measures: [0.1, 0.1], r: hr, centres } });
  const phiPath = discImage(Bt, B.cx, B.cy, B.R);
  const P = m.TP ? xzBlock(m.TP) : null;
  const rk = P ? rank2(P) : -1;
  if (t >= 0.5 && P) {
    const paths = [phiPath];
    if (rk === 2) paths.push(discImage(P, B.cx, B.cy, B.R));
    items.push({ kind: 'form', ink: 'pink', coverage: 'a-pink', role: 'difference', paths });
  }
  items.push({ kind: 'outline', ink: 'ink', weight: 1.1, role: 'once', paths: [phiPath] });
  if (t >= 0.9 && P) {
    if (rk === 2) items.push({ kind: 'outline', ink: 'green', weight: 1.5, role: 'exact', paths: [discImage(P, B.cx, B.cy, B.R)] });
    else if (rk === 1) {
      const [a, b] = segmentEnds(P);
      items.push({ kind: 'outline', ink: 'green', weight: 1.8, role: 'exact', paths: [poly([[B.cx + B.R * a[0], B.cy - B.R * a[1]], [B.cx + B.R * b[0], B.cy - B.R * b[1]]])] });
      // where P's image leaves the ball, its two ends are marked
      if (Math.hypot(a[0], a[1]) > 1 + 1e-9) for (const e of [a, b]) items.push(ring('green', B.cx + B.R * e[0], B.cy - B.R * e[1], RING, 'exact-end'));
    } else items.push(ring('green', B.cx, B.cy, RING_BIG, 'exact'));
  }
  // labels: Φ at the top right of its image, P at the end of its image
  if (t >= 0.9) {
    if (P && rk === 1) {
      const [a] = segmentEnds(P);
      const s = Math.hypot(a[0], a[1]);
      const ex = B.cx + B.R * a[0], ey = B.cy - B.R * a[1];
      const right = ex >= B.cx;
      items.push(label(ex + (right ? -4 : 4), ey + (a[1] >= 0 ? -10 : 18), m.pPositive === false ? words.pOut(fmt(s - 1, 3)) : words.p, 'green', right ? 'end' : 'start'));
    } else if (P) items.push(label(B.cx + B.R * 0.74, B.cy - B.R * 0.74 - 6, words.p, 'green', 'start'));
    else items.push(label(B.cx, B.cy - B.R - 8, words.noP, 'muted', 'middle'));
  }
  const alt = `The ball of qubit states from the side: Φ presses it to the ink outline; P ${P ? (rk === 2 ? 'keeps the whole disc' : rk === 1 ? 'flattens it onto a line' : 'sends it to the centre') : 'is not defined'}.`;
  return { width: B.width, height: B.height, items, alt };
}

// ---------------------------------------------------------------------------------------------
// The distance beside its allowance

export const DIST = { width: 420, height: 150, x0: 6, x1: 406, max: 0.5, step: 0.01 };

export function distX(v: number): number {
  return DIST.x0 + (Math.min(v, DIST.max) / DIST.max) * (DIST.x1 - DIST.x0);
}

export const DIST_WORDS = {
  dist: (v: string) => `‖Φ − P‖ on hermitian matrices = ${v}, computed`,
  noDist: 'no P, so no distance',
  bound: (v: string) => `4η = ${v}, the first theorem's bound`,
  noClaim: (v: string) => `4η = ${v}: no claim, η is above 1/16`,
  notPositive: (v: string) => `4η = ${v}: no claim, Φ is not positive`,
  beyond: (v: string) => `${v}, beyond the scale`,
};

/**
 * The distance ‖Φ − P‖_sa as a pink bar perforated every 0.01 (one hole per hundredth), above the
 * theorem's allowance 4η as an ink outline, with yellow under it where the theorem applies (and a
 * dashed outline, no yellow, where it claims nothing). Scale 0 to 0.5.
 */
export function distanceFigure(st: ExactState, words = DIST_WORDS): DisplayList {
  const D = DIST;
  const m = exact(st);
  const items: Item[] = [];
  const yA = 34, yB = 92, h = 16;
  const pitch = distX(D.step) - distX(0);
  if (m.distP !== null) {
    const w = distX(m.distP) - D.x0;
    const centres: Pt[] = [];
    for (let k = 1; (k + 0.5) * pitch < w; k++) centres.push([D.x0 + k * pitch, yA + h / 2]);
    items.push({ kind: 'form', ink: 'pink', coverage: 'a-pink', role: 'distance', paths: [rect(D.x0, yA, Math.max(w, 0.5), h)], holes: { pitch: [pitch, 0], measures: [D.step, 0], r: 2.1, centres } });
    const v = sci(m.distP);
    items.push(label(D.x0, yA - 8, m.distP > D.max ? words.beyond(words.dist(v)) : words.dist(v)));
  } else items.push(label(D.x0, yA - 8, words.noDist, 'muted'));
  const wb = distX(m.bound4) - D.x0;
  if (m.inside) items.push({ kind: 'form', ink: 'yellow', coverage: 1, role: 'applies', paths: [rect(D.x0, yB, wb, h)] });
  items.push({ kind: 'outline', ink: 'ink', weight: 1, role: 'bound', paths: [rect(D.x0, yB, wb, h)], dash: m.inside ? undefined : [4, 3] });
  const v4 = fmt(m.bound4, 4);
  const lb = m.inside ? words.bound(v4) : m.phiPositive ? words.noClaim(v4) : words.notPositive(v4);
  items.push(label(D.x0, yB - 8, m.bound4 > D.max ? words.beyond(lb) : lb));
  for (let k = 0; k <= 5; k++) items.push(label(distX(k / 10), D.height - 8, fmt(k / 10, 1), 'ink', k === 0 ? 'start' : k === 5 ? 'end' : 'middle', 'num'));
  const alt = `‖Φ − P‖ = ${m.distP === null ? 'undefined' : fmt(m.distP, 4)} beside 4η = ${v4}.`;
  return { width: D.width, height: D.height, items, alt };
}

// ---------------------------------------------------------------------------------------------
// The presets as small maps

export const SMALL2 = { width: 120, height: 120, c: 60, R: 52 };

/** A preset as a small still: the ball, Φ's image, the pink difference, P in green. */
export function smallMapFigure(st: ExactState): DisplayList {
  const S = SMALL2;
  const m = exact(st);
  const items: Item[] = [];
  items.push({ kind: 'form', ink: 'cyan', coverage: 'a-cyan', role: 'ball', paths: [ellipse(S.c, S.c, S.R, S.R)] });
  const phiPath = discImage(xzBlock(m.T), S.c, S.c, S.R, 72);
  const P = m.TP ? xzBlock(m.TP) : null;
  const rk = P ? rank2(P) : -1;
  if (P) items.push({ kind: 'form', ink: 'pink', coverage: 'a-pink', role: 'difference', paths: rk === 2 ? [phiPath, discImage(P, S.c, S.c, S.R, 72)] : [phiPath] });
  items.push({ kind: 'outline', ink: 'ink', weight: 0.9, role: 'once', paths: [phiPath] });
  if (P && rk === 2) items.push({ kind: 'outline', ink: 'green', weight: 1.3, role: 'exact', paths: [discImage(P, S.c, S.c, S.R, 72)] });
  else if (P && rk === 1) {
    const [a, b] = segmentEnds(P);
    items.push({ kind: 'outline', ink: 'green', weight: 1.6, role: 'exact', paths: [poly([[S.c + S.R * a[0], S.c - S.R * a[1]], [S.c + S.R * b[0], S.c - S.R * b[1]]])] });
    // where P's image leaves the ball (P not positive), its two ends are ringed, as on the large view
    if (Math.hypot(a[0], a[1]) > 1 + 1e-9) for (const e of [a, b]) items.push(ring('green', S.c + S.R * e[0], S.c - S.R * e[1], { r: 3.5, width: 1.4 }, 'exact-end'));
  } else if (P) items.push(ring('green', S.c, S.c, { r: 4, width: 2 }, 'exact'));
  return { width: S.width, height: S.height, items, alt: `η ${fmt(m.eta, 4)}` };
}
