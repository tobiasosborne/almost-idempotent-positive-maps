# The genuine Jordan algebras

## Lead

The second and third theorems end in a genuine JB-algebra, a Jordan algebra with a norm like the matrix norm, and in finite dimensions there are only a few kinds. All but one can be realised inside ordinary hermitian matrices.

## Body

A JB-algebra is a Jordan algebra with a norm that behaves like the operator norm: ‖a∘b‖ ≤ ‖a‖‖b‖, ‖a∘a‖ = ‖a‖² and ‖a∘a‖ ≤ ‖a∘a + b∘b‖. Every finite-dimensional one is a direct sum, that is a block-diagonal combination, of the kinds on the plate: hermitian matrices with real, complex or quaternion entries; spin factors, spanned by the identity and m anticommuting Pauli-type matrices; and one exceptional algebra, the hermitian 3×3 matrices with octonion entries, which hermitian matrices of no size can realise.

This classification, due to Jordan, von Neumann and Wigner (1934), was not assumed in the formalisation: it comes out as the zero-error case of the second theorem.

## Caption

One square per entry of a hermitian matrix, one green stroke per real number needed to write it: one on the diagonal and one, two, four or eight above it. Entries below the diagonal are conjugates and carry none, so the strokes count the dimension. A spin factor is the identity beside its m generators. Press an algebra to read its count.

## Key

How to read: green, exact: a genuine Jordan algebra; one stroke, one real number.

## Readout line

- `family`: `algebra`
- `size`: `n, the size`
- `sizeSpin`: `m, generators`
- `k`: `k, real numbers per entry`
- `rule`: `strokes, n + k·n(n − 1)/2`
- `ruleSpin`: `strokes, 1 + m`
- `dim`: `dimension`
- `none`: `–`

## Labels

- `familyR`: `Hermitian matrices, real entries`
- `familyC`: `Hermitian matrices, complex entries`
- `familyH`: `Hermitian matrices, quaternion entries`
- `familyO`: `Hermitian matrices, octonion entries`
- `familySpin`: `Spin factor`
- `rowR`: `real numbers`
- `rowC`: `complex numbers`
- `rowH`: `quaternions`
- `rowO`: `octonions`
- `rowSpin`: `spin factors`
- `rowK`: `k = {k}`
- `rowSpinK`: `1 + m`
- `exceptional`: `the exceptional one`
- `memberN`: `n = {n}`
- `memberM`: `m = {m}`
- `memberAria`: `{name}: dimension {dim}`
- `plateLabel`: `the families, one stroke per real number, all at one scale`
