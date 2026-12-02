/**
 * The figures of section 3, "Why the product turns Jordan": the product of two observables printed
 * twice, ab in near-black and ba in pink, over each other.
 *
 * The observables are a = a·σ and b = b·σ for two unit Bloch vectors a, b on the upper half of the
 * sphere (the reader moves them on a disc that shows the half-sphere from above). Then ab and ba are
 * 2×2 matrices with entries in the unit disc of the complex plane, and ba = (ab)† (a, b hermitian).
 * ab = a∘b + ½[a, b] and ba = a∘b − ½[a, b]: the two impressions agree on the Jordan product and
 * are out of register by exactly the commutator. They coincide if and only if a and b commute.
 *
 * The figure is the 2×2 matrix drawn as four large cells. Each cell is a window on the complex plane
 * (real across, imaginary up, its centre is 0, marked by a small cross) and the entry of each product
 * is printed at its value as a square of side S centred there, like a block of type. The
 *   squares of ab and ba overlap where the two impressions agree: that part is printed green, and
 *   its centre is exactly the entry of a∘b. Where only one of them prints, pink (the misregistration,
 *   whose width across and in height are the real and imaginary parts of the commutator entry).
 *   The ab square is outlined in near-black. A green ring marks a∘b when the squares no longer
 *   overlap. (A second study, rings joined by a pink band, was made and set aside; see
 *   design/renders/sheet3-study-b-rings.png.)
 *
 * With the transpose on, the figure shows the products of the images aᵀ, bᵀ: aᵀbᵀ in near-black and
 * bᵀaᵀ in pink, and a thin near-black circle marks the image (ab)ᵀ of the product, which lands on
 * bᵀaᵀ: the map has reversed the order. The image (a∘b)ᵀ is aᵀ∘bᵀ, the green.
 *
 * Meaning of t (film; the page draws t = 1): t ∈ [0, ½] the near-black impression is printed alone;
 * t ∈ [½, 1] the pink impression slides from the place of ab to the place of ba (the impression
 * printed at ab − s[a, b], s = 2t − 1), so the misregistration grows to the commutator; green and the
 * image circle are printed from t = 0.9. Every intermediate print is a true matrix.
 */
import type { DisplayList, Item, Label, Pt, SubPath, TextInk } from './display.ts';
import { ellipse, phase, poly, rect } from './display.ts';
import {
  commutator, defectNormUnitalQubit, fromBloch, get, jordan, mul, opNorm, sub, transpose, IDENTITY_T, TRANSPOSE_T,
} from '../engine/index.ts';
import type { CMat, Complex } from '../engine/index.ts';

/** A point of the control disc: the first two coordinates of a unit Bloch vector with z ≥ 0. */
export type DiscPt = [number, number];

export type Section3State = { a: DiscPt; b: DiscPt; transpose: boolean };

/** The unit Bloch vector of a point of the disc (clamped to the disc). */
export function bloch(p: DiscPt): [number, number, number] {
  const r = Math.hypot(p[0], p[1]);
  if (r >= 1) return [p[0] / r, p[1] / r, 0];
  return [p[0], p[1], Math.sqrt(1 - r * r)];
}

/** Presets: a general pair; X and Y (on the rim); a real pair (both in the x–z plane); a commuting pair (b = a). */
export const PRESET_GENERAL: { a: DiscPt; b: DiscPt } = { a: [0.2, 0.3], b: [0.45, 0.1] };
export const PRESET_XY: { a: DiscPt; b: DiscPt } = { a: [1, 0], b: [0, 1] };
export const PRESET_REAL: { a: DiscPt; b: DiscPt } = { a: [-0.6, 0], b: [0.8, 0] };
export const PRESET_COMMUTING: { a: DiscPt; b: DiscPt } = { a: [0.45, -0.3], b: [0.45, -0.3] };

export type JordanModel = {
  /** The observables as given and the ones shown (their transposes with the transpose on). */
  a: CMat; b: CMat; A: CMat; B: CMat;
  /** The two impressions AB, BA, the Jordan product, the commutator AB − BA. */
  AB: CMat; BA: CMat; J: CMat; C: CMat;
  /** With the transpose: the images (ab)ᵀ and (a∘b)ᵀ. */
  imageAB: CMat | null; imageJ: CMat | null;
  /** ‖AB − BA‖ (operator norm), and ‖Φ(ab) − Φ(b)Φ(a)‖, ‖Φ(ab) − Φ(a)Φ(b)‖, ‖Φ(a∘b) − Φ(a)∘Φ(b)‖. */
  commNorm: number; reversed: number; kept: number; jordanKept: number;
  /** ‖Φ² − Φ‖ of the map shown: 0 for none (the identity), 2 for the transpose (engine). */
  defect: number;
  /** ‖ba − (ab)†‖: the adjoint relation, checked. */
  adjointResidual: number;
};

const adj = (m: CMat): CMat => transpose({ ...m, im: m.im.map((x) => -x) });

/** Everything section 3 prints, from the engine. */
export function jordanModel(st: Section3State): JordanModel {
  const a = fromBloch(0, ...bloch(st.a)), b = fromBloch(0, ...bloch(st.b));
  const phi = (m: CMat) => (st.transpose ? transpose(m) : m);
  const A = phi(a), B = phi(b);
  const AB = mul(A, B), BA = mul(B, A), J = jordan(A, B), C = commutator(A, B);
  const iAB = phi(mul(a, b)), iJ = phi(jordan(a, b));
  return {
    a, b, A, B, AB, BA, J, C,
    imageAB: st.transpose ? iAB : null, imageJ: st.transpose ? iJ : null,
    commNorm: opNorm(C), reversed: opNorm(sub(iAB, BA)), kept: opNorm(sub(iAB, AB)), jordanKept: opNorm(sub(iJ, J)),
    defect: defectNormUnitalQubit(st.transpose ? TRANSPOSE_T : IDENTITY_T),
    adjointResidual: opNorm(sub(BA, adj(AB))),
  };
}

/**
 * Geometry of the matrix figure: cells of side C, U sheet units per unit of the complex plane,
 * squares of side S (in units of the plane) in the 'plates' study. Entries have modulus at most
 * ‖a‖‖b‖ = 1, so a square never leaves its cell (tested).
 */
export const MAT = { width: 640, height: 640, x0: 20, y0: 20, C: 300, U: 98, S: 1 };

/** The hole step of the pink: one hole every 0.1 of the plane. */
export const HOLE3 = 0.1;

/** Sheet position of value z in cell (i, j). */
export function cellAt(i: number, j: number, z: Complex): Pt {
  const cx = MAT.x0 + MAT.C * (j + 0.5), cy = MAT.y0 + MAT.C * (i + 0.5);
  return [cx + MAT.U * z.re, cy - MAT.U * z.im];
}

/** The axis-aligned square of side S (plane units) centred at a point: [x0, y0, x1, y1] in sheet units. */
function square(c: Pt): [number, number, number, number] {
  const h = (MAT.S * MAT.U) / 2;
  return [c[0] - h, c[1] - h, c[0] + h, c[1] + h];
}
const rectOf = (q: [number, number, number, number]): SubPath => rect(q[0], q[1], q[2] - q[0], q[3] - q[1]);

/** The intersection of two boxes, or null. */
export function meet(p: [number, number, number, number], q: [number, number, number, number]): [number, number, number, number] | null {
  const r: [number, number, number, number] = [Math.max(p[0], q[0]), Math.max(p[1], q[1]), Math.min(p[2], q[2]), Math.min(p[3], q[3])];
  return r[2] - r[0] > 1e-9 && r[3] - r[1] > 1e-9 ? r : null;
}

/** Holes on a grid of pitch HOLE3·U, kept where the disc of radius r lies in `inside`. */
function holes(q: [number, number, number, number], r: number, inside: (x: number, y: number) => boolean, origin: Pt): Pt[] {
  const p = HOLE3 * MAT.U, out: Pt[] = [];
  const i0 = Math.ceil((q[0] - origin[0]) / p - 0.5), i1 = Math.floor((q[2] - origin[0]) / p - 0.5);
  const j0 = Math.ceil((q[1] - origin[1]) / p - 0.5), j1 = Math.floor((q[3] - origin[1]) / p - 0.5);
  for (let i = i0; i <= i1; i++) for (let j = j0; j <= j1; j++) {
    const x = origin[0] + (i + 0.5) * p, y = origin[1] + (j + 0.5) * p;
    if (inside(x - r, y) && inside(x + r, y) && inside(x, y - r) && inside(x, y + r)) out.push([x, y]);
  }
  return out;
}

export const MATRIX_WORDS = {
  ab: 'ab', ba: 'ba', jordan: 'a∘b', abT: 'aᵀbᵀ', baT: 'bᵀaᵀ', imageAB: '(ab)ᵀ',
};

function label(x: number, y: number, text: string, ink: TextInk, anchor: Label['anchor'] = 'start'): Label {
  return { kind: 'label', x, y, text, ink, anchor, face: 'text', size: 'small' };
}

/** The matrix figure: the two impressions of the product, over each other, cell by cell. */
export function matrixFigure(st: Section3State, t = 1, words = MATRIX_WORDS, model = jordanModel(st)): DisplayList {
  const items: Item[] = [];
  const T = st.transpose;
  const slide = phase(t, 0.5, 1), late = t >= 0.9;
  const { x0, y0, C, U } = MAT, s = 2 * C;
  // brackets of the matrix
  const br = (x: number, dir: number) => poly([[x + dir * 12, y0], [x, y0], [x, y0 + s], [x + dir * 12, y0 + s]]);
  items.push({ kind: 'outline', ink: 'ink', weight: 1.4, role: 'brackets', paths: [br(x0 - 6, 1), br(x0 + s + 6, -1)] });
  // the zero of each cell: a small cross (it is the origin of that entry's plane)
  const zeros: SubPath[] = [];
  for (let i = 0; i < 2; i++) for (let j = 0; j < 2; j++) {
    const [cx, cy] = cellAt(i, j, { re: 0, im: 0 });
    zeros.push(poly([[cx - 7, cy], [cx + 7, cy]]), poly([[cx, cy - 7], [cx, cy + 7]]));
  }
  items.push({ kind: 'outline', ink: 'ink', weight: 0.7, role: 'zeros', paths: zeros });

  let best = { d: -1, i: 0, j: 0 };
  for (let i = 0; i < 2; i++) for (let j = 0; j < 2; j++) {
    const ab = get(model.AB, i, j), baTrue = get(model.BA, i, j), c = get(model.C, i, j), jz = get(model.J, i, j);
    // the pink impression slides from ab to ba with t: ab − s·[a, b]
    const ba: Complex = slide >= 1 ? baTrue : { re: ab.re - slide * c.re, im: ab.im - slide * c.im };
    const PA = cellAt(i, j, ab), PB = cellAt(i, j, ba), PJ = cellAt(i, j, jz);
    const d = Math.hypot(PA[0] - PB[0], PA[1] - PB[1]);
    if (d > best.d) best = { d, i, j };
    {
      const qa = square(PA), qb = square(PB), both = meet(qa, qb);
      if (t >= 0.5 && d > 0.01) {
        // pink: where exactly one of the two squares prints (even-odd of the two squares)
        const inA = (x: number, y: number) => x > qa[0] && x < qa[2] && y > qa[1] && y < qa[3];
        const inB = (x: number, y: number) => x > qb[0] && x < qb[2] && y > qb[1] && y < qb[3];
        const box: [number, number, number, number] = [Math.min(qa[0], qb[0]), Math.min(qa[1], qb[1]), Math.max(qa[2], qb[2]), Math.max(qa[3], qb[3])];
        const r = 2.4;
        items.push({ kind: 'form', ink: 'pink', coverage: 'a-pink', role: `misregistration-${i}${j}`, paths: [rectOf(qa), rectOf(qb)],
          holes: { pitch: [HOLE3 * U, HOLE3 * U], measures: [HOLE3, HOLE3], r, centres: holes(box, r, (x, y) => inA(x, y) !== inB(x, y), cellAt(i, j, { re: 0, im: 0 })) } });
      }
      if (late && (both || d <= 0.01)) {
        const g = both ?? qa;
        items.push({ kind: 'form', ink: 'green', coverage: 0.85, role: `register-${i}${j}`, paths: [rectOf(g)] });
      }
      if (late && !both && d > 0.01) items.push({ kind: 'ring', ink: 'green', x: PJ[0], y: PJ[1], r: 9.4, width: 3.9, role: `jordan-${i}${j}` });
      items.push({ kind: 'outline', ink: 'ink', weight: 2.2, role: `ab-${i}${j}`, paths: [rectOf(qa)] });
      if (t >= 0.5) items.push({ kind: 'outline', ink: 'pink', weight: 1.2, role: `ba-${i}${j}`, paths: [rectOf(qb)] });
    }
    // with the transpose: where the map sends ab (a thin circle about the computed (ab)ᵀ)
    if (T && late && model.imageAB) {
      const I = cellAt(i, j, get(model.imageAB, i, j));
      const r = (MAT.S * U) / 2 + 12;
      items.push({ kind: 'outline', ink: 'ink', weight: 1, role: `image-ab-${i}${j}`, paths: [ellipse(I[0], I[1], r, r)] });
    }
  }
  // names, once, in the cell where the impressions are furthest apart (or the first cell, in register)
  if (t >= 0.5) {
    const { i, j } = best;
    const ab = get(model.AB, i, j), ba = get(model.BA, i, j);
    const PA = cellAt(i, j, ab), PB = cellAt(i, j, ba);
    // clear of the squares, and of the circle about (ab)ᵀ when the transpose is on
    const h = (MAT.S * U) / 2 + (T && model.imageAB ? 12 : 0);
    const onB = T && model.imageAB ? Math.hypot(...(cellAt(i, j, get(model.imageAB, i, j)).map((v, k) => v - PB[k]) as [number, number])) < 0.5 : false;
    const nA = T ? words.abT : words.ab, nB = (T ? words.baT : words.ba) + (onB ? ` = ${words.imageAB}` : '');
    if (best.d > 0.5) {
      const above = PA[1] <= PB[1];
      items.push(label(PA[0], PA[1] + (above ? -h - 8 : h + 20), nA, 'ink', 'middle'));
      items.push(label(PB[0], PB[1] + (above ? h + 20 : -h - 8), nB, 'pink', 'middle'));
    } else {
      items.push(label(PA[0], PA[1] - h - 8, `${nA} = ${nB}`, 'ink', 'middle'));
    }
  }
  const alt = `The product printed twice: ${T ? 'aᵀbᵀ' : 'ab'} in black, ${T ? 'bᵀaᵀ' : 'ba'} in pink, out of register by the commutator, of norm ${model.commNorm.toFixed(3)}.`;
  return { width: MAT.width, height: MAT.height, items, alt };
}

/** The control disc: the upper half of the Bloch sphere seen from above, with a and b. */
export const DISC = { width: 260, height: 260, cx: 130, cy: 130, R: 104 };

export const DISC_WORDS = { a: 'a', b: 'b', aT: 'aᵀ', bT: 'bᵀ', X: 'X', Y: 'Y', Z: 'Z' };

/** Sheet position of a disc point, and back (clamped to the disc). */
export function discAt(p: DiscPt): Pt { return [DISC.cx + DISC.R * p[0], DISC.cy - DISC.R * p[1]]; }
export function discPoint(x: number, y: number): DiscPt {
  let u = (x - DISC.cx) / DISC.R, v = (DISC.cy - y) / DISC.R;
  const r = Math.hypot(u, v);
  if (r > 1) { u /= r; v /= r; }
  return [u, v];
}

/**
 * The control: the rim of the disc (Bloch vectors with z = 0), the directions X and Y on it and Z at
 * the centre; a and b as cyan rings (the observables before any map); with the transpose, their
 * images aᵀ, bᵀ (y ↦ −y) as near-black rings.
 */
export function discFigure(st: Section3State, words = DISC_WORDS): DisplayList {
  const { cx, cy, R } = DISC, items: Item[] = [];
  items.push({ kind: 'form', ink: 'cyan', coverage: 'a-cyan', role: 'disc', paths: [ellipse(cx, cy, R, R)] });
  items.push({ kind: 'outline', ink: 'ink', weight: 0.6, role: 'axes', paths: [poly([[cx - R, cy], [cx + R, cy]]), poly([[cx, cy - R], [cx, cy + R]])] });
  const A = discAt(st.a), B = discAt(st.b);
  if (st.transpose) {
    const AT = discAt([st.a[0], -st.a[1]]), BT = discAt([st.b[0], -st.b[1]]);
    items.push({ kind: 'ring', ink: 'ink', x: AT[0], y: AT[1], r: 9.4, width: 3.2, role: 'aT' });
    items.push({ kind: 'ring', ink: 'ink', x: BT[0], y: BT[1], r: 9.4, width: 3.2, role: 'bT' });
    items.push(label(AT[0] + 13, AT[1] + 16, words.aT, 'ink'));
    items.push(label(BT[0] + 13, BT[1] + 16, words.bT, 'ink'));
  }
  items.push({ kind: 'ring', ink: 'cyan', x: A[0], y: A[1], r: 12, width: 5, role: 'a' });
  items.push({ kind: 'ring', ink: 'cyan', x: B[0], y: B[1], r: 12, width: 5, role: 'b' });
  items.push(label(A[0] - 16, A[1] - 12, words.a, 'ink', 'end'));
  items.push(label(B[0] + 16, B[1] - 12, words.b, 'ink'));
  items.push(label(cx + R + 6, cy + 5, words.X, 'muted'));
  items.push(label(cx, cy - R - 8, words.Y, 'muted', 'middle'));
  items.push(label(cx + 6, cy - 6, words.Z, 'muted'));
  return { width: DISC.width, height: DISC.height, items, alt: `a = (${bloch(st.a).map((x) => x.toFixed(2)).join(', ')}), b = (${bloch(st.b).map((x) => x.toFixed(2)).join(', ')})` };
}
