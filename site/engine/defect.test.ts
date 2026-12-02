import { test } from 'node:test';
import assert from 'node:assert/strict';
import { blochMapNorm, mapNormLowerBound, mapNormRankOneQubit, mapNormUpperBound } from './defect.ts';
import { randomMatrix, rng } from './random.ts';
import { unitalQubitMap } from './qubitMaps.ts';
import type { Mat3 } from './qubitMaps.ts';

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

test('blochMapNorm: no complex witness beats it, the upper bound is not below it', () => {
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

