/**
 * The spectral idempotent P of a map Φ whose eigenvalues lie near 0 and 1 (dictionary,
 * "Spectral idempotent P"; node n1-spectral; Lean `spectralIdempotent`).
 *
 * The dictionary defines P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^{-1/2}], the inverse square root by its
 * binomial series, valid when ‖Φ² − Φ‖ < 1/4. On an eigenvector with eigenvalue λ this acts by
 * ½[1 + (2λ−1)/|2λ−1|] (for real λ, since 1 − 4(λ − λ²) = (2λ − 1)²), i.e. by 1 if λ > ½ and 0 if
 * λ < ½. The iteration x ↦ 3x² − 2x³ has fixed points 0 and 1 with zero derivative there, so it
 * converges quadratically to the same projection; both are computed here and must agree.
 */
import { addSuperop, composeSuperop, identitySuperop, scaleSuperop, subSuperop, superopFrobenius } from './superop.ts';
import type { Superop } from './superop.ts';
import { cadd, cmul, cscale } from './complex.ts';
import type { Complex } from './complex.ts';

/** The polynomial 3x² − 2x³ applied to a map. */
export function snapStep(x: Superop): Superop {
  const x2 = composeSuperop(x, x);
  const x3 = composeSuperop(x2, x);
  return subSuperop(scaleSuperop(3, x2), scaleSuperop(2, x3));
}

/** Result of the iteration: the limit, every iterate (iterates[0] = Φ), and the residuals. */
export type SnapResult = {
  P: Superop;
  iterates: Superop[];
  /** Frobenius norm of the superoperator Xₖ² − Xₖ for each iterate: a convergence gauge, not ‖·‖. */
  idempotencyResiduals: number[];
  converged: boolean;
};

/**
 * The spectral idempotent by the iteration X₀ = Φ, Xₖ₊₁ = 3Xₖ² − 2Xₖ³. Stops when the Frobenius norm
 * of Xₖ² − Xₖ is below tol·(1 + ‖Xₖ‖_F) or after maxIter steps; `converged` reports which.
 */
export function spectralIdempotentIteration(phi: Superop, maxIter = 60, tol = 1e-14): SnapResult {
  const iterates: Superop[] = [phi];
  const idempotencyResiduals: number[] = [];
  let x = phi;
  for (let k = 0; ; k++) {
    const res = superopFrobenius(subSuperop(composeSuperop(x, x), x));
    idempotencyResiduals.push(res);
    // A diverging orbit overflows: then res and the norm of x are both infinite and `res <= tol·(1 + ‖x‖)`
    // would hold as ∞ <= ∞. Divergence is never convergence, so finiteness is tested first.
    if (!Number.isFinite(res)) return { P: x, iterates, idempotencyResiduals, converged: false };
    if (res <= tol * (1 + superopFrobenius(x))) return { P: x, iterates, idempotencyResiduals, converged: true };
    if (k >= maxIter) return { P: x, iterates, idempotencyResiduals, converged: false };
    x = snapStep(x);
    iterates.push(x);
  }
}

/**
 * The spectral idempotent by the dictionary's binomial series: X = 2Φ − I, D = 4(Φ − Φ²),
 * S = Σ_k c_k D^k with c_k = binom(2k, k)/4^k, P = (I + XS)/2. Sums until the Frobenius norm of a
 * term is below tol (or maxTerms). Converges when the spectral radius of D is below 1, in
 * particular when ‖Φ² − Φ‖ < 1/4 as the dictionary requires.
 */
export function spectralIdempotentSeries(phi: Superop, maxTerms = 400, tol = 1e-16): { P: Superop; terms: number; converged: boolean } {
  const n = phi.n;
  const I = identitySuperop(n);
  const X = subSuperop(scaleSuperop(2, phi), I);
  const D = scaleSuperop(4, subSuperop(phi, composeSuperop(phi, phi)));
  let S = I;
  let power = I;
  let ck = 1;
  let converged = false;
  let k = 1;
  for (; k <= maxTerms; k++) {
    ck *= (2 * k - 1) / (2 * k); // c_k = c_{k-1}·(2k−1)/(2k)
    power = composeSuperop(power, D);
    const term = scaleSuperop(ck, power);
    S = addSuperop(S, term);
    if (superopFrobenius(term) <= tol) { converged = true; break; }
  }
  const P = scaleSuperop(0.5, addSuperop(I, composeSuperop(X, S)));
  return { P, terms: k, converged };
}

/** The scalar map x ↦ 3x² − 2x³ on a complex number. */
export function snapScalar(z: Complex): Complex {
  const z2 = cmul(z, z);
  return cadd(cscale(3, z2), cscale(-2, cmul(z2, z)));
}

/**
 * The orbits of given eigenvalues of Φ under x ↦ 3x² − 2x³: row k holds the eigenvalues of the k-th
 * iterate. Correct by the spectral mapping theorem (the k-th iterate is a polynomial pₖ(Φ), whose
 * eigenvalues are pₖ(λ)). For the demo where eigenvalues snap onto 0 and 1.
 */
export function snapEigenvalues(lambdas: Complex[], steps: number): Complex[][] {
  const rows: Complex[][] = [lambdas];
  for (let k = 0; k < steps; k++) rows.push(rows[rows.length - 1].map(snapScalar));
  return rows;
}
