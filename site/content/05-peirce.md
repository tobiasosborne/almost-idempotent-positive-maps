# Cutting along a projection

## Lead

A projection p cuts every hermitian matrix into three pieces, which the Jordan product with p multiplies by exactly 1, ½ and 0.

## Body

A projection is a hermitian matrix with p² = p: it picks out a subspace. With q = 1 − p, every hermitian matrix a splits as

a = pap + (paq + qap) + qaq.

Taking the Jordan product with p multiplies the first piece by 1, the second by ½ and the third by 0. This is the Peirce decomposition, and the three pieces are written a₁, a½ and a₀.

The second theorem deals with algebras in which every rule holds only approximately. Its proof finds approximate projections and cuts along them in this way. It then chooses a largest family of nearly orthogonal projections, works out how the pieces link, recognises each linked block as one of the genuine algebras of the previous section, and merges the blocks two at a time, resetting the error after each merge so that it does not grow with the dimension.

## Caption

A hermitian 3×3 matrix drawn as a grid of nine cells, in a basis in which p is diagonal. Drag p: a line (rank one) or a plane (rank two) in three-dimensional space. The matrix falls into three blocks: top left, the piece a₁; the two off-diagonal blocks, a½; bottom right, a₀. Each block is labelled with the number by which the Jordan product with p multiplies it.

## Key

How to read: a block's label, 1, ½ or 0, is what the Jordan product with p does to it.

## Readouts

- `pieces`: `p has rank {rank}. Sizes of the pieces: a₁ {n1}, a½ {nHalf}, a₀ {n0}.`
- `check`: `p∘a₁ = a₁, p∘a½ = ½a½, p∘a₀ = 0, each to within {residual}.`
