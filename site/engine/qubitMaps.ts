/**
 * Unital qubit maps given by a real 3×3 matrix T on Bloch vectors:
 * Φ(a0·1 + a·σ) = a0·1 + (T a)·σ, extended complex-linearly (a ∈ ℂ³ for non-hermitian inputs).
 * Such a Φ is unital and preserves hermitian matrices.
 */
import { add, fromRows, scale } from './matrix.ts';
import type { CMat } from './matrix.ts';
import { I2, PAULIS, blochCoefficients } from './qubit.ts';
import { applySuperop, superopFromMap } from './superop.ts';
import type { Superop } from './superop.ts';
import { opNorm } from './eigen.ts';

/** A real 3×3 matrix, as rows. */
export type Mat3 = number[][];

/** The superoperator of the unital qubit map with Bloch matrix T. */
export function unitalQubitMap(T: Mat3): Superop {
  return superopFromMap(2, (x: CMat) => {
    const [a0, a1, a2, a3] = blochCoefficients(x);
    const a = [a1, a2, a3];
    let y = scale(a0, I2);
    for (let i = 0; i < 3; i++) {
      let re = 0, im = 0;
      for (let j = 0; j < 3; j++) {
        re += T[i][j] * a[j].re;
        im += T[i][j] * a[j].im;
      }
      y = add(y, scale({ re, im }, PAULIS[i]));
    }
    return y;
  });
}

/** The largest singular value of a real 3×3 matrix. */
export function mat3Norm(T: Mat3): number {
  return opNorm(fromRows(T));
}

/**
 * Whether the unital qubit map with Bloch matrix T is positive. A positive 2×2 matrix is a
 * nonnegative multiple of 1 + r·σ with |r| ≤ 1, which the map sends to 1 + (Tr)·σ; that is positive
 * for all such r exactly when T maps the unit ball into itself, i.e. the largest singular value of
 * T is at most 1. Tested with tolerance tol.
 */
export function isPositiveUnitalQubit(T: Mat3, tol = 1e-12): boolean {
  return mat3Norm(T) <= 1 + tol;
}

/** T₁T₂ for real 3×3 matrices. */
export function mat3Mul(A: Mat3, B: Mat3): Mat3 {
  return A.map((row) => [0, 1, 2].map((j) => row[0] * B[0][j] + row[1] * B[1][j] + row[2] * B[2][j]));
}

/** A − B for real 3×3 matrices. */
export function mat3Sub(A: Mat3, B: Mat3): Mat3 {
  return A.map((row, i) => row.map((x, j) => x - B[i][j]));
}

/** The 3×3 diagonal matrix with the given entries. */
export function mat3Diag(d: [number, number, number]): Mat3 {
  return [[d[0], 0, 0], [0, d[1], 0], [0, 0, d[2]]];
}

/** The default δ of the worked example (design/PLAN.md section 4). */
export const WORKED_DELTA = 0.06;

/**
 * Bloch matrix of the worked example diag(1, 1, δ): the ball squashed along Z.
 * Positive and unital for 0 ≤ δ ≤ 1; not completely positive for δ < 1 (see qubitMaps.test.ts).
 */
export function workedExampleT(delta = WORKED_DELTA): Mat3 {
  return mat3Diag([1, 1, delta]);
}

/** Bloch matrix of the transpose X ↦ Xᵀ: diag(1, −1, 1) (Yᵀ = −Y). Positive, not CP, Φ² = I. */
export const TRANSPOSE_T: Mat3 = mat3Diag([1, -1, 1]);

/** Bloch matrix of the identity map. */
export const IDENTITY_T: Mat3 = mat3Diag([1, 1, 1]);

/** Bloch matrix of complete dephasing X ↦ diag(X): diag(0, 0, 1). Completely positive, idempotent. */
export const DEPHASING_T: Mat3 = mat3Diag([0, 0, 1]);

/**
 * Bloch matrix of symmetrisation X ↦ (X + Xᵀ)/2: diag(1, 0, 1). Positive, unital, exactly
 * idempotent and not completely positive: the honest "positive, not CP, idempotent" preset.
 */
export const SYMMETRISATION_T: Mat3 = mat3Diag([1, 0, 1]);

/** The Bloch matrix of a qubit superoperator: T_ij = Re Tr(σ_i Φ(σ_j))/2 (check isUnital separately). */
export function blochMatrixOf(s: Superop): Mat3 {
  const T: Mat3 = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
  for (let j = 0; j < 3; j++) {
    const b = blochCoefficients(applySuperop(s, PAULIS[j]));
    for (let i = 0; i < 3; i++) T[i][j] = b[i + 1].re;
  }
  return T;
}
