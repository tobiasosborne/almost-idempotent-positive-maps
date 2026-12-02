/**
 * The defect ‖Φ² − Φ‖ and norms of maps.
 *
 * Which norm. The dictionary ("Norms of maps", "Defect η") and the first theorem (Lean
 * `AlmostIdempotent.n1`, hypothesis `‖Φ(ΦX) − ΦX‖ ≤ η‖X‖` for all X) use ‖L‖ = sup ‖L(X)‖/‖X‖ over
 * ALL complex matrices X, with ‖·‖ the operator norm. ‖L‖_sa is the same supremum over hermitian X
 * only; for hermiticity-preserving L, ‖L‖_sa ≤ ‖L‖ ≤ 2‖L‖_sa.
 *
 * Computing ‖L‖ exactly for a general map is a non-convex maximisation; this module computes it
 * exactly only where a closed form is proved below, and otherwise returns functions named as lower
 * or upper bounds.
 */
import { applySuperop } from './superop.ts';
import type { Superop } from './superop.ts';
import { opNorm } from './eigen.ts';
import { fromRows } from './matrix.ts';
import type { CMat } from './matrix.ts';
import { mat3Mul, mat3Sub } from './qubitMaps.ts';
import type { Mat3 } from './qubitMaps.ts';
import { eigvalsh } from './eigen.ts';

/**
 * The map norm ‖L‖ (operator norm to operator norm, all complex inputs) of the qubit map L that kills
 * 1 and acts on Bloch vectors by the real 3×3 matrix M, provided M has rank at most one.
 * Throws if M has rank two or more (then no closed form is claimed here).
 *
 * Proof that the value |s| returned equals ‖L‖ and ‖L‖_sa. Write M = s·e fᵀ with e, f real unit
 * vectors and s = ‖M‖ (largest singular value). For any complex X with Bloch coefficients a ∈ ℂ³,
 * L(X) = s (f·a) (e·σ), and e·σ has eigenvalues ±1, so ‖L(X)‖ = |s| |f·a|. Now
 * f·a = Tr(X (f·σ))/2 and |Tr(XY)| ≤ ‖X‖ Tr|Y| for every complex X; Tr|f·σ| = 2, so |f·a| ≤ ‖X‖.
 * Equality holds at the hermitian X = f·σ, so ‖L‖ = ‖L‖_sa = |s|.
 */
export function mapNormRankOneQubit(M: Mat3): number {
  const m = fromRows(M);
  const sv = eigvalsh(fromRows(mat3Mul(M.map((r, i) => M.map((q) => q[i])), M))).map((x) => Math.sqrt(Math.max(0, x)));
  const top = sv[2];
  if (sv[1] > 1e-12 * Math.max(1, top)) throw new Error('mapNormRankOneQubit: Bloch matrix has rank ≥ 2; no closed form');
  return opNorm(m);
}

/**
 * The defect ‖Φ² − Φ‖ (full induced norm, as in the first theorem) of the unital qubit map with
 * Bloch matrix T, when T² − T has rank at most one (true for every diagonal preset in qubitMaps.ts
 * with at most one entry outside {0, 1}, e.g. the worked example diag(1, 1, δ), where it equals
 * δ(1 − δ), and the transpose diag(1, −1, 1), where T² − T = diag(0, 2, 0) and it equals 2).
 * Proof: Φ² − Φ kills 1 and acts on Bloch vectors by T² − T; apply mapNormRankOneQubit.
 * Throws otherwise.
 */
export function defectNormUnitalQubit(T: Mat3): number {
  return mapNormRankOneQubit(mat3Sub(mat3Mul(T, T), T));
}

/**
 * A lower bound on ‖L‖ (full induced norm): the largest ratio ‖L(X)‖/‖X‖ over the given witnesses X.
 * Every witness gives a valid lower bound, so the result is never above the true norm.
 */
export function mapNormLowerBound(l: Superop, witnesses: CMat[]): { value: number; argmax: number } {
  let value = 0, argmax = -1;
  witnesses.forEach((x, k) => {
    const nx = opNorm(x);
    if (nx === 0) return;
    const r = opNorm(applySuperop(l, x)) / nx;
    if (r > value) { value = r; argmax = k; }
  });
  return { value, argmax };
}

/**
 * An upper bound on ‖L‖ (full induced norm): √n · σ_max(S), where S is the superoperator matrix.
 * Proof: vec is an isometry from the Frobenius norm, so ‖L(X)‖ ≤ ‖L(X)‖_F ≤ σ_max ‖X‖_F ≤ σ_max √n ‖X‖.
 * Costs one hermitian eigenproblem of size n²; use for n ≤ 8.
 */
export function mapNormUpperBound(l: Superop): number {
  return Math.sqrt(l.n) * opNorm(l.mat);
}
