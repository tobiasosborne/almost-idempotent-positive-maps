/**
 * The model behind section 1, computed by the engine and nothing else: the qubit map Φ that
 * multiplies the Bloch vector by (1, 1, δ) (design/PLAN.md section 4), applied once and twice, its
 * defect η, the spectral idempotent P, and the numbers the readout line prints.
 */
import {
  N1_CONST, N1_P_DISTANCE, N1_THRESHOLD,
  blochMapNorm, blochMatrixOf, defectNormUnitalQubit, isCompletelyPositive, jordan, jordanIdentityDefect, mapNormRankOneQubit,
  mat3Mul, mat3Sub, rangeBasis, rangeResidual, spectralIdempotentIteration, unitalQubitMap,
  workedExampleT, WORKED_DELTA,
} from '../engine/index.ts';
import type { Mat3 } from '../engine/index.ts';

export { WORKED_DELTA, N1_THRESHOLD, N1_CONST, N1_P_DISTANCE };

export type Press = {
  /** δ for the family diag(1, 1, δ); NaN for a map given by its Bloch matrix alone. */
  delta: number;
  /** Completely positive, by the engine's Choi test (`isCompletelyPositive`). */
  cp: boolean;
  /** Bloch matrices of Φ and Φ². */
  T: Mat3;
  T2: Mat3;
  /** ‖Φ² − Φ‖, full induced norm (engine `defectNormUnitalQubit`). */
  eta: number;
  /** η ≤ 1/16: the first theorem applies. */
  inside: boolean;
  /**
   * Bloch matrix of the spectral idempotent P, or null where the iteration has no limit (δ = ½,
   * where η = ¼ and the dictionary's P is not defined).
   */
  TP: Mat3 | null;
  /** ‖Φ − P‖ (Φ − P has rank one on Bloch vectors, so the engine computes it exactly), or null. */
  distP: number | null;
  /** The theorem's bound on ‖Φ − P‖: 4η. */
  bound4: number;
  /** The theorem's bound on the Jordan error of the range: 485η. */
  bound485: number;
  /**
   * The true error of the range algebra of P: the largest of ‖P(a∘b) − a∘b‖ (closure under a∘b) and
   * the Jordan-identity defect, over pairs of an orthonormal basis of the range. Null without P.
   */
  rangeError: number | null;
};

/** Map a Bloch vector (x, y, z) by a 3×3 matrix. */
export function applyT(T: Mat3, v: [number, number, number]): [number, number, number] {
  return [0, 1, 2].map((i) => T[i][0] * v[0] + T[i][1] * v[1] + T[i][2] * v[2]) as [number, number, number];
}

const cache = new Map<string, Press>();

/** Everything section 1 prints about Φ at this δ, from the engine. Memoised by δ. */
export function press(delta: number): Press {
  return qubitModel(workedExampleT(delta), delta);
}

/**
 * Everything section 1 prints about the unital qubit map with Bloch matrix T, from the engine.
 * The defect and ‖Φ − P‖ use the engine's exact closed form, which needs T² − T (and T − P) of rank
 * at most one; for other T they are NaN and null, and nothing claims a value.
 */
export function qubitModel(T: Mat3, delta = NaN): Press {
  const key = JSON.stringify(T) + '|' + delta;
  const hit = cache.get(key);
  if (hit) return hit;
  const T2 = mat3Mul(T, T);
  let eta = NaN;
  // For a unital qubit map, a difference of two such maps acts on Bloch vectors only, and its norm
  // over all matrices equals its norm over hermitian ones (engine `blochMapNorm`): the readout need
  // not say which norm it prints.
  try { eta = defectNormUnitalQubit(T); } catch { eta = blochMapNorm(mat3Sub(T2, T)); }
  const phi = unitalQubitMap(T);
  const cp = isCompletelyPositive(phi);
  const snap = spectralIdempotentIteration(phi);
  let TP: Mat3 | null = null, distP: number | null = null, rangeError: number | null = null;
  // The engine's iteration can report convergence while diverging (the transpose: an eigenvalue −1
  // grows to 1e193 and the relative stopping test passes). P is accepted only under the dictionary's
  // condition η < 1/4, with a finite limit that is idempotent on Bloch vectors.
  const cand = snap.converged ? blochMatrixOf(snap.P) : null;
  const idem = (M: Mat3) => M.every((r) => r.every(Number.isFinite)) &&
    mat3Sub(mat3Mul(M, M), M).every((r) => r.every((x) => Math.abs(x) < 1e-9));
  if (cand && eta < 0.25 && idem(cand)) {
    TP = cand;
    const D = mat3Sub(T, TP);
    try {
      distP = D.every((r) => r.every((x) => Math.abs(x) < 1e-15)) ? 0 : mapNormRankOneQubit(D);
    } catch { distP = blochMapNorm(D); }
    const basis = rangeBasis(snap.P);
    let e = 0;
    for (const a of basis) for (const b of basis) {
      e = Math.max(e, rangeResidual(snap.P, jordan(a, b)), jordanIdentityDefect(snap.P, a, b));
    }
    rangeError = e;
  }
  const out: Press = {
    delta, cp, T, T2, eta, inside: eta <= N1_THRESHOLD, TP, distP,
    bound4: N1_P_DISTANCE * eta, bound485: N1_CONST * eta, rangeError,
  };
  if (cache.size > 2000) cache.clear();
  cache.set(key, out);
  return out;
}

/**
 * The two values of δ where η = δ(1 − δ) equals the threshold 1/16: the theorem applies for δ at
 * most the first or at least the second. Solved from the closed form the engine proves
 * (`defectNormUnitalQubit` of diag(1, 1, δ) is δ(1 − δ)), then moved by single rounding steps until
 * the engine's own η is at most 1/16 there, so that these δ are inside the range in floating point
 * too. The tests check both against the engine.
 */
export function thresholdDeltas(): [number, number] {
  const s = Math.sqrt(1 - 4 * N1_THRESHOLD);
  let lo = (1 - s) / 2, hi = (1 + s) / 2;
  const eta = (d: number) => defectNormUnitalQubit(workedExampleT(d));
  for (let k = 0; k < 64 && eta(lo) > N1_THRESHOLD; k++) lo -= Number.EPSILON * lo;
  for (let k = 0; k < 64 && eta(hi) > N1_THRESHOLD; k++) hi += Number.EPSILON * hi;
  return [lo, hi];
}

/** The stretch factors the magnified views may use: 1, 2, 5, 10, 20, … */
export const STRETCHES = [1, 2, 5, 10, 20, 50, 100, 200, 500];

/**
 * The stretch for a magnified view: the largest allowed K with K·δ ≤ fill, so that Φ's image,
 * of half-height δ, fills at most the fraction `fill` of the window's half-height.
 */
export function chooseStretch(delta: number, fill = 0.8): number {
  let K = 1;
  for (const k of STRETCHES) if (k * delta <= fill) K = k;
  return K;
}
