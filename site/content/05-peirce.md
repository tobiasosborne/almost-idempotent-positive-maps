# Cutting along a projection

## Lead

A projection p cuts every hermitian matrix into three pieces, which the Jordan product with p multiplies by exactly 1, ½ and 0.

## Body

A projection is a hermitian matrix with p² = p. With q = 1 − p, every hermitian matrix splits as a = pap + (paq + qap) + qaq. This is the Peirce decomposition, and the three pieces are written a₁, a½ and a₀.

The second theorem deals with algebras in which every rule holds only approximately. Its proof finds approximate projections and cuts along them in this way. It takes a largest family of nearly orthogonal projections, recognises each linked block of pieces as one of the algebras of sheet 4, and merges the blocks two at a time, resetting the error after each merge so that it does not grow with the dimension.

## Caption

A hermitian 3×3 matrix a of norm 1, in a basis in which p is diagonal. Each bar is as long as the modulus of the entry printed above it (holes are 0.125 apart; a full cell would be 1). The green print of p∘a covers the bar fully in a₁, half of it in a½ and none of it in a₀. Drag the knobs on the cuts to change the rank of p.

## Key

How to read: cyan, the matrix a; near-black, the brackets and all text; green, exact: p, the cuts along it, and p∘a.

## Readouts

- `pieces`: `p has rank {rank}. Sizes of the pieces: a₁ {n1}, a½ {nHalf}, a₀ {n0}.`
- `half`: `In the blocks a½ every green bar is half its cyan bar: largest entry of a½ {big}, of p∘a½ {bigHalf}.`

## Readout line

- `rank`: `rank of p`
- `v`: `v`
- `rules`: `p² = p, p∘a₁ = a₁, p∘a½ = ½a½, p∘a₀ = 0, a₁ + a½ + a₀ = a`
- `exact`: `exact, checked to rounding`
- `failed`: `not satisfied`

## Labels

- `gridName`: `the matrix cut along p; left and right arrows move the cuts`
- `another`: `another matrix a`
- `padTitle`: `p, seen from above: drag v`
- `padHint`: `Rank one: p projects onto the line through v. Rank two: onto the plane at right angles to v, whose unit circle is the green ellipse. Moving v turns the basis; the cuts stay.`
- `padName`: `the direction v`
- `figTitle`: `a in cyan, p∘a in green over it`
- `printOne`: `rank one`
- `printTwo`: `rank two`
- `printAxis`: `rank one, v = e₃`
