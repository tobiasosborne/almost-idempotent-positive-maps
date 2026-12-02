import { test } from 'node:test';
import assert from 'node:assert/strict';
import { SIMPLEX_FAMILY_DISTANCE_BOUND, simplexClassicalDefect, simplexFamily } from './simplex.ts';
import { identity, maxAbsDiff, sub } from './matrix.ts';
import { opNorm } from './eigen.ts';
import { randomMatrix, rng } from './random.ts';

const close = (a: number, b: number, tol = 1e-12) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);

test('simplex channel n = 8: unit vectors with overlaps −1/m, unital, defect formula', () => {
  const f = simplexFamily(8);
  for (let i = 0; i < 8; i++)
    for (let j = 0; j < 8; j++) {
      let s = 0;
      for (let a = 0; a < f.m; a++) s += f.u[i][a] * f.u[j][a];
      close(s, i === j ? 1 : -1 / f.m);
    }
  assert.ok(maxAbsDiff(f.apply(identity(f.m)), identity(f.m)) < 1e-14);
  const X = randomMatrix(rng(1), f.m);
  assert.ok(maxAbsDiff(f.applyDefect(X), sub(f.apply(f.apply(X)), f.apply(X))) < 1e-12);
  close(simplexClassicalDefect(f), 2 / 8);
  assert.equal(SIMPLEX_FAMILY_DISTANCE_BOUND, 1 / 64);
});

test('simplex channel n = 256 is cheap to apply', () => {
  const f = simplexFamily(256);
  const X = randomMatrix(rng(2), f.m);
  const y = f.applyDefect(X);
  // consistent at one input with ‖Ψ² − Ψ‖ ≤ ‖Ψ² − Ψ‖_cb ≤ 2/n (node s-simplex, step ⟨2⟩2)
  assert.ok(opNorm(y) <= (2 / 256) * opNorm(X) + 1e-12);
  close(simplexClassicalDefect(f), 2 / 256);
});
