/**
 * The film's grid: 1920 × 1080 at 30 frames a second, cut to 120 beats a minute, so one beat is
 * 15 frames. Every shot is a whole number of beats and every impression lands on a beat or on a
 * stated fraction of one.
 */
export const FPS = 30;
export const BEAT = 15;
export const W = 1920;
export const H = 1080;

/** Frames of b beats. */
export const beats = (b: number): number => Math.round(b * BEAT);

/** Progress of a phase [a, b] of frames, clamped to [0, 1]. */
export function span(f: number, a: number, b: number): number {
  if (b <= a) return f >= b ? 1 : 0;
  return Math.min(1, Math.max(0, (f - a) / (b - a)));
}

/** A platen falling: slow start, fastest at the moment of impression (quadratic ease-in). */
export const falling = (s: number): number => s * s;

/** A form coming to rest: fast start, landing gently (cubic ease-out). */
export const settling = (s: number): number => 1 - (1 - s) ** 3;

/** A turn of the camera: starts and stops at rest (smoothstep), no overshoot. */
export const turning = (s: number): number => s * s * (3 - 2 * s);

/** Interpolate a number between a and b by s. */
export const mix = (a: number, b: number, s: number): number => a + (b - a) * s;
