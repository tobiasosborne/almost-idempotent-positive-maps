# One dimension short

## Lead

The exact projection P need not be positive, and sometimes no positive one exists nearby. Some almost-idempotent maps imitate a Jordan algebra that needs one more dimension than they have.

## Body

Kitaev asked whether every almost-idempotent quantum channel is close to an exactly idempotent channel, with a bound independent of the dimension. The answer is no, even if the idempotent may be any positive unital map.

For k ≥ 4, take m = 2k Pauli-type matrices that anticommute in pairs. With the identity they span a spin factor, which needs matrices of size 2ᵏ to be realised faithfully. Cut them down to a subspace one dimension smaller, n = 2ᵏ − 1. The resulting positive unital map Φ has defect at most 2/n, yet stays at distance at least 1/3 from every exactly idempotent positive unital map. What such a map keeps is a Jordan algebra that fits on the same space (Effros and Størmer, 1979); this spin factor does not fit.

A second family, of quantum channels on n − 1 dimensions with n ≥ 256, stays at distance at least 1/64. Tian (2026) found this independently for channels.

## Caption

The same strip printed twice, for n = 15, 31 and 63, on one scale of distance from Φ: the near-black leading edge sits at 0, the pink at the defect over hermitian inputs. The green edge at 1/3 is the proved distance to every exactly idempotent positive unital map. Dashed, at the far end: the one slot more a faithful spin factor needs.

## Key

How to read: near-black, Φ applied once; pink, Φ applied twice; green, exact positive idempotents.

## Readouts

- `member`: `k = {k}: {m} anticommuting matrices on n = {n} dimensions, one short of {twoToK}.`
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

- `row`: `n = {n}`
- `greenLabel`: `exact positive idempotents: 1/3 or further`
- `axis0`: `0`
- `axisThird`: `1/3`
- `rowAria`: `k = {k}, n = {n}: second impression off by {v}`
- `figLabel`: `distance from Φ, one common scale`
