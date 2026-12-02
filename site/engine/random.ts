/**
 * A seeded pseudo-random generator, so that demos and tests are reproducible.
 */
import { add, adjoint, scale, zeros } from './matrix.ts';
import type { CMat } from './matrix.ts';

/** A function returning uniform numbers in [0, 1). */
export type Rng = () => number;

/** The mulberry32 generator with the given 32-bit seed. */
export function rng(seed: number): Rng {
  let s = seed >>> 0;
  return () => {
    s = (s + 0x6d2b79f5) >>> 0;
    let t = s;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/** A standard normal sample (Box–Muller). */
export function gaussian(r: Rng): number {
  const u = 1 - r(), v = r();
  return Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v);
}

/** An n×m matrix with independent standard complex Gaussian entries. */
export function randomMatrix(r: Rng, n: number, m = n): CMat {
  const a = zeros(n, m);
  for (let k = 0; k < a.re.length; k++) {
    a.re[k] = gaussian(r);
    a.im[k] = gaussian(r);
  }
  return a;
}

/** A random n×n hermitian matrix (G + G†)/2 with G complex Gaussian. */
export function randomHermitian(r: Rng, n: number): CMat {
  const g = randomMatrix(r, n);
  return scale(0.5, add(g, adjoint(g)));
}
