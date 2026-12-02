import { test } from 'node:test';
import assert from 'node:assert/strict';
import { snapEigenvalues, spectralIdempotentIteration, spectralIdempotentSeries } from './spectral.ts';
import { DEPHASING_T, SYMMETRISATION_T, blochMatrixOf, unitalQubitMap, workedExampleT } from './qubitMaps.ts';
import { applySuperop, composeSuperop, subSuperop } from './superop.ts';
import { maxAbsDiff, identity } from './matrix.ts';
import { mapNormRankOneQubit } from './defect.ts';
import { mat3Sub } from './qubitMaps.ts';
import { PX, PY, PZ } from './qubit.ts';
import { associatorNorm, jordanIdentityDefect, projectOntoSpan, rangeBasis, rangeProduct, rangeResidual } from './rangeAlgebra.ts';
import { randomHermitian, rng } from './random.ts';
import { jordan, mul, scale, zeros } from './matrix.ts';
import { opNorm } from './eigen.ts';

const close = (a: number, b: number, tol = 1e-12) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);
const delta = 0.06, eta = delta * (1 - delta);
const phi = unitalQubitMap(workedExampleT(delta));

test('P = diag(1, 1, 0) on Bloch vectors, by iteration and by the dictionary series', () => {
  const it = spectralIdempotentIteration(phi);
  const se = spectralIdempotentSeries(phi);
  assert.ok(it.converged && se.converged);
  const Ti = blochMatrixOf(it.P), Ts = blochMatrixOf(se.P);
  const want = [[1, 0, 0], [0, 1, 0], [0, 0, 0]];
  for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) { close(Ti[i][j], want[i][j]); close(Ts[i][j], want[i][j]); }
  assert.ok(maxAbsDiff(applySuperop(it.P, identity(2)), identity(2)) < 1e-14); // P(1) = 1
  assert.ok(maxAbsDiff(composeSuperop(it.P, it.P).mat, it.P.mat) < 1e-14); // P² = P
  assert.ok(it.iterates.length <= 8, `quadratic convergence: ${it.iterates.length} iterates`);
});

test('‖P − Φ‖ = 0.06 ≤ 4η, and ≤ the sharper (3/2)((1−4η)^{-1/2} − 1)', () => {
  const P = blochMatrixOf(spectralIdempotentIteration(phi).P);
  const dist = mapNormRankOneQubit(mat3Sub(P, workedExampleT(delta)));
  close(dist, 0.06);
  assert.ok(dist <= 4 * eta);
  assert.ok(dist <= 1.5 * (1 / Math.sqrt(1 - 4 * eta) - 1));
});

test('eigenvalue orbits snap onto 0 and 1', () => {
  const rows = snapEigenvalues([{ re: 1, im: 0 }, { re: delta, im: 0 }], 5);
  close(rows[5][0].re, 1, 0); close(rows[5][1].re, 0, 1e-15);
  close(rows[1][1].re, 3 * delta ** 2 - 2 * delta ** 3);
});

test('range of P is span{1, X, Y}', () => {
  const P = spectralIdempotentIteration(phi).P;
  const B = rangeBasis(P);
  assert.equal(B.length, 3);
  for (const a of [identity(2), PX, PY]) {
    close(rangeResidual(P, a), 0, 1e-14);
    assert.ok(maxAbsDiff(projectOntoSpan(B, a), a) < 1e-13);
  }
  assert.ok(rangeResidual(P, PZ) > 0.99);
});

test('on the range: X∘Y = 0, XY = iZ leaves it, Jordan identity holds, associativity fails', () => {
  const P = spectralIdempotentIteration(phi).P;
  assert.ok(maxAbsDiff(jordan(PX, PY), zeros(2)) === 0);
  assert.ok(maxAbsDiff(mul(PX, PY), scale({ re: 0, im: 1 }, PZ)) === 0);
  close(rangeResidual(P, mul(PX, PY)), 1, 1e-14); // iZ is not in the range (P kills it)
  // (X∘X)∘Y = Y but X∘(X∘Y) = 0
  assert.ok(maxAbsDiff(rangeProduct(P, rangeProduct(P, PX, PX), PY), PY) < 1e-14);
  assert.ok(maxAbsDiff(rangeProduct(P, PX, rangeProduct(P, PX, PY)), zeros(2)) < 1e-14);
  close(associatorNorm(P, PX, PX, PY), 1, 1e-14);
  // Jordan identity on random elements of the range
  const r = rng(11);
  for (let t = 0; t < 50; t++) {
    const x = applySuperop(P, randomHermitian(r, 2)), y = applySuperop(P, randomHermitian(r, 2));
    assert.ok(jordanIdentityDefect(P, x, y) < 1e-13 * (1 + opNorm(x) ** 3 * opNorm(y)));
  }
});

test('series and iteration agree on a non-diagonal almost-idempotent qubit map', () => {
  const T = [[0.97, 0.02, 0], [0.01, 0.95, 0.02], [0, 0.03, 0.04]];
  const m = unitalQubitMap(T);
  const a = spectralIdempotentIteration(m).P, b = spectralIdempotentSeries(m).P;
  assert.ok(maxAbsDiff(a.mat, b.mat) < 1e-12);
  assert.ok(maxAbsDiff(subSuperop(composeSuperop(a, a), a).mat, zeros(4)) < 1e-12);
});

test('exact idempotents are fixed: symmetrisation and dephasing', () => {
  for (const T of [SYMMETRISATION_T, DEPHASING_T]) {
    const m = unitalQubitMap(T);
    const it = spectralIdempotentIteration(m);
    assert.ok(it.converged && it.iterates.length === 1);
  }
});

test('a diverging orbit is not reported as converged: the transpose has eigenvalue −1', () => {
  // −1 ↦ 3 + 2 = 5 ↦ −175 ↦ …: the orbit overflows, and ∞ <= tol·(1 + ∞) must not count as convergence.
  const it = spectralIdempotentIteration(unitalQubitMap([[1, 0, 0], [0, -1, 0], [0, 0, 1]]));
  assert.equal(it.converged, false);
});
