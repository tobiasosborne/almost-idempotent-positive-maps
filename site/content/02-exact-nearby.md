# The exact projection nearby

## Lead

Close to an almost-idempotent map lies an exactly idempotent one, P. It is built from Φ by a formula that moves each eigenvalue near 1 exactly to 1 and each eigenvalue near 0 exactly to 0.

## Body

An exactly idempotent map has no eigenvalues other than 0 and 1. An almost-idempotent map has eigenvalues close to them. The qubit map Φ has eigenvalue 1 on the identity and on the Pauli matrices X and Y, and eigenvalue δ on Z.

The formula, taken from Kitaev's paper, is P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)], with the inverse square root expanded as a power series. It works whenever η is below 1/4. For the qubit map, P keeps 1, X and Y and sends Z to 0: it flattens the ball exactly onto the disc.

The first theorem says that P differs from Φ by at most 4η on hermitian matrices whenever η ≤ 1/16. Here the difference is δ = 0.06; 4η is 0.2256.

P is exactly idempotent but need not be positive.

## Caption

A line from 0 to 1. Each black mark is an eigenvalue of Φ; each green mark is the matching eigenvalue of P, which sits exactly on 0 or on 1. Move δ and the black mark at δ moves while its green partner stays at 0; past ½ the partner jumps to 1. The pink bar between them is the distance from Φ to P, beside the first theorem's allowance 4η.

## Key

How to read: black, eigenvalues of Φ; green, eigenvalues of the exact map P; pink, the distance between Φ and P.

## Readouts

- `eigen`: `Eigenvalues of Φ: 1, 1, 1, {delta}. Eigenvalues of P: 1, 1, 1, {pdelta}.`
- `distance`: `Distance from Φ to P on hermitian matrices: {dist}. The first theorem allows 4η = {fourEta}.`
- `aboveThreshold`: `η = {eta} is above 1/16. P still exists, because η is below 1/4, but the first theorem makes no claim about its distance from Φ.`
- `formulaFails`: `At δ = 0.5, η = 1/4: the eigenvalue is as close to 1 as to 0, and the formula is undefined.`
