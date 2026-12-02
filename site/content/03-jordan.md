# Why the product turns Jordan

## Lead

A positive map may reverse the order of a product. The product that survives is the one that does not depend on order, a∘b = (ab + ba)/2, called the Jordan product.

## Body

For completely positive maps, Kitaev worked with the ordinary matrix product. For a map that is only positive, the general tool is Kadison's inequality, Φ(a)² ≤ Φ(a²) for every hermitian a. It controls squares, not products of two different observables.

The transpose shows why. It is positive, and it turns ab into bᵀaᵀ, the product in the opposite order. The symmetrised product a∘b = (ab + ba)/2 does not care about order, and it turns hermitian matrices into hermitian matrices. Its rules are commutativity, a∘b = b∘a, and the Jordan identity ((a∘a)∘b)∘a = (a∘a)∘(b∘a), a weak form of associativity. A real space of hermitian matrices closed under ∘ is a Jordan algebra.

The matrices kept by P in the qubit example, a·1 + xX + yY, form one: X∘Y = 0 and X∘X = Y∘Y = 1 stay inside, while XY = iZ leaves.

## Caption

The 2×2 matrix ab printed twice, entry by entry: ab outlined in black, ba = (ab)† in pink. Each cell is the complex plane around its cross at 0. Green where the two agree, centred on a∘b; pink where they do not, as wide as the commutator ab − ba. Holes are 0.1 apart.

## Key

How to read: cyan, a and b; near-black, ab, and all text; pink, ba and the commutator; green, a∘b, in register; the offset between the black and pink registration marks is the defect ‖Φ² − Φ‖ of the map applied.

## Readouts

- `general`: `Drag b onto a: when they commute, the two impressions register.`
- `commuting`: `a and b commute: the two impressions register, and ab = ba = a∘b.`
- `transposeOn`: `The black circles are where the transpose sends ab: onto bᵀaᵀ, the product in the other order.`
- `qubitRange`: `Here a∘b = X∘Y = 0: nothing is in register. All of ab = XY = iZ is misregistration, on the diagonal.`

## Readout line

- `commNorm`: `‖ab − ba‖`
- `map`: `map applied, Φ`
- `none`: `none`
- `transpose`: `transpose`
- `defect`: `defect ‖Φ² − Φ‖`
- `reversed`: `‖Φ(ab) − Φ(b)Φ(a)‖`
- `jordanKept`: `‖Φ(a∘b) − Φ(a)∘Φ(b)‖`

## Labels

- `presetGeneral`: `a general pair`
- `presetXY`: `a = X, b = Y`
- `presetReal`: `a real pair`
- `presetCommuting`: `b = a`
- `presets`: `Presets`
- `transposeToggle`: `apply the transpose, X ↦ Xᵀ`
- `transposeNote`: `positive, not completely positive, not idempotent: applied twice it is the identity`
- `discTitle`: `a and b, unit Bloch vectors seen from above`
- `discHint`: `Drag a or b; arrow keys move b, with Shift a.`
- `discName`: `a and b`
- `figTitle`: `the product, printed twice`
- `printGeneral`: `a general pair`
- `printTransposed`: `the same, transposed`
- `printXY`: `a = X, b = Y`
- `printCommuting`: `b = a`
