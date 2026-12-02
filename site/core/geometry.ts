/**
 * Shared geometry of the section-1 figures: the images of the ball under Φ and Φ², the error band
 * between them, perforation on a pitch, and the part of the ball inside a magnified window.
 *
 * Convention: a figure maps Bloch coordinates (x across, z up) to sheet units by
 * X = cx + U·x and Y = cy − V·z, with U units per Bloch unit across and V = K·U in height
 * (K the stretch; K = 1 is true scale).
 */
import type { Coverage, Form, Perforation, Pt, SubPath } from './display.ts';
import { ellipse, poly } from './display.ts';
import type { Mat3 } from '../engine/index.ts';

export type Frame = { cx: number; cy: number; U: number; V: number };

/** Half-axes (across, height) of the image of the unit ball under a diagonal Bloch matrix, side view. */
export function sideAxes(T: Mat3): [number, number] {
  return [Math.abs(T[0][0]), Math.abs(T[2][2])];
}

/** The side view of the image of the ball under T, as an ellipse sub-path in the frame. */
export function imageEllipse(fr: Frame, T: Mat3): SubPath {
  const [a, c] = sideAxes(T);
  return ellipse(fr.cx, fr.cy, fr.U * a, fr.V * c);
}

/**
 * Hole centres on a grid of the given pitch (sheet units), at x = i·px and y = ±(j + ½)·py from the
 * centre, kept only where `fits(x, y)` (offsets from the centre, y up).
 */
export function holeGrid(cx: number, cy: number, px: number, py: number, extent: [number, number], fits: (x: number, y: number) => boolean): Pt[] {
  const out: Pt[] = [];
  const nx = Math.floor(extent[0] / px), ny = Math.ceil(extent[1] / py);
  for (let i = -nx; i <= nx; i++) {
    for (let j = 0; j < ny; j++) {
      for (const s of [1, -1]) {
        const x = i * px, y = s * (j + 0.5) * py;
        if (fits(x, y)) out.push([cx + x, cy - y]);
      }
    }
  }
  return out;
}

/** Whether the disc of radius r at (x, y) lies inside the ellipse (a, b) centred at 0. */
export function discInsideEllipse(x: number, y: number, r: number, a: number, b: number): boolean {
  if (a <= r || b <= r) return false;
  return (x / (a - r)) ** 2 + (y / (b - r)) ** 2 <= 1;
}

/** Whether the disc of radius r at (x, y) lies outside the ellipse (a, b) centred at 0. */
export function discOutsideEllipse(x: number, y: number, r: number, a: number, b: number): boolean {
  return (x / (a + r)) ** 2 + (y / (b + r)) ** 2 >= 1;
}

/**
 * The error form: where once and twice disagree, i.e. the image of Φ minus the image of Φ²
 * (Φ²(ball) lies inside Φ(ball)). Null when the two images coincide (no pink is printed).
 * With a hole pitch, the form is perforated: one step across measures `pitch/U` Bloch units, one
 * step in height `pitchY/V`.
 */
export function errorForm(fr: Frame, T: Mat3, T2: Mat3, holes?: { px: number; py: number; r: number }, coverage: Coverage = 'a-pink'): Form | null {
  const [a1, c1] = sideAxes(T), [a2, c2] = sideAxes(T2);
  if (Math.abs(a1 - a2) < 1e-15 && Math.abs(c1 - c2) < 1e-15) return null;
  const A1 = fr.U * a1, C1 = fr.V * c1, A2 = fr.U * a2, C2 = fr.V * c2;
  const form: Form = {
    kind: 'form', ink: 'pink', coverage, role: 'error',
    paths: [ellipse(fr.cx, fr.cy, A1, C1), ellipse(fr.cx, fr.cy, A2, C2)],
  };
  if (holes) {
    const centres = holeGrid(fr.cx, fr.cy, holes.px, holes.py, [A1, C1], (x, y) =>
      discInsideEllipse(x, y, holes.r, A1, C1) && discOutsideEllipse(x, y, holes.r, A2, C2));
    const p: Perforation = { pitch: [holes.px, holes.py], measures: [holes.px / fr.U, holes.py / fr.V], r: holes.r, centres };
    form.holes = p;
  }
  return form;
}

/**
 * The outline of the part of the ball inside a window of half-height `halfH` sheet units, in the
 * stretched frame: the arcs x = ±√(1 − z²) for |z| ≤ zw, joined by the window's top and bottom edges,
 * where zw = min(1, halfH/V). Sampled with n + 1 points per arc, evenly in angle.
 */
export function ballInWindow(fr: Frame, halfH: number, n = 48): SubPath {
  const zw = Math.min(1, halfH / fr.V);
  const a = Math.asin(zw);
  const pts: Pt[] = [];
  // sampled evenly in angle, so the arcs stay round near the poles when the window holds them
  for (let k = 0; k <= n; k++) {
    const th = a - (2 * a * k) / n;
    pts.push([fr.cx + fr.U * Math.cos(th), fr.cy - fr.V * Math.sin(th)]);
  }
  for (let k = 0; k <= n; k++) {
    const th = -a + (2 * a * k) / n;
    pts.push([fr.cx - fr.U * Math.cos(th), fr.cy - fr.V * Math.sin(th)]);
  }
  return poly(pts, true);
}

/** Sheet position of the Bloch point (x, z) in a frame. */
export function at(fr: Frame, x: number, z: number): Pt {
  return [fr.cx + fr.U * x, fr.cy - fr.V * z];
}

/** Fixed-point decimal with n places; '0' for an exact or rounded zero. */
export function fmt(x: number, n: number): string {
  const s = x.toFixed(n);
  return /^-?0\.?0*$/.test(s) ? '0' : s;
}
