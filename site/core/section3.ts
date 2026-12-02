/**
 * The figures of section 3, "Why the product turns Jordan". Two hermitian 2×2 matrices a and b,
 * each written in the basis 1, X, Y, Z of the identity and the Pauli matrices (real coefficients),
 * and their two products ab and ba, whose coefficients are complex.
 *
 * The picture: one column per basis matrix. In each column, a and b are cyan bars on a real axis,
 * and below them a plane of complex coefficients (real across, imaginary up) where the two
 * products are printed as two impressions: ab as a near-black ring, ba as a pink ring. Because a
 * and b are hermitian, ab = a∘b + ½[a, b] and ba = a∘b − ½[a, b] with a∘b hermitian (real
 * coefficients) and [a, b] anti-hermitian (imaginary coefficients). So the two impressions are
 * mirror images in the real axis: they agree on the real part, which is the Jordan product (a green
 * bar along the real axis), and they are misregistered vertically by the commutator (a pink bar
 * from ba to ab). Everything here is computed by the engine; the tests check the mirror property
 * rather than assume it.
 *
 * With the transpose switched on, the column shows the transposed pair aᵀ, bᵀ (near-black outline
 * bars over the cyan), their two impressions aᵀbᵀ and bᵀaᵀ, and the image (ab)ᵀ of the product as
 * a thin near-black circle: it lands on bᵀaᵀ, the impression in the reversed order. The image
 * (a∘b)ᵀ, a thin green circle, lands on the end of the green bar aᵀ∘bᵀ.
 *
 * Meaning of t (build-up for the film; the page draws t = 1): t ∈ [0, ⅓] the cyan bars of a and
 * b grow from 0 to their values (the matrices s·a, s·b); t ∈ [⅓, ⅔] the products of those partial
 * matrices are printed (both impressions together, so the products shown are always true products
 * of the bars shown); t ∈ [⅔, 1] the pink commutator bar and the green Jordan bar are printed,
 * and, with the transpose, the images of the products from t = 0.9.
 */
import type { DisplayList, Item, Label, Pt, SubPath, TextInk } from './display.ts';
import { ellipse, phase, poly, rect } from './display.ts';
import { blochCoefficients, commutator, fromBloch, jordan, mul, opNorm, sub, transpose, defectNormUnitalQubit, IDENTITY_T, TRANSPOSE_T } from '../engine/index.ts';
import type { CMat, Complex } from '../engine/index.ts';

/** Coefficients [c₀, c₁, c₂, c₃] of a hermitian matrix c₀·1 + c₁X + c₂Y + c₃Z. */
export type Coeffs = [number, number, number, number];

export type Section3State = { a: Coeffs; b: Coeffs; transpose: boolean };

/** The names of the four basis matrices, in order. */
export const BASIS = ['1', 'X', 'Y', 'Z'] as const;

/**
 * The domain the reader may move a and b in: |c₀| ≤ ½ and c₁² + c₂² + c₃² ≤ 1. Then every
 * coefficient of a product lies within ±5/4 in its real part (|a₀b₀ + a·b| ≤ ¼ + 1 and
 * |a₀b_k + b₀a_k| ≤ 1) and ±1 in its imaginary part (|(a × b)_k| ≤ 1). The figure's plane is drawn
 * to exactly that size, so nothing is ever clipped (tested).
 */
export const DOMAIN = { trace: 0.5, vector: 1 };
/** Half-extent of the plane of products: real, imaginary. */
export const PLANE = { re: 1.25, im: 1 };

/** Clamp coefficient k of c to the domain, keeping the others. */
export function setCoeff(c: Coeffs, k: number, value: number): Coeffs {
  const out = c.slice() as Coeffs;
  if (k === 0) { out[0] = Math.max(-DOMAIN.trace, Math.min(DOMAIN.trace, value)); return out; }
  let rest = 0;
  for (let j = 1; j < 4; j++) if (j !== k) rest += c[j] * c[j];
  const max = Math.sqrt(Math.max(0, DOMAIN.vector ** 2 - rest));
  out[k] = Math.max(-max, Math.min(max, value));
  return out;
}

/** Presets: a general pair, the qubit pair X and Y, and a commuting pair (b = a²). */
export const PRESET_GENERAL: { a: Coeffs; b: Coeffs } = { a: [0.5, 0.8, 0.2, 0.5], b: [0.4, 0.2, 0.7, 0.6] };
export const PRESET_XY: { a: Coeffs; b: Coeffs } = { a: [0, 1, 0, 0], b: [0, 0, 1, 0] };

/** The shift that brings a² back into the domain for the general pair's a. */
export const SQUARE_SHIFT = 0.7;

/**
 * b = a² − c·1, a function of a, so the two commute; computed by the engine
 * (a² = (c₀² + |c|²)·1 + 2c₀ c·σ). For the general pair's a and c = 0.7 it lies in the domain (tested).
 */
export function squarePair(a: Coeffs, c = SQUARE_SHIFT): { a: Coeffs; b: Coeffs } {
  const A = fromBloch(...a);
  const z = blochCoefficients(mul(A, A)).map((w) => w.re) as Coeffs;
  z[0] -= c;
  return { a, b: z };
}
export const PRESET_COMMUTING = squarePair(PRESET_GENERAL.a);

/** Everything section 3 prints, from the engine. */
export type JordanModel = {
  /** The matrices shown: a, b, or aᵀ, bᵀ with the transpose on. */
  A: CMat; B: CMat;
  /** Their coefficients (real, since they are hermitian). */
  a: Coeffs; b: Coeffs;
  /** Coefficients (complex) of the two impressions AB and BA, of A∘B and of the commutator AB − BA. */
  ab: Complex[]; ba: Complex[]; jordan: Complex[]; comm: Complex[];
  /** ‖AB − BA‖ (operator norm). */
  commNorm: number;
  /** With the transpose: coefficients of (ab)ᵀ and (a∘b)ᵀ, the images of the original products. */
  imageAB: Complex[] | null; imageJordan: Complex[] | null;
  /** ‖Φ(ab) − Φ(b)Φ(a)‖, ‖Φ(ab) − Φ(a)Φ(b)‖, ‖Φ(a∘b) − Φ(a)∘Φ(b)‖ for the map shown (identity or transpose). */
  reversed: number; kept: number; jordanKept: number;
  /** ‖Φ² − Φ‖ of the map shown: 0 for the identity, 2 for the transpose (engine). */
  defect: number;
};

const coeffs = (m: CMat) => blochCoefficients(m) as Complex[];
const real = (m: CMat) => blochCoefficients(m).map((z) => z.re) as Coeffs;

/** The products of a and b, or of their transposes, from the engine. */
export function jordanModel(st: Section3State): JordanModel {
  const A0 = fromBloch(...st.a), B0 = fromBloch(...st.b);
  const phi = (m: CMat) => (st.transpose ? transpose(m) : m);
  const A = phi(A0), B = phi(B0);
  const AB = mul(A, B), BA = mul(B, A), J = jordan(A, B), C = commutator(A, B);
  const imgAB = phi(mul(A0, B0)), imgJ = phi(jordan(A0, B0));
  return {
    A, B, a: real(A), b: real(B),
    ab: coeffs(AB), ba: coeffs(BA), jordan: coeffs(J), comm: coeffs(C),
    commNorm: opNorm(C),
    imageAB: st.transpose ? coeffs(imgAB) : null,
    imageJordan: st.transpose ? coeffs(imgJ) : null,
    reversed: opNorm(sub(imgAB, BA)), kept: opNorm(sub(imgAB, AB)), jordanKept: opNorm(sub(imgJ, J)),
    defect: defectNormUnitalQubit(st.transpose ? TRANSPOSE_T : IDENTITY_T),
  };
}

/** Geometry of one column, in sheet units. U units per unit of coefficient, both axes. */
export const COL = { width: 440, height: 390, x0: 220, U: 120, head: 18, rowA: 48, rowB: 78, yc: 240, bar: 18, ring: { r: 9.4, width: 3.9 } };

/** The hole step of every bar: one hole every 0.25 of a coefficient. */
export const HOLE3 = 0.25;
const HOLE_R = 3;

/** Sheet position of a complex coefficient in the plane of a column. */
export function planeAt(z: Complex): Pt {
  return [COL.x0 + COL.U * z.re, COL.yc - COL.U * z.im];
}

/** Sheet x of a real coefficient on the input rows, and back. */
export function inputX(v: number): number { return COL.x0 + COL.U * v; }
export function inputValue(x: number): number { return (x - COL.x0) / COL.U; }

/** Holes along a segment from (x0, y0) of signed length len (sheet units) in direction d, one per step. */
function holesAlong(x0: number, y0: number, len: number, d: Pt): Pt[] {
  const pitch = HOLE3 * COL.U, out: Pt[] = [];
  const n = Math.floor((Math.abs(len) - 2 * HOLE_R) / pitch + 0.5);
  const s = Math.sign(len);
  for (let j = 0; j < n; j++) {
    const at = s * (j + 0.5) * pitch;
    if (Math.abs(at) + HOLE_R <= Math.abs(len)) out.push([x0 + d[0] * at, y0 + d[1] * at]);
  }
  return out;
}

/** A horizontal bar from x = x0 to x0 + len at height y, perforated from x0. */
function hbar(x0: number, y: number, len: number, h: number): { path: SubPath; holes: Pt[] } {
  return { path: rect(Math.min(x0, x0 + len), y - h / 2, Math.abs(len), h), holes: holesAlong(x0, y, len, [1, 0]) };
}

/** The words of a column; the page passes its own from the content file. */
export const COLUMN_WORDS = {
  a: 'a', b: 'b', ab: 'ab', ba: 'ba', jordan: 'a∘b',
  aT: 'aᵀ', bT: 'bᵀ', abT: 'aᵀbᵀ', baT: 'bᵀaᵀ', jordanT: 'aᵀ∘bᵀ', imageAB: '(ab)ᵀ', imageJordan: '(a∘b)ᵀ',
  coefficient: (name: string) => `coefficient of ${name}`,
};

function label(x: number, y: number, text: string, ink: TextInk = 'ink', anchor: Label['anchor'] = 'start'): Label {
  return { kind: 'label', x, y, text, ink, anchor, face: 'text', size: 'label' };
}

/** Which way a label should sit from a point near x: away from the nearer edge. */
const side = (x: number): 1 | -1 => (x >= COL.x0 ? 1 : -1);

/**
 * Column k of the figure: the coefficient of the k-th basis matrix in a, b and their products.
 */
export function columnFigure(st: Section3State, k: number, t = 1, words = COLUMN_WORDS, model = jordanModel(st)): DisplayList {
  const items: Item[] = [];
  const s1 = phase(t, 0, 1 / 3), s2 = phase(t, 1 / 3, 2 / 3), s3 = phase(t, 2 / 3, 1);
  // partial matrices for the film: s·a and s·b; their products scale by s², so the impressions shown
  // are always the true products of the bars shown.
  const m = s1 === 1 ? model : jordanModel({ ...st, a: st.a.map((v) => v * s1) as Coeffs, b: st.b.map((v) => v * s1) as Coeffs });
  const T = st.transpose;
  const x0 = COL.x0, U = COL.U, yc = COL.yc, h = COL.bar;

  // the column's name
  items.push(label(4, COL.head - 4, words.coefficient(BASIS[k])));
  // axes: zero of the input rows, the real axis and the imaginary axis of the plane (hairlines)
  items.push({ kind: 'outline', ink: 'ink', weight: 0.5, role: 'axis', paths: [
    poly([[x0, COL.rowA - 16], [x0, COL.rowB + 14]]),
    poly([[x0 - PLANE.re * U, yc], [x0 + PLANE.re * U, yc]]),
    poly([[x0, yc - PLANE.im * U], [x0, yc + PLANE.im * U]]),
  ] });
  // the two inputs, cyan, perforated; with the transpose, their images as near-black outlines
  const inputs: [number, number, string][] = [[st.a[k] * s1, COL.rowA, words.a], [st.b[k] * s1, COL.rowB, words.b]];
  for (const [v, y, name] of inputs) {
    const bar = hbar(x0, y, U * v, h);
    items.push({ kind: 'form', ink: 'cyan', coverage: 'a-cyan', role: `input-${name}`, paths: [bar.path],
      holes: { pitch: [HOLE3 * U, 0], measures: [HOLE3, 0], r: HOLE_R, centres: bar.holes } });
  }
  if (T && s1 > 0) {
    const imgs: [number, number, string][] = [[m.a[k], COL.rowA, 'image-a'], [m.b[k], COL.rowB, 'image-b']];
    for (const [v, y, role] of imgs) {
      if (Math.abs(v) * U > 0.5) items.push({ kind: 'outline', ink: 'ink', weight: 1.1, role, paths: [rect(Math.min(x0, x0 + U * v), y - h / 2, Math.abs(U * v), h)] });
    }
  }
  const nameX = 4;
  items.push(label(nameX, COL.rowA + 4.5, T ? `${words.a}, ${words.aT}` : words.a, 'ink', 'start'));
  items.push(label(nameX, COL.rowB + 4.5, T ? `${words.b}, ${words.bT}` : words.b, 'ink', 'start'));

  if (s2 > 0) {
    const ab = m.ab[k], ba = m.ba[k], j = m.jordan[k], c = m.comm[k];
    const PA = planeAt(ab), PB = planeAt(ba), PJ = planeAt(j);
    if (s3 > 0) {
      // green: the Jordan product, a bar along the real axis from 0 to its (real) coefficient
      const g = hbar(x0, yc, (PJ[0] - x0) * s3, h);
      if (Math.abs(PJ[0] - x0) > 0.01) items.push({ kind: 'form', ink: 'green', coverage: 0.85, role: 'jordan', paths: [g.path],
        holes: { pitch: [HOLE3 * U, 0], measures: [HOLE3, 0], r: HOLE_R, centres: g.holes } });
      // pink: the misregistration, a bar from ba to ab, whose length is the commutator's coefficient
      const len = (PB[1] - PA[1]) * s3;
      if (Math.abs(len) > 0.01) {
        const ymid = (PA[1] + PB[1]) / 2, y0 = ymid - len / 2;
        const w = 10;
        items.push({ kind: 'form', ink: 'pink', coverage: 'a-pink', role: 'commutator',
          paths: [rect(PJ[0] - w / 2, Math.min(y0, y0 + len), w, Math.abs(len))],
          holes: { pitch: [0, HOLE3 * U], measures: [0, HOLE3], r: HOLE_R, centres: holesAlong(PJ[0], ymid, len / 2, [0, 1]).concat(holesAlong(PJ[0], ymid, -len / 2, [0, 1])) } });
      }
      void c;
    }
    // the two impressions: ab in near-black, ba in pink
    items.push({ kind: 'ring', ink: 'pink', x: PB[0], y: PB[1], r: COL.ring.r, width: COL.ring.width, role: 'ba' });
    items.push({ kind: 'ring', ink: 'ink', x: PA[0], y: PA[1], r: COL.ring.r, width: COL.ring.width, role: 'ab' });
    // labels of the impressions (one label when they register)
    const sx = side(PA[0]), lx = PA[0] + sx * 15, an: Label['anchor'] = sx > 0 ? 'start' : 'end';
    const apart = Math.abs(PA[1] - PB[1]) > 18;
    // with the transpose, the image (ab)ᵀ is named beside the ring it lands on (computed, not assumed)
    const img = T && t >= 0.9 && m.imageAB ? planeAt(m.imageAB[k]) : null;
    const on = (P: Pt) => img !== null && Math.hypot(img[0] - P[0], img[1] - P[1]) < 0.5;
    const nameA = (T ? words.abT : words.ab) + (on(PA) ? ` = ${words.imageAB}` : '');
    const nameB = (T ? words.baT : words.ba) + (on(PB) ? ` = ${words.imageAB}` : '');
    if (apart) {
      items.push(label(lx, PA[1] + 4.5, nameA, 'ink', an));
      items.push(label(lx, PB[1] + 4.5, nameB, 'pink', an));
    } else {
      const names = [T ? words.abT : words.ab, T ? words.baT : words.ba];
      if (img && (on(PA) || on(PB))) names.push(words.imageAB);
      items.push(label(lx, PA[1] - 16, names.join(' = '), 'ink', an));
    }
    if (s3 > 0 && Math.abs(PJ[0] - x0) > 0.01) {
      const gs = PJ[0] >= x0 ? -1 : 1;
      items.push(label(x0 + gs * 8, yc + h / 2 + 16, T ? words.jordanT : words.jordan, 'green', gs < 0 ? 'end' : 'start'));
    }
    // with the transpose: where the images of the original products land
    if (T && t >= 0.9 && m.imageAB && m.imageJordan) {
      const IA = planeAt(m.imageAB[k]), IJ = planeAt(m.imageJordan[k]);
      items.push({ kind: 'outline', ink: 'green', weight: 1.1, role: 'image-jordan', paths: [ellipse(IJ[0], IJ[1], 16, 16)] });
      items.push({ kind: 'outline', ink: 'ink', weight: 1.1, role: 'image-ab', paths: [ellipse(IA[0], IA[1], 16, 16)] });
      if (!on(PA) && !on(PB)) items.push(label(IA[0] + sx * 22, IA[1] + 22, words.imageAB, 'ink', an));
    }
  }
  const alt = `${words.coefficient(BASIS[k])}: ${T ? 'aᵀ' : 'a'} ${model.a[k].toFixed(2)}, ${T ? 'bᵀ' : 'b'} ${model.b[k].toFixed(2)}; ` +
    `the two products differ by ${model.comm[k].im.toFixed(2)}i, their average is ${model.jordan[k].re.toFixed(2)}.`;
  return { width: COL.width, height: COL.height, items, alt };
}

/** The four columns at progress t. */
export function columns(st: Section3State, t = 1, words = COLUMN_WORDS): DisplayList[] {
  const model = jordanModel(st);
  return [0, 1, 2, 3].map((k) => columnFigure(st, k, t, words, model));
}
