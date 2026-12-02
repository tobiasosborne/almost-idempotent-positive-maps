# Why the product turns Jordan

## Lead

A positive map may reverse the order of a product. The product that survives is the one that does not depend on order, a∘b = (ab + ba)/2, called the Jordan product.

## Body

For completely positive maps, Kitaev worked with the ordinary matrix product. For a map that is only positive, the general tool is Kadison's inequality, Φ(a)² ≤ Φ(a²) for every hermitian a. It controls squares, not products of two different observables.

The transpose shows why. It is positive, and it turns ab into bᵀaᵀ, the product in the opposite order. The symmetrised product a∘b = (ab + ba)/2 does not care about order, and it turns hermitian matrices into hermitian matrices. Its rules are commutativity, a∘b = b∘a, and the Jordan identity ((a∘a)∘b)∘a = (a∘a)∘(b∘a), a weak form of associativity. A real space of hermitian matrices closed under ∘ is a Jordan algebra.

The matrices kept by P in the qubit example, a·1 + xX + yY, form one: X∘Y = 0 and X∘X = Y∘Y = 1 stay inside, while XY = iZ leaves.

## Caption

Two traceless hermitian 2×2 matrices, a = a₁X + a₂Y + a₃Z and b likewise, drawn as black arrows. Their Jordan product is a multiple of the identity, a∘b = (a₁b₁ + a₂b₂ + a₃b₃)·1, printed as a green bar. Their ordinary product adds a second part, i times the matrix of the cross product a × b; it is not hermitian, and it is printed in pink as an arrow perpendicular to both. Switch on the transpose: the pink arrow of the transposed product points the other way from that of the product of the transposes, and the green bar does not change.

## Key

How to read: black, two observables; green, their Jordan product, which does not depend on order; pink, the part of the ordinary product that does.

## Readouts

- `products`: `a∘b = {dot}·1. ab = {dot}·1 + i({cx}X + {cy}Y + {cz}Z).`
- `transposeOn`: `With the transpose: (ab)ᵀ = bᵀaᵀ = {dotT}·1 + i({tx}X + {ty}Y + {tz}Z), while aᵀbᵀ = {dotT}·1 − i({tx}X + {ty}Y + {tz}Z). (a∘b)ᵀ = aᵀ∘bᵀ = {dotT}·1 either way.`
- `qubitRange`: `Inside the disc: X∘Y = 0. Outside it: XY = iZ.`
