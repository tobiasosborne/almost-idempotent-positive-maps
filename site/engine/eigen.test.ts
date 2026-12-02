import { test } from 'node:test';
import assert from 'node:assert/strict';
import { eigh, opNorm, traceNorm } from './eigen.ts';
import { adjoint, diag, fromRows, identity, maxAbsDiff, mul } from './matrix.ts';
import { randomHermitian, randomMatrix, rng } from './random.ts';

test('eigh reconstructs random hermitian matrices up to 64×64 to ~1e-12', () => {
  const r = rng(1);
  for (const n of [1, 2, 3, 8, 33, 64]) {
    const a = randomHermitian(r, n);
    const { values, vectors } = eigh(a);
    const recon = mul(mul(vectors, diag(values)), adjoint(vectors));
    const scale = opNorm(a);
    assert.ok(maxAbsDiff(recon, a) <= 1e-12 * Math.max(1, scale), `reconstruction n=${n}`);
    assert.ok(maxAbsDiff(mul(adjoint(vectors), vectors), identity(n)) <= 1e-12, `unitarity n=${n}`);
    for (let i = 1; i < n; i++) assert.ok(values[i - 1] <= values[i]);
  }
});

test('eigh on a known matrix: Pauli Y has eigenvalues ±1', () => {
  const y = fromRows([[0, { re: 0, im: -1 }], [{ re: 0, im: 1 }, 0]]);
  const v = eigh(y).values;
  assert.ok(Math.abs(v[0] + 1) < 1e-15 && Math.abs(v[1] - 1) < 1e-15);
});

test('operator norm and trace norm of known matrices', () => {
  assert.ok(Math.abs(opNorm(fromRows([[0, 1], [0, 0]])) - 1) < 1e-15);
  assert.ok(Math.abs(opNorm(fromRows([[3, 0], [4, 0]])) - 5) < 1e-14);
  assert.ok(Math.abs(traceNorm(diag([1, -2, 3])) - 6) < 1e-14);
  const g = randomMatrix(rng(7), 5, 3);
  assert.ok(Math.abs(opNorm(g) - opNorm(adjoint(g))) < 1e-12);
});
