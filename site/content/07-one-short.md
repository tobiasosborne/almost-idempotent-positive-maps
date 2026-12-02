# One dimension short

## Lead

The exact projection P need not be positive, and sometimes no positive one exists nearby. Some almost-idempotent maps imitate a Jordan algebra that needs one more dimension than they have.

## Body

Kitaev asked whether every almost-idempotent quantum channel is close to an exactly idempotent channel, with a bound independent of the dimension. The answer is no, even if the idempotent may be any positive unital map.

For k ≥ 4, take m = 2k Pauli-type matrices that anticommute in pairs. With the identity they span a spin factor, which needs matrices of size 2ᵏ to be realised faithfully. Cut them down to a subspace one dimension smaller, n = 2ᵏ − 1. The resulting positive unital map Φ has defect at most 2/n, yet stays at distance at least 1/3 from every exactly idempotent positive unital map. What such a map keeps is a Jordan algebra that fits on the same space (Effros and Størmer, 1979); this spin factor does not fit.

A second family, of quantum channels, stays at distance at least 1/64. Tian (2026) found this independently for channels.

## Caption

One column for each of k = 4, 5 and 6, that is n = 15, 31 and 63. The pink bar is the defect of Φ: its outline is the proved bound 2/n, and its solid part is the defect over hermitian inputs as computed in the page, (n − 1)/n². The black line at 1/3 is the proved lower bound on the distance from Φ to every exactly idempotent positive unital map. The defect shrinks as k grows; the line does not move. Both 2/n and 1/3 are bounds from the theorem, not computations: no finite computation ranges over all idempotent maps.

## Key

How to read: pink, the defect; black line, the distance that no exact positive idempotent can beat.

## Readouts

- `member`: `k = {k}: {m} anticommuting matrices on n = {n} dimensions, one short of {twoToK}.`
- `defect`: `Defect at most 2/n = {bound} (proved). Over hermitian inputs, computed: {defectSa}.`
- `distance`: `Distance to every exactly idempotent positive unital map: at least 1/3 (proved).`
- `simplex`: `Second family, quantum channels on n − 1 dimensions, n ≥ 256: defect at most 2/n, distance at least 1/64 (proved).`
