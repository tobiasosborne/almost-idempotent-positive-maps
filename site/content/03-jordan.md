# Why the product turns Jordan

## Lead

A positive map may reverse product order. The product that survives is the symmetrised *Jordan product* a∘b = (ab + ba)/2, which ignores order.

## Body

Kitaev's completely positive case uses the ordinary matrix product. For merely positive maps, the general tool is Kadison's inequality, Φ(a)² ≤ Φ(a²) for hermitian a: it controls squares, not products of distinct observables, and the positive transpose reverses order, (ab)ᵀ = bᵀaᵀ.

Unlike ab, a∘b keeps hermitian matrices hermitian and obeys commutativity (a∘b = b∘a) and the Jordan identity ((a∘a)∘b)∘a = (a∘a)∘(b∘a), a weak associativity. A real space of hermitian matrices closed under ∘ is a Jordan algebra. In the qubit example, P's range a·1 + xX + yY is one: X∘Y = 0 and X∘X = Y∘Y = 1 stay inside, while XY = iZ leaves.

## Caption

Each cell is the complex plane around its cross at 0: ab (black) and ba = (ab)† (pink). Green marks agreement, centred on a∘b; pink marks the commutator ab − ba. Holes are 0.1 apart.

## Key

How to read: cyan, a and b; near-black, ab and text; pink, ba and commutator; green, a∘b in register.

## Readouts

- `general`: `Drag b onto a: when they commute, the impressions register.`
- `commuting`: `a and b commute: the impressions register, and ab = ba = a∘b.`
- `transposeOn`: `Black circles show (ab)ᵀ = bᵀaᵀ: the transpose reverses product order.`
- `qubitRange`: `Here X∘Y = 0 (nothing in register); all of XY = iZ is misregistration on the diagonal.`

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
- `discHint`: `Drag a or b; arrows move b, Shift moves a.`
- `discName`: `a and b`
- `figTitle`: `the product, printed twice`
- `printGeneral`: `a general pair`
- `printTransposed`: `the same, transposed`
- `printXY`: `a = X, b = Y`
- `printCommuting`: `b = a`
