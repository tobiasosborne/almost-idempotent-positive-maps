/**
 * The headline constants of summary/summary.tex ("Main results at a glance" and section "Current
 * state"), each with the Lean name it comes from (lean/AlmostIdempotent/Constants.lean and
 * Main.lean). Numbers too large or too small for a double are exact decimal records, never floats.
 */

/** An exact number mantissa · 10^exponent, with the mantissa written as a decimal integer string. */
export type Exact = { mantissa: string; exponent: number };

/** N1 threshold: the first theorem assumes η ≤ 1/16. Summary "N1"; Lean `n1Threshold`. */
export const N1_THRESHOLD = 1 / 16;

/** N1 error: the range algebra is a 485η-JB-algebra. Summary "N1"; Lean `n1Const`. */
export const N1_CONST = 485;

/**
 * N1: the spectral idempotent P is within 4η of Φ on hermitian inputs (‖P − Φ‖_sa ≤ 4η).
 * Summary "N1"; Lean `AlmostIdempotent.n1` (literal 4 in the statement); node n1-spectral.
 */
export const N1_P_DISTANCE = 4;

/**
 * The sharper form of the same bound, (3/2)((1 − 4η)^{-1/2} − 1) (dictionary, "Spectral idempotent";
 * node n1-spectral, step ⟨1⟩4). Not in the summary's headline; given for the worked example.
 */
export function n1PDistanceSharp(eta: number): number {
  return 1.5 * (1 / Math.sqrt(1 - 4 * eta) - 1);
}

/** N2 constant C = R_B = 4096·10^7 (exactly representable as a double). Summary "N2"; Lean `resetConstB`. */
export const N2_CONST = 4096e7;

/** N2 threshold ε ≤ 10^-1105. Summary "N2"; Lean `n2Threshold`. */
export const N2_THRESHOLD: Exact = { mantissa: '1', exponent: -1105 };

/** N3 threshold η ≤ 10^-1108. Summary "N3"; Lean `n3Threshold`. */
export const N3_THRESHOLD: Exact = { mantissa: '1', exponent: -1108 };

/**
 * N3 constant C = 3·10^69·(5 + 485·4096·10^7) = 59596800000015·10^69 exactly (≈ 6·10^82 in the
 * summary). Summary "N3"; Lean `n3Const`.
 */
export const N3_CONST: Exact = { mantissa: '59596800000015', exponent: 69 };

/** N3 lower bound: max(‖ΔΥ − Φ‖, ‖ΥΔ − I‖) ≥ η/8. Summary "N3"; Lean `n3LowerConst`, `n3_lower_bound`. */
export const N3_LOWER_CONST = 8;

/** Side result, spin family: distance ≥ 1/3 to every positive unital idempotent. Summary "Side result"; Lean `side_spin`. */
export const SIDE_SPIN_DISTANCE = 1 / 3;

/** Side result, spin family: defect ≤ 2/n with n = 2^k − 1, k ≥ 4. Summary "Side result" (η → 0); Lean `side_spin`. */
export const SIDE_SPIN_DEFECT_NUMERATOR = 2;

/** Side result, simplex family: distance ≥ 1/64. Summary "Side result"; Lean `side_simplex`. */
export const SIDE_SIMPLEX_DISTANCE = 1 / 64;

/** Side result, simplex family: cb defect ≤ 2/n, n ≥ 256. Summary "Side result" (η → 0); Lean `side_simplex`. */
export const SIDE_SIMPLEX_DEFECT_NUMERATOR = 2;

/**
 * The earlier √η route to N3 has C ≈ 9·10^11 (an approximate value, as the summary gives it in
 * section "Current state", N3). No Lean name: this route's constant is not a Lean headline.
 */
export const N3_SQRT_CONST_APPROX: Exact = { mantissa: '9', exponent: 11 };

/** The decimal string of an Exact value, e.g. '1e-1108' or '59596800000015e69'. */
export function exactToString(x: Exact): string {
  return x.exponent === 0 ? x.mantissa : `${x.mantissa}e${x.exponent}`;
}

/** log10 of an Exact value, as a double (safe: the exponent range is small). */
export function exactLog10(x: Exact): number {
  return Math.log10(Number(x.mantissa)) + x.exponent;
}
