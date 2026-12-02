# Why the product turns Jordan

## Lead

A positive map may reverse the order of a product. The product that survives is the one that does not depend on order, a∘b = (ab + ba)/2, called the Jordan product.

## Body

For completely positive maps, Kitaev worked with the ordinary matrix product. For a map that is only positive, the general tool is Kadison's inequality, Φ(a)² ≤ Φ(a²) for every hermitian a. It controls squares, not products of two different observables.

The transpose shows why. It is positive, and it turns ab into bᵀaᵀ, the product in the opposite order. The symmetrised product a∘b = (ab + ba)/2 does not care about order, and it turns hermitian matrices into hermitian matrices. Its rules are commutativity, a∘b = b∘a, and the Jordan identity ((a∘a)∘b)∘a = (a∘a)∘(b∘a), a weak form of associativity. A real space of hermitian matrices closed under ∘ is a Jordan algebra.

The matrices kept by P in the qubit example, a·1 + xX + yY, form one: X∘Y = 0 and X∘X = Y∘Y = 1 stay inside, while XY = iZ leaves.

## Caption

One column for each of 1, X, Y, Z. Cyan bars: the coefficients of a and b. Below, real part across and imaginary part up: ab is the near-black ring, ba the pink ring. They agree on the real part, the green bar, which is a∘b; they are out of register by the commutator ab − ba, the pink bar. Holes are 0.25 apart. With the transpose on, the thin black circle marks where the map sends ab, the thin green one where it sends a∘b.

## Key

How to read: cyan, the two observables a and b before any map; near-black, the product ab, the transposed observables and the image of ab under the map, and all text; pink, the product in the other order, ba, and the commutator ab − ba by which the two impressions are out of register; green, exact: the Jordan product a∘b, the part in register, which does not depend on order; the offset between the black and pink registration marks is the defect ‖Φ² − Φ‖ of the map applied: 0 for none, 2 for the transpose.

## Readouts

- `products`: `a∘b = {j}: the part in register. ab − ba = {comm}: the misregistration.`
- `transposeOn`: `With the transpose, (ab)ᵀ lands on bᵀaᵀ (distance {rev}), not on aᵀbᵀ (distance {kept}). (a∘b)ᵀ lands on aᵀ∘bᵀ (distance {jk}).`
- `transposeOff`: `Switch on the transpose: it is positive and not completely positive, and it reverses the order of every product.`
- `qubitRange`: `These are the X and Y of the disc that P keeps on sheet 1: X∘Y = 0 stays inside the disc, while XY = iZ leaves it.`

## Readout line

- `jordan`: `a∘b, in 1, X, Y, Z`
- `half`: `½(ab − ba), in 1, X, Y, Z`
- `commNorm`: `‖ab − ba‖`
- `map`: `map applied, Φ`
- `none`: `none`
- `transpose`: `transpose`
- `defect`: `defect of Φ, ‖Φ² − Φ‖`
- `reversed`: `‖Φ(ab) − Φ(b)Φ(a)‖`
- `jordanKept`: `‖Φ(a∘b) − Φ(a)∘Φ(b)‖`

## Labels

- `presetGeneral`: `a general pair`
- `presetXY`: `a = X, b = Y`
- `presetCommuting`: `b = a² − {c}·1, they commute`
- `presets`: `Presets`
- `transposeToggle`: `apply the transpose, X ↦ Xᵀ`
- `transposeNote`: `positive, not completely positive; applied twice it is the identity, so its defect is 2 and it is not idempotent`
- `figTitle`: `the coefficients of a, b and of their two products`
- `figHint`: `Drag a cyan bar, or focus it and use the arrow keys, to change a or b.`
- `coefficient`: `coefficient of {name}`
- `sliderName`: `coefficient of {name} in {m}`
- `printOff`: `a general pair`
- `printOn`: `the same pair, transposed`
- `printXY`: `a = X, b = Y`
