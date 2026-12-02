/**
 * Spin factors and the spin-factor counterexample family of the side result (node s-spin; Lean
 * `AlmostIdempotent.side_spin`).
 */
import { add, adjoint, identity, mul, scale, traceProduct, zeros } from './matrix.ts';
import type { CMat } from './matrix.ts';
import { pauliString } from './qubit.ts';
import { eigh, opNorm } from './eigen.ts';
import type { Complex } from './complex.ts';
import type { Rng } from './random.ts';
import { gaussian } from './random.ts';

/** An element (a, v) of the spin factor S_m = ℝ ⊕ ℝ^m (dictionary, "Spin factor S_m"). */
export type SpinElement = { a: number; v: number[] };

/** The spin-factor product (a, v)∘(b, w) = (ab + ⟨v, w⟩, a w + b v). */
export function spinProduct(x: SpinElement, y: SpinElement): SpinElement {
  let dot = 0;
  for (let i = 0; i < x.v.length; i++) dot += x.v[i] * y.v[i];
  return { a: x.a * y.a + dot, v: x.v.map((vi, i) => x.a * y.v[i] + y.a * vi) };
}

/** The spin-factor norm ‖(a, v)‖ = |a| + |v| (Euclidean |v|), as in the dictionary. */
export function spinNorm(x: SpinElement): number {
  return Math.abs(x.a) + Math.hypot(...x.v);
}

/** Whether (a, v) lies in the positive cone a ≥ |v| (to tolerance tol). */
export function inSpinCone(x: SpinElement, tol = 0): boolean {
  return x.a + tol >= Math.hypot(...x.v);
}

/** The unit (1, 0) of S_m. */
export function spinUnit(m: number): SpinElement {
  return { a: 1, v: new Array(m).fill(0) };
}

/**
 * The 2k anticommuting hermitian unitaries on (ℂ²)^{⊗k} of node s-spin, step ⟨2⟩1:
 * G_{2j−1} = Z^{⊗(j−1)}⊗X⊗I^{⊗(k−j)}, G_{2j} = Z^{⊗(j−1)}⊗Y⊗I^{⊗(k−j)}, j = 1..k (array index 2j−2, 2j−1).
 */
export function cliffordGenerators(k: number): CMat[] {
  const g: CMat[] = [];
  for (let j = 1; j <= k; j++)
    for (const mid of ['X', 'Y']) g.push(pauliString('Z'.repeat(j - 1) + mid + 'I'.repeat(k - j)));
  return g;
}

/**
 * The faithful representation (a, v) ↦ a·1 + Σ v_i G_i of S_{2k} on dimension 2^k. It is an exact
 * Jordan embedding and isometric for the spin norm (eigenvalues a ± |v|).
 */
export function spinRepresentation(k: number): (x: SpinElement) => CMat {
  const g = cliffordGenerators(k);
  const N = 2 ** k;
  return (x) => {
    let m = scale(x.a, identity(N));
    x.v.forEach((vi, i) => { if (vi !== 0) m = add(m, scale(vi, g[i])); });
    return m;
  };
}

/**
 * The distance bound of the side result for this family: every positive unital idempotent E on M_n
 * satisfies ‖Φ_m − E‖ ≥ ‖Φ_m − E‖_sa ≥ 1/3. This is a THEOREM (node s-spin, statement; Lean
 * `AlmostIdempotent.side_spin`), not something the engine computes: no finite computation ranges
 * over all positive idempotents.
 */
export const SPIN_FAMILY_DISTANCE_BOUND = 1 / 3;

/** The family member Φ_m on M_n, m = 2k, n = 2^k − 1, in structured (not superoperator) form. */
export type SpinFamily = {
  k: number;
  m: number;
  n: number;
  /** c = 1 − 1/n, the Gram constant τ(B_iB_j) = c δ_ij. */
  c: number;
  /** The compressed generators B_i = p G_i|_{H_m}, as n×n matrices. */
  B: CMat[];
  /** τ(X) = Tr(X)/n. */
  tau: (x: CMat) => Complex;
  /** Φ_m(X) = τ(X)·1 + Σ_i τ(X B_i) B_i (complex-linear extension of D∘U). */
  apply: (x: CMat) => CMat;
  /** (Φ_m² − Φ_m)(X) = −(1/n) Σ_i τ(X B_i) B_i (derived in the doc of spinFamily; tested against apply). */
  applyDefect: (x: CMat) => CMat;
  /** The spectral idempotent P(X) = τ(X)·1 + (1/c) Σ_i τ(X B_i) B_i (node s-spin, step ⟨2⟩1). */
  applyP: (x: CMat) => CMat;
  /** The real coefficient vector-builder B(v) = Σ v_i B_i, for complex v. */
  Bof: (w: Complex[]) => CMat;
};

/**
 * The spin-family member of node s-spin for k ≥ 1 (the theorem needs k ≥ 4), m = 2k, n = 2^k − 1.
 * H_m = ξ^⊥ with ξ = (1,0)^{⊗k} = the first standard basis vector, so B_i is G_i with its first row
 * and column deleted. With D(a, v) = a·1 + B(v) and U(h) = (τh, (τ(hB_i))_i) (node step ⟨1⟩2),
 * Φ_m = DU. Since τB_i = 0 and τ(B_iB_j) = c δ_ij, UD(a, v) = (a, c v), so
 * Φ_m² − Φ_m = D(UD − I)U sends X to (c − 1) Σ_i τ(XB_i) B_i = −(1/n) B(w(X)).
 * Cost: the 2^k×2^k Pauli strings and n×n matrices; k = 6 (n = 63) is a few milliseconds per
 * application. The explicit n²×n² superoperator is NOT needed and is infeasible at k = 6.
 */
export function spinFamily(k: number): SpinFamily {
  const m = 2 * k, N = 2 ** k, n = N - 1;
  const B = cliffordGenerators(k).map((g) => {
    const b = zeros(n);
    for (let i = 0; i < n; i++)
      for (let j = 0; j < n; j++) {
        b.re[i * n + j] = g.re[(i + 1) * N + (j + 1)];
        b.im[i * n + j] = g.im[(i + 1) * N + (j + 1)];
      }
    return b;
  });
  const c = 1 - 1 / n;
  const tau = (x: CMat): Complex => {
    let re = 0, im = 0;
    for (let i = 0; i < n; i++) { re += x.re[i * n + i]; im += x.im[i * n + i]; }
    return { re: re / n, im: im / n };
  };
  const coeffs = (x: CMat): Complex[] => B.map((b) => { const t = traceProduct(x, b); return { re: t.re / n, im: t.im / n }; });
  const Bof = (w: Complex[]): CMat => {
    let s = zeros(n);
    w.forEach((wi, i) => { s = add(s, scale(wi, B[i])); });
    return s;
  };
  const apply = (x: CMat) => add(scale(tau(x), identity(n)), Bof(coeffs(x)));
  const applyDefect = (x: CMat) => scale(-1 / n, Bof(coeffs(x)));
  const applyP = (x: CMat) => add(scale(tau(x), identity(n)), scale(1 / c, Bof(coeffs(x))));
  return { k, m, n, c, B, tau, apply, applyDefect, applyP, Bof };
}

/**
 * The self-adjoint defect ‖Φ_m² − Φ_m‖_sa of the family member, EXACTLY: (n − 1)/n².
 *
 * Proof. For hermitian X, (Φ_m² − Φ_m)(X) = −(1/n) B(v) with v_i = τ(XB_i) real.
 * (i) ‖B(u)‖ = 1 for every real unit u: ≤ 1 is node s-spin step ⟨2⟩1; for ≥, G(u) = Σ u_iG_i is a
 * symmetry with trace 0, so its +1 eigenspace has dimension 2^{k−1} ≥ 2 and meets the hyperplane
 * H_m, where B(u) acts as 1. Hence ‖B(v)‖ = |v|.
 * (ii) sup over hermitian contractions X of |v(X)| = sup_{|u|=1} sup_X τ(X B(u)) = sup_u τ|B(u)|.
 * B(u) is the compression of G(u) (eigenvalues ±1, each 2^{k−1} times) to a hyperplane; by Cauchy
 * interlacing it has 2^{k−1} − 1 eigenvalues 1, 2^{k−1} − 1 eigenvalues −1 and one more, which is 0
 * because Tr B(u) = 0 (node step ⟨2⟩2). So τ|B(u)| = (n − 1)/n for every u.
 * Together: ‖Φ_m² − Φ_m‖_sa = (1/n)(n − 1)/n, attained at X = sign(B(u)).
 * The node proves only the upper bounds 1/n (self-adjoint) and 2/n (full); this value is below both.
 */
export function spinFamilyDefectSa(k: number): number {
  const n = 2 ** k - 1;
  return (n - 1) / (n * n);
}

/** The defect upper bound proved in node s-spin and stated in Lean `side_spin`: ‖Φ_m² − Φ_m‖ ≤ 2/n. */
export function spinFamilyDefectBound(k: number): number {
  return 2 / (2 ** k - 1);
}

/** X = sign(B(e_1)) (computed by diagonalisation): the hermitian contraction attaining the sa defect. */
export function spinFamilySaWitness(f: SpinFamily): CMat {
  const { values, vectors } = eigh(f.B[0]);
  const s = values.map((x) => (x > 1e-9 ? 1 : x < -1e-9 ? -1 : 0));
  const D = zeros(f.n);
  s.forEach((x, i) => { D.re[i * f.n + i] = x; });
  return mul(mul(vectors, D), adjoint(vectors));
}

/**
 * A partial isometry X with τ(XY) = τ|Y| (so ‖X‖ ≤ 1): X = Σ_{σ_k > 0} v_k u_k† from the singular
 * vectors of Y.
 */
function polarDual(y: CMat): CMat {
  const n = y.rows;
  const { values, vectors: V } = eigh(mul(adjoint(y), y));
  let x = zeros(n);
  const top = Math.max(...values, 0);
  values.forEach((lam, k) => {
    if (lam <= 1e-24 * Math.max(1, top)) return;
    const sigma = Math.sqrt(lam);
    const v: CMat = { rows: n, cols: 1, re: Float64Array.from({ length: n }, (_, i) => V.re[i * n + k]), im: Float64Array.from({ length: n }, (_, i) => V.im[i * n + k]) };
    const u = scale(1 / sigma, mul(y, v));
    x = add(x, mul(v, adjoint(u)));
  });
  return x;
}

/**
 * A LOWER BOUND on the full defect ‖Φ_m² − Φ_m‖ (all complex inputs), by alternating maximisation
 * from random complex starts: X ↦ w = (τ(XB_i)) ↦ top singular pair (φ, ψ) of B(w) ↦
 * β = (φ†B_iψ) ↦ X = polar dual of B(β). Every value reported is ‖(Φ_m² − Φ_m)(X)‖ at an explicit
 * contraction X, so it never exceeds the true norm. It starts from the self-adjoint witness, so it is
 * at least spinFamilyDefectSa(k). The true full norm lies in [this, 2·spinFamilyDefectSa(k)]
 * (dictionary: ‖L‖ ≤ 2‖L‖_sa for hermiticity-preserving L).
 */
export function spinFamilyDefectLowerBound(f: SpinFamily, r: Rng, starts = 4, iters = 30): number {
  const n = f.n;
  const value = (x: CMat) => opNorm(f.applyDefect(x)) / Math.max(opNorm(x), 1e-300);
  let best = value(spinFamilySaWitness(f));
  for (let s = 0; s < starts; s++) {
    const x0 = zeros(n);
    for (let i = 0; i < x0.re.length; i++) { x0.re[i] = gaussian(r); x0.im[i] = gaussian(r); }
    let x = scale(1 / opNorm(x0), x0);
    for (let t = 0; t < iters; t++) {
      best = Math.max(best, value(x));
      const y = f.applyDefect(x);
      const { values, vectors: V } = eigh(mul(adjoint(y), y));
      const k = values.length - 1;
      const sigma = Math.sqrt(Math.max(values[k], 0));
      if (sigma === 0) break;
      const psi: CMat = { rows: n, cols: 1, re: Float64Array.from({ length: n }, (_, i) => V.re[i * n + k]), im: Float64Array.from({ length: n }, (_, i) => V.im[i * n + k]) };
      const phi = scale(1 / sigma, mul(y, psi));
      const beta = f.B.map((b) => { const z = mul(adjoint(phi), mul(b, psi)); return { re: z.re[0], im: z.im[0] }; });
      x = polarDual(f.Bof(beta));
    }
    best = Math.max(best, value(x));
  }
  return best;
}
