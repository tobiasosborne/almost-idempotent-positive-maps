import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  SPIN_FAMILY_DISTANCE_BOUND, cliffordGenerators, inSpinCone, spinFamily, spinFamilyDefectBound,
  spinFamilyDefectLowerBound, spinFamilyDefectSa, spinFamilySaWitness, spinNorm, spinProduct, spinRepresentation,
} from './spin.ts';
import { adjoint, identity, jordan, maxAbsDiff, mul, sub, traceProduct, zeros } from './matrix.ts';
import { eigvalsh, opNorm } from './eigen.ts';
import { randomHermitian, randomMatrix, rng } from './random.ts';
import { spectralIdempotentIteration } from './spectral.ts';
import { applySuperop, superopFromMap } from './superop.ts';

const close = (a: number, b: number, tol = 1e-12) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);

test('spin factor product, norm and representation', () => {
  const x = { a: 0.3, v: [0.1, -0.2, 0.4, 0] }, y = { a: -1, v: [0.5, 0.5, 0, 1] };
  const xy = spinProduct(x, y);
  close(xy.a, 0.3 * -1 + 0.05 - 0.1);
  const rep = spinRepresentation(2);
  assert.ok(maxAbsDiff(jordan(rep(x), rep(y)), rep(xy)) < 1e-14);
  close(opNorm(rep(x)), spinNorm(x));
  assert.ok(inSpinCone({ a: 1, v: [0.6, 0.8] }, 1e-15) && !inSpinCone({ a: 1, v: [0.6, 0.81] }));
  const g = cliffordGenerators(3);
  for (let i = 0; i < 6; i++)
    for (let j = 0; j < 6; j++)
      assert.ok(maxAbsDiff(jordan(g[i], g[j]), i === j ? identity(8) : zeros(8)) === 0);
});

for (const k of [4, 5, 6]) {
  test(`spin family k = ${k}: Gram formula, traces, norms, defect formula`, () => {
    const f = spinFamily(k);
    const n = 2 ** k - 1;
    assert.equal(f.n, n);
    for (let i = 0; i < f.m; i++) {
      close(f.tau(f.B[i]).re, 0);
      for (let j = 0; j < f.m; j++) close(traceProduct(f.B[i], f.B[j]).re / n, i === j ? 1 - 1 / n : 0);
    }
    // B(u) for a random unit u: eigenvalues 1, −1 (2^{k−1}−1 times each) and 0 once
    const r = rng(k);
    const u = Array.from({ length: f.m }, () => r() - 0.5);
    const nu = Math.hypot(...u);
    const ev = eigvalsh(f.Bof(u.map((x) => ({ re: x / nu, im: 0 }))));
    const half = 2 ** (k - 1) - 1;
    ev.forEach((e, i) => close(e, i < half ? -1 : i === half ? 0 : 1, 1e-11));
    // closed-form defect map agrees with Φ(Φ(X)) − Φ(X) on a complex X
    const X = randomMatrix(r, n);
    assert.ok(maxAbsDiff(f.applyDefect(X), sub(f.apply(f.apply(X)), f.apply(X))) < 1e-12);
    // unital; P is idempotent, unital and fixes B_i
    assert.ok(maxAbsDiff(f.apply(identity(n)), identity(n)) < 1e-14);
    assert.ok(maxAbsDiff(f.applyP(f.applyP(X)), f.applyP(X)) < 1e-12);
    assert.ok(maxAbsDiff(f.applyP(f.B[0]), f.B[0]) < 1e-12);
    // exact sa defect (n−1)/n², attained at the explicit hermitian witness, below 1/n and 2/n
    const w = spinFamilySaWitness(f);
    close(opNorm(w), 1, 1e-12);
    close(opNorm(f.applyDefect(w)), spinFamilyDefectSa(k), 1e-12);
    assert.ok(spinFamilyDefectSa(k) < 1 / n && spinFamilyDefectBound(k) === 2 / n);
    // sanity (not a proof): Φ of a random positive matrix is positive
    const h = randomMatrix(r, n);
    assert.ok(eigvalsh(f.apply(mul(h, adjoint(h))))[0] > -1e-12);
  });
}

test('spin family k = 4: full defect bracket [lower, 2·sa] with lower > sa', () => {
  const f = spinFamily(4);
  const lo = spinFamilyDefectLowerBound(f, rng(1), 2, 20);
  assert.ok(lo >= spinFamilyDefectSa(4) * 1.05, `${lo}`); // full norm strictly exceeds the sa norm here
  assert.ok(lo <= 2 * spinFamilyDefectSa(4));
  assert.ok(lo <= spinFamilyDefectBound(4));
  assert.equal(SPIN_FAMILY_DISTANCE_BOUND, 1 / 3);
});

test('spin family k = 4: structured P agrees with the superoperator iteration', () => {
  const f = spinFamily(4);
  const S = superopFromMap(f.n, f.apply);
  const it = spectralIdempotentIteration(S, 20, 1e-12);
  assert.ok(it.converged);
  const X = randomHermitian(rng(4), f.n);
  assert.ok(maxAbsDiff(applySuperop(it.P, X), f.applyP(X)) < 1e-10);
});
