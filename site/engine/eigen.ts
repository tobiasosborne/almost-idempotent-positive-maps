/**
 * Hermitian eigen-decomposition by the cyclic complex Jacobi method, and the operator norm.
 * Accurate to roughly 1e-13·‖a‖ for sizes up to 64×64 (see eigen.test.ts).
 */
import { adjoint, clone, isHermitian, mul, zeros } from './matrix.ts';
import type { CMat } from './matrix.ts';

/** Eigenvalues (ascending) and unitary V whose column k is a unit eigenvector for values[k]. */
export type HermitianEigen = { values: number[]; vectors: CMat };

/**
 * Eigenvalues and orthonormal eigenvectors of a hermitian matrix a, so that a = V diag(values) V†.
 * Each Jacobi rotation first removes the phase of the pivot a_pq and then applies a real plane
 * rotation; sweeps continue until the off-diagonal Frobenius mass is below 1e-15·‖a‖_F.
 * Throws if a is not hermitian to 1e-10 relative accuracy.
 */
export function eigh(a: CMat): HermitianEigen {
  const n = a.rows;
  let scaleRef = 0;
  for (let k = 0; k < a.re.length; k++) scaleRef = Math.max(scaleRef, Math.hypot(a.re[k], a.im[k]));
  if (!isHermitian(a, 1e-10 * Math.max(1, scaleRef))) throw new Error('eigh: matrix is not hermitian');
  const A = clone(a);
  // symmetrise exactly so that rounding in the input cannot leak into the result
  for (let i = 0; i < n; i++) {
    A.im[i * n + i] = 0;
    for (let j = i + 1; j < n; j++) {
      const r = (A.re[i * n + j] + A.re[j * n + i]) / 2, m = (A.im[i * n + j] - A.im[j * n + i]) / 2;
      A.re[i * n + j] = r; A.im[i * n + j] = m;
      A.re[j * n + i] = r; A.im[j * n + i] = -m;
    }
  }
  const V = zeros(n);
  for (let i = 0; i < n; i++) V.re[i * n + i] = 1;
  let total = 0;
  for (let k = 0; k < A.re.length; k++) total += A.re[k] ** 2 + A.im[k] ** 2;
  const tol = 1e-30 * Math.max(total, Number.MIN_VALUE);
  const re = A.re, im = A.im;
  for (let sweep = 0; sweep < 100; sweep++) {
    let off = 0;
    for (let p = 0; p < n; p++) for (let q = p + 1; q < n; q++) off += re[p * n + q] ** 2 + im[p * n + q] ** 2;
    if (off <= tol) break;
    for (let p = 0; p < n - 1; p++) {
      for (let q = p + 1; q < n; q++) {
        const gr = re[p * n + q], gi = im[p * n + q];
        const g = Math.hypot(gr, gi);
        if (g === 0) continue;
        const app = re[p * n + p], aqq = re[q * n + q];
        if (g < 1e-300) continue;
        // phase e = g/|g|; the unitary U = diag(1, ē) R makes the pivot real, then zero.
        const er = gr / g, ei = gi / g;
        const tau = (aqq - app) / (2 * g);
        const t = (tau >= 0 ? 1 : -1) / (Math.abs(tau) + Math.sqrt(1 + tau * tau));
        const c = 1 / Math.sqrt(1 + t * t), s = t * c;
        // U = [[c, s], [-s·ē, c·ē]] acting on columns p, q (ē = conj(e)).
        const u_pp_r = c, u_pp_i = 0;
        const u_pq_r = s, u_pq_i = 0;
        const u_qp_r = -s * er, u_qp_i = s * ei;
        const u_qq_r = c * er, u_qq_i = -c * ei;
        // A ← A U (columns p, q)
        for (let k = 0; k < n; k++) {
          const xr = re[k * n + p], xi = im[k * n + p], yr = re[k * n + q], yi = im[k * n + q];
          re[k * n + p] = xr * u_pp_r - xi * u_pp_i + yr * u_qp_r - yi * u_qp_i;
          im[k * n + p] = xr * u_pp_i + xi * u_pp_r + yr * u_qp_i + yi * u_qp_r;
          re[k * n + q] = xr * u_pq_r - xi * u_pq_i + yr * u_qq_r - yi * u_qq_i;
          im[k * n + q] = xr * u_pq_i + xi * u_pq_r + yr * u_qq_i + yi * u_qq_r;
        }
        // A ← U† A (rows p, q)
        for (let k = 0; k < n; k++) {
          const xr = re[p * n + k], xi = im[p * n + k], yr = re[q * n + k], yi = im[q * n + k];
          // row p ← conj(u_pp) x + conj(u_qp) y ; row q ← conj(u_pq) x + conj(u_qq) y
          re[p * n + k] = u_pp_r * xr + u_pp_i * xi + u_qp_r * yr + u_qp_i * yi;
          im[p * n + k] = u_pp_r * xi - u_pp_i * xr + u_qp_r * yi - u_qp_i * yr;
          re[q * n + k] = u_pq_r * xr + u_pq_i * xi + u_qq_r * yr + u_qq_i * yi;
          im[q * n + k] = u_pq_r * xi - u_pq_i * xr + u_qq_r * yi - u_qq_i * yr;
        }
        re[p * n + q] = 0; im[p * n + q] = 0; re[q * n + p] = 0; im[q * n + p] = 0;
        im[p * n + p] = 0; im[q * n + q] = 0;
        // V ← V U
        const vr = V.re, vi = V.im;
        for (let k = 0; k < n; k++) {
          const xr = vr[k * n + p], xi = vi[k * n + p], yr = vr[k * n + q], yi = vi[k * n + q];
          vr[k * n + p] = xr * u_pp_r - xi * u_pp_i + yr * u_qp_r - yi * u_qp_i;
          vi[k * n + p] = xr * u_pp_i + xi * u_pp_r + yr * u_qp_i + yi * u_qp_r;
          vr[k * n + q] = xr * u_pq_r - xi * u_pq_i + yr * u_qq_r - yi * u_qq_i;
          vi[k * n + q] = xr * u_pq_i + xi * u_pq_r + yr * u_qq_i + yi * u_qq_r;
        }
      }
    }
  }
  const order = Array.from({ length: n }, (_, i) => i).sort((i, j) => re[i * n + i] - re[j * n + j]);
  const values = order.map((i) => re[i * n + i]);
  const vectors = zeros(n);
  order.forEach((src, dst) => {
    for (let k = 0; k < n; k++) {
      vectors.re[k * n + dst] = V.re[k * n + src];
      vectors.im[k * n + dst] = V.im[k * n + src];
    }
  });
  return { values, vectors };
}

/** The eigenvalues (ascending) of a hermitian matrix. */
export function eigvalsh(a: CMat): number[] {
  return eigh(a).values;
}

/**
 * The operator norm ‖a‖ (largest singular value) of any complex matrix, computed as
 * sqrt(λ_max(a†a)). This is the norm ‖·‖ of the dictionary ("H, B(H)").
 */
export function opNorm(a: CMat): number {
  const g = a.rows <= a.cols ? mul(a, adjoint(a)) : mul(adjoint(a), a);
  const v = eigvalsh(g);
  return Math.sqrt(Math.max(0, v[v.length - 1]));
}

/** The trace norm Tr|a| (sum of singular values) of any complex matrix. */
export function traceNorm(a: CMat): number {
  const g = a.rows <= a.cols ? mul(a, adjoint(a)) : mul(adjoint(a), a);
  return eigvalsh(g).reduce((s, x) => s + Math.sqrt(Math.max(0, x)), 0);
}

/** Whether a hermitian matrix is positive semidefinite: smallest eigenvalue ≥ −tol. */
export function isPSD(a: CMat, tol = 1e-12): boolean {
  return eigvalsh(a)[0] >= -tol;
}
