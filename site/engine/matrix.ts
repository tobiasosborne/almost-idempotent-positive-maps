/**
 * Small dense complex matrices, stored row-major as two Float64Arrays (real and imaginary parts).
 * Every function returns a new matrix; nothing is mutated in place unless the name says so.
 */
import type { Complex } from './complex.ts';

/** A rows×cols complex matrix; entry (i, j) is re[i*cols+j] + i·im[i*cols+j]. */
export type CMat = { rows: number; cols: number; re: Float64Array; im: Float64Array };

/** The rows×cols zero matrix. */
export function zeros(rows: number, cols = rows): CMat {
  return { rows, cols, re: new Float64Array(rows * cols), im: new Float64Array(rows * cols) };
}

/** The n×n identity matrix. */
export function identity(n: number): CMat {
  const m = zeros(n);
  for (let i = 0; i < n; i++) m.re[i * n + i] = 1;
  return m;
}

/** A matrix from nested rows; an entry is a real number or a Complex. */
export function fromRows(rows: (number | Complex)[][]): CMat {
  const r = rows.length;
  const c = r === 0 ? 0 : rows[0].length;
  const m = zeros(r, c);
  for (let i = 0; i < r; i++) {
    if (rows[i].length !== c) throw new Error('fromRows: ragged rows');
    for (let j = 0; j < c; j++) {
      const v = rows[i][j];
      if (typeof v === 'number') m.re[i * c + j] = v;
      else {
        m.re[i * c + j] = v.re;
        m.im[i * c + j] = v.im;
      }
    }
  }
  return m;
}

/** The diagonal matrix with the given real entries. */
export function diag(d: number[]): CMat {
  const n = d.length;
  const m = zeros(n);
  for (let i = 0; i < n; i++) m.re[i * n + i] = d[i];
  return m;
}

/** Entry (i, j) as a Complex. */
export function get(a: CMat, i: number, j: number): Complex {
  const k = i * a.cols + j;
  return { re: a.re[k], im: a.im[k] };
}

/** An independent copy of a. */
export function clone(a: CMat): CMat {
  return { rows: a.rows, cols: a.cols, re: a.re.slice(), im: a.im.slice() };
}

function sameShape(a: CMat, b: CMat, what: string): void {
  if (a.rows !== b.rows || a.cols !== b.cols) throw new Error(`${what}: shape mismatch`);
}

/** a + b. */
export function add(a: CMat, b: CMat): CMat {
  sameShape(a, b, 'add');
  const m = zeros(a.rows, a.cols);
  for (let k = 0; k < a.re.length; k++) {
    m.re[k] = a.re[k] + b.re[k];
    m.im[k] = a.im[k] + b.im[k];
  }
  return m;
}

/** a − b. */
export function sub(a: CMat, b: CMat): CMat {
  sameShape(a, b, 'sub');
  const m = zeros(a.rows, a.cols);
  for (let k = 0; k < a.re.length; k++) {
    m.re[k] = a.re[k] - b.re[k];
    m.im[k] = a.im[k] - b.im[k];
  }
  return m;
}

/** z·a for a complex (or real) scalar z. */
export function scale(z: Complex | number, a: CMat): CMat {
  const zr = typeof z === 'number' ? z : z.re;
  const zi = typeof z === 'number' ? 0 : z.im;
  const m = zeros(a.rows, a.cols);
  for (let k = 0; k < a.re.length; k++) {
    m.re[k] = zr * a.re[k] - zi * a.im[k];
    m.im[k] = zr * a.im[k] + zi * a.re[k];
  }
  return m;
}

/** The matrix product ab. */
export function mul(a: CMat, b: CMat): CMat {
  if (a.cols !== b.rows) throw new Error('mul: shape mismatch');
  const n = a.rows, p = a.cols, q = b.cols;
  const m = zeros(n, q);
  for (let i = 0; i < n; i++) {
    for (let k = 0; k < p; k++) {
      const ar = a.re[i * p + k], ai = a.im[i * p + k];
      if (ar === 0 && ai === 0) continue;
      const bo = k * q, mo = i * q;
      for (let j = 0; j < q; j++) {
        const br = b.re[bo + j], bi = b.im[bo + j];
        m.re[mo + j] += ar * br - ai * bi;
        m.im[mo + j] += ar * bi + ai * br;
      }
    }
  }
  return m;
}

/** The adjoint (conjugate transpose) a†. */
export function adjoint(a: CMat): CMat {
  const m = zeros(a.cols, a.rows);
  for (let i = 0; i < a.rows; i++)
    for (let j = 0; j < a.cols; j++) {
      m.re[j * a.rows + i] = a.re[i * a.cols + j];
      m.im[j * a.rows + i] = -a.im[i * a.cols + j];
    }
  return m;
}

/** The transpose aᵀ (no conjugation). */
export function transpose(a: CMat): CMat {
  const m = zeros(a.cols, a.rows);
  for (let i = 0; i < a.rows; i++)
    for (let j = 0; j < a.cols; j++) {
      m.re[j * a.rows + i] = a.re[i * a.cols + j];
      m.im[j * a.rows + i] = a.im[i * a.cols + j];
    }
  return m;
}

/** The trace Tr a of a square matrix. */
export function trace(a: CMat): Complex {
  if (a.rows !== a.cols) throw new Error('trace: not square');
  let re = 0, im = 0;
  for (let i = 0; i < a.rows; i++) {
    re += a.re[i * a.cols + i];
    im += a.im[i * a.cols + i];
  }
  return { re, im };
}

/** Tr(ab) without forming ab. */
export function traceProduct(a: CMat, b: CMat): Complex {
  if (a.cols !== b.rows || a.rows !== b.cols) throw new Error('traceProduct: shape mismatch');
  let re = 0, im = 0;
  for (let i = 0; i < a.rows; i++)
    for (let k = 0; k < a.cols; k++) {
      const x = i * a.cols + k, y = k * b.cols + i;
      re += a.re[x] * b.re[y] - a.im[x] * b.im[y];
      im += a.re[x] * b.im[y] + a.im[x] * b.re[y];
    }
  return { re, im };
}

/** The Jordan product a∘b = (ab + ba)/2 (dictionary, "Jordan product"). */
export function jordan(a: CMat, b: CMat): CMat {
  return scale(0.5, add(mul(a, b), mul(b, a)));
}

/** The commutator [a, b] = ab − ba. */
export function commutator(a: CMat, b: CMat): CMat {
  return sub(mul(a, b), mul(b, a));
}

/** The Kronecker (tensor) product a ⊗ b, with entry ((i,k),(j,l)) = a_ij b_kl. */
export function kron(a: CMat, b: CMat): CMat {
  const m = zeros(a.rows * b.rows, a.cols * b.cols);
  for (let i = 0; i < a.rows; i++)
    for (let j = 0; j < a.cols; j++) {
      const ar = a.re[i * a.cols + j], ai = a.im[i * a.cols + j];
      if (ar === 0 && ai === 0) continue;
      for (let k = 0; k < b.rows; k++)
        for (let l = 0; l < b.cols; l++) {
          const br = b.re[k * b.cols + l], bi = b.im[k * b.cols + l];
          const idx = (i * b.rows + k) * m.cols + (j * b.cols + l);
          m.re[idx] = ar * br - ai * bi;
          m.im[idx] = ar * bi + ai * br;
        }
    }
  return m;
}

/** The Frobenius (Hilbert–Schmidt) norm sqrt(Tr a†a). Not the operator norm. */
export function frobenius(a: CMat): number {
  let s = 0;
  for (let k = 0; k < a.re.length; k++) s += a.re[k] * a.re[k] + a.im[k] * a.im[k];
  return Math.sqrt(s);
}

/** The largest modulus of an entry of a − b; a tolerance test, not a norm used by the theorems. */
export function maxAbsDiff(a: CMat, b: CMat): number {
  sameShape(a, b, 'maxAbsDiff');
  let s = 0;
  for (let k = 0; k < a.re.length; k++) s = Math.max(s, Math.hypot(a.re[k] - b.re[k], a.im[k] - b.im[k]));
  return s;
}

/** Whether a is square and a† = a up to the entrywise tolerance tol. */
export function isHermitian(a: CMat, tol = 1e-12): boolean {
  return a.rows === a.cols && maxAbsDiff(a, adjoint(a)) <= tol;
}

/** The hermitian part (a + a†)/2. */
export function hermitianPart(a: CMat): CMat {
  return scale(0.5, add(a, adjoint(a)));
}
