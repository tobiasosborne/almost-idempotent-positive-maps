# Real division dimensions

The target is `AlmostIdempotent.Topology.finrank_mem_of_nonsingular_bilinear` in
`AlmostIdempotent/Topology/DivisionDimensions.lean`. Its bilinear-map argument is
definitionally `N2.Product V`. Positivity of the dimension comes from `[Nontrivial V]`.
The existing project theorem can use the result by direct application after the
obligations below are discharged.

## Why complex K-theory suffices

Write `A(x)` for the real matrix of left multiplication. It is linear in `x` and
its determinant is nonzero off the origin. In dimension greater than one the punctured
space is connected. If the dimension were odd, the determinants at `x` and `-x`
would have opposite signs. This already excludes every odd dimension greater than one.

In even dimension `n = 2m`, identify the parameter space real-linearly with
`ℂᵐ` and embed the **entries** of `A` in ℂ. On the boundary of the polydisk this
gives an isomorphism between `n` sign lines and `n` trivial lines for the antipodal
action. The complex equivariant Euler class of the disk at its center is
`(1−t)^m` in `ℤ[t]/(t²−1)`. The virtual fiber difference is `n(t−1)`.
The Thom isomorphism and restriction to the center would give
`2^(m−1) ∣ n`. Equivalently, on the quotient sphere the complexified tautological
line on real projective space has reduced class of order `2^(m−1)`.
For `m ≥ 5` the power exceeds `2m`. For `m = 3` it fails to divide 6.
This uses only the complex matrix obstruction in the nonsingular-matrix problem.
[Adams, Lax and Phillips](https://doi.org/10.1090/S0002-9939-1965-0179183-6) ·
[Segal, *Equivariant K-theory*, §3](https://www.numdam.org/item/PMIHES_1968__34__129_0.pdf)

The Lean route extracts the requisite one-line index from polynomial matrices.
A symbol consists of actual matrices with specified row and column signs. Its
`weight` counts negative source columns minus negative target rows. Each index
step removes one complex coordinate and halves the weight. The code only needs
this implication of periodicity. The polynomial-loop construction below is a
proposed finite-dimensional adaptation of the clutching proof in Atiyah and Bott.
Its analytic and equivariant details remain proof obligations. [Atiyah and Bott,
*On the periodicity theorem for complex vector bundles*](https://webhomes.maths.ed.ac.uk/~v1ranick/papers/atiyahbott.pdf)

## Module graph and status

Paths in the table are relative to `AlmostIdempotent/`. The sign-symbol modules
live under `ForMathlib/AlgebraicTopology/EquivariantKTheory/` (abbreviated `EK/`
here). Each row imports its prerequisites. No module imports the project structure
layer.

| Module | Prerequisites in this track | Main interface or proof |
|---|---|---|
| `ForMathlib/Topology/Matrix/OddFamily` | Mathlib | `Matrix.even_of_odd_nonsingular_family`, by the intermediate value theorem |
| `Topology/MatrixPencil` | OddFamily | `leftPencil`, `det_leftPencil_ne_zero`, `even_finrank_of_nonsingular_bilinear` |
| `ForMathlib/Analysis/Complex/Polynomial/UnitDiskFactor` | Mathlib | monic interior factor, divisibility, root multiset, degree, and multiplication of interior root multisets |
| `ForMathlib/Analysis/Complex/Polynomial/UnitDiskRootsSq` | UnitDiskFactor | `card_unitDiskRoots_expand_two`, factoring over ℂ |
| `ForMathlib/RingTheory/Polynomial/CoprimeFactors` | Mathlib | injectivity of the factorization differential with a padded degree bound |
| `ForMathlib/Analysis/Complex/Polynomial/UnitDiskContinuity` | UnitDiskFactor, CoprimeFactors | `continuousOn_unitDiskFactor_det` (open), interior multiplicities in a bounded-degree family |
| `EK/SignSymbol` | Mathlib | polydisk symbols, entrywise equivariance and integral weight |
| `EK/PolynomialLoop` | SignSymbol, UnitDiskFactor | polynomial families, compression to invariant vectors, `SignSymbol.exists_polynomialLoop` (open) |
| `EK/ProjectionClutch` | SignSymbol | graded frames and disk projections, `DiskProjection.exists_symbol` (open) |
| `EK/CharacterCount` | PolynomialLoop, UnitDiskRootsSq, UnitDiskContinuity | invariant-sector determinant identity and `twice_invariantZeros_sub` |
| `EK/PolynomialIndex` | CharacterCount, ProjectionClutch | `exists_cokernelProjection` (open), hence `exists_indexSymbol` |
| `EK/Divisibility` | PolynomialIndex | `exists_half_weight`, then `pow_two_dvd_weight` by induction |
| `Topology/ComplexSymbol` | MatrixPencil, SignSymbol | `exists_symbol_of_nonsingular_bilinear`, via entrywise complexification |
| `Topology/DimensionArithmetic` | Mathlib | `twice_succ_mem_of_pow_two_dvd`, elementary arithmetic |
| `Topology/DivisionDimensions` | ComplexSymbol, DimensionArithmetic, Divisibility | project signature |

## Proof packets and dependencies

The estimates below are new Lean lines, including reusable helper files. They are
planning ranges for workers familiar with the relevant Mathlib areas. The largest
risk is identifying the central graded fiber of the continuous cokernel. Establish
the scalar- and diagonal-matrix cases before parallelizing the final assembly.

1. **Polynomial approximation** (400–1,200 lines). Own the proof of `SignSymbol.exists_polynomialLoop` in `EK/PolynomialLoop.lean`.
   Write the parameter as `(w,z)`. On `‖w‖ ≤ 1/2` evaluate the symbol at
   `(2w,z)` for `|z|=1`. On the outer collar use
   `(w/‖w‖, 2(1−‖w‖)z)`. These formulas agree on the seam and stay on the
   original polydisk boundary. The outermost loop is constant in `z`. Approximate
   uniformly by finite Laurent sums with continuous coefficients in `w`.
   A partition of unity in the parameter and density of trigonometric polynomials
   suffice. For the flattened loop `F`, first subtract the constant-in-`z` term
   `F(w,1)` from the target loop, approximate
   the difference, and cut off the approximant near the boundary where that
   difference is uniformly small. Add back `F(w,1)`. Average with the signed
   antipodal transform to restore equivariance. Compactness gives a uniform
   invertibility tolerance. Multiplying by `z^(2h)` clears the negative powers
   and preserves both gradings. The resulting coefficient functions need only
   be continuous on the closed base disk.
2. **Scalar interior factor** (300–1,000 lines). Own `UnitDiskContinuity`. Under a uniform degree bound,
   coefficientwise continuity, and no zero on the unit circle, show that the
   interior-root count is locally constant and the monic interior factor is
   coefficientwise continuous. An inverse-function argument works in fixed coefficient coordinates. At a given
   parameter factor the nonzero determinant as `fg`, where `f` is the monic interior
   factor of degree `D` and `g` has no zeros on the closed disk. For degree bound `B`,
   use lower coefficients of `f` and coefficients through degree `B−D` of `g`.
   The derivative of multiplication is `(h,j) ↦ hg+fj`. Coprimality gives `f ∣ h`
   on the kernel. Since `deg h < D`, both variations vanish. Source and target have
   equal dimension `B+1`. The finite-dimensional inverse function theorem therefore
   supplies continuous local factors, including where the degree of `g` drops.
   On the closed disk, `g` and the reversal `z^D f(1/z)` have positive minimum
   modulus. This persists in a coefficient neighborhood, keeping the roots of the
   first factor inside and those of the second outside. Uniqueness identifies the
   local factor with `unitDiskFactor`. This argument works with repeated interior roots.
   The derivative is the Sylvester linear map in coefficient coordinates.
3. **Central character count** (implemented). The calculation lives in
   `EK/CharacterCount.lean` as `EquivariantKTheory.PolynomialLoop.twice_invariantZeros_sub`. Write `s_j,t_i ∈ {0,1}` for
   negative-character indicators. At the center `P(-z)_{ij}=(-1)^(t_i+s_j)P(z)_{ij}`.
   Over `u=z²`, invariant column and row bases are `z^s_j e_j` and `z^t_i e_i`.
   The matrix `H` compiled with `invariantEntry` satisfies
   `diag(z^t) H(z²) = P(z) diag(z^s)`. Take determinants and count interior roots
   with multiplicity. Composition with `z²` doubles their number, including at zero.
   On the boundary `det P = det(A) z^(2hk)`, so packet 2 gives the full count
   `2hk` at the center. Thus `2(#roots(det H)−hk) = Σs−Σt`.
4. **Finite polynomial cokernel** (600–1,800 lines). Own helper modules below
   `PolynomialIndex`. Let `p` be the interior factor of `det P` and `D=deg p`.
   Use multiplication by the matrix `P` modulo monic `p` on vectors of coefficient
   lists of length `D`. Smith normal form over `ℂ[z]` shows that the complex
   cokernel dimension is `D`: each invariant factor contributes its interior
   roots with multiplicity. At zero, invariant polynomial vectors descend
   exactly onto the invariant cokernel by averaging with the involution.
   Equivalently separate the interior and exterior primary summands of the full
   polynomial cokernel first. Over `ℂ[u]` its invariant sector is presented by
   `H` from packet 3, with inside and outside corresponding under squaring.
   Conclude its invariant interior dimension is `invariantZeros`. This handles
   repeated roots and singular leading coefficients.
5. **Projection family and frames** (400–1,200 lines beyond packets 2 and 4).
   Own `exists_cokernelProjection` in `EK/PolynomialIndex.lean`. In the fixed coefficient space
   use the orthogonal projection onto the complement of the image of multiplication
   modulo `p`. The rank is constant. On the neighborhood of a nonzero maximal
   minor, independent columns `U` give the image projection
   `U(U*U)⁻¹U*`. Uniqueness glues these expressions and preserves equivariance.
   The ambient grading on `z^j e_i` is `j+t_i` modulo two. At boundary points
   `p=z^(2hk)`; the cokernel frame consists of target monomials of degrees
   below `2h`, half in each grading. At the center split the two eigenspaces
   and choose orthonormal bases. For `k=0` or `h=0` the cokernel is zero.
6. **Radial projection transport** (150–500 lines, independent). Own
   `ProjectionClutch`. For idempotents `P,Q`, the matrix
   `U(Q,P)=QP+(I−Q)(I−P)` intertwines their images and equals the identity
   on the diagonal. Continuity of its determinant and compactness give one
   subdivision of every radial segment for which consecutive transports are
   invertible. Multiply them in path order, compress between the two frames,
   and take the adjoint to obtain the boundary-to-center symbol. Only invertibility
   of this compressed matrix on the boundary is required.

Expected total remaining effort is roughly 2,000–6,500 lines and several
experienced formalizer-months, with considerable uncertainty in packets 2 and 4.
A separate cohomological Hopf milestone would require additional chain-level
work and yield only a power-of-two bound. The present determinant milestone and
the polynomial and projection APIs can be developed independently of that route.

## Pinned Mathlib inventory

The paths below are relative to the installed v4.36.0 `Mathlib/` directory.
The survey checked the algebraic-topology, bundle, homotopy, linear-algebra and
analysis trees and searched the full pin for theorem and construction names.

| Area | Source and declarations | Consequence for this track |
|---|---|---|
| Singular simplices and realization | `AlgebraicTopology/SingularSet.lean` defines `TopCat.toSSet`, `SSet.toTop`, `sSetTopAdj` | Space-to-simplicial-set comparison is available |
| Simplicial and singular homology | `AlgebraicTopology/SimplicialSet/Homology/{Basic,Relative,Nondegenerate,HomotopyInvariance}.lean`, including `SSet.chainComplex` and `SSet.homologyFunctor`; `AlgebraicTopology/SingularHomology/{Basic,HomotopyInvariance,HomologyZero}.lean`, including `AlgebraicTopology.singularChainComplexFunctor`, `AlgebraicTopology.singularHomologyFunctor`, `TopCat.singularHomology₀Iso` | Chain complexes and homotopy invariance are available. The projective-space cup-product computation still needs development |
| Homological foundations | `AlgebraicTopology/DoldKan/Equivalence.lean` has `CategoryTheory.Abelian.DoldKan.equivalence`; `AlgebraicTopology/EilenbergSteenrod.lean` has `TopPair.HomologyPretheory` and its excision and pair-sequence properties | Abstract excision properties require verification for a concrete theory |
| Homotopy groups and cells | `Topology/Homotopy/HomotopyGroup.lean` has `HomotopyGroup.Pi` and `HomotopyGroup.pi1EquivFundamentalGroup`; `Topology/CWComplex/Classical/{Basic,Finite,Subcomplex}.lean` has `Topology.CWComplex` and relative skeleta | Search located no Hopf-invariant-one, Adams vector-field, or Borsuk–Ulam theorem closing this problem |
| Real projective spaces | `LinearAlgebra/Projectivization/{Basic,Constructions}.lean`, `Topology/Algebra/Projectivization.lean` give `Projectivization`, `Projectivization.isQuotientMap_mk'`, `Projectivization.continuous_iff` | The quotient topology is ready. No pinned real projective-space mod-two cohomology presentation or complex K-ring calculation was located |
| Bundles | `Topology/VectorBundle/{Basic,Constructions,FiniteDimensional,Hom}.lean` give `VectorBundle`, `VectorBundleCore`, `VectorBundle.pullback`, fiberwise products and Hom bundles; `Geometry/Manifold/IsManifold/Basic.lean` defines `TangentBundle`, with bundle instances in `Geometry/Manifold/VectorBundle/Tangent.lean` | Local trivializations are available. The symbol presentation avoids a general equivariant bundle category |
| K-theory and index | `GroupTheory/MonoidLocalization/GrothendieckGroup.lean` gives `GrothendieckGroup.lift`; `Analysis/Normed/Operator/Fredholm/{Basic,Open}.lean` gives `ContinuousLinearMap.IsFredholm` and `ContinuousLinearMap.FredholmPackage` | No topological vector-bundle K-functor, equivariant Thom isomorphism, Bott periodicity or Atiyah–Bott–Shapiro isomorphism was found |
| Clifford algebras | `LinearAlgebra/CliffordAlgebra/{Basic,Grading,Prod,EvenEquiv,SpinGroup}.lean`, including `CliffordAlgebra.ι_mul_ι_add_swap`, `CliffordAlgebra.prodEquiv`, `CliffordAlgebra.equivEven` | Useful for explicit examples. An arbitrary division multiplication supplies no anticommutation relations |
| Coprime factorization in families | `RingTheory/Polynomial/Basic.lean` gives `Polynomial.degreeLTEquiv`, `RingTheory/Polynomial/Resultant/Basic.lean` gives `Polynomial.sylvesterMap`, and `Analysis/Calculus/InverseFunctionTheorem/FDeriv.lean` gives `HasStrictFDerivAt.toOpenPartialHomeomorph` | Fixed-dimensional coordinates and the inverse function theorem for packet 2 |
| Root perturbation and contour integration | `Analysis/Normed/Field/Approximation.lean` has `Polynomial.exists_roots_norm_sub_lt_of_norm_coeff_sub_lt` for nearby fixed-degree monic polynomials; `MeasureTheory/Integral/CircleIntegral.lean` has `circleIntegral.integral_sub_inv_of_mem_ball`; `Topology/ContinuousMap/StoneWeierstrass.lean` has `ContinuousMap.starSubalgebra_topologicalClosure_eq_top_of_separatesPoints` | Root proximity alone does not count matching multiplicities. The contour formula gives their sum and accommodates a vanishing leading coefficient |
| Polynomial cokernels | `LinearAlgebra/FreeModule/Finite/Quotient.lean` gives `Submodule.quotientEquivPiSpan`; `RingTheory/AdjoinRoot.lean` gives `finrank_quotient_span_eq_natDegree`; `LinearAlgebra/FreeModule/Norm.lean` proves `finrank_quotient_span_eq_natDegree_norm` in the principal-ideal case | After reduction to Smith coefficients these compute the dimensions of the scalar cokernels |
| Matrix and polynomial index tools | `Topology/Instances/Matrix.lean` (`Continuous.matrix_det`); `Analysis/Normed/Module/Connected.lean` (`isConnected_compl_singleton_of_one_lt_rank`); `Analysis/Fourier/AddCircle.lean` (`fourierSubalgebra_closure_eq_top`); `Algebra/Polynomial/Roots.lean` (`roots_mul`, `roots_multiset_prod_X_sub_C`); `LinearAlgebra/FreeModule/PID.lean` (`Submodule.smithNormalForm`); `Analysis/InnerProductSpace/Projection/Basic.lean` (`Submodule.starProjection`) | These are direct inputs to the determinant and one-line index packets |

## Verification

The low-priority build compiled `Topology.DivisionDimensions` and every module above.
The only warnings in the final build were the four allowlisted open declarations.
The axiom audit of the parity theorem, complexification, Sylvester injectivity,
square-substitution count, and invariant determinant identity returned
`[propext, Classical.choice, Quot.sound]`. The arithmetic endpoint returned
`[propext, Quot.sound]`. The dimension interface returned
`[propext, sorryAx, Classical.choice, Quot.sound]`.
The remaining proof dependencies are polynomial approximation, continuity of the
interior factor, construction of the cokernel projection, and radial transport.

## Acceptance

Build the single target from `lean/` with
`AIPM_LOWPRI=1 scripts/lake.sh build AlmostIdempotent.Topology.DivisionDimensions`.
The allowlist names the open interface files. For the completed library,
`#print axioms AlmostIdempotent.Topology.finrank_mem_of_nonsingular_bilinear`
must contain only standard Lean foundations and no `sorryAx`. Until then the
declaration is available only as an interface.
