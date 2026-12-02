/**
 * The range algebra (R, •): R = P(B(H)_sa) and a • b = P(a∘b) (dictionary, "Range algebra";
 * the first theorem, Lean `AlmostIdempotent.n1`, `rangeMul`). Norms are operator norms, which on R
 * equal the order-unit norm (node n1-spectral, step ⟨1⟩5).
 */
import { applySuperop } from './superop.ts';
import type { Superop } from './superop.ts';
import { adjoint, add, jordan, scale, sub, traceProduct, zeros } from './matrix.ts';
import type { CMat } from './matrix.ts';
import { opNorm } from './eigen.ts';

/** a • b = P(a∘b). */
export function rangeProduct(P: Superop, a: CMat, b: CMat): CMat {
  return applySuperop(P, jordan(a, b));
}

/**
 * The Jordan-identity defect ‖(x²•y)•x − x²•(y•x)‖ with x² = x•x, in the form of the dictionary's
 * fourth axiom of an ε-JB-algebra (which bounds it by ε‖x‖³‖y‖). Operator norm.
 */
export function jordanIdentityDefect(P: Superop, x: CMat, y: CMat): number {
  const x2 = rangeProduct(P, x, x);
  const lhs = rangeProduct(P, rangeProduct(P, x2, y), x);
  const rhs = rangeProduct(P, x2, rangeProduct(P, y, x));
  return opNorm(sub(lhs, rhs));
}

/** The associator norm ‖(x•y)•z − x•(y•z)‖ (operator norm): how far • is from associative. */
export function associatorNorm(P: Superop, x: CMat, y: CMat, z: CMat): number {
  return opNorm(sub(rangeProduct(P, rangeProduct(P, x, y), z), rangeProduct(P, x, rangeProduct(P, y, z))));
}

/** ‖P(a) − a‖: zero exactly when a lies in the range of P. */
export function rangeResidual(P: Superop, a: CMat): number {
  return opNorm(sub(applySuperop(P, a), a));
}

/**
 * An orthonormal real basis (Hilbert–Schmidt inner product Re Tr(a†b)) of R = P(B(H)_sa), obtained by
 * applying P to a hermitian basis of B(H)_sa and Gram–Schmidt with relative cut-off tol.
 */
export function rangeBasis(P: Superop, tol = 1e-10): CMat[] {
  const n = P.n;
  const basis: CMat[] = [];
  const herm: CMat[] = [];
  for (let i = 0; i < n; i++)
    for (let j = i; j < n; j++) {
      const e = zeros(n);
      if (i === j) e.re[i * n + i] = 1;
      else { e.re[i * n + j] = 1; e.re[j * n + i] = 1; }
      herm.push(e);
      if (i !== j) {
        const f = zeros(n);
        f.im[i * n + j] = -1; f.im[j * n + i] = 1;
        herm.push(f);
      }
    }
  const ip = (a: CMat, b: CMat) => traceProduct(adjoint(a), b).re;
  for (const h of herm) {
    let v = applySuperop(P, h);
    for (const b of basis) v = sub(v, scale(ip(b, v), b));
    const nv = Math.sqrt(Math.max(0, ip(v, v)));
    if (nv > tol) basis.push(scale(1 / nv, v));
  }
  return basis;
}

/** The orthogonal projection (Hilbert–Schmidt) of a onto the span of an orthonormal real basis. */
export function projectOntoSpan(basis: CMat[], a: CMat): CMat {
  let v = zeros(a.rows, a.cols);
  for (const b of basis) v = add(v, scale(traceProduct(adjoint(b), a).re, b));
  return v;
}
