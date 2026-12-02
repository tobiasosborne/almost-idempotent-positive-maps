/**
 * The figures of section 5, "Cutting along a projection": the Peirce decomposition of a hermitian
 * 3×3 matrix a with respect to a projection p (engine `peirce.ts`).
 *
 * The state is a unit vector v in the upper half of the unit sphere of ℝ³ (given by its first two
 * coordinates), a rank (1 or 2) and a seed for a. The projection p is onto the line through v
 * (rank one) or onto the plane at right angles to v (rank two). The matrix is redrawn in a basis
 * adapted to p: the range of p first, then its complement. The basis is R e₁, R e₂, R e₃ (reordered
 * so the range comes first), where R is the rotation about the axis e₃ × v that takes e₃ to v;
 * it depends continuously on v on the whole upper half-sphere.
 *
 * Each entry is drawn by its modulus: a flat bar from the left edge of its cell, as long as the
 * modulus, with the entry printed above it. Cyan is the matrix a; p∘a is printed in green over it:
 * the Jordan product with p scales each block by 1, ½ or 0, so the green covers the cyan fully, by
 * exactly half, or not at all. Holes are punched on a fixed pitch along every bar, so counting them
 * measures it. One figure; the cuts along p carry handles, and dragging them sets the rank.
 *
 * Meaning of t (build-up for the film; the page draws t = 1): t ∈ [0, ½] the basis turns from the
 * standard one (reordered) to the adapted one, through the rotations by the fraction 2t of the
 * angle, and a is shown in each intermediate basis; t ∈ [½, 1] the green prints, as s·(p∘a) with
 * s = 2t − 1 (that is (s·p)∘a); the cuts along p appear at t = ½.
 */
import type { DisplayList, Item, Label, Pt, TextInk } from './display.ts';
import { ellipse, phase, poly } from './display.ts';
import {
  adjoint, fromRows, get, jordan, mul, opNorm, peirce, peirceResiduals, projectionOnto, randomHermitian, rng, scale, sub,
} from '../engine/index.ts';
import type { CMat, Complex } from '../engine/index.ts';

export type Section5State = {
  /** First two coordinates of the unit vector v, x² + y² ≤ 1; v₃ = √(1 − x² − y²) ≥ 0. */
  v: [number, number];
  rank: 1 | 2;
  /** Seed of the matrix a (engine `randomHermitian`, scaled to norm 1). */
  seed: number;
};

export const DEFAULT5: Section5State = { v: [0.42, 0.3], rank: 1, seed: 7 };

/** The unit vector v of the state. */
export function unitV(v: [number, number]): [number, number, number] {
  const r2 = v[0] * v[0] + v[1] * v[1];
  if (r2 >= 1) { const r = Math.sqrt(r2); return [v[0] / r, v[1] / r, 0]; }
  return [v[0], v[1], Math.sqrt(1 - r2)];
}

/** The rotation R (3×3 real, rows) about e₃ × v taking e₃ to v, by the fraction s of its angle. */
export function rotationTo(v: [number, number, number], s = 1): number[][] {
  const [x, y, z] = v;
  const angle = Math.acos(Math.max(-1, Math.min(1, z))) * s;
  const h = Math.hypot(x, y);
  if (h < 1e-15) return [[1, 0, 0], [0, 1, 0], [0, 0, 1]];
  const k = [-y / h, x / h, 0]; // unit axis e₃ × v / |e₃ × v|
  const c = Math.cos(angle), sn = Math.sin(angle), C = 1 - c;
  return [
    [c + k[0] * k[0] * C, k[0] * k[1] * C - k[2] * sn, k[0] * k[2] * C + k[1] * sn],
    [k[1] * k[0] * C + k[2] * sn, c + k[1] * k[1] * C, k[1] * k[2] * C - k[0] * sn],
    [k[2] * k[0] * C - k[1] * sn, k[2] * k[1] * C + k[0] * sn, c + k[2] * k[2] * C],
  ];
}

/** The matrix a of a seed: a random hermitian 3×3 matrix (engine), scaled to operator norm 1. */
export function matrixA(seed: number): CMat {
  const a = randomHermitian(rng(seed), 3);
  return scale(1 / opNorm(a), a);
}

/** The adapted basis as a unitary U (columns): the range of p first. At s < 1, the partial rotation. */
export function adaptedBasis(st: Section5State, s = 1): CMat {
  const R = rotationTo(unitV(st.v), s);
  const col = (j: number) => [R[0][j], R[1][j], R[2][j]];
  // rank 1: range = R e₃ (= v at s = 1), then R e₁, R e₂; rank 2: range = R e₁, R e₂, then R e₃
  const order = st.rank === 1 ? [2, 0, 1] : [0, 1, 2];
  const cols = order.map(col);
  return fromRows([0, 1, 2].map((i) => cols.map((c) => c[i])));
}

/** Which Peirce block a cell (i, j) of the adapted basis lies in: 1, ½ or 0. */
export function blockOf(rank: number, i: number, j: number): 1 | 0.5 | 0 {
  const a = i < rank, b = j < rank;
  return a && b ? 1 : !a && !b ? 0 : 0.5;
}

export type PeirceModel = {
  p: CMat; a: CMat; U: CMat;
  /** a, and the three pieces and their products with p, in the adapted basis. */
  aU: CMat;
  pieces: { one: CMat; half: CMat; zero: CMat };
  products: { one: CMat; half: CMat; zero: CMat };
  /** Engine residuals (operator norms): sum, p∘a₁ − a₁, p∘a½ − ½a½, p∘a₀, a₁∘a₀; and ‖p² − p‖. */
  residuals: { sum: number; one: number; half: number; zero: number; oneTimesZero: number; idempotent: number };
};

const toBasis = (U: CMat, m: CMat) => mul(mul(adjoint(U), m), U);

/** Everything section 5 prints, from the engine. */
export function peirceModel(st: Section5State): PeirceModel {
  const U = adaptedBasis(st);
  const cols: CMat[] = [];
  for (let j = 0; j < st.rank; j++) cols.push(fromRows([[get(U, 0, j)], [get(U, 1, j)], [get(U, 2, j)]]));
  const p = projectionOnto(cols);
  const a = matrixA(st.seed);
  const pc = peirce(p, a);
  const r = peirceResiduals(p, a);
  return {
    p, a, U, aU: toBasis(U, a),
    pieces: { one: toBasis(U, pc.one), half: toBasis(U, pc.half), zero: toBasis(U, pc.zero) },
    products: { one: toBasis(U, jordan(p, pc.one)), half: toBasis(U, jordan(p, pc.half)), zero: toBasis(U, jordan(p, pc.zero)) },
    residuals: { ...r, idempotent: opNorm(sub(mul(p, p), p)) },
  };
}

/** The piece of a, and its product with p, that a cell belongs to, read in that cell. */
export function cellEntries(m: PeirceModel, rank: number, i: number, j: number): { a: Complex; piece: Complex; product: Complex; block: 1 | 0.5 | 0 } {
  const block = blockOf(rank, i, j);
  const key = block === 1 ? 'one' : block === 0 ? 'zero' : 'half';
  return { a: get(m.aU, i, j), piece: get(m.pieces[key], i, j), product: get(m.products[key], i, j), block };
}

/**
 * Geometry of the grid: cells of side C; in each cell the modulus of the entry is a bar from the
 * cell's left edge, L sheet units per unit of modulus and W high. Every entry has modulus at most
 * ‖a‖ = 1 and L + 2·12 < C, so a bar never leaves its cell (tested).
 */
export const GRID = { width: 700, height: 690, x0: 46, y0: 62, C: 200, L: 172, W: 54 };

/** The hole step along every bar: one hole every 0.125 of modulus. */
export const HOLE5 = 0.125;
export const HOLE_R5 = 4.2;

/** Cell geometry: top-left corner, the bar's start and centre line, the entry's baseline. */
export function cellGeometry(i: number, j: number) {
  const X = GRID.x0 + GRID.C * j, Y = GRID.y0 + GRID.C * i;
  return { X, Y, barX: X + 14, barY: Y + 118, text: [X + 14, Y + 72] as Pt };
}

/** The bar of modulus |z| in a cell: its corners, its holes and its length. */
export function modulusBar(i: number, j: number, z: Complex): { pts: Pt[]; holes: Pt[]; len: number } {
  const g = cellGeometry(i, j), l = Math.hypot(z.re, z.im) * GRID.L, w = GRID.W / 2;
  const pts: Pt[] = [[g.barX, g.barY - w], [g.barX + l, g.barY - w], [g.barX + l, g.barY + w], [g.barX, g.barY + w]];
  const pitch = HOLE5 * GRID.L, holes: Pt[] = [];
  for (let k = 0; (k + 0.5) * pitch + HOLE_R5 <= l; k++) holes.push([g.barX + (k + 0.5) * pitch, g.barY]);
  return { pts, holes, len: l };
}

/** An entry as text: "0.42 − 0.13i", with true minus signs. */
export function entryText(z: Complex): string {
  const r = (x: number) => Math.abs(x).toFixed(2);
  const re = Number(r(z.re)) === 0 ? '' : (z.re < 0 ? '−' : '') + r(z.re);
  const im = Number(r(z.im)) === 0 ? '' : r(z.im) + 'i';
  if (!re && !im) return '0';
  if (!im) return re;
  if (!re) return (z.im < 0 ? '−' : '') + im;
  return `${re} ${z.im < 0 ? '−' : '+'} ${im}`;
}

/** The words of the grid; the page passes its own from the content file. */
export const GRID_WORDS = {
  factor: (f: string) => `×${f}`,
};

function label(x: number, y: number, text: string, ink: TextInk = 'ink', anchor: Label['anchor'] = 'start', face: Label['face'] = 'text', size: Label['size'] = 'label'): Label {
  return { kind: 'label', x, y, text, ink, anchor, face, size };
}

/** Where the cut after the first `rank` rows and columns runs (sheet units). */
export const cutAt = (rank: number) => GRID.x0 + rank * GRID.C;

/** The cut handles: at the top of the vertical cut and the left of the horizontal one. */
export function cutHandles(rank: number): { top: Pt; left: Pt } {
  const c = cutAt(rank), r = GRID.y0 + rank * GRID.C;
  return { top: [c, GRID.y0 - 30], left: [GRID.x0 - 30, r] };
}

/** The rank whose cut is nearer a sheet position (dragging a handle). */
export function rankNear(x: number, y: number): 1 | 2 {
  const d = (k: number) => Math.min(Math.abs(x - cutAt(k)), Math.abs(y - (GRID.y0 + k * GRID.C)));
  return d(1) <= d(2) ? 1 : 2;
}

/** The brackets of the matrix (near-black), and the cuts along p with their handles (green). */
function frame(rank: number, show: boolean): Item[] {
  const { x0, y0, C } = GRID, s = 3 * C, items: Item[] = [];
  const br = (x: number, dir: number) => poly([[x + dir * 9, y0], [x, y0], [x, y0 + s], [x + dir * 9, y0 + s]]);
  items.push({ kind: 'outline', ink: 'ink', weight: 1.4, role: 'brackets', paths: [br(x0 - 4, 1), br(x0 + s + 4, -1)] });
  if (show) {
    const c = cutAt(rank), r = y0 + rank * C, h = cutHandles(rank);
    items.push({ kind: 'outline', ink: 'green', weight: 2.6, role: 'cut', paths: [poly([[c, h.top[1]], [c, y0 + s + 12]]), poly([[h.left[0], r], [x0 + s + 12, r]])] });
    // the handles: a filled knob at the outer end of each cut, the thing to take hold of
    items.push({ kind: 'form', ink: 'green', coverage: 1, role: 'cut-handle', paths: [ellipse(h.top[0], h.top[1], 11, 11), ellipse(h.left[0], h.left[1], 11, 11)] });
  }
  return items;
}

const HALF = '½';
const factorName = (b: 1 | 0.5 | 0) => (b === 1 ? '1' : b === 0 ? '0' : HALF);

/** The factor of each block, in green at its top-left corner. */
function blockLabels(rank: number, words: typeof GRID_WORDS): Item[] {
  const { x0, y0, C } = GRID, items: Item[] = [];
  const corners: [number, number, 1 | 0.5 | 0][] = [[0, 0, 1], [0, rank, 0.5], [rank, 0, 0.5], [rank, rank, 0]];
  for (const [i, j, b] of corners) items.push(label(x0 + C * j + 14, y0 + C * i + 30, words.factor(factorName(b)), 'green', 'start', 'text', 'small'));
  return items;
}

/**
 * The figure: a in the adapted basis, each entry a pale cyan bar with a cyan outline as long as its
 * modulus, its value printed above; p∘a printed in green over it, from the same edge and with the
 * same holes, so the green covers the cyan fully in the block a₁, by half in a½ and not at all in a₀.
 */
export function gridFigure(st: Section5State, t = 1, words = GRID_WORDS, model = peirceModel(st)): DisplayList {
  const items: Item[] = [];
  const s1 = phase(t, 0, 0.5), s2 = phase(t, 0.5, 1);
  // the basis shown: the partial rotation while t < ½
  const aU = s1 < 1 ? toBasis(adaptedBasis(st, s1), model.a) : model.aU;
  items.push(...frame(st.rank, s1 >= 1));
  for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) {
    const g = cellGeometry(i, j);
    const z = get(aU, i, j);
    const bar = modulusBar(i, j, z);
    if (bar.len > 0.5) {
      items.push({ kind: 'form', ink: 'cyan', coverage: 0.4, role: `a-${i}${j}`, paths: [poly(bar.pts, true)],
        holes: { pitch: [HOLE5 * GRID.L, 0], measures: [HOLE5, 0], r: HOLE_R5, centres: bar.holes } });
      items.push({ kind: 'outline', ink: 'cyan', weight: 1.6, role: `outline-${i}${j}`, paths: [poly(bar.pts, true)] });
    }
    items.push(label(g.text[0], g.text[1], entryText(z), 'ink', 'start', 'text', 'small'));
    if (s2 > 0) {
      const e = cellEntries(model, st.rank, i, j);
      const gb = modulusBar(i, j, { re: e.product.re * s2, im: e.product.im * s2 });
      if (gb.len > 0.5) {
        items.push({ kind: 'form', ink: 'green', coverage: 0.9, role: `pa-${i}${j}`, paths: [poly(gb.pts, true)],
          holes: { pitch: [HOLE5 * GRID.L, 0], measures: [HOLE5, 0], r: HOLE_R5, centres: gb.holes } });
      }
    }
  }
  if (s1 >= 1) items.push(...blockLabels(st.rank, words));
  const alt = `The matrix a in a basis adapted to p of rank ${st.rank}, and p∘a in green over it: the block a₁ is covered fully, the blocks a½ by half, a₀ not at all.`;
  return { width: GRID.width, height: GRID.height, items, alt };
}

/** The direction pad: unit vectors seen from above (x across, y up), the line or plane of p in green. */
export const PAD = { width: 240, height: 240, cx: 120, cy: 120, R: 100 };

export const PAD_WORDS = { e1: 'e₁', e2: 'e₂', e3: 'e₃', v: 'v' };

/**
 * The pad: the unit disc (the upper half-sphere seen from above), in near-black hairline; the image of
 * p's range on it in green: for rank one the segment of the line through ±v, for rank two the great
 * circle at right angles to v, which projects to an ellipse with half-axes 1 and v₃; the ring at v.
 */
export function padFigure(st: Section5State, words = PAD_WORDS): DisplayList {
  const { cx, cy, R } = PAD, items: Item[] = [];
  const v = unitV(st.v);
  const at = (x: number, y: number): Pt => [cx + R * x, cy - R * y];
  items.push({ kind: 'outline', ink: 'ink', weight: 1, role: 'sphere', paths: [ellipse(cx, cy, R, R)] });
  items.push({ kind: 'outline', ink: 'ink', weight: 0.5, role: 'axes', paths: [poly([[cx - R, cy], [cx + R, cy]]), poly([[cx, cy - R], [cx, cy + R]])] });
  if (st.rank === 1) {
    items.push({ kind: 'outline', ink: 'green', weight: 3, role: 'range', paths: [poly([at(-v[0], -v[1]), at(v[0], v[1])])] });
  } else {
    // the unit circle of the plane ⊥ v: u(θ) = cos θ·n₁ + sin θ·n₂, seen from above
    const R3 = rotationTo(v);
    const n1 = [R3[0][0], R3[1][0]], n2 = [R3[0][1], R3[1][1]];
    const pts: Pt[] = [];
    for (let k = 0; k <= 96; k++) { const th = (2 * Math.PI * k) / 96; pts.push(at(Math.cos(th) * n1[0] + Math.sin(th) * n2[0], Math.cos(th) * n1[1] + Math.sin(th) * n2[1])); }
    items.push({ kind: 'outline', ink: 'green', weight: 3, role: 'range', paths: [poly(pts, true)] });
  }
  const V = at(v[0], v[1]);
  items.push({ kind: 'ring', ink: 'green', x: V[0], y: V[1], r: 12, width: 5, role: 'v' });
  items.push(label(V[0] + 17, V[1] - 12, words.v, 'green', 'start', 'text', 'small'));
  items.push(label(cx + R + 4, cy + 4, words.e1, 'muted'));
  items.push(label(cx, cy - R - 6, words.e2, 'muted', 'middle'));
  // e₃ is the centre; its name sits beside it, at right angles to the direction of v (off the line ±v)
  const h = Math.hypot(v[0], v[1]) || 1, px = h > 1e-9 ? v[1] / h : 0, py = h > 1e-9 ? v[0] / h : 1;
  items.push(label(cx + 16 * px, cy + 16 * py + 4, words.e3, 'muted', 'middle'));
  return { width: PAD.width, height: PAD.height, items, alt: `p: rank ${st.rank}, v = (${v.map((x) => x.toFixed(2)).join(', ')})` };
}

/** The pad's state from a sheet position: v from (x, y), clamped to the disc. */
export function padV(sx: number, sy: number): [number, number] {
  let x = (sx - PAD.cx) / PAD.R, y = (PAD.cy - sy) / PAD.R;
  const r = Math.hypot(x, y);
  if (r > 0.995) { x *= 0.995 / r; y *= 0.995 / r; }
  return [x, y];
}
