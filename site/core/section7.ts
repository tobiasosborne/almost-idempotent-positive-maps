/**
 * The figures of section 7, "One dimension short": the spin-factor counterexample family of the side
 * result (node s-spin; Lean `side_spin`) for k = 4, 5, 6, drawn to one common scale of distance from
 * Φ. The numbers are read from site/data/spin-family.json (made from the engine by
 * site/tools/build-spin-family.ts) and passed in; nothing here computes or types them.
 *
 * The idea drawn: the same form printed twice, the second impression (pink outline) off by the
 * defect of Φ over hermitian inputs (an exact computation), shrinking as n grows; and a fixed green
 * edge at the proved distance 1/3, beyond which every exactly idempotent positive unital map lies.
 * Bounds and brackets are not drawn: the page prints them in the readout line.
 *
 * One row per k. The form is a perforated strip with one hole per dimension of the space Φ acts
 * on, n = 2^k − 1. Strips are aligned by their leading (right-hand) edge: the ink impression's at 0,
 * the pink impression's at the defect, so every position right of 0 is a distance and nothing else
 * is. Behind the trailing end, a hairline ghost of the one slot more that a faithful copy of the spin factor
 * needs (2^k; node s-spin, step ⟨2⟩1: H_m is a hyperplane of (ℂ²)^{⊗k}). (A second study, one
 * disc with three pink impressions, was drawn and set aside: design/renders/sheet7-study-B-disc.png.)
 *
 * Meaning of t (film; the page draws t = 1): t ∈ (0, 0.4] the ink impression is printed;
 * t ∈ [0.4, 0.8] the pink impression lands, its offset growing from 0 to the defect; from t = 0.8
 * the green edge is printed.
 */
import type { DisplayList, Item, Label, Pt, SubPath } from './display.ts';
import { ellipse, lerp, phase, poly, rect } from './display.ts';

/** One member as recorded in site/data/spin-family.json (only the fields the figure uses). */
export type SpinRow = {
  k: number; m: number; n: number; twoToK: number;
  defectBound: { value: number };
  defectHermitian: { value: number };
  defectFull: { lower: { value: number }; upper: { value: number } };
  distanceBound: { value: number };
};

/** A layout: one common scale, the form's size, and whether words are printed in the figure. */
export type Layout = {
  width: number;
  /** x of distance 0, in sheet units. */
  x0: number;
  /** Sheet units per unit of distance (the common scale). */
  S: number;
  /** Length and height of a strip (the same for every k). */
  FW: number;
  F: number;
  /** Band above a strip for its label (narrow layout), 0 in the wide one. */
  band: number;
  words: boolean;
};

export const WIDE: Layout = { width: 1296, x0: 520, S: 1950, FW: 400, F: 58, band: 0, words: true };
export const NARROW: Layout = { width: 358, x0: 150, S: 570, FW: 140, F: 24, band: 20, words: false };

/** The step of the axis perforation, in units of distance. */
export const AXIS_STEP = 0.01;

const ROW_PAD = 22;
const W_TWICE = 1.8, W_EDGE = 3, W_GHOST = 1;
const GREEN_COVER = 0.26;

/** Height of a strip row in a layout. */
export function rowHeight(L: Layout): number {
  return L.band + L.F + ROW_PAD;
}

/** Sheet x of a distance d. */
export const xOf = (L: Layout, d: number) => L.x0 + d * L.S;

const label = (x: number, y: number, text: string, ink: Label['ink'] = 'ink', anchor: Label['anchor'] = 'start', face: Label['face'] = 'text', size: Label['size'] = 'label'): Label =>
  ({ kind: 'label', x, y, text, ink, anchor, face, size });

/** A strip with round ends from x to x + len, centred on cy, of height h. */
function stripPath(x: number, len: number, cy: number, h: number): SubPath {
  const r = h / 2, pts: Pt[] = [];
  for (let i = 0; i <= 16; i++) { const a = -Math.PI / 2 + (Math.PI * i) / 16; pts.push([x + len - r + r * Math.cos(a), cy + r * Math.sin(a)]); }
  for (let i = 0; i <= 16; i++) { const a = Math.PI / 2 + (Math.PI * i) / 16; pts.push([x + r + r * Math.cos(a), cy + r * Math.sin(a)]); }
  return poly(pts, true);
}

/**
 * Geometry of the strip for a member, in offsets from its leading (right-hand) edge, which sits on the
 * distance being shown: 2^k slots on one pitch; the strip covers the n = 2^k − 1 slots nearest the
 * leading edge (one hole each), and the slot beyond its trailing end is the ghost. The strip runs back
 * to the left of 0: it is the object, not a measurement.
 */
export function stripGeometry(r: SpinRow, L: Layout): { pitch: number; len: number; holeR: number; centres: number[]; ghost: number } {
  const pitch = (L.FW - L.F) / (r.twoToK - 1);
  const holeR = Math.min(0.3 * pitch, 0.2 * L.F);
  const len = L.F + (r.n - 1) * pitch;
  const centres = Array.from({ length: r.n }, (_, i) => -L.F / 2 - i * pitch);
  return { pitch, len, holeR, centres, ghost: -L.F / 2 - r.n * pitch };
}

export type RowWords = { row: string };

/**
 * Study A, one row: the perforated strip printed once in ink, again as a pink outline offset by the
 * exact hermitian defect, the ghost of the missing slot as an ink hairline, and the green field from
 * the proved 1/3, edged by a solid green line.
 */
export function rowFigure(r: SpinRow, L: Layout, t = 1, words?: RowWords): DisplayList {
  const items: Item[] = [];
  const H = rowHeight(L), cy = L.band + ROW_PAD / 2 + L.F / 2;
  const sa = r.defectHermitian.value;
  const g = stripGeometry(r, L);
  const third = xOf(L, r.distanceBound.value);
  if (t >= 0.8) {
    items.push({ kind: 'form', ink: 'green', coverage: GREEN_COVER, role: 'exact-field', paths: [rect(third, 0, L.width - third, H)] });
    items.push({ kind: 'outline', ink: 'green', weight: W_EDGE, role: 'exact-edge', paths: [poly([[third, 0], [third, H]])] });
  }
  if (t > 0) {
    const holes = (dx: number) => g.centres.map((c) => ellipse(L.x0 + dx + c, cy, g.holeR, g.holeR));
    // leading edge at distance 0 (Φ); the strip runs back to the left of it
    items.push({
      kind: 'form', ink: 'ink', coverage: 1, role: 'once', paths: [stripPath(L.x0 - g.len, g.len, cy, L.F)],
      holes: { pitch: [g.pitch, 0], measures: [1, 0], r: g.holeR, centres: g.centres.map((c) => [L.x0 + c, cy] as Pt) },
    });
    // the slot a faithful copy of the spin factor would need: one more, not there, at the trailing end
    const t0 = L.x0 - g.len;
    items.push({ kind: 'outline', ink: 'ink', weight: W_GHOST, dash: [2, 2.5], role: 'ghost', paths: [poly([[t0, cy - L.F / 2], [t0 - g.pitch, cy - L.F / 2], [t0 - g.pitch, cy + L.F / 2], [t0, cy + L.F / 2]]), ellipse(L.x0 + g.ghost, cy, g.holeR, g.holeR)] });
    if (t > 0.4) {
      // the second impression: the same strip, its leading edge at the defect
      const d = lerp(0, sa, phase(t, 0.4, 0.8)) * L.S;
      items.push({ kind: 'outline', ink: 'pink', weight: W_TWICE, role: 'twice', paths: [stripPath(L.x0 - g.len + d, g.len, cy, L.F), ...holes(d)] });
    }
  }
  if (words) {
    if (L.band === 0) items.push(label(L.x0 - g.len - g.pitch - 14, cy + 5, words.row, 'ink', 'end'));
    else items.push(label(0, 14, words.row));
  }
  return { width: L.width, height: H, items, alt: `n = ${r.n}: the strip printed twice, off by ${sa.toFixed(4)}; every exact positive idempotent at least ${r.distanceBound.value.toFixed(4)} away` };
}

/** Sheet units of one axis hole step. */
export const axisPitch = (L: Layout) => AXIS_STEP * L.S;

/**
 * The axis: an ink strip from distance 0 perforated every 0.01, as far as the sheet allows, with
 * the green field and edge continuing over it from 1/3, and numbers at the given distances.
 */
export function axisFigure(L: Layout, third: number, marks: { d: number; text: string }[] = []): DisplayList {
  const h = 34, cy = 9, half = L.words ? 6 : 4.5;
  const end = Math.min(L.width - 4, xOf(L, 0.4));
  const items: Item[] = [];
  items.push({ kind: 'form', ink: 'green', coverage: GREEN_COVER, role: 'exact-field', paths: [rect(xOf(L, third), 0, L.width - xOf(L, third), cy + half + 4)] });
  items.push({ kind: 'outline', ink: 'green', weight: W_EDGE, role: 'exact-edge', paths: [poly([[xOf(L, third), 0], [xOf(L, third), cy + half + 4]])] });
  const centres: [number, number][] = [];
  const p = axisPitch(L);
  for (let i = 0; L.x0 + i * p <= end - half; i++) centres.push([L.x0 + i * p, cy]);
  items.push({
    kind: 'form', ink: 'ink', coverage: 1, role: 'axis', paths: [rect(L.x0 - half, cy - half, end - L.x0 + half, 2 * half)],
    holes: { pitch: [p, 0], measures: [AXIS_STEP, 0], r: L.words ? 2.4 : 1.6, centres },
  });
  for (const m of marks) items.push(label(xOf(L, m.d), h - 2, m.text, m.d === third ? 'green' : 'ink', 'middle', 'num'));
  return { width: L.width, height: h, items, alt: `axis of distance from Φ, holes every ${AXIS_STEP}` };
}

/** The band above the figure: the one label of the green edge. */
export function headFigure(L: Layout, third: number, words: { label: string }): DisplayList {
  const items: Item[] = [
    { kind: 'form', ink: 'green', coverage: GREEN_COVER, role: 'exact-field', paths: [rect(xOf(L, third), 0, L.width - xOf(L, third), 30)] },
    { kind: 'outline', ink: 'green', weight: W_EDGE, role: 'exact-edge', paths: [poly([[xOf(L, third), 0], [xOf(L, third), 30]])] },
    label(xOf(L, third) - 10, 21, words.label, 'green', 'end', 'text', L.words ? 'small' : 'label'),
  ];
  return { width: L.width, height: 30, items, alt: words.label };
}
