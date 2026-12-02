import { test } from 'node:test';
import assert from 'node:assert/strict';
import { commutator, jordan, kron, maxAbsDiff, mul, scale, trace, zeros } from './matrix.ts';
import { PX, PY, PZ, fromBloch, pauliString, toBloch } from './qubit.ts';

const iZ = scale({ re: 0, im: 1 }, PZ);

test('XY = iZ, X∘Y = 0, [X,Y] = 2iZ', () => {
  assert.equal(maxAbsDiff(mul(PX, PY), iZ), 0);
  assert.equal(maxAbsDiff(jordan(PX, PY), zeros(2)), 0);
  assert.equal(maxAbsDiff(commutator(PX, PY), scale(2, iZ)), 0);
});

test('Kronecker product and Pauli strings', () => {
  const zx = pauliString('ZX');
  assert.equal(maxAbsDiff(zx, kron(PZ, PX)), 0);
  assert.equal(zx.rows, 4);
  // ZX and ZY anticommute; their traces vanish
  assert.equal(maxAbsDiff(jordan(zx, pauliString('ZY')), zeros(4)), 0);
  assert.equal(trace(pauliString('XIZ')).re, 0);
});

test('Bloch coordinates round-trip', () => {
  const h = fromBloch(0.5, 0.1, -0.2, 0.3);
  assert.deepEqual(toBloch(h).map((x) => +x.toFixed(15)), [0.5, 0.1, -0.2, 0.3]);
});
