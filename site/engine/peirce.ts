/**
 * The Peirce decomposition of a hermitian matrix with respect to a projection p (dictionary,
 * "Peirce spaces": J_i(p) = {x : p∘x = i x}, i ∈ {0, ½, 1}). With q = 1 − p:
 * a₁ = p a p, a_½ = p a q + q a p, a₀ = q a q.
 */
import { add, identity, jordan, mul, scale, sub } from './matrix.ts';
import type { CMat } from './matrix.ts';
import { opNorm } from './eigen.ts';

/** The three Peirce components of a with respect to the projection p. */
export type Peirce = { one: CMat; half: CMat; zero: CMat };

/** Peirce components of a with respect to the projection p (p hermitian, p² = p; not checked). */
export function peirce(p: CMat, a: CMat): Peirce {
  const q = sub(identity(p.rows), p);
  return {
    one: mul(mul(p, a), p),
    half: add(mul(mul(p, a), q), mul(mul(q, a), p)),
    zero: mul(mul(q, a), q),
  };
}

/** The projection onto the span of the given orthonormal column vectors (each an n×1 CMat). */
export function projectionOnto(cols: CMat[]): CMat {
  const n = cols[0].rows;
  let p: CMat = scale(0, identity(n));
  for (const v of cols) {
    const vt: CMat = { rows: 1, cols: n, re: v.re.slice(), im: v.im.map((x) => -x) };
    p = add(p, mul(v, vt));
  }
  return p;
}

/**
 * Residuals (operator norms) of the Peirce rules for a with respect to p: the components sum to a,
 * p∘a_i = i·a_i for i = 1, ½, 0, and a₁∘a₀ = 0 (the 1- and 0-spaces multiply to zero).
 * All entries are zero up to rounding when p is a projection.
 */
export function peirceResiduals(p: CMat, a: CMat): { sum: number; one: number; half: number; zero: number; oneTimesZero: number } {
  const c = peirce(p, a);
  return {
    sum: opNorm(sub(add(add(c.one, c.half), c.zero), a)),
    one: opNorm(sub(jordan(p, c.one), c.one)),
    half: opNorm(sub(jordan(p, c.half), scale(0.5, c.half))),
    zero: opNorm(jordan(p, c.zero)),
    oneTimesZero: opNorm(jordan(c.one, c.zero)),
  };
}
