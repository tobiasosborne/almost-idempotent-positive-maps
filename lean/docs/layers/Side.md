# Spin and simplex separation

Both obstructions concern every positive unital idempotent on the same matrix algebra. The spin construction controls the full induced defect. The simplex construction supplies completely positive legs through the complex diagonal algebra and controls the defect at every matrix level, including the empty index type. `Separated` produces an actual hermitian input of norm one.

## Dependency graph

```text
EffrosStormer → Corner → Geometry → SpinConstruction → SpinObstruction ─────┐
                   │           HancheOlsenStormer ──↑            │
                   └→ SimplexConstruction → SimplexTransport    ├→ Theorem
                           └────────────────→ SimplexObstruction ┘
```

In the spin branch the represented range has real dimension 2k+1, rank at most two and hence a spin presentation. Its 2k anticommuting symmetries require at least 2ᵏ complex dimensions. In the simplex branch the represented range has real dimension n. A small associator forces commutation, hence real dimension at most the complex corner dimension, which is at most n−1.

## Upstream contracts and conventions

The support is the complement of the largest killed projection. An arbitrary invariant state's support need not represent the whole range faithfully. For example, the identity on M₂ fixes a pure state whose support kills one of the two diagonal projections. The local source is [Effros–Størmer, pp. 129–131](../../../refs/effros-stormer-1979/positive-projections-jordan-structure.pdf).

The finite-matrix forms of HOS 2.9.6 and 2.9.8 are distinct interfaces. The first uses the frame count and excludes scalar sums by dimension. The second identifies the simple rank-two factor. A real dimension count by itself does not imply the Clifford lower bound. [HOS, §2.9](../../../refs/hos/hos-book.pdf)

`Corner` uses the ordinary fixed subspace of a genuine projection. Its product field identifies the projected product in the original matrix algebra with the concrete product in the corner. No N1 or N2 conclusion is required. `Hilb n` unfolds to the same EuclideanSpace as Main.Cn. The two assembled conclusions quantify over the same types as the fixed targets.

The spin obstruction only needs step ⟨1⟩4's dimension and norm bounds. Its optional product estimate at ⟨2⟩3 is unnecessary for the frame argument. The simplex proof similarly only needs a nearby rank-n projection, so computing its spectral functional calculus is unnecessary.

## Worker files and obligations

Short, medium and hard describe the size of the Lean proof after the imports are available. Hard entries require substantial spectral or representation arguments.

### [EffrosStormer](../../AlmostIdempotent/Inputs/EffrosStormer.lean)

The support is the complement of the largest killed projection, as on p. 129.

| Declaration | Blueprint step | Difficulty | Lean route |
|---|---|---|---|
| `support_commutes` | s-corner 1.3 | Medium | Use the support from the largest killed projection. Apply the Kadison argument on a fixed square and faithfulness on the support. Polarize for two fixed elements. These are the finite-matrix uses of Effros–Størmer Lemma 1.2. |
| `support_product` | s-corner 1.3 | Medium | Use the support from the largest killed projection. Apply the Kadison argument on a fixed square and faithfulness on the support. Polarize for two fixed elements. These are the finite-matrix uses of Effros–Størmer Lemma 1.2. |
| `projectionRangeJC` | s-corner QED | Medium | Take π(x)=exe on the original Hilbert space, with corner unit e. The support identity gives isometry on the range and the projected-product identity gives multiplicativity. |

### [HancheOlsenStormer](../../AlmostIdempotent/Inputs/HancheOlsenStormer.lean)

The classification input below is its finite concrete rank-at-most-two consequence.

| Declaration | Blueprint step | Difficulty | Lean route |
|---|---|---|---|
| `albertExceptional` | t3-no-albert 1.1/2.3 | Hard | Use HOS Cor. 2.8.5 or evaluate the special Glennie identity on the explicit nonzero witness. No unit-preservation assumption on the embedding. |
| `twoMinimalOfNoThree` | s-spin 1.5/2.3 | Hard | Use HOS 2.9.6: the simple-factor frames form a frame of the sum. Three atoms are excluded. Rank-one simple factors are scalar, and dimension > 2 excludes scalar sums. |
| `spinOfTwoMinimal` | s-spin 1.5/2.3 | Hard | Apply the two-minimal-projection construction of HOS 2.9.8. Identify its inner-product space with EuclideanSpace using an orthonormal basis. |

### [Corner](../../AlmostIdempotent/SideResult/Corner.lean)

The ambient dimension of the concrete representation is bounded explicitly. The codomain unit is the corner identity.

| Declaration | Blueprint step | Difficulty | Lean route |
|---|---|---|---|
| `supportExists` | s-corner 1.1 | Medium | Take the support of the normalized trace composed with P. Faithfulness of the trace proves its complement is killed. Each pulled-back state is supported on e, giving P(exe)=Px. |
| `largestInvariant` | s-corner 1.1/2.1–2 | Medium | Take τ=tr∘P with normalized trace. For a projection q, positivity and faithfulness of tr imply τ(q)=0 iff P(q)=0. Invariance and P(exe)=Px imply every invariant state factors through the corner. |
| `cornerExists` | s-corner 1.2–3 | Medium | Apply the support identities and contractivity in both directions. Choose an orthonormal basis of the support and identify it with ℂᵈ, where 0<d≤n. |
| `near_of_not_separated` | s-spin and s-simplex QED | Short | Maximize the continuous norm of the difference on the compact hermitian unit sphere. Its maximum is strictly below the threshold if there is no witness. |

### [Geometry](../../AlmostIdempotent/SideResult/Geometry.lean)

All Gram constraints use the Hilbert space inner product or the operator Jordan product.

| Declaration | Blueprint step | Difficulty | Lean route |
|---|---|---|---|
| `pauliSystem` | s-spin 1.1/2.1–2 | Hard | Use bit flips for X and Y and a parity phase from the earlier Z factors. Verify anticommutation on basis vectors. All strings have zero diagonal in that basis. |
| `simplexFrame` | s-simplex 1.1 | Medium | Project each standard vector off the normalized all-ones vector and identify the hyperplane with ℂⁿ⁻¹. Compute its Gram matrix and compress the identity resolution. |

### [SimplexConstruction](../../AlmostIdempotent/SideResult/SimplexConstruction.lean)

The legs are completely positive maps into and out of the complex diagonal algebra.

| Declaration | Blueprint step | Difficulty | Lean route |
|---|---|---|---|
| `simplexLegs` | s-simplex 1.1/2.1 | Hard | Compress standard vectors to the zero-sum hyperplane and normalize. At each matrix level diagonal compression and each vector compression are positive. Their Gram coefficients give the BA formula. |
| `simplexChannel` | s-simplex 1.1/2.2 | Medium | Compose the two CP maps. At each matrix level bound I−BA by the absolute row sums, then compose with completely contractive A and B. |
| `simplexProjection` | s-simplex 1.2 | Medium | Invert BA on constants and the zero-sum part. AD⁻¹B fixes A(ℝⁿ), is idempotent and has the stated bound by the Neumann estimate. |

### [SimplexObstruction](../../AlmostIdempotent/SideResult/SimplexObstruction.lean)

Associators use the ordinary operator Jordan product only after faithful compression.

| Declaration | Blueprint step | Difficulty | Lean route |
|---|---|---|---|
| `simplexRank` | s-simplex 1.3 | Short | Insert the rank-n algebraic projection near AB. Distance less than one gives reciprocal injections of its range and the range of P. |
| `simplexAssoc` | s-simplex 1.4/2.3 | Short | Polarize at x±y for 6r. Apply the product estimate twice to each association and the lower norm bound on f to recover the norm before decoding. |
| `assocWitness` | s-simplex 1.5 | Medium | Choose a noncommuting spectral projection, put u=2p−1, and normalize b−ubu. Then u∘z=0 and the associator is z. |
| `commutingDimension` | s-simplex QED | Medium | Simultaneously diagonalize a finite basis of commuting hermitians. The real diagonal coefficients give an injection into ℝᵈ. |

### [SimplexTransport](../../AlmostIdempotent/SideResult/SimplexTransport.lean)

The corner product is inherited from operators. The target of the decoder is the real diagonal algebra.

| Declaration | Blueprint step | Difficulty | Lean route |
|---|---|---|---|
| `simplexPair` | s-simplex 1.4/2.1 | Medium | Transport PA and B restricted to the range using the corner equivalence. Unital isometry preserves the centered order interval. BA and closeness to P give the two round trips. |
| `diagonalSquare` | s-simplex 1.4/2.2 | Medium | Use spectral projections in the concrete Jordan domain to establish Kadison for f and v. Compare the square of vfx to x² at cost 2r and apply fv at cost r. |
| `diagonalProduct` | s-simplex 1.4/2.3 | Short | Polarize at x±y for 6r. Apply the product estimate twice to each association and the lower norm bound on f to recover the norm before decoding. |

### [SpinConstruction](../../AlmostIdempotent/SideResult/SpinConstruction.lean)

The scalar component of the decoder is fixed to the normalized trace.

| Declaration | Blueprint step | Difficulty | Lean route |
|---|---|---|---|
| `compressedPauli` | s-spin 1.1 | Hard | Construct the 2k Pauli strings on bit-indexed basis vectors and delete the all-zero basis vector. Expand the compressed trace with both rank-one correction terms. Use the Clifford square for the norm bound. |
| `spinLegs` | s-spin 1.2 | Medium | Define D(a,v)=aI+B(v) and U by normalized trace pairing. Duality of the Euclidean norm gives spin-cone positivity, and polarized Gram gives UD. |
| `spinChannel` | s-spin 1.3 | Medium | Complexify the real map DU with the real and imaginary hermitian parts. The defect on hermitians is D(UD−I)U. Double its bound to cover all inputs. |

### [SpinObstruction](../../AlmostIdempotent/SideResult/SpinObstruction.lean)

The projection competitor is arbitrary and only its hermitian distance enters.

| Declaration | Blueprint step | Difficulty | Lean route |
|---|---|---|---|
| `spinRank` | s-spin 1.4/2.1–2 | Medium | Form D(UD)⁻¹U. It lies within 1/(n−1) of DU. Restrict the two projections to each other’s ranges to get injections. Use contraction of D for the lower bound on U. |
| `spinNoThree` | s-spin 1.5/2.1–2 | Medium | Pull back three orthogonal corner projections. Each has norm one and is positive as an image of a square under P. The trace coordinate is at least (1−t)/2. Their sum is ≤I by order preservation of the unital isometric inverse. |
| `cliffordDimension` | s-spin 1.6 | Hard | Use the images of the standard spin vectors as anticommuting symmetries. The commuting imaginary pair products split into joint sign spaces, and a symmetry flips each sign independently. |

### [Theorem](../../AlmostIdempotent/SideResult/Theorem.lean)

Hilb is definitionally equal to the fixed Cn abbreviation in Main. Importing Main here would create a layer cycle.

This file has no local proof placeholders.
