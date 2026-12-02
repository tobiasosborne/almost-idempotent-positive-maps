/**
 * The model behind section 2, "The exact projection nearby", computed by the engine: a unital qubit
 * map Φ given by the eigenvalues and eigenvectors of its Bloch matrix, its defect η, the spectral
 * idempotent P computed both ways the engine offers (the iteration x ↦ 3x² − 2x³, every iterate kept,
 * and the dictionary's binomial series), the distance ‖Φ − P‖ on hermitian inputs, and whether Φ and
 * P are positive.
 *
 * Every preset keeps the y axis apart: its Bloch matrix T has T e_y = λ₂ e_y and leaves the x–z plane
 * invariant, so the side view (x across, z up) of the image of the ball is the image of the unit disc
 * under the 2×2 block of T on (x, z). The figures rely on this; `blochFromEigen` checks it.
 */
import {
  N1_P_DISTANCE, N1_THRESHOLD,
  blochMatrixOf, isPositiveUnitalQubit, mat3Mul, mat3Norm, mat3Sub, spectralIdempotentIteration,
  spectralIdempotentSeries, unitalQubitMap,
} from '../engine/index.ts';
import type { Mat3 } from '../engine/index.ts';

export { N1_P_DISTANCE, N1_THRESHOLD };

/**
 * The norm ‖L‖ of a qubit map L that kills 1 and acts on Bloch vectors by the real 3×3 matrix M
 * (L(a₀1 + a·σ) = (Ma)·σ, a ∈ ℂ³), in the full induced norm and in the norm over hermitian inputs:
 * both equal the largest singular value s of M. The engine proves this only for rank one
 * (`mapNormRankOneQubit`); here is the general case.
 *
 * ‖L‖_sa = s. A hermitian X = a₀1 + a·σ (a real) has eigenvalues a₀ ± |a|, so ‖X‖ = |a₀| + |a|, and
 * ‖L(X)‖ = |Ma|. Hence ‖L(X)‖ ≤ s|a| ≤ s‖X‖, with equality at a₀ = 0 and a a top right singular
 * vector.
 * ‖L‖ ≤ s. Write M = U D Vᵀ with U, V orthogonal and D = diag(d₁, d₂, d₃), 0 ≤ dᵢ ≤ s. Every
 * orthogonal Q is the Bloch matrix of a unital map Ψ_Q that is an isometry for the operator norm on
 * all complex 2×2 matrices (rotations: X ↦ WXW* for a unitary W; −1 = transpose ∘ conjugation by Y).
 * D/s lies in the cube [−1, 1]³, the convex hull of the sign matrices diag(±1, ±1, ±1), which are
 * orthogonal. The traceless part τ(X) = X − Tr(X)/2·1 = (X − Y Xᵀ Y)/2 (Cayley–Hamilton: X + adj X =
 * Tr X·1, and adj X = Y Xᵀ Y for 2×2 X) has ‖τ(X)‖ ≤ ‖X‖. Now L = Ψ_U ∘ τ ∘ (Σ pₖ s Ψ_{Dₖ}) ∘ Ψ_{Vᵀ},
 * so ‖L(X)‖ ≤ s‖X‖. With ‖L‖_sa ≤ ‖L‖, both norms are s.
 */
export function blochMapNorm(M: Mat3): number {
  return mat3Norm(M);
}

/** A 3×3 inverse by cofactors; throws on a singular matrix. */
export function mat3Inv(A: Mat3): Mat3 {
  const [[a, b, c], [d, e, f], [g, h, i]] = A;
  const C = [
    [e * i - f * h, -(d * i - f * g), d * h - e * g],
    [-(b * i - c * h), a * i - c * g, -(a * h - b * g)],
    [b * f - c * e, -(a * f - c * d), a * e - b * d],
  ];
  const det = a * C[0][0] + b * C[0][1] + c * C[0][2];
  if (Math.abs(det) < 1e-12) throw new Error('mat3Inv: singular');
  return [0, 1, 2].map((r) => [0, 1, 2].map((s) => C[s][r] / det));
}

/** T = V diag(λ) V⁻¹: the Bloch matrix with eigenvector V[:, k] for eigenvalue λₖ. */
export function blochFromEigen(V: Mat3, lambdas: [number, number, number]): Mat3 {
  const VL = V.map((row) => row.map((x, k) => x * lambdas[k]));
  const T = mat3Mul(VL, mat3Inv(V));
  if (Math.abs(T[0][1]) + Math.abs(T[1][0]) + Math.abs(T[1][2]) + Math.abs(T[2][1]) > 1e-12) {
    throw new Error('blochFromEigen: the y axis must stay apart');
  }
  return T;
}

/** A preset: eigenvectors (columns of V; the middle one is e_y) and default eigenvalues. */
export type ExactPreset = { key: string; V: Mat3; lambdas: [number, number, number] };

const I3: Mat3 = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];

/** Rotation by angle a in the x–z plane: the eigenvectors of the tilted preset. */
function tilt(a: number): Mat3 {
  return [[Math.cos(a), 0, -Math.sin(a)], [0, 1, 0], [Math.sin(a), 0, Math.cos(a)]];
}

/**
 * The presets of the sheet. Every Φ is positive (checked by the tests, engine
 * `isPositiveUnitalQubit`):
 * - worked: the worked example diag(1, 1, 0.06);
 * - plane: diag(0.96, 0.05, 0.94), three eigenvalues off 0 and 1; P = diag(1, 0, 1), symmetrisation;
 * - line: diag(0.04, 0.03, 0.95); P = diag(0, 0, 1), complete dephasing;
 * - tilted: eigenvalues 0.95, 0.96, 0.06 on axes turned 35° in the x–z plane (T symmetric, not
 *   diagonal); P is the orthogonal projection onto a tilted plane;
 * - oblique: eigenvalues 0.94, 0.97, 0.02 on eigenvectors x, y and (0.36, 0, 1), not orthogonal. Φ is
 *   positive with η ≤ 1/16, and P is an oblique projection of norm above 1: P is not positive;
 * - past: diag(1, 1, 0.2), η = 0.16, above 1/16;
 * - half: diag(1, 1, 0.5), η = 1/4, no P.
 */
export const EXACT_PRESETS: ExactPreset[] = [
  { key: 'worked', V: I3, lambdas: [1, 1, 0.06] },
  { key: 'plane', V: I3, lambdas: [0.96, 0.05, 0.94] },
  { key: 'line', V: I3, lambdas: [0.04, 0.03, 0.95] },
  { key: 'tilted', V: tilt((35 * Math.PI) / 180), lambdas: [0.95, 0.96, 0.06] },
  { key: 'oblique', V: [[1, 0, 0.36], [0, 1, 0], [0, 0, 1]], lambdas: [0.94, 0.97, 0.02] },
  { key: 'past', V: I3, lambdas: [1, 1, 0.2] },
  { key: 'half', V: I3, lambdas: [1, 1, 0.5] },
];

export function presetByKey(key: string): ExactPreset {
  return EXACT_PRESETS.find((p) => p.key === key) ?? EXACT_PRESETS[0];
}

export type ExactState = { preset: string; lambdas: [number, number, number] };

/** The state of a preset at its default eigenvalues. */
export function presetState(key: string): ExactState {
  const p = presetByKey(key);
  return { preset: p.key, lambdas: [...p.lambdas] as [number, number, number] };
}

/** The distance of x from the nearer of 0 and 1. */
export function snapDistance(x: number): number {
  return Math.min(Math.abs(x), Math.abs(1 - x));
}

/**
 * The orbit of a distance from {0, 1} under the snap: if x is at distance d from 0 or from 1, then
 * 3x² − 2x³ is at distance d²(3 − 2d) from the same point (p(d) = d²(3 − 2d) and p(1 − x) = 1 − p(x)).
 * Computed in this form there is no cancellation, so distances far below the double's resolution
 * near 1 stay exact to rounding.
 */
export function distanceOrbit(d: number, steps: number): number[] {
  const out = [d];
  for (let k = 0; k < steps; k++) { const x = out[out.length - 1]; out.push(x * x * (3 - 2 * x)); }
  return out;
}

export type ExactModel = {
  state: ExactState;
  T: Mat3;
  /** η = ‖Φ² − Φ‖ (full induced norm; `blochMapNorm`). */
  eta: number;
  /** Φ positive (engine `isPositiveUnitalQubit`). */
  phiPositive: boolean;
  /** Φ positive and η ≤ 1/16: the first theorem applies. */
  inside: boolean;
  /** The theorem's allowance 4η. */
  bound4: number;
  /** Bloch matrices of the iterates X₀ = Φ, X₁, … (engine `spectralIdempotentIteration`). */
  iterates: Mat3[];
  /** ‖Xₖ² − Xₖ‖ for each iterate: the defect of the k-th impression. */
  iterateDefects: number[];
  /** Eigenvalues of each iterate: pₖ(λ) by the spectral mapping theorem (λ the state's eigenvalues). */
  eigenRows: number[][];
  /** For each iterate, the largest distance of an eigenvalue from {0, 1}, by `distanceOrbit`. */
  worst: number[];
  converged: boolean;
  /** Bloch matrix of P (the limit of the iteration), or null if the iteration has no limit. */
  TP: Mat3 | null;
  /** The eigenvalues of P: 1 where λ > ½, 0 where λ < ½. */
  pLambdas: number[] | null;
  /** ‖Φ − P‖_sa = ‖Φ − P‖ (`blochMapNorm`), or null. */
  distP: number | null;
  /** P positive (engine `isPositiveUnitalQubit` on P's Bloch matrix), or null. */
  pPositive: boolean | null;
  /** ‖P_series − P_iteration‖ when the dictionary's series converged, else null. */
  seriesGap: number | null;
  seriesTerms: number | null;
};

const cache = new Map<string, ExactModel>();

/** Everything section 2 prints about this state, from the engine. Memoised. */
export function exact(state: ExactState): ExactModel {
  const id = `${state.preset}:${state.lambdas.join(',')}`;
  const hit = cache.get(id);
  if (hit) return hit;
  const pre = presetByKey(state.preset);
  const T = blochFromEigen(pre.V, state.lambdas);
  const eta = blochMapNorm(mat3Sub(mat3Mul(T, T), T));
  const phi = unitalQubitMap(T);
  const phiPositive = isPositiveUnitalQubit(T);
  const snap = spectralIdempotentIteration(phi);
  const iterates = snap.iterates.map(blochMatrixOf);
  const iterateDefects = iterates.map((X) => blochMapNorm(mat3Sub(mat3Mul(X, X), X)));
  const steps = iterates.length - 1;
  const orbits = state.lambdas.map((l) => distanceOrbit(snapDistance(l), steps));
  const eigenRows: number[][] = [];
  for (let k = 0; k <= steps; k++) {
    eigenRows.push(state.lambdas.map((l, i) => (l > 0.5 ? 1 - orbits[i][k] : l < 0.5 ? orbits[i][k] : 0.5)));
  }
  const worst = eigenRows.map((_, k) => Math.max(...orbits.map((o) => o[k])));
  let TP: Mat3 | null = null, distP: number | null = null, pPositive: boolean | null = null, pLambdas: number[] | null = null;
  let seriesGap: number | null = null, seriesTerms: number | null = null;
  if (snap.converged) {
    TP = blochMatrixOf(snap.P);
    distP = blochMapNorm(mat3Sub(T, TP));
    pPositive = isPositiveUnitalQubit(TP);
    pLambdas = state.lambdas.map((l) => (l > 0.5 ? 1 : 0));
    if (eta < 0.25) {
      const se = spectralIdempotentSeries(phi);
      if (se.converged) { seriesGap = blochMapNorm(mat3Sub(blochMatrixOf(se.P), TP)); seriesTerms = se.terms; }
    }
  }
  const out: ExactModel = {
    state, T, eta, phiPositive, inside: phiPositive && eta <= N1_THRESHOLD, bound4: N1_P_DISTANCE * eta,
    iterates, iterateDefects, eigenRows, worst, converged: snap.converged, TP, pLambdas, distP, pPositive,
    seriesGap, seriesTerms,
  };
  if (cache.size > 2000) cache.clear();
  cache.set(id, out);
  return out;
}
