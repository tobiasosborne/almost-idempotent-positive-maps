/**
 * One qubit: Pauli matrices, the Bloch parametrisation of hermitian 2×2 matrices, Pauli strings.
 */
import { add, fromRows, identity, kron, scale, traceProduct } from './matrix.ts';
import type { CMat } from './matrix.ts';
import type { Complex } from './complex.ts';

/** The 2×2 identity. */
export const I2: CMat = identity(2);
/** Pauli X = [[0,1],[1,0]]. */
export const PX: CMat = fromRows([[0, 1], [1, 0]]);
/** Pauli Y = [[0,−i],[i,0]]. */
export const PY: CMat = fromRows([[0, { re: 0, im: -1 }], [{ re: 0, im: 1 }, 0]]);
/** Pauli Z = [[1,0],[0,−1]]. */
export const PZ: CMat = fromRows([[1, 0], [0, -1]]);
/** The three Paulis (X, Y, Z) in order. */
export const PAULIS: readonly CMat[] = [PX, PY, PZ];

/** The hermitian matrix a0·1 + x·X + y·Y + z·Z. */
export function fromBloch(a0: number, x: number, y: number, z: number): CMat {
  return add(add(scale(a0, I2), scale(x, PX)), add(scale(y, PY), scale(z, PZ)));
}

/**
 * The coordinates [a0, x, y, z] of a hermitian 2×2 matrix h = a0·1 + x·X + y·Y + z·Z,
 * a0 = Tr(h)/2 and x = Tr(hX)/2 etc. Throws if h is not hermitian to 1e-12.
 */
export function toBloch(h: CMat): [number, number, number, number] {
  const c = blochCoefficients(h);
  for (const z of c) if (Math.abs(z.im) > 1e-12) throw new Error('toBloch: matrix is not hermitian');
  return [c[0].re, c[1].re, c[2].re, c[3].re];
}

/** The complex coordinates [a0, a1, a2, a3] of any 2×2 matrix in the basis 1, X, Y, Z. */
export function blochCoefficients(m: CMat): [Complex, Complex, Complex, Complex] {
  const f = (p: CMat): Complex => {
    const t = traceProduct(m, p);
    return { re: t.re / 2, im: t.im / 2 };
  };
  return [f(I2), f(PX), f(PY), f(PZ)];
}

/**
 * The Pauli string on several qubits named by a word in I, X, Y, Z, for example 'ZXI' = Z⊗X⊗I.
 * The first letter is the first (most significant) tensor factor.
 */
export function pauliString(word: string): CMat {
  const table: Record<string, CMat> = { I: I2, X: PX, Y: PY, Z: PZ };
  let m: CMat = identity(1);
  for (const ch of word) {
    const p = table[ch];
    if (!p) throw new Error(`pauliString: unknown letter ${ch}`);
    m = kron(m, p);
  }
  return m;
}
