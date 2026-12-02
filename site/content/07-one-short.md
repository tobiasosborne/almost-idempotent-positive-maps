# One dimension short

## Lead

The exact projection P need not be positive, and sometimes no positive unital one exists nearby. Some almost-idempotent maps imitate a Jordan algebra that needs one more dimension than they have.

## Body

Kitaev asked whether every almost-idempotent quantum channel is close to an exactly idempotent channel, with a bound independent of the dimension. The answer is no, as Tian and Li, Lin and Ragone showed in 2026, and it stays no even if the idempotent may be any positive unital map.

For k ≥ 4, take m = 2k Pauli-type matrices that anticommute in pairs. With the identity they span a spin factor, which needs matrices of size 2ᵏ to be realised faithfully. Cut them down to a subspace one dimension smaller, n = 2ᵏ − 1. The resulting positive unital map Φ has defect at most 2/n, yet stays at distance at least 1/3 from every exactly idempotent positive unital map. What an exactly idempotent positive unital map E keeps is a Jordan algebra under the product E(a∘b), one that fits on the same space (Effros and Størmer, 1979); this spin factor does not fit.

## Caption

The same strip printed twice for n = 15, 31 and 63, on one scale of distance from Φ: the near-black leading edge sits at 0, the pink at the defect on hermitian inputs. The green edge at 1/3 is the proved lower bound on the distance to every exactly idempotent positive unital map. Dashed, at the far end: the one slot more a faithful spin factor needs.

## Key

How to read: near-black, Φ applied once; pink, Φ applied twice; green, exact positive unital idempotents.

## Readouts

- `member`: `k = {k}: {m} anticommuting matrices on n = {n} dimensions, one short of {twoToK}.`
- `simplex`: `A second family, of quantum channels on n − 1 dimensions with n ≥ 256, has defect at most 2/n and stays at distance at least 1/64 from every exactly idempotent positive unital map (proved). It is the simplex channel of Tian (2026) and of Li, Lin and Ragone (2026), who showed it far from every idempotent channel; here the idempotent may be any positive unital map.`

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
- `greenLabel`: `exact positive unital idempotents: 1/3 or further`
- `axis0`: `0`
- `axisThird`: `1/3`
- `rowAria`: `k = {k}, n = {n}: second impression off by {v}`
- `figLabel`: `distance from Φ, one common scale`
