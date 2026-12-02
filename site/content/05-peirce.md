# Cutting along a projection

## Lead

A projection p cuts every hermitian matrix into three pieces, which the Jordan product with p multiplies by exactly 1, ½ and 0.

## Body

A projection is a hermitian matrix with p² = p: it picks out a subspace. With q = 1 − p, every hermitian matrix a splits as

a = pap + (paq + qap) + qaq.

Taking the Jordan product with p multiplies the first piece by 1, the second by ½ and the third by 0. This is the Peirce decomposition, and the three pieces are written a₁, a½ and a₀.

The second theorem deals with algebras in which every rule holds only approximately. Its proof finds approximate projections and cuts along them in this way. It then chooses a largest family of nearly orthogonal projections, works out how the pieces link, recognises each linked block as one of the genuine algebras of the previous section, and merges the blocks two at a time, resetting the error after each merge so that it does not grow with the dimension.

## Caption

A hermitian 3×3 matrix a of norm 1, in a basis in which p is diagonal. Each entry is printed above its bar; the bar is the modulus of the entry (the cell's width would be 1; holes are 0.125 apart). The cyan bar is a; p∘a is printed in green over it from the same edge: it covers the bar fully in the block a₁, exactly half of it in the blocks a½, and not at all in a₀. The green lines are the cuts along p; drag their knobs to change the rank of p.

## Key

How to read: cyan, the matrix a before anything acts on it; near-black, the brackets of the matrix, and all text; green, exact: the projection p, the cuts along it, the product p∘a, and the label of each block, 1, ½ or 0, which is what the Jordan product with p does to that block; the offset between the black and pink registration marks is the largest rounding error in the identities checked.

## Readouts

- `pieces`: `p has rank {rank}. Sizes of the pieces: a₁ {n1}, a½ {nHalf}, a₀ {n0}.`
- `half`: `In the blocks a½ every green bar is half its cyan outline: largest entry of a½ {big}, of p∘a½ {bigHalf}.`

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
- `padHint`: `Rank one: p projects onto the line through v. Rank two: onto the plane at right angles to v, whose unit circle is the green ellipse. Moving v turns the basis, and the entries change; the cuts stay.`
- `padName`: `the direction v`
- `figTitle`: `a in cyan, p∘a in green over it`
- `printOne`: `rank one`
- `printTwo`: `rank two`
- `printAxis`: `rank one, v = e₃`
