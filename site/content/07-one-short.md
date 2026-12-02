# One dimension short

## Lead

The exact projection P need not be positive, and sometimes no positive one exists nearby. Some almost-idempotent maps imitate a Jordan algebra that needs one more dimension than they have.

## Body

Kitaev asked whether every almost-idempotent quantum channel is close to an exactly idempotent channel, with a bound independent of the dimension. The answer is no, even if the idempotent may be any positive unital map.

For k ≥ 4, take m = 2k Pauli-type matrices that anticommute in pairs. With the identity they span a spin factor, which needs matrices of size 2ᵏ to be realised faithfully. Cut them down to a subspace one dimension smaller, n = 2ᵏ − 1. The resulting positive unital map Φ has defect at most 2/n, yet stays at distance at least 1/3 from every exactly idempotent positive unital map. What such a map keeps is a Jordan algebra that fits on the same space (Effros and Størmer, 1979); this spin factor does not fit.

A second family, of quantum channels on n − 1 dimensions with n ≥ 256, stays at distance at least 1/64. Tian (2026) found this independently for channels.

## Caption

Rows k = 4, 5, 6, that is n = 15, 31, 63, all on one scale; the holes of the strip below are {step} apart. Each form has 2ᵏ squares, the dimensions a faithful copy of the spin factor needs; the hole is the one cut away. It is printed once in near-black and again in pink, offset by the defect over hermitian inputs. Under it, solid pink is that defect, computed exactly; the bracket holds the full defect; the outline ends at the proved bound 2/n. The green begins at the proved 1/3: no exactly idempotent positive unital map is closer.

## Key

How to read: near-black, Φ applied once; pink, Φ applied twice, and the defect; green, exact: every exactly idempotent positive unital map lies in the green; the registration marks are offset by the defect over hermitian inputs of the row pressed.

## Readouts

- `member`: `k = {k}: {m} anticommuting matrices on n = {n} dimensions, one short of {twoToK}.`
- `defect`: `Defect at most 2/n = {bound} (proved). Over hermitian inputs, computed exactly: {defectSa}. In the full norm it lies between {lo} (computed) and {hi} (twice the hermitian value, a bound).`
- `distance`: `Distance to every exactly idempotent positive unital map: at least 1/3 (proved). No finite computation ranges over all of them, so this is a bound, not a computation.`
- `simplex`: `Second family, quantum channels on n − 1 dimensions, n ≥ 256: defect at most 2/n, distance at least 1/64 (proved).`

## Readout line

- `k`: `k`
- `m`: `m = 2k`
- `n`: `n = 2ᵏ − 1`
- `bound`: `defect, bound 2/n`
- `sa`: `defect on hermitian inputs, exact`
- `full`: `defect, full norm, bracket`
- `dist`: `distance to exact, bound`
- `atLeast`: `≥ {v}`

## Labels

- `rowK`: `k = {k}`
- `rowN`: `n = {n} = {twoToK} − 1`
- `rowM`: `m = {m}`
- `legendSa`: `solid: hermitian inputs, exact, {v}`
- `legendFull`: `bracket: full norm, {lo} to {hi}`
- `legendBound`: `outline: proved bound 2/n, {v}`
- `greenEdge`: `1/3`
- `greenLabel`: `every exactly idempotent positive unital map is at least 1/3 from Φ (proved)`
- `axis0`: `0`
- `rowAria`: `k = {k}, n = {n}: defect over hermitian inputs {v}`
- `figLabel`: `distance from Φ, one common scale`
