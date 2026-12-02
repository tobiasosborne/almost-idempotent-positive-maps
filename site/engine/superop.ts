/**
 * Linear maps on n×n matrices as explicit n²×n² superoperator matrices.
 * Convention: vec(X)[i·n + j] = X_ij, and vec(Φ(X)) = S · vec(X).
 * An explicit superoperator costs n⁴ complex entries and composition costs n⁶ operations, so this
 * representation is for small n (n ≤ 16 is instant; n = 31 takes seconds; n = 63 needs 250 MB).
 */
import { add, identity, mul, scale, sub, zeros } from './matrix.ts';
import type { CMat } from './matrix.ts';
import { isPSD } from './eigen.ts';

/** A linear map on n×n complex matrices, as its n²×n² matrix. */
export type Superop = { n: number; mat: CMat };

/** The superoperator of the linear map f on n×n matrices (f is evaluated on the n² matrix units). */
export function superopFromMap(n: number, f: (x: CMat) => CMat): Superop {
  const N = n * n;
  const mat = zeros(N);
  for (let col = 0; col < N; col++) {
    const e = zeros(n);
    e.re[col] = 1;
    const y = f(e);
    for (let row = 0; row < N; row++) {
      mat.re[row * N + col] = y.re[row];
      mat.im[row * N + col] = y.im[row];
    }
  }
  return { n, mat };
}

/** Φ(X). */
export function applySuperop(s: Superop, x: CMat): CMat {
  const N = s.n * s.n;
  const v: CMat = { rows: N, cols: 1, re: x.re, im: x.im };
  const y = mul(s.mat, v);
  return { rows: s.n, cols: s.n, re: y.re, im: y.im };
}

/** The composition s∘t (apply t first). */
export function composeSuperop(s: Superop, t: Superop): Superop {
  if (s.n !== t.n) throw new Error('composeSuperop: size mismatch');
  return { n: s.n, mat: mul(s.mat, t.mat) };
}

/** s + t. */
export function addSuperop(s: Superop, t: Superop): Superop {
  return { n: s.n, mat: add(s.mat, t.mat) };
}

/** s − t. */
export function subSuperop(s: Superop, t: Superop): Superop {
  return { n: s.n, mat: sub(s.mat, t.mat) };
}

/** c·s for a real scalar c. */
export function scaleSuperop(c: number, s: Superop): Superop {
  return { n: s.n, mat: scale(c, s.mat) };
}

/** The identity map I on n×n matrices. */
export function identitySuperop(n: number): Superop {
  return { n, mat: identity(n * n) };
}

/** The map Φ² − Φ whose norm is the defect (dictionary, "Defect η"). */
export function defectMap(phi: Superop): Superop {
  return subSuperop(composeSuperop(phi, phi), phi);
}

/**
 * The Choi matrix C = Σ_ij E_ij ⊗ Φ(E_ij) (n²×n², trace n for unital-and-trace-preserving maps).
 * Choi's theorem: Φ is completely positive if and only if C is positive semidefinite.
 */
export function choiMatrix(s: Superop): CMat {
  const n = s.n, N = n * n;
  const c = zeros(N);
  for (let i = 0; i < n; i++)
    for (let j = 0; j < n; j++)
      for (let k = 0; k < n; k++)
        for (let l = 0; l < n; l++) {
          const src = (k * n + l) * N + (i * n + j);
          const dst = (i * n + k) * N + (j * n + l);
          c.re[dst] = s.mat.re[src];
          c.im[dst] = s.mat.im[src];
        }
  return c;
}

/** Whether Φ is completely positive: its Choi matrix is positive semidefinite (to −tol). */
export function isCompletelyPositive(s: Superop, tol = 1e-12): boolean {
  return isPSD(choiMatrix(s), tol);
}

/** Whether Φ(1) = 1 up to the entrywise tolerance tol. */
export function isUnital(s: Superop, tol = 1e-12): boolean {
  const y = applySuperop(s, identity(s.n));
  const one = identity(s.n);
  for (let k = 0; k < y.re.length; k++) if (Math.hypot(y.re[k] - one.re[k], y.im[k] - one.im[k]) > tol) return false;
  return true;
}

/** The Frobenius norm of the superoperator matrix: a convergence gauge, not the map norm ‖L‖. */
export function superopFrobenius(s: Superop): number {
  let t = 0;
  for (let k = 0; k < s.mat.re.length; k++) t += s.mat.re[k] ** 2 + s.mat.im[k] ** 2;
  return Math.sqrt(t);
}
