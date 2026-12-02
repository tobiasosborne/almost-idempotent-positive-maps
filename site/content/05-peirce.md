# Cutting along a projection

## Lead

A projection p cuts every hermitian matrix into three pieces, which the Jordan product with p multiplies by 1, ½ and 0.

## Body

A projection is a hermitian matrix with p² = p. With q = 1 − p, every hermitian matrix a splits into its Peirce decomposition a = pap + (paq + qap) + qaq, written a₁ + a½ + a₀.

In the second theorem, every algebra rule holds only approximately. Its proof builds a maximal family of nearly orthogonal approximate projections, cuts along them, recognises each linked block as one of sheet 4's algebras, and merges blocks pairwise — resetting the error after each merge so it stays independent of dimension.

## Caption

Hermitian 3×3 matrix a of norm 1, in a basis where p is diagonal. Bar lengths show entry moduli (cell width 1; holes 0.125 apart). Drag the green knobs to switch rank 1 and 2.

## Key

How to read: cyan, matrix a; near-black, brackets and text; green, exact p, cuts and p∘a.

## Readouts

- `pieces`: `Rank {rank}: block sizes a₁ {n1}, a½ {nHalf}, a₀ {n0}.`
- `half`: `Largest modulus in a½: {big}; after p∘, {bigHalf}.`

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
- `padHint`: `Rank 1 projects onto v; rank 2 onto the plane perpendicular to v (green ellipse). Dragging v rotates the basis; the cuts stay fixed.`
- `padName`: `the direction v`
- `figTitle`: `a in cyan, p∘a in green over it`
- `printOne`: `rank one`
- `printTwo`: `rank two`
- `printAxis`: `rank one, v = e₃`
