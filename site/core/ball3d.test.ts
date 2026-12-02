import { test } from 'node:test';
import assert from 'node:assert/strict';
import { SYMMETRISATION_T, TRANSPOSE_T, mat3Mul } from '../engine/index.ts';
import { BALL3D_BOX, BALL3D_WORDS, DEFAULT_VIEW, SCREENS, ball3d, labelWidth, outlineAxes, project, viewBasis } from './ball3d.ts';
import { press, qubitModel } from './press.ts';
import { DEFAULT_POINT } from './section1.ts';
import { withRole } from './display.ts';

const close = (a: number, b: number, tol = 1e-9) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);
const R = BALL3D_BOX.R;

test('view basis is orthonormal and z points up on the screen', () => {
  const [r, u, d] = viewBasis(DEFAULT_VIEW);
  const dot = (a: number[], b: number[]) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  for (const [a, b, v] of [[r, r, 1], [u, u, 1], [d, d, 1], [r, u, 0], [r, d, 0], [u, d, 0]] as [number[], number[], number][]) close(dot(a, b), v, 1e-15);
  assert.ok(project(DEFAULT_VIEW, [0, 0, 1])[1] < BALL3D_BOX.cy);
});

test('outline of the ball is a circle of radius R in every view', () => {
  for (const v of [DEFAULT_VIEW, { azimuth: 1, elevation: -0.7 }]) {
    const [a, b] = outlineAxes([[1, 0, 0], [0, 1, 0], [0, 0, 1]], v);
    close(a, R); close(b, R);
  }
});

test('outline of the pressed ball: half-height R·√(sin²e + δ²cos²e); side on it is Rδ', () => {
  const d = 0.06, T = press(d).T;
  const e = DEFAULT_VIEW.elevation;
  const [, b] = outlineAxes(T, DEFAULT_VIEW);
  close(b, R * Math.sqrt(Math.sin(e) ** 2 + d * d * Math.cos(e) ** 2));
  const [, side] = outlineAxes(T, { azimuth: 0.3, elevation: 0 });
  close(side, R * d);
  const [, side2] = outlineAxes(mat3Mul(T, T), { azimuth: 0.3, elevation: 0 });
  close(side - side2, R * press(d).eta);
});

test('pink shell only where once and twice differ; none for δ = 0, 1 and symmetrisation', () => {
  assert.ok(ball3d(press(0.06), DEFAULT_POINT, DEFAULT_VIEW).solids.some((s) => s.role === 'once'));
  for (const p of [press(0), press(1), qubitModel(SYMMETRISATION_T)]) {
    assert.ok(!ball3d(p, DEFAULT_POINT, DEFAULT_VIEW).solids.some((s) => s.ink === 'pink'));
  }
  // the transpose: once and twice differ pointwise, but as sets they coincide: equal outlines
  const tr = qubitModel(TRANSPOSE_T);
  const [a1, b1] = outlineAxes(tr.T, DEFAULT_VIEW), [a2, b2] = outlineAxes(tr.T2, DEFAULT_VIEW);
  close(a1, a2); close(b1, b2);
  assert.equal(withRole(ball3d(tr, DEFAULT_POINT, DEFAULT_VIEW).overlay, 'exact').length, 0); // no P
});

test('the point and its image under the transpose: the mirror image in y = 0', () => {
  const tr = qubitModel(TRANSPOSE_T);
  const s = ball3d(tr, DEFAULT_POINT, DEFAULT_VIEW);
  const ring = withRole(s.overlay, 'once-image')[0] as { x: number; y: number };
  const [x, y] = project(DEFAULT_VIEW, [DEFAULT_POINT[0], -DEFAULT_POINT[1], DEFAULT_POINT[2]]);
  close(ring.x, x); close(ring.y, y);
});

test('t = 0 prints the unpressed ball and nothing pink; t = 1 is the still', () => {
  const s0 = ball3d(press(0.06), DEFAULT_POINT, DEFAULT_VIEW, undefined, 0);
  assert.ok(!s0.solids.some((s) => s.ink === 'pink'));
  assert.deepEqual(ball3d(press(0.06), DEFAULT_POINT, DEFAULT_VIEW, undefined, 1), ball3d(press(0.06), DEFAULT_POINT, DEFAULT_VIEW));
});

test('a surface screen is printed again in pink on the image under Φ² (the same dots, carried by the map)', () => {
  const s = ball3d(press(0.5), DEFAULT_POINT, DEFAULT_VIEW, SCREENS.rows);
  const tw = s.solids.filter((x) => x.role === 'twice' && x.use === 'print');
  assert.equal(tw.length, 1);
  assert.equal(tw[0].screen.kind, 'rows');
  assert.deepEqual(Object.keys(SCREENS).sort(), ['flat', 'rows']); // the one screen of the ball, and flat ink
});

test('with fit, every label of the overlay stays inside the box (a phone), for any view and point', () => {
  const inside = (it: { x: number; text: string; anchor: string }) => {
    const w = labelWidth(it.text);
    const x0 = it.anchor === 'start' ? it.x : it.anchor === 'end' ? it.x - w : it.x - w / 2;
    return x0 >= 0 && x0 + w <= BALL3D_BOX.width;
  };
  const words = { ...BALL3D_WORDS, pDisc: 'P: the disc', pAll: 'P: all of the ball' };
  for (const d of [0.06, 0.5, 1]) for (const az of [-0.6, 0.4, 2.5]) for (const pt of [DEFAULT_POINT, [0.95, 0, 0.1], [0, 0.95, 0.1]] as [number, number, number][]) {
    const s = ball3d(press(d), pt, { azimuth: az, elevation: 0.38 }, SCREENS.rows, 1, words, true);
    for (const it of s.overlay.items) if (it.kind === 'label' && it.text.length > 1) assert.ok(inside(it), `${it.text} at ${it.x.toFixed(0)}, δ=${d}, az=${az}`);
  }
  // without fit, P's label stands to the left of the ball, as on a wide screen
  const wide = ball3d(press(0.06), DEFAULT_POINT, DEFAULT_VIEW, SCREENS.rows, 1, words);
  assert.ok(wide.overlay.items.some((it) => it.kind === 'label' && it.text === 'P: the disc' && it.anchor === 'end'));
});
