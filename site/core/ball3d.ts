/**
 * The ball in three dimensions, as a pure description: which solids are printed, in which ink,
 * with which screen, under which view; and an overlay display list (contours, rings, labels)
 * drawn by the one SVG renderer on top of the solids. A renderer (site/web/src/lib/three/) turns
 * the solids into pixels with three.js; the film drives the same description frame by frame.
 *
 * Geometry. Every solid is the image of the unit ball under a real 3×3 matrix M (from the
 * engine's Bloch matrices): the ball itself (M = I), Φ's image (M = T), Φ²'s image (M = T²) and
 * P's image (M = T_P). The view is orthographic: the camera looks at the origin from the unit
 * direction d(azimuth, elevation), with z up on the screen. The projected outline of M·ball is
 * the ellipse {N u : |u| = 1} with N = B M, where B has the screen axes as rows; it is computed
 * here exactly (2×2 eigen-decomposition), not traced from pixels.
 *
 * Units: the figure box is BALL3D_BOX in sheet units; the unit of Bloch length is R sheet units.
 *
 * Meaning of t (film only; the page draws t = 1): t ∈ [0, ½] the press, M going from I to T along
 * the straight line (1 − s)I + sT; t ∈ [½, 1] the second impression landing, the twice image going
 * from T to T²; P's outline and the image rings are printed from t = 0.9.
 */
import type { Coverage, DisplayList, Ink, Item, Label, Pt, Ring, SubPath, TextInk } from './display.ts';
import { lerp, phase, poly } from './display.ts';
import type { Mat3 } from '../engine/index.ts';
import { mat3Mul } from '../engine/index.ts';
import type { Press } from './press.ts';
import { applyT } from './press.ts';
import type { BlochPt3 } from './section1.ts';
import { ROW_DS, ROW_DZ } from './section1.ts';

export type View = { azimuth: number; elevation: number };

/** A three-quarter view from slightly above: reads at once as a ball being pressed. */
export const DEFAULT_VIEW: View = { azimuth: -0.6, elevation: 0.38 };

/** A view that shows the y axis across, for maps that act on y (symmetrisation, transpose). */
export const Y_VIEW: View = { azimuth: -0.25, elevation: 0.32 };

export const BALL3D_BOX = { width: 420, height: 400, cx: 210, cy: 200, R: 165 };

/**
 * The screens a solid can carry. The page, the PDF and the film print the ball in one screen, `rows`:
 * it lives on the surface, so the map carries it and the second impression can be printed in pink.
 * (The optional screens were removed on 2 Dec 2026: two lived in the plane and could not carry the
 * second impression, the third showed nothing `rows` does not.)
 */
export type Screen =
  /** Flat ink at the coverage: no texture (the masks of the pink shell). */
  | { kind: 'flat' }
  /**
   * A dot screen on the surface: rows of dots at the heights z = ±dz/2, ±3dz/2, … (contour lines of
   * the height, `dz` apart), dots `ds` apart along each row, each of radius `r` (all Bloch units).
   */
  | { kind: 'rows'; dz: number; ds: number; r: number };

export const onSurface = (s: Screen) => s.kind === 'rows';

export type Solid = {
  role: 'ball' | 'once' | 'twice';
  ink: Ink;
  coverage: Coverage;
  /** The solid is M applied to the unit ball. Row-major. */
  M: Mat3;
  screen: Screen;
  /**
   * 'print' prints it; 'mask' prints nothing and masks: the solid marked 'masked-by' is printed
   * only outside the mask (once minus twice: pink only where once and twice disagree).
   */
  use: 'print' | 'mask' | 'print-outside-mask';
};

export type Ball3D = {
  box: typeof BALL3D_BOX;
  view: View;
  /** Rows: screen right, screen up, towards the viewer, in Bloch coordinates. */
  basis: [number[], number[], number[]];
  solids: Solid[];
  overlay: DisplayList;
  /** Sheet position of the point's ring, for hit-testing a drag. */
  pointAt: Pt;
};

/** The screen basis of a view: right, up, towards the viewer. */
export function viewBasis(v: View): [number[], number[], number[]] {
  const ca = Math.cos(v.azimuth), sa = Math.sin(v.azimuth), ce = Math.cos(v.elevation), se = Math.sin(v.elevation);
  const d = [ce * ca, ce * sa, se];
  const r = [-sa, ca, 0];
  const u = [-se * ca, -se * sa, ce];
  return [r, u, d];
}

/** Sheet position of a Bloch point, and its depth towards the viewer. */
export function project(v: View, p: number[], box = BALL3D_BOX): [number, number, number] {
  const [r, u, d] = viewBasis(v);
  const dot = (a: number[]) => a[0] * p[0] + a[1] * p[1] + a[2] * p[2];
  return [box.cx + box.R * dot(r), box.cy - box.R * dot(u), dot(d)];
}

/**
 * The outline of M·ball under the view, as a closed polyline in sheet units: the ellipse
 * N·circle with N = B·M (B the first two rows of the view basis). Uses S = N Nᵀ = Q diag(λ) Qᵀ;
 * the outline is Q diag(√λ) (cos θ, sin θ). A flat solid seen edge-on gives a segment.
 */
export function outline(M: Mat3, v: View, n = 96, box = BALL3D_BOX): SubPath {
  const [r, u] = viewBasis(v);
  const N = [r, u].map((row) => [0, 1, 2].map((j) => row[0] * M[0][j] + row[1] * M[1][j] + row[2] * M[2][j]));
  const a = N[0][0] ** 2 + N[0][1] ** 2 + N[0][2] ** 2;
  const b = N[0][0] * N[1][0] + N[0][1] * N[1][1] + N[0][2] * N[1][2];
  const c = N[1][0] ** 2 + N[1][1] ** 2 + N[1][2] ** 2;
  const tr = a + c, disc = Math.sqrt(Math.max(0, ((a - c) / 2) ** 2 + b * b));
  const l1 = Math.max(0, tr / 2 + disc), l2 = Math.max(0, tr / 2 - disc);
  const phi = 0.5 * Math.atan2(2 * b, a - c);
  const q1 = [Math.cos(phi), Math.sin(phi)], q2 = [-Math.sin(phi), Math.cos(phi)];
  const pts: Pt[] = [];
  for (let k = 0; k < n; k++) {
    const th = (2 * Math.PI * k) / n;
    const s1 = Math.sqrt(l1) * Math.cos(th), s2 = Math.sqrt(l2) * Math.sin(th);
    const x = q1[0] * s1 + q2[0] * s2, y = q1[1] * s1 + q2[1] * s2;
    pts.push([box.cx + box.R * x, box.cy - box.R * y]);
  }
  return poly(pts, true);
}

/** Semi-axes (sheet units) of the projected outline of M·ball: [major, minor]. */
export function outlineAxes(M: Mat3, v: View, box = BALL3D_BOX): [number, number] {
  const [r, u] = viewBasis(v);
  const N = [r, u].map((row) => [0, 1, 2].map((j) => row[0] * M[0][j] + row[1] * M[1][j] + row[2] * M[2][j]));
  const a = N[0][0] ** 2 + N[0][1] ** 2 + N[0][2] ** 2;
  const b = N[0][0] * N[1][0] + N[0][1] * N[1][1] + N[0][2] * N[1][2];
  const c = N[1][0] ** 2 + N[1][1] ** 2 + N[1][2] ** 2;
  const disc = Math.sqrt(Math.max(0, ((a - c) / 2) ** 2 + b * b));
  return [box.R * Math.sqrt(Math.max(0, (a + c) / 2 + disc)), box.R * Math.sqrt(Math.max(0, (a + c) / 2 - disc))];
}

const I3: Mat3 = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];
const mix3 = (A: Mat3, B: Mat3, s: number): Mat3 => A.map((row, i) => row.map((x, j) => lerp(x, B[i][j], s)));
const same = (A: Mat3, B: Mat3) => A.every((row, i) => row.every((x, j) => Math.abs(x - B[i][j]) < 1e-15));

export const BALL3D_WORDS = {
  point: 'a point',
  pDisc: 'P: the disc',
  pAll: 'P: all of the ball',
  pOther: 'P',
  axes: ['x', 'y', 'z'] as [string, string, string],
};

/** The ball's one screen (`rows`), and flat ink (the masks of the pink shell). */
export const SCREENS: Record<'rows' | 'flat', Screen> = {
  rows: { kind: 'rows', dz: ROW_DZ, ds: ROW_DS, r: 0.03 },
  flat: { kind: 'flat' },
};

/**
 * Width of a label of the overlay in sheet units, an over-estimate: on a phone the overlay's labels
 * are set at 16 px in a box about 360 px wide (420 sheet units), and the text face averages under
 * half an em per character.
 */
export const labelWidth = (text: string) => text.length * 10;

/**
 * The scene for a map (its engine model), a point, a view and a screen for the ball, at progress t.
 * With `fit` every label stays inside the box (a phone, where the figure meets the page gutter):
 * P's label goes to the free corner below the ball's left side, with a dotted green leader to the
 * leftmost point of P, and the point's label turns to the left when it would leave the box.
 */
export function ball3d(p: Press, point: BlochPt3, view: View, screen: Screen = SCREENS.rows, t = 1, words = BALL3D_WORDS, fit = false): Ball3D {
  const box = BALL3D_BOX;
  const first = phase(t, 0, 0.5), second = phase(t, 0.5, 1);
  const T = first < 1 ? mix3(I3, p.T, first) : p.T;
  const T2 = first < 1 ? T : mix3(p.T, mat3Mul(p.T, p.T), second);
  const solids: Solid[] = [
    { role: 'ball', ink: 'cyan', coverage: 'a-cyan', M: I3, screen, use: 'print' },
  ];
  const differ = !same(T, T2);
  if (differ) {
    solids.push({ role: 'twice', ink: 'pink', coverage: 'a-pink', M: T2, screen: SCREENS.flat, use: 'mask' });
    solids.push({ role: 'once', ink: 'pink', coverage: 'a-pink', M: T, screen: SCREENS.flat, use: 'print-outside-mask' });
    // the second impression: the same screened ball printed again in pink, carried by Φ²
    if (onSurface(screen) && second > 0) solids.push({ role: 'twice', ink: 'pink', coverage: 'a-pink', M: T2, screen, use: 'print' });
  }
  const items: Item[] = [];
  const contour = (ink: Ink, weight: number, M: Mat3, role: string): Item => ({ kind: 'outline', ink, weight, paths: [outline(M, view)], role });
  items.push(contour('ink', 1.1, T, 'once'));
  if (second > 0 && differ) items.push(contour('pink', 0.9, T2, 'twice'));
  const late = t >= 0.9;
  if (late && p.TP) items.push(contour('green', 1.5, p.TP, 'exact'));
  // axis labels at the ends of the three positive axes, on the ball's surface
  const lab = (x: number, y: number, text: string, ink: TextInk = 'muted', anchor: Label['anchor'] = 'start'): Label =>
    ({ kind: 'label', x, y, text, ink, anchor, face: 'text', size: 'label' });
  [[1, 0, 0], [0, 1, 0], [0, 0, 1]].forEach((e, i) => {
    const [x, y] = project(view, e.map((c) => c * 1.08));
    items.push(lab(x, y + 4, words.axes[i], 'muted', 'middle'));
  });
  // the point, and a dotted leader to its image under Φ (the images' rings are in the magnified view)
  const P0 = project(view, point), im = applyT(T, point), P1 = project(view, im);
  const len = Math.hypot(P1[0] - P0[0], P1[1] - P0[1]);
  if (len > 10) {
    const ux = (P1[0] - P0[0]) / len, uy = (P1[1] - P0[1]) / len;
    items.push({ kind: 'outline', ink: 'ink', weight: 0.6, dash: [1.5, 3], role: 'leader', paths: [poly([[P0[0] + ux * 9.4, P0[1] + uy * 9.4], [P1[0], P1[1]]])] });
  }
  if (late) items.push({ kind: 'ring', ink: 'ink', x: P1[0], y: P1[1], r: 4.2, width: 1.8, role: 'once-image' } as Ring);
  items.push({ kind: 'ring', ink: 'cyan', x: P0[0], y: P0[1], r: 9.4, width: 3.9, role: 'point' } as Ring);
  const pointLeft = fit && P0[0] + 14 + labelWidth(words.point) > box.width;
  items.push(lab(P0[0] + (pointLeft ? -14 : 14), P0[1] + 5, words.point, 'ink', pointLeft ? 'end' : 'start'));
  if (late && p.TP) {
    const flat = Math.abs(p.TP[2][2]) < 1e-12 && Math.abs(p.TP[0][0] - 1) < 1e-12 && Math.abs(p.TP[1][1] - 1) < 1e-12;
    const all = same(p.TP, I3);
    // at the leftmost point of P's outline
    const o = outline(p.TP, view);
    const left = o.kind === 'poly' ? o.pts.reduce((a, b) => (b[0] < a[0] ? b : a)) : [box.cx - box.R, box.cy];
    const name = flat ? words.pDisc : all ? words.pAll : words.pOther;
    if (fit && left[0] - 6 - labelWidth(name) < 0) {
      // below the ball, in the corner the ball leaves free, with a leader up to P's leftmost point
      const lx = 4, ly = box.height - 8, foot: Pt = [lx + 14, ly - 18];
      items.push({ kind: 'outline', ink: 'green', weight: 0.8, dash: [1.5, 3], role: 'exact-leader', paths: [poly([foot, [left[0] - 3, left[1] + 3]])] });
      items.push(lab(lx, ly, name, 'green', 'start'));
    } else items.push(lab(left[0] - 6, left[1] + 4, name, 'green', 'end'));
  }
  const overlay: DisplayList = { width: box.width, height: box.height, items, alt: 'The ball of qubit states in three dimensions, and its images under the map once and twice.' };
  return { box, view, basis: viewBasis(view), solids, overlay, pointAt: [P0[0], P0[1]] };
}

/** The coverage of a ball solid as a number, given the token values (for renderers). */
export function coverageValue(c: Coverage, tokens: { 'a-cyan': number; 'a-pink': number }): number {
  return typeof c === 'number' ? c : tokens[c];
}
