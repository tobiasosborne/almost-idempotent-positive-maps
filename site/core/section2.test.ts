import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  N1_THRESHOLD, blochMatrixOf, mapNormLowerBound, mapNormRankOneQubit, mapNormUpperBound, mat3Mul, mat3Sub,
  randomMatrix, rng, snapEigenvalues, unitalQubitMap, isPositiveUnitalQubit, workedExampleT,
} from '../engine/index.ts';
import type { Mat3 } from '../engine/index.ts';
import { EXACT_PRESETS, blochFromEigen, blochMapNorm, distanceOrbit, exact, presetByKey, presetState } from './exact.ts';
import {
  DECADES, DIST, SNAP, ballFigure2, decX, distX, distanceFigure, linX, segmentEnds, shownIterates, smallMapFigure,
  snapDecadesFigure, snapLineFigure, snapRowY, xzBlock, REG_CAP,
} from './section2.ts';
import { formsWithRole, inksUsed, withRole } from './display.ts';
import type { Form, Ring } from './display.ts';
import { toSvg } from './svg.ts';

const close = (a: number, b: number, tol = 1e-12) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);

test('blochMapNorm: equals the engine where it has a closed form (rank one)', () => {
  const r = rng(7);
  for (let k = 0; k < 20; k++) {
    // one nonzero entry: rank one exactly, so the engine's rank test passes in floating point
    const M: Mat3 = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
    M[k % 3][Math.floor(k / 3) % 3] = 2 * r() - 1;
    close(blochMapNorm(M), mapNormRankOneQubit(M), 1e-12);
  }
});

test('blochMapNorm: no complex witness beats it, its top singular vector attains it, the √n bound holds', () => {
  const r = rng(11);
  for (let k = 0; k < 12; k++) {
    const M: Mat3 = [0, 1, 2].map(() => [0, 1, 2].map(() => 2 * r() - 1));
    // L kills 1 and acts by M: the unital map with Bloch matrix M, minus the trace map 1·Tr/2
    const L = unitalQubitMap(M);
    for (const row of [0, 3]) for (const col of [0, 3]) L.mat.re[row * 4 + col] -= 0.5;
    const ws = [...Array(400)].map(() => randomMatrix(r, 2));
    const s = blochMapNorm(M);
    assert.ok(mapNormLowerBound(L, ws).value <= s + 1e-12);
    assert.ok(mapNormUpperBound(L) >= s - 1e-12);
    // L(1) = 0
    close(L.mat.re[0] + L.mat.re[3], 0);
  }
});

test('presets: every Φ is positive, keeps y apart, and has the eigenvalues it is built from', () => {
  for (const p of EXACT_PRESETS) {
    const T = blochFromEigen(p.V, p.lambdas);
    assert.ok(isPositiveUnitalQubit(T), p.key);
    for (let k = 0; k < 3; k++) {
      const v = [0, 1, 2].map((i) => p.V[i][k]);
      const Tv = [0, 1, 2].map((i) => T[i][0] * v[0] + T[i][1] * v[1] + T[i][2] * v[2]);
      for (let i = 0; i < 3; i++) close(Tv[i], p.lambdas[k] * v[i], 1e-12);
    }
  }
});

test('worked example: η, P, distance 0.06 ≤ 4η, as on sheet 1', () => {
  const m = exact(presetState('worked'));
  close(m.eta, 0.0564);
  assert.ok(m.inside && m.converged && m.pPositive);
  close(m.distP!, 0.06);
  close(m.bound4, 0.2256);
  for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) close(m.TP![i][j], i === j && i < 2 ? 1 : 0);
  assert.ok(m.seriesGap! < 1e-14);
});

test('the first five presets are inside the range and the distance is within 4η', () => {
  for (const k of ['worked', 'plane', 'line', 'tilted', 'oblique']) {
    const m = exact(presetState(k));
    assert.ok(m.eta <= N1_THRESHOLD, k);
    assert.ok(m.inside && m.distP! <= m.bound4, k);
    assert.ok(m.seriesGap !== null && m.seriesGap < 1e-13, `${k}: series and iteration agree`);
  }
  // several eigenvalues off 0 and 1
  for (const k of ['plane', 'line', 'tilted', 'oblique']) assert.ok(presetByKey(k).lambdas.filter((l) => l !== 0 && l !== 1).length === 3);
});

test('oblique: Φ positive, P exactly idempotent and unital but not positive; its image leaves the ball', () => {
  const m = exact(presetState('oblique'));
  assert.ok(m.phiPositive);
  assert.equal(m.pPositive, false);
  const P = m.TP!;
  const P2 = mat3Mul(P, P);
  for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) close(P2[i][j], P[i][j], 1e-12);
  const [a] = segmentEnds(xzBlock(P));
  assert.ok(Math.hypot(a[0], a[1]) > 1.05);
  const ball = ballFigure2(presetState('oblique'));
  assert.equal(withRole(ball, 'exact-end').length, 2);
  assert.equal(withRole(smallMapFigure(presetState('oblique')), 'exact-end').length, 2);
  assert.equal(withRole(smallMapFigure(presetState('worked')), 'exact-end').length, 0);
  // every other preset with a P has a positive P
  for (const k of ['worked', 'plane', 'line', 'tilted', 'past']) assert.equal(exact(presetState(k)).pPositive, true, k);
});

test('past: η = 0.16, P exists, no claim; half: η = 1/4, no P', () => {
  const past = exact(presetState('past'));
  close(past.eta, 0.16);
  assert.ok(!past.inside && past.converged);
  const half = exact(presetState('half'));
  close(half.eta, 0.25);
  assert.ok(!half.converged);
  assert.equal(half.TP, null);
  assert.equal(withRole(ballFigure2(presetState('half')), 'exact').length, 0);
  assert.equal(withRole(snapLineFigure(presetState('half')), 'p-row').length, 0);
});

test('snap rows: eigenvalues are the spectral images pₖ(λ), and match the iterates of the engine', () => {
  for (const k of ['worked', 'tilted', 'oblique']) {
    const st = presetState(k);
    const m = exact(st);
    const rows = snapEigenvalues(st.lambdas.map((re) => ({ re, im: 0 })), m.iterates.length - 1);
    m.eigenRows.forEach((row, r) => row.forEach((l, i) => close(l, rows[r][i].re, 1e-12)));
    // the iterate's Bloch matrix has those eigenvalues on the preset's eigenvectors
    const V = presetByKey(k).V;
    m.iterates.forEach((X, r) => {
      for (let c = 0; c < 3; c++) {
        const v = [0, 1, 2].map((i) => V[i][c]);
        for (let i = 0; i < 3; i++) close(X[i][0] * v[0] + X[i][1] * v[1] + X[i][2] * v[2], m.eigenRows[r][c] * v[i], 1e-9);
      }
    });
  }
});

test('distanceOrbit: d²(3 − 2d) agrees with 3x² − 2x³ where both are exact, and doubles the decades', () => {
  const o = distanceOrbit(0.06, 4);
  let x = 0.06;
  for (let k = 1; k <= 4; k++) { x = 3 * x * x - 2 * x * x * x; close(o[k], x, 1e-18); }
  for (let k = 2; k < o.length; k++) assert.ok(-Math.log10(o[k]) > 1.5 * -Math.log10(o[k - 1]));
});

test('snap geometry: rings on the line, worst ring on the ruler, cross offset = defect, P row in register', () => {
  const st = presetState('worked');
  const m = exact(st);
  const line = snapLineFigure(st), dec = snapDecadesFigure(st);
  const r0 = withRole(line, 'eigenvalue-2')[0] as Ring;
  close(r0.x, linX(0.06), 1e-9);
  close(r0.y, snapRowY(0), 1e-9);
  const worst = withRole(dec, 'worst') as Ring[];
  assert.equal(worst.length, m.iterates.length);
  worst.forEach((w, k) => close(w.x, decX(m.worst[k]), 1e-9));
  close(decX(1e-8) - decX(1), 8 * SNAP.dec.pitch, 1e-9);
  const crosses = dec.items.filter((i) => i.kind === 'regcross');
  assert.equal(crosses.length, m.iterates.length + 1);
  crosses.slice(0, -1).forEach((c, k) => close((c as { eta: number }).eta, Math.min(m.iterateDefects[k], REG_CAP)));
  close((crosses.at(-1) as { eta: number }).eta, 0, 0);
  const holes = (formsWithRole(dec, 'decades')[0] as Form).holes!;
  assert.equal(holes.centres.length, DECADES + 1);
  assert.deepEqual(holes.measures, [1, 0]);
  assert.equal(withRole(line, 'p-eigenvalue-2').length, 1);
  assert.deepEqual(inksUsed(line).sort(), ['green', 'ink', 'pink']);
});

test('shownIterates elides the middle when there are many', () => {
  const m = exact(presetState('half'));
  const s = shownIterates(m);
  assert.ok(s.includes('gap'));
  assert.equal(s.at(-1), m.iterates.length - 1);
});

test('distance figure: pink bar = ‖Φ − P‖, outline = 4η, yellow only inside the range', () => {
  const st = presetState('worked');
  const d = distanceFigure(st);
  const bar = formsWithRole(d, 'distance')[0];
  const xs = (bar.paths[0] as { pts: [number, number][] }).pts.map((p) => p[0]);
  close(Math.max(...xs) - DIST.x0, distX(0.06) - DIST.x0, 1e-9);
  assert.deepEqual(bar.holes!.measures, [DIST.step, 0]);
  assert.equal(formsWithRole(d, 'applies').length, 1);
  assert.equal(formsWithRole(distanceFigure(presetState('past')), 'applies').length, 0);
});

test('figures render to SVG', () => {
  for (const p of EXACT_PRESETS) {
    const st = presetState(p.key);
    for (const l of [snapLineFigure(st), snapDecadesFigure(st), ballFigure2(st), distanceFigure(st), smallMapFigure(st), snapLineFigure(st, 0.3), ballFigure2(st, 0.4)]) {
      assert.ok(toSvg(l).startsWith('<svg'));
    }
  }
  // Φ of the worked example is the engine's
  const T = exact(presetState('worked')).T;
  const W = workedExampleT(0.06);
  for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) close(T[i][j], W[i][j]);
  void blochMatrixOf; void mat3Sub;
});
