/**
 * The simplex channel of the side result's second family (node s-simplex; Lean
 * `AlmostIdempotent.side_simplex`; Tian's construction), in structured form.
 *
 * m = n − 1, H = (1,…,1)^⊥ ⊂ ℂ^n ≅ ℂ^m, u_i = sqrt(n/m)·p e_i (unit vectors, ⟨u_i, u_j⟩ = −1/m),
 * q_i = u_i u_i†, A(t) = (m/n) Σ t_i q_i, B(X)_i = u_i† X u_i, Ψ_n = A∘B, D = B∘A.
 * Costs O(n³) per application; n = 256 takes a fraction of a second. The theorem needs n ≥ 256.
 */
import { zeros } from './matrix.ts';
import type { CMat } from './matrix.ts';
import type { Complex } from './complex.ts';

/**
 * The distance bound of the second family: every positive unital idempotent E on M_{n−1} satisfies
 * ‖Ψ_n − E‖ ≥ ‖Ψ_n − E‖_sa ≥ 1/64 for n ≥ 256. A THEOREM (node s-simplex; Lean `side_simplex`), not a
 * computation.
 */
export const SIMPLEX_FAMILY_DISTANCE_BOUND = 1 / 64;

/** The smallest n for which the simplex-family theorem is stated (node s-simplex, Lean `side_simplex`). */
export const SIMPLEX_FAMILY_MIN_N = 256;

/** The simplex channel Ψ_n on M_{n−1} in structured form. */
export type SimplexFamily = {
  n: number;
  m: number;
  /** u_i as m-vectors in the Helmert orthonormal basis of (1,…,1)^⊥. */
  u: Float64Array[];
  A: (t: Complex[]) => CMat;
  B: (x: CMat) => Complex[];
  apply: (x: CMat) => CMat;
  /** (Ψ_n² − Ψ_n)(X) = A((D − I)B(X)). */
  applyDefect: (x: CMat) => CMat;
  /** The n×n real matrix D = BA: m/n on the diagonal, 1/(mn) off it. */
  D: number[][];
};

/** Builds the simplex channel for n ≥ 3 (any n; the 1/64 theorem needs n ≥ 256). */
export function simplexFamily(n: number): SimplexFamily {
  const m = n - 1;
  // Helmert basis h_k (k = 1..m) of (1,…,1)^⊥: k ones, then −k, then zeros, normalised.
  const u: Float64Array[] = Array.from({ length: n }, () => new Float64Array(m));
  for (let k = 1; k <= m; k++) {
    const norm = Math.sqrt(k * (k + 1));
    for (let i = 0; i < n; i++) {
      const hk = i < k ? 1 / norm : i === k ? -k / norm : 0;
      u[i][k - 1] = Math.sqrt(n / m) * hk;
    }
  }
  const A = (t: Complex[]): CMat => {
    const x = zeros(m);
    for (let i = 0; i < n; i++) {
      const c = { re: (m / n) * t[i].re, im: (m / n) * t[i].im };
      const ui = u[i];
      for (let a = 0; a < m; a++) for (let b = 0; b < m; b++) {
        const w = ui[a] * ui[b];
        x.re[a * m + b] += c.re * w;
        x.im[a * m + b] += c.im * w;
      }
    }
    return x;
  };
  const B = (x: CMat): Complex[] => u.map((ui) => {
    let re = 0, im = 0;
    for (let a = 0; a < m; a++) for (let b = 0; b < m; b++) {
      const w = ui[a] * ui[b];
      re += w * x.re[a * m + b];
      im += w * x.im[a * m + b];
    }
    return { re, im };
  });
  const D = Array.from({ length: n }, (_, i) => Array.from({ length: n }, (_, j) => (i === j ? m / n : 1 / (m * n))));
  const apply = (x: CMat) => A(B(x));
  const applyDefect = (x: CMat) => {
    const b = B(x);
    const t = D.map((row, i) => {
      let re = -b[i].re, im = -b[i].im;
      row.forEach((d, j) => { re += d * b[j].re; im += d * b[j].im; });
      return { re, im };
    });
    return A(t);
  };
  return { n, m, u, A, B, apply, applyDefect, D };
}

/**
 * ‖I − D‖ on ℓ∞^n, which is exactly 2/n (largest absolute row sum: 1/n + (n−1)/(mn)); node s-simplex
 * step ⟨2⟩2 shows it is also the completely bounded norm, so the cb defect of Ψ_n is at most 2/n.
 * This is the classical (commutative) part of the defect, not ‖Ψ_n² − Ψ_n‖ itself.
 */
export function simplexClassicalDefect(f: SimplexFamily): number {
  return Math.max(...f.D.map((row, i) => row.reduce((s, d, j) => s + Math.abs((i === j ? 1 : 0) - d), 0)));
}
