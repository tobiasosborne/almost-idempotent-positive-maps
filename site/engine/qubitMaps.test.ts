import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  DEPHASING_T, IDENTITY_T, SYMMETRISATION_T, TRANSPOSE_T, WORKED_DELTA,
  blochMatrixOf, isPositiveUnitalQubit, unitalQubitMap, workedExampleT,
} from './qubitMaps.ts';
import { applySuperop, choiMatrix, composeSuperop, defectMap, isCompletelyPositive, isUnital } from './superop.ts';
import { eigvalsh } from './eigen.ts';
import { maxAbsDiff, transpose } from './matrix.ts';
import { randomMatrix, rng } from './random.ts';
import { defectNormUnitalQubit, mapNormLowerBound, mapNormUpperBound } from './defect.ts';
import { PX, PY, PZ, pauliString } from './qubit.ts';

const close = (a: number, b: number, tol = 1e-12) => assert.ok(Math.abs(a - b) <= tol, `${a} vs ${b}`);

test('worked example: δ = 0.06 gives η = δ(1−δ) = 0.0564 ≤ 1/16', () => {
  const T = workedExampleT();
  assert.equal(WORKED_DELTA, 0.06);
  const eta = defectNormUnitalQubit(T);
  close(eta, 0.06 * 0.94, 1e-15);
  close(eta, 0.0564, 1e-15);
  assert.ok(eta <= 1 / 16);
});

test('worked example is positive and unital but not completely positive', () => {
  const T = workedExampleT();
  const phi = unitalQubitMap(T);
  assert.ok(isPositiveUnitalQubit(T));
  assert.ok(isUnital(phi));
  assert.ok(!isCompletelyPositive(phi));
  // Choi matrix Σ E_ij ⊗ Φ(E_ij) = ½(1⊗1 + X⊗X − Y⊗Y + δ Z⊗Z); on the Bell basis its
  // eigenvalues are −(1−δ)/2 (on (|00⟩−|11⟩)/√2), (1−δ)/2 twice, (3+δ)/2.
  const ev = eigvalsh(choiMatrix(phi));
  const d = 0.06;
  [-(1 - d) / 2, (1 - d) / 2, (1 - d) / 2, (3 + d) / 2].forEach((x, i) => close(ev[i], x));
  close(ev[0], -0.47);
});

test('the defect equals the closed form and sits between the generic bounds', () => {
  const phi = unitalQubitMap(workedExampleT());
  const L = defectMap(phi);
  const r = rng(3);
  const wit = [PX, PY, PZ, ...Array.from({ length: 200 }, () => randomMatrix(r, 2))];
  const lo = mapNormLowerBound(L, wit).value;
  close(lo, 0.0564); // attained at X = Z
  assert.ok(lo <= 0.0564 + 1e-15);
  assert.ok(mapNormUpperBound(L) >= 0.0564);
});

test('transpose: positive, not completely positive, NOT idempotent (Φ² = I, defect 2)', () => {
  const phi = unitalQubitMap(TRANSPOSE_T);
  const x = randomMatrix(rng(5), 2);
  assert.ok(maxAbsDiff(applySuperop(phi, x), transpose(x)) < 1e-15);
  assert.ok(isPositiveUnitalQubit(TRANSPOSE_T));
  assert.ok(!isCompletelyPositive(phi));
  close(eigvalsh(choiMatrix(phi))[0], -1); // Choi of the transpose is the swap
  close(defectNormUnitalQubit(TRANSPOSE_T), 2);
  // witness: ‖Yᵀ − Y‖ = ‖−2Y‖ = 2
  close(mapNormLowerBound(defectMap(phi), [PY]).value, 2);
});

test('symmetrisation (X + Xᵀ)/2: positive, unital, exactly idempotent, not completely positive', () => {
  const phi = unitalQubitMap(SYMMETRISATION_T);
  assert.ok(isPositiveUnitalQubit(SYMMETRISATION_T));
  assert.ok(!isCompletelyPositive(phi));
  close(defectNormUnitalQubit(SYMMETRISATION_T), 0);
  assert.ok(maxAbsDiff(composeSuperop(phi, phi).mat, phi.mat) < 1e-15);
});

test('identity and dephasing are completely positive and idempotent', () => {
  for (const T of [IDENTITY_T, DEPHASING_T]) {
    const phi = unitalQubitMap(T);
    assert.ok(isCompletelyPositive(phi));
    assert.ok(isPositiveUnitalQubit(T));
    close(defectNormUnitalQubit(T), 0);
  }
  const deph = unitalQubitMap(DEPHASING_T);
  const x = randomMatrix(rng(9), 2);
  const y = applySuperop(deph, x);
  assert.ok(Math.hypot(y.re[1], y.im[1], y.re[2], y.im[2]) < 1e-15);
});

test('blochMatrixOf inverts unitalQubitMap', () => {
  const T = [[0.3, 0.1, 0], [-0.2, 0.5, 0.1], [0, 0.05, 0.9]];
  const back = blochMatrixOf(unitalQubitMap(T));
  for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) close(back[i][j], T[i][j], 1e-15);
});

test('a rank-two defect is refused rather than guessed', () => {
  assert.throws(() => defectNormUnitalQubit([[0.5, 0, 0], [0, 0.5, 0], [0, 0, 1]]));
  assert.ok(pauliString('X').rows === 2);
});
