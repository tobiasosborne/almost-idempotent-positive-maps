/**
 * Complex numbers as plain records. No classes, so values serialise and cross workers unchanged.
 */

/** A complex number re + i·im. */
export type Complex = { re: number; im: number };

/** The complex number re + i·im. */
export function cx(re: number, im = 0): Complex {
  return { re, im };
}

/** z + w. */
export function cadd(z: Complex, w: Complex): Complex {
  return { re: z.re + w.re, im: z.im + w.im };
}

/** z − w. */
export function csub(z: Complex, w: Complex): Complex {
  return { re: z.re - w.re, im: z.im - w.im };
}

/** z·w. */
export function cmul(z: Complex, w: Complex): Complex {
  return { re: z.re * w.re - z.im * w.im, im: z.re * w.im + z.im * w.re };
}

/** s·z for real s. */
export function cscale(s: number, z: Complex): Complex {
  return { re: s * z.re, im: s * z.im };
}

/** The complex conjugate of z. */
export function cconj(z: Complex): Complex {
  return { re: z.re, im: -z.im };
}

/** The modulus |z|. */
export function cabs(z: Complex): number {
  return Math.hypot(z.re, z.im);
}

/** z / w (w nonzero). */
export function cdiv(z: Complex, w: Complex): Complex {
  const d = w.re * w.re + w.im * w.im;
  return { re: (z.re * w.re + z.im * w.im) / d, im: (z.im * w.re - z.re * w.im) / d };
}
