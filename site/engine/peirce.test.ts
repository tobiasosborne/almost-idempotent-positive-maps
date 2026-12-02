import { test } from 'node:test';
import assert from 'node:assert/strict';
import { peirce, peirceResiduals, projectionOnto } from './peirce.ts';
import { randomHermitian, rng } from './random.ts';
import { eigh } from './eigen.ts';
import { diag, maxAbsDiff, add } from './matrix.ts';

test('Peirce components of a random hermitian 3×3 matrix sum to it and obey p∘a_i = i a_i', () => {
  const r = rng(21);
  for (let t = 0; t < 20; t++) {
    // a rank-one projection from a random unit vector, and a rank-two one
    const V = eigh(randomHermitian(r, 3)).vectors;
    const col = (k: number) => ({ rows: 3, cols: 1, re: Float64Array.from([0, 1, 2].map((i) => V.re[i * 3 + k])), im: Float64Array.from([0, 1, 2].map((i) => V.im[i * 3 + k])) });
    for (const p of [projectionOnto([col(0)]), projectionOnto([col(0), col(1)])]) {
      const a = randomHermitian(r, 3);
      const res = peirceResiduals(p, a);
      for (const v of Object.values(res)) assert.ok(v < 1e-13, JSON.stringify(res));
    }
  }
});

test('Peirce blocks for p = diag(1,0,0) are the obvious blocks', () => {
  const p = diag([1, 0, 0]);
  const a = randomHermitian(rng(2), 3);
  const c = peirce(p, a);
  assert.equal(c.one.re[0], a.re[0]);
  assert.equal(c.one.re[4], 0);
  assert.equal(c.zero.re[4], a.re[4]);
  assert.equal(c.half.re[1], a.re[1]);
  assert.ok(maxAbsDiff(add(add(c.one, c.half), c.zero), a) === 0);
});
