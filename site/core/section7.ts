/**
 * The figures of section 7, "One dimension short": the spin-factor counterexample family of the side
 * result (node s-spin; Lean `side_spin`) for k = 4, 5, 6, drawn to one common scale of distance from
 * Φ. The numbers are read from site/data/spin-family.json (made from the engine by
 * site/tools/build-spin-family.ts) and passed in; nothing here computes or types them.
 *
 * One row per k. The form (one size for every k) is the space (ℂ²)^{⊗k}: 2^k squares, one per standard basis vector, the
 * square of ξ = (1, 0)^{⊗k} cut away as a hole, so n = 2^k − 1 squares remain (node s-spin, step
 * ⟨2⟩1: H_m = ξ^⊥). It is printed once in ink and again as a pink hairline offset by the defect over
 * hermitian inputs, which is computed exactly; pink fills only where the two impressions disagree.
 * Under it a measure on the same scale: solid pink to that exact defect, a pink bracket over the
 * bracket of the full defect, and a pink outline to the proved bound 2/n. A green field begins at
 * the proved distance 1/3 and runs to the edge: every exactly idempotent positive unital map lies in
 * it. The axis strip below is perforated every 0.01.
 *
 * Meaning of t (film; the page draws t = 1): t ∈ [0, 0.4] the ink impression is printed (it is
 * there from t > 0); t ∈ [0.4, 0.8] the pink impression lands, its offset growing from 0 to the
 * defect; from t = 0.8 the measure and the green field are printed.
 */
import type { DisplayList, Item, Label, SubPath } from './display.ts';
import { lerp, phase, poly, rect } from './display.ts';

/** One member as recorded in site/data/spin-family.json (only the fields the figure uses). */
export type SpinRow = {
  k: number; m: number; n: number; twoToK: number;
  defectBound: { value: number };
  defectHermitian: { value: number };
  defectFull: { lower: { value: number }; upper: { value: number } };
  distanceBound: { value: number };
};

/** Two layouts at one scale each: the wide one with words in the figure, the narrow one without. */
export type Layout = {
  width: number;
  /** x of distance 0, in sheet units. */
  x0: number;
  /** Sheet units per unit of distance (the common scale). */
  S: number;
  /** Width and height of a form (the same for every k: the same space, cut finer). */
  FW: number;
  F: number;
  /** Band above the form for the row's label (narrow layout), 0 in the wide one. */
  band: number;
  words: boolean;
};

export const WIDE: Layout = { width: 1296, x0: 170, S: 2700, FW: 360, F: 116, band: 0, words: true };
export const NARROW: Layout = { width: 358, x0: 0, S: 900, FW: 150, F: 52, band: 22, words: false };

/** The step of the axis perforation, in units of distance. */
export const AXIS_STEP = 0.01;

const MEASURE_GAP = 12, BAR_H = 9, BRACKET_GAP = 10, BRACKET_CAP = 5, ROW_PAD = 26;

/** Height of a row in a layout. */
export function rowHeight(L: Layout): number {
  return L.band + L.F + MEASURE_GAP + BAR_H + BRACKET_GAP + BRACKET_CAP + ROW_PAD;
}

/** Columns × rows of the 2^k squares: 4×4, 8×4, 8×8. */
export function gridShape(k: number): [number, number] {
  const rows = 2 ** Math.floor(k / 2), cols = 2 ** k / rows;
  return [cols, rows];
}

/** Sheet x of a distance d. */
export const xOf = (L: Layout, d: number) => L.x0 + d * L.S;

/** The outer rectangle and the hole (the square of ξ, top left) of a form whose left edge is at x. */
function formPaths(k: number, L: Layout, x: number, y: number): { outer: SubPath; hole: SubPath; cw: number; ch: number; cols: number; rows: number } {
  const [cols, rows] = gridShape(k);
  const cw = L.FW / cols, ch = L.F / rows;
  return { outer: rect(x, y, L.FW, L.F), hole: rect(x, y, cw, ch), cw, ch, cols, rows };
}

const label = (x: number, y: number, text: string, ink: Label['ink'] = 'ink', anchor: Label['anchor'] = 'start', face: Label['face'] = 'text'): Label =>
  ({ kind: 'label', x, y, text, ink, anchor, face, size: 'label' });

export type RowWords = { rowK: string; rowN: string; rowM: string; legendSa: string; legendFull: string; legendBound: string };

/** One row of the figure: the two impressions of the form, the measure, the green field. */
export function rowFigure(r: SpinRow, L: Layout, t = 1, words?: RowWords): DisplayList {
  const items: Item[] = [];
  const H = rowHeight(L), y = L.band + 4;
  const sa = r.defectHermitian.value;
  const late = t >= 0.8;
  // the green field: every exact positive unital idempotent is at least 1/3 away
  if (late) items.push({ kind: 'form', ink: 'green', coverage: 0.3, role: 'exact-field', paths: [rect(xOf(L, r.distanceBound.value), 0, L.width - xOf(L, r.distanceBound.value), H)] });
  if (t > 0) {
    const a = formPaths(r.k, L, L.x0, y);
    const d = lerp(0, sa, phase(t, 0.4, 0.8)) * L.S;
    const grid: SubPath[] = [];
    for (let i = 1; i < a.cols; i++) grid.push(poly([[L.x0 + i * a.cw, y], [L.x0 + i * a.cw, y + L.F]]));
    for (let j = 1; j < a.rows; j++) grid.push(poly([[L.x0, y + j * a.ch], [L.x0 + L.FW, y + j * a.ch]]));
    if (t > 0.4) {
      const b = formPaths(r.k, L, L.x0 + d, y);
      // even-odd over both holed forms is exactly where the two impressions disagree
      if (d > 0) items.push({ kind: 'form', ink: 'pink', coverage: 'a-pink', role: 'error', paths: [a.outer, a.hole, b.outer, b.hole] });
      items.push({ kind: 'outline', ink: 'pink', weight: 0.9, role: 'twice', paths: [b.outer, b.hole] });
    }
    items.push({ kind: 'outline', ink: 'ink', weight: 0.45, role: 'cells', paths: grid });
    items.push({ kind: 'outline', ink: 'ink', weight: 1.1, role: 'once', paths: [a.outer, a.hole] });
  }
  if (late) {
    const yb = y + L.F + MEASURE_GAP;
    items.push({ kind: 'form', ink: 'pink', coverage: 1, role: 'defect-exact', paths: [rect(L.x0, yb, sa * L.S, BAR_H)] });
    items.push({ kind: 'outline', ink: 'pink', weight: 1, role: 'defect-bound', paths: [rect(L.x0, yb, r.defectBound.value * L.S, BAR_H)] });
    const yk = yb + BAR_H + BRACKET_GAP, lo = xOf(L, r.defectFull.lower.value), hi = xOf(L, r.defectFull.upper.value);
    items.push({ kind: 'outline', ink: 'pink', weight: 1, role: 'defect-bracket', paths: [poly([[lo, yk + BRACKET_CAP], [lo, yk], [hi, yk], [hi, yk + BRACKET_CAP]])] });
    if (words && L.words) {
      const xl = xOf(L, r.defectBound.value) + 14;
      items.push(label(xl, yb + 8, words.legendSa, 'pink'));
      items.push(label(xl, yb + 25, words.legendFull, 'pink'));
      items.push(label(xl, yb + 42, words.legendBound, 'pink'));
    }
  }
  if (words) {
    if (L.band === 0) {
      items.push(label(0, y + 14, words.rowK));
      items.push(label(0, y + 32, words.rowN));
      items.push(label(0, y + 50, words.rowM, 'muted'));
    } else {
      items.push(label(0, 15, `${words.rowK} · ${words.rowN}`));
    }
  }
  return { width: L.width, height: H, items, alt: `k = ${r.k}, n = ${r.n}: defect over hermitian inputs ${sa}, distance to every exact positive idempotent at least ${r.distanceBound.value}` };
}

/** Sheet units of one axis hole step. */
export const axisPitch = (L: Layout) => AXIS_STEP * L.S;

/**
 * The axis: an ink strip from distance 0 perforated every 0.01, as far as the sheet allows, with
 * the green field continuing over it from 1/3.
 */
export function axisFigure(L: Layout, third: number, marks: { d: number; text: string }[] = []): DisplayList {
  const h = 34, cy = 9, half = L.words ? 6 : 4.5;
  const end = Math.min(L.width - 4, xOf(L, 0.4));
  const items: Item[] = [];
  items.push({ kind: 'form', ink: 'green', coverage: 0.3, role: 'exact-field', paths: [rect(xOf(L, third), 0, L.width - xOf(L, third), cy + half + 4)] });
  const centres: [number, number][] = [];
  const p = axisPitch(L);
  for (let i = 0; L.x0 + i * p <= end - half; i++) centres.push([L.x0 + i * p, cy]);
  items.push({
    kind: 'form', ink: 'ink', coverage: 1, role: 'axis', paths: [rect(L.x0 - half, cy - half, end - L.x0 + half, 2 * half)],
    holes: { pitch: [p, 0], measures: [AXIS_STEP, 0], r: L.words ? 2.4 : 1.6, centres },
  });
  for (const m of marks) items.push(label(xOf(L, m.d), h - 2, m.text, 'ink', 'middle', 'num'));
  return { width: L.width, height: h, items, alt: `axis of distance, holes every ${AXIS_STEP}` };
}

/** The band above the rows: the label of the green field at its edge. */
export function headFigure(L: Layout, third: number, words: { edge: string; label: string }): DisplayList {
  const items: Item[] = [{ kind: 'form', ink: 'green', coverage: 0.3, role: 'exact-field', paths: [rect(xOf(L, third), 0, L.width - xOf(L, third), 30)] }];
  if (L.words) items.push(label(xOf(L, third) - 8, 22, words.label, 'green', 'end'));
  items.push(label(xOf(L, third) + 6, 22, words.edge, 'green', 'start', 'num'));
  return { width: L.width, height: 30, items, alt: words.label };
}
