# Cutting along a projection

## Lead

A projection p cuts every hermitian matrix into three pieces, which the Jordan product with p multiplies by exactly 1, ½ and 0.

## Body

A projection is a hermitian matrix with p² = p: it picks out a subspace. With q = 1 − p, every hermitian matrix a splits as

a = pap + (paq + qap) + qaq.

Taking the Jordan product with p multiplies the first piece by 1, the second by ½ and the third by 0. This is the Peirce decomposition, and the three pieces are written a₁, a½ and a₀.

The second theorem deals with algebras in which every rule holds only approximately. Its proof finds approximate projections and cuts along them in this way. It then chooses a largest family of nearly orthogonal projections, works out how the pieces link, recognises each linked block as one of the genuine algebras of the previous section, and merges the blocks two at a time, resetting the error after each merge so that it does not grow with the dimension.

## Caption

A hermitian 3×3 matrix a of norm 1, in a basis in which p is diagonal. In each cell the bar is the modulus of the entry (the cell's width would be 1; holes are 0.125 apart) and the dial's hand its phase (right: positive real; up: positive imaginary). The green lines are the cuts along p. At right, p∘a is printed in green over the outline of a: it covers the bar fully in the block a₁, exactly half of it in the blocks a½, and not at all in a₀.

## Key

How to read: cyan, the matrix a before anything acts on it, a hairline where only its outline is drawn; near-black, the brackets of the matrix, and all text; green, exact: the projection p, the cuts along it, the product p∘a, and the label of each block, 1, ½ or 0, which is what the Jordan product with p does to that block; the offset between the black and pink registration marks is the largest rounding error in the identities checked.

## Readouts

- `pieces`: `p has rank {rank}. Sizes of the pieces: a₁ {n1}, a½ {nHalf}, a₀ {n0}.`
- `check`: `p∘a₁ = a₁, p∘a½ = ½a½, p∘a₀ = 0, each to within {residual}.`
- `half`: `In the blocks a½ every green bar is half its cyan outline: largest entry of a½ {big}, of p∘a½ {bigHalf}.`

## Readout line

- `rank`: `rank of p`
- `v`: `v`
- `idem`: `‖p² − p‖`
- `one`: `‖p∘a₁ − a₁‖`
- `half`: `‖p∘a½ − ½a½‖`
- `zero`: `‖p∘a₀‖`
- `sum`: `‖a₁ + a½ + a₀ − a‖`

## Labels

- `rankOne`: `a line: rank one`
- `rankTwo`: `a plane: rank two`
- `rankGroup`: `the rank of p`
- `another`: `another matrix a`
- `padTitle`: `p, seen from above`
- `padHint`: `Drag v, or focus it and use the arrow keys. Rank one: p projects onto the line through v. Rank two: onto the plane at right angles to v, whose unit circle is the green ellipse.`
- `padName`: `the direction v`
- `gridA`: `a, in a basis adapted to p`
- `gridPA`: `p∘a, in green over the outline of a`
- `figTitle`: `the matrix cut along p`
- `printOne`: `rank one`
- `printTwo`: `rank two`
- `printAxis`: `rank one, v = e₃`
