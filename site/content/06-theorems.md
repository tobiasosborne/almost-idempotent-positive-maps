# The three theorems, stated plainly

## Lead

Three theorems and a lower bound, each with an explicit constant that does not depend on the dimension. The first applies at moderate η; the other two only at values of η far too small to be of practical use.

## Body

Written out, 10⁻¹¹⁰⁸ is a decimal point, 1107 zeros and a 1. The theorems are true as stated; the large constants and the tiny thresholds are what the proof gives, with no attempt to make them sharp.

The lower bound shows that the third theorem has the right rate: however Φ is factored through a finite-dimensional JB-algebra by positive unital maps Δ and Υ, one of the two errors ‖ΔΥ − Φ‖ₛₐ and ‖ΥΔ − I‖ is at least ‖Φ² − Φ‖/8.

## In words

If η ≤ 1/16, an exactly idempotent map P lies within 4η of Φ on hermitian matrices, and what P keeps obeys each rule of a JB-algebra up to an error of 485η.

A product that obeys the rules of a JB-algebra up to a small enough error ε comes from a genuine JB-algebra, with norms and products changed by at most Cε.

For small enough η, Φ is within Cη of a decoder into a genuine JB-algebra followed by an encoder back into the hermitian matrices; decoding after encoding changes nothing, and the pair respects the Jordan product, each up to Cη.

## Statements

**Setting.** H is a finite-dimensional complex Hilbert space and B(H) the complex matrices acting on it. ‖X‖ is the operator norm, the largest singular value of X; B(H)ₛₐ denotes the hermitian matrices. A linear map Φ on B(H) is positive if it sends positive semidefinite matrices to positive semidefinite matrices, and unital if Φ(1) = 1. The norm of a linear map L is ‖L‖ = max{‖L(X)‖ : ‖X‖ ≤ 1}, the maximum taken over all matrices; ‖L‖ₛₐ is the same maximum over hermitian X only. Throughout, Φ is positive, unital and ‖Φ² − Φ‖ ≤ η. No constant below depends on the dimension of H.

**First theorem (approximate Jordan algebra).** Suppose η ≤ 1/16. Let P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)], the inverse square root defined by its binomial series. Then P² = P, P(1) = 1, P sends hermitian matrices to hermitian matrices, and ‖P − Φ‖ₛₐ ≤ 4η. Let R = P(B(H)ₛₐ), with the product a•b = P(a∘b), the unit 1, and the order and norm of the hermitian matrices. Then, with ε = 485η, for all x, y in R:
‖x•y‖ ≤ (1 + ε)‖x‖‖y‖; ‖x•x‖ ≥ (1 − ε)‖x‖²; x•x ≥ −ε‖x‖²·1; ‖((x•x)•y)•x − (x•x)•(y•x)‖ ≤ ε‖x‖³‖y‖.
With ε = 0 these are the rules of a JB-algebra. The order η cannot be improved: explicit positive unital maps violate each rule by an amount proportional to η.

**Second theorem (structure).** Call A an approximate JB-algebra with defect ε if it is a finite-dimensional real normed space with a commutative bilinear product and an element e such that, for all x, y:
‖xy‖ ≤ (1 + ε)‖x‖‖y‖; ‖x²‖ ≥ (1 − ε)‖x‖²; ‖x²‖ ≤ ‖x² + y²‖ + ε(‖x‖² + ‖y‖²); ‖(x²y)x − x²(yx)‖ ≤ ε‖x‖³‖y‖; ‖ex − x‖ ≤ ε‖x‖; |‖e‖ − 1| ≤ ε.
Every nonzero algebra R of the first theorem is one, with the same ε. If 0 ≤ ε ≤ 10⁻¹¹⁰⁵, there are a genuine JB-algebra J, a direct sum of the kinds listed on the sheet “The genuine Jordan algebras”, and a linear bijection v from J to A with v(1) = e and, for all x, y in J,
(1 − Cε)‖x‖ ≤ ‖v(x)‖ ≤ (1 + Cε)‖x‖ and ‖v(x)v(y) − v(xy)‖ ≤ Cε‖x‖‖y‖, where C = 4096·10⁷.

**Third theorem (factorisation).** Suppose η ≤ 10⁻¹¹⁰⁸. There are a genuine JB-algebra J with no exceptional summand and positive unital real-linear maps Δ from J to B(H)ₛₐ (an encoder) and Υ from B(H)ₛₐ to J (a decoder) such that, for all hermitian X and all x, y in J,
‖Δ(Υ(X)) − Φ(X)‖ ≤ Cη‖X‖, ‖Υ(Δ(x)) − x‖ ≤ Cη‖x‖, ‖Υ(Δ(x)∘Δ(y)) − x∘y‖ ≤ Cη‖x‖‖y‖,
where C = 3·10⁶⁹·(5 + 485·4096·10⁷), about 6·10⁸². Positive means: Δ sends squares in J to positive matrices, and Υ sends positive matrices to squares in J.

**Lower bound.** For every positive unital Φ, with no condition on η, every finite-dimensional unital JB-algebra J and all positive unital real-linear Δ, Υ as above, the larger of ‖ΔΥ − Φ‖ₛₐ and ‖ΥΔ − I‖ is at least ‖Φ² − Φ‖/8.

## Caption

A ruler in powers of ten, one hole per decade: {holes} holes, from 485 at the top left down to 10⁻¹¹⁰⁸ at the bottom right. Yellow marks where each theorem applies: the first along almost the whole ruler, the second and the third only at the end of the last row. The black ring is the reader's η; pink rings are the bounds at that η.

## Key

How to read: near-black, the ruler, the reader's η, and all text; yellow, where a theorem applies; pink, the size of the error it allows, and the lower bound η/8.

## Readouts

- `first`: `Here the first theorem applies and 485η is below 1: its bound says something.`
- `firstVacuous`: `Here the first theorem applies, but 485η is at least 1, so its bound allows errors of 100% or more. It bites only below η = 1/485.`
- `firstOut`: `Above η = 1/16 the first theorem does not apply.`

## Readout line

- `eta`: `η`
- `first`: `first theorem, η ≤ 1/16`
- `four`: `4η`
- `b485`: `485η`
- `second`: `second theorem, 485η ≤ 10⁻¹¹⁰⁵`
- `third`: `third theorem, η ≤ 10⁻¹¹⁰⁸`
- `cEta`: `Cη, C ≈ 6·10⁸²`
- `lower`: `lower bound η/8`
- `decades`: `decades down to 10⁻¹¹⁰⁸`
- `applies`: `applies`
- `notApplies`: `does not apply`
- `noClaim`: `no claim`

## Labels

- `rulerTitle`: `η on a ruler of powers of ten, one hole per decade`
- `rulerHint`: `Drag along the ruler, or use the arrow keys: a tenth of a decade per press, ten decades with Page Up and Page Down.`
- `rulerName`: `η on the ruler`
- `top`: `485`
- `sixteenth`: `1/16`
- `bite`: `1/485`
- `worked`: `worked example`
- `secondTrack`: `second theorem, from 10⁻¹¹⁰⁵/485 down`
- `thirdTrack`: `third theorem, from 10⁻¹¹⁰⁸ down`
- `presetWorked`: `the worked example, 0.0564`
- `presetBite`: `10⁻⁴, where 485η says something`
- `presetThird`: `10⁻¹¹⁰⁸, where the third theorem begins`
- `bFour`: `4η`
- `b485`: `485η`
- `bC`: `Cη`
- `bLower`: `η/8`
- `plateTitle`: `The exact statements`
- `plateNote`: `the setting, the three theorems and the lower bound`

