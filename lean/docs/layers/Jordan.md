# Exact Jordan and JB algebras

This layer has two entry points. Algebraic arguments take a type `A` with
`[RealJordanAlgebra A]`. Analytic arguments on a unital JB-algebra take
`[UnitalJBAlgebra A]`. Add `[FiniteDimensional ℝ A]` at the finite spectral
theorem or finite classification. The limit algebras in `t2-uniformity`,
`t2-links` and `t2-blocks` can be infinite-dimensional.

**Decision needed before assigning the matrix norm proofs.** The current
`HermMat.IsJBCase` proposition has constructor `⟨trivial⟩` at every index.
There is no proof by classification on this hypothesis. For a counterexample
take size one over the commutative dual numbers ℝ[d]/(d²) with identity star.
For every t > 0 the elements t ± d have square roots
√t ± d/(2√t). Thus the given infimum for d is zero, although d ≠ 0.
Even the square-norm law alone would rule out a nonzero square-zero element
in a normed JB-algebra. Independently, the raw identity matrix proof uses
a free `[One 𝕜]` alongside `[NonUnitalNonAssocRing 𝕜]` and `[StarRing 𝕜]`.
Choose ordinary complex multiplication and conjugation but choose i for that
`One`. In size one the resulting diagonal matrix fails hermiticity.

The compiling interface adds a closed indexed proposition
`HermMat.StandardCase` with four constructors, indexing **all** the coefficient
operations, including the module. The model theorem eliminates it in Prop.
The old tag supplies the already declared normed space. Both resolve at all
four intended models, including any classical size zero. For the proof phase,
move this case distinction below the norm and make it the existing
`IsJBCase` gate (or supply its eliminator there). Use a genuine unital
coefficient ring or a proof `star (1 : 𝕜) = 1` for the raw matrix unit.
The fixed data formulas, public wrapper types and model norms survive both
repairs. The two generic obligations above require changing their hypotheses.
No Jordan proof should rely on the overly general obligations in the meantime.

The implemented algebraic proofs include multiplier commutation, full
polarization, the Peirce cubic and P₁=Uₚ. The power theorem, decomposition
laws, fusion table and model JB laws are tracked statement interfaces.
All four matrix families have kernel-checked reduction examples.

## Consumers and exact statements

HOS numbers below refer to Hanche-Olsen and Størmer, *Jordan Operator Algebras*,
in the project's local reference collection. Equation numbers in parentheses
refer to that book. Several effective estimates have their own proofs in the
nodes. The cited exact results specify the algebraic steps that those estimates
specialize, perturb or use on the source.

| Consumers | Exact assertion needed | Source |
|---|---|---|
| `t2-class-unit`, `t2-idempotent` | At defect zero the three norm laws, exact identity and completeness give a unital JB-algebra. In a nontrivial one the identity has norm one. The even tangent field proof of an idempotent for a perturbed algebra uses separate topology. | HOS 3.1.4, 3.3.10 |
| `t2-peirce`, `t2-reset-linf`, `t2-reset-bijective` | Commutation of L(a) with L(a²), cyclic sum of the three polarized commutators zero, product of powers of a single generator, and [Lₐ,Lᵦ] a derivation. For p²=p the multiplier satisfies 2L³−3L²+L=0. The polynomial projections split the carrier and recover Uₚ. | HOS 2.4.2–5, (2.32)–(2.35), 2.4.20, 2.5.5, 2.6.2 |
| `t2-rank2`, `t2-blocks`, `s-spin` | Complementary minimal projections have scalar diagonal corners. On the mixed space x²=λ(p+q), λ>0 for x≠0. Polarization and the direction p−q give the spin inner product. The resulting spin eigenvalues are a±‖v‖, cone a≥‖v‖ and norm abs(a)+‖v‖. | HOS 2.9.4(ii,iv), 2.9.7–8, 6.1.3, 6.1.6 |
| `t2-uniformity`, `t2-links`, `t2-assembly` | For a **finite** family of orthogonal idempotents summing to the unit, decompose into diagonal and unordered edge spaces. Nonincident spaces annihilate, adjacent edges multiply into their third edge, and the square of an edge lies on its two diagonals. The mixed projection for distinct p,q is 4LₚL_q. UₚA is the one-space with unit p and the zero-space is U₁₋ₚA. Orthogonal central corners give the maximum norm. | HOS 2.5.5–6, 2.6.2–5 and (2.70), 3.1.4, 3.3.10 |
| `t2-links`, `t2-blocks`, `t2-effective` | A strong connection is witnessed by an edge t with t²=p+q. Links sharing a vertex complete a triangle. For r≥3, chosen star links give matrix coordinates sending the prescribed diagonals and links to the standard ones. Transport along a permutation depends only on the two edge endpoints. With scalar self-adjoint coefficients and x* x≠0 for x≠0 the coefficient algebra is ℝ, ℂ, ℍ or 𝕆, with 𝕆 excluded for r≥4. Extension must agree on every old entry and respect reversal. | HOS 2.7.6–8, 2.8.1, 2.8.9–20, (2.87)–(2.89), (2.97) |
| `t2-effective` steps 2–3 | A nonsingular bilinear tensor on three real n-spaces yields n−1 independent tangent fields and hence n∈{1,2,4,8}. After correction to a norm-composing tensor and unitalization by two isometries, the quadratic alternative division algebra is isometrically ℝ, ℂ, ℍ or 𝕆. Only the latter conclusion follows by algebraic Hurwitz. | Adams Thm 1.1 and HOS 2.2.3–6 |
| `t2-reset-bijective`, `t2-effective`, `s-spin` | Finite formally real unital algebras have spectral frames. Decompose a frame into central components. Rank one gives a real line, simple rank two a spin factor and rank ≥3 a standard matrix algebra. An arbitrary contraction is a convex combination of diagonal sign symmetries in a spectral frame. Jordan isomorphisms preserve the square order and its unit norm. | HOS 2.9.3–8, 3.1.6–7, 3.2.4, 3.3.3, 3.3.10 |
| `t2-reset-bijective`, `t2-blocks`, `t2-effective`, `t3-repair-matrix`, `t3-repair-sums`, `t3-linear-general` | Real and complex self-adjoint operator norms, quaternionic complex realization, conjugation isometries, eigenbasis and rank-one maximizer, square roots, cutoffs, column norm, primitive tests and real trace duality. Normal quaternionic diagonalization also supplies logarithms of unitaries. On each special block Uₐb=aba. | HOS 2.3, 2.4.16, 2.9.2, 3.1.2, 3.2.4, Loring Cor. 2.6 via Thm 2.4(2) |
| `t2-albert-reset-structural`, `t3-albert-effective` | Albert is formally real, dim 27, with diagonal and three eight-dimensional edges. Its real trace satisfies Tr(Lₓ)=9 tr(x). Every automorphism preserves trace and norm. The structural reset needs bounded products of rotations fixing a frame and every orbit meeting the diagonal. | HOS 2.2, 2.6.5, 2.7.3–5, 2.9.2, 3.2.4, and the structural node steps 1–4 for the cost |
| `s-corner`, `t3-no-albert` | With the projected product, a positive unital projection on a JC-algebra has JC range. In the finite operator case compression by maximal invariant support is an isometric Jordan embedding. Albert admits no injective Jordan homomorphism even into an associative symmetrization with a different unit. | Effros–Størmer Lemma 1.2(2–3), Thm 1.4(1), HOS 2.8.5 |
| `t3-albert-effective` | Glennie's homogeneous degree-eight polynomial vanishes in every special algebra. For the specified three Albert contractions the value has square (p₁+p₃)/729 and norm 1/27. The transfer needs the coefficient mass ≤324 as well as a nonzero value. | McCrimmon Def. B.5.2, Thm B.5.3, §B.5.2, node step 1.3 |
| `t3-linear-general`, `t3-repair-linear-complex-C` | On three letters every reversal-fixed free polynomial is a Jordan polynomial. For a word of length k≤11 obtain a homogeneous expansion of w+rev(w) with coefficient mass ≤4000ᵏ. The tetrad on four distinct letters explains the restriction. | Cohn 1954 Thm 4.2, Scholium 4.3, quantitative induction in the node |
| `t3-repair-comm`, `t3-repair-spin-enc`, `t3-repair-sums`, `t3-repair-petz`, `s-spin` | Coordinatewise square order on finite sums, spin trace pairing ab+⟨v,w⟩, Lorentz self-duality, spin representation by anticommuting Hermitian symmetries and a dimension lower bound for such a representation. The same cone and states apply to the off-path spin decoder. | HOS 3.1.2, 3.3.3–10, 6.1.2–7, 6.2.1–2, joint sign spaces in `s-spin` step 6 |
| `t3-product-free` used by `t3-linear-general` | For a general unital JB-algebra C(a) has isometric real continuous functional calculus. Positive elements are squares, the cone is closed and proper, Uₐ preserves it, and the JB norm equals the order-unit norm. A positive unital map is contractive and satisfies Kadison's square inequality. | HOS 3.2.2–4, 3.3.3–10, then the node's partition-of-unity argument |

## File-level proof graph

Paths below are relative to `AlmostIdempotent/Jordan/` unless prefixed with
`../`. Each row names one Lean module (suffix `.lean` understood). The parent
column lists direct **project** imports for the completed proof library.
Mathlib imports are additional. A dash means Mathlib suffices. Sizes are
estimates of proof lines, not claims about existing code. L, M, H and VH mean
routine, moderate, difficult and research-sized Lean work. Modules above 400
lines are budgets to split into sublemmas as proofs land. **Core** marks a
compiling interface delivered here.

### Algebra and spectra

| Module | Parents | Contract and proof route | Lines / difficulty |
|---|---|---|---|
| **Basic** | — | `RealJordanAlgebra`, `leftMul`, positive `powSucc`, `quadraticRep`. Upgrade Mathlib's Jordan commutation to `Module.End`, cancel the factor two in Mathlib's polarization over ℝ, then induct on total degree as in 2.4.5. Include commuting multipliers for any two powers. | 170 / M |
| Hom | Basic | Product-preserving linear equivalences and embeddings. Start from `A →ₙₐ[ℝ] B`, with injectivity or bijectivity and a unit equation when needed. Transport U and each Peirce space by linearity. Automorphisms form a group under composition. | 150 / L |
| Quadratic | Basic | Triple product (half the outer polarization of U), fundamental formula U(Uₐb)=Uₐ Uᵦ Uₐ and derivation law for [Lₐ,Lᵦ]. Derive by polarization and the operator identities of 2.4.16–22. For a symmetry s, Uₛ is an involutive unital automorphism. Prove the specific multilinear identities used in (2.84–85) by Jordan identity expansions. | 380 / H |
| **Peirce** | Basic | Actual equivalence to the three multiplier eigenspaces, inverse addition, with coordinate maps 1−P½−P₁, 4(L−L²), 2L²−L. Derive the cubic by linearizing at p. Reduce compositions modulo the cubic to prove the inverse laws. Use 2.5.5 and polarized commutation for the four fusion statements. | 250 / M |
| Frame | Peirce, Quadratic | Finite orthogonal systems summing to a specified unit, minimal idempotents and frames. Index the joint direct sum by i≤j, using Uₚᵢ on the diagonal and 4LₚᵢLₚⱼ off diagonal. Sum the projections and verify each acts by its Kronecker delta. Establish the full edge table of 2.6.5 by the one-idempotent rules. | 350 / H |
| OneGenerated | Basic | The span of positive powers together with the unit is an associative commutative algebra **on the subspace**. Use product-of-powers and distributivity, obtain polynomial evaluation and finite-dimensional reducedness from Mathlib's `IsFormallyReal`. | 210 / M |
| Spectral | Frame, OneGenerated | A finite real unital formally real algebra has a spectral expansion x=∑λᵢpᵢ on a minimal frame, including a frame refining a given orthogonal system. Split the real reduced Artinian one-generator algebra into fields. Formal reality excludes a complex field factor. Refine in Peirce one-corners by dimension induction. Prove minimal iff nonzero with scalar corner. HOS 2.9.3–4. | 380 / H |
| SquareCone | Spectral | Define the order relation by `IsSquare (y - x)`. Show minimal compressions of squares are nonnegative scalar multiples of p. Deduce coefficientwise positivity in a spectral frame and that sums of squares are single squares (2.9.4(iv–vii)). Obtain a generating salient cone and Archimedean order unit. | 260 / H |
| **JBAlgebra** | Basic | The Banach hierarchy, proof-only `IsJBNorm`, data-preserving constructor `UnitalJBAlgebra.ofLaws` and coherence checks. Use the existing concrete metric, group and real action at each construction. | 90 / L |
| FiniteOrderNorm | SquareCone, JBAlgebra, Models/JordanNorm | The set defining `jordanNorm x` on a spectral frame is exactly t≥0 with abs(λᵢ)≤t for every i. Obtain the sup norm on that frame (zero for the empty frame). Use order intervals for subadditivity, symmetry and scaling, then 3.1.6 for submultiplicativity by polarization, square norm and square monotonicity. Return an explicit group norm, normed space and complete JB structure on the supplied data using finite-dimensional completeness. | 320 / H |
| FunctionalCalculus | JBAlgebra, OneGenerated | Close C(a) in norm, extend associativity by continuity. Complexify this associative JB-algebra with norm ‖x²+y²‖½, establish the commutative C*-identity and use Mathlib's Gelfand representation. Export an isometric real calculus on the compact spectrum sending the coordinate to a. HOS 3.2.2–4. | 650 / VH |
| JBOrder | FunctionalCalculus, Quadratic, Models/JordanNorm, ../OrderUnit/Defs | Prove squares are exactly the positive-spectrum elements. Follow HOS 3.2.8–11 and 3.3.4–6 (invertibility, perturbation, and a path of positive invertibles) to show closedness and U-positivity, then cone addition and salience. Return an explicit partial order, `IsOrderUnitNormed 1` in that order and ‖x‖=jordanNorm x. Obtain `IsFormallyReal` by salience and the square norm. | 650 / VH |
| PositiveMap | JBOrder | A unit-preserving square-positive real linear map is contractive, and (Sa)²≤S(a²). Use interpolation of the identity and square by hat functions in C(a) and ∑ U_(b−λᵢ1) Fᵢ≥0. Specialize to finite models without a dimension constant. | 180 / M |
| Products | JBAlgebra | Build unital JB instances for binary products and finite dependent functions with Mathlib's maximum/sup norm. Check contraction and monotonicity coordinatewise, exchange squaring with finite sup of nonnegative reals. Test the empty product, which has 1=0. | 150 / M |

### Coefficients and fixed models

The following factoring of `Models/HermMat` is necessary when its proofs are
filled in. Algebraic proofs about the fixed raw carrier must precede its
`NormedAddCommGroup` declaration. Importing `Models/Instances` back into the
existing norm file would make the build cyclic. The present interface commit
adds no imports to the fixed model files.

| Module | Parents | Contract and proof route | Lines / difficulty |
|---|---|---|---|
| Models/JordanNorm | — | Existing real infimum, with the explicit t≥0 conjunct. All norm equality theorems use this definition. | 35 / L |
| Models/Octonion | — | Existing pairs of quaternions with their designated unit, conjugation and Cayley–Dickson product. Prove the pending additive, distributive and star laws by component extensionality, preserving component reductions. | 150 / M |
| Models/OctonionNorm | Models/Octonion | N(a,b)=normSq(a)+normSq(b), x* x=N(x)1, N(xy)=N(x)N(y), both alternative laws, Moufang identities, and commutant of all left multipliers consists of right real scalars. Expand in quaternions, cancel real-part cross terms. For the commutant evaluate at 1 and test i,j,ℓ. Use √N as Euclidean length. | 350 / H |
| Models/HermMat/Defs | Models/Octonion, Models/JordanNorm, ../ForMathlib/Quaternion | Factor out existing carrier, `Albert`, additive group, module, symmetrized product, true matrix unit, raw norm and closed case gate. Prove scalar and matrix closure entrywise, (XY)*=Y*X* uses only the binary product. Add linear coordinate injections and finite-dimensional instances for the four coefficient types. | 230 / M |
| Special | Basic, Hom | Symmetrization of a real associative algebra, embeddings, `Uₓ y = xyx`, commutator of multipliers = ordinary double commutator/4. Use Mathlib `SymAlg` and a locally fixed inverse of 2, or evaluate explicit polynomial identities via the forgetful map. Define algebraic speciality via an embedding, JC realizability via a closed isometric operator realization. | 180 / M |
| Models/Classical | Models/HermMat/Defs, Special | Hₙ(ℝ/ℂ/ℍ) is real Jordan, with the given unit, and formally real. Embed the existing matrix product into associative symmetrization. For a finite sum of squares take real trace, Tr(x²)=∑abs(xᵢⱼ)². Handle n=0,1. | 200 / M |
| Models/Albert | Models/HermMat/Defs, Models/OctonionNorm, Basic | H₃(𝕆) is Jordan (2.7.3–5), formally real by the same real trace argument (2.9.2). Use the three-edge expansion and alternativity. A fallback is the fully polarized identity on a fixed real basis with exact rational structure constants and proved multilinear extension. Supply dim 27 and standard basis product, including orientations. | 370 / H |
| Models/HermMat | Models/Classical, Models/Albert, FiniteOrderNorm | Public existing module. Eliminate the repaired case gate, apply the norm theorem **before** installing the normed group. Obtain map_zero, add_le, neg, separation and norm_smul from the raw infimum theorem. Reduce the norm field back to the original `jordanNorm`. | 100 / M |
| Models/SpinFactor | — | Fixed product and norm. Prove the four additive norm fields via abs, the Euclidean triangle inequality and nonnegativity. Homogeneity follows componentwise. Use the underlying linear equivalence for finite dimension. | 145 / L |
| Models/SpinGeometry | Models/SpinFactor, JBAlgebra | Square and polarization formulas, primitive pair (1,±u)/2 for a unit vector, Lorentz cone and normalized trace-state pairing. Eigenvalues a±‖v‖ give the spectral norm and positive square root. Check v=0 separately. S₀≃ℝ and S₁≃ℝ×ℝ also satisfy the JB laws. | 220 / M |
| **Models/Instances** | Models/HermMat, Models/SpinFactor, JBAlgebra (add Models/SpinGeometry for proofs) | Assemble proofs for exactly the prescribed models via `ofLaws`. No algebraic or analytic data are filled by a proof hole. Compiled reductions cover the spin product, complex matrix norm and Albert unit. | 85 / L after predecessors |
| Models/Model | Models/HermMat, Models/SpinFactor | Fixed reducible product type. After importing Products and Models/Instances, infer its structure from the factors. Write model checks in a consumer importing those modules, with no instance on `JBModel s`. | 60 / L |
| Models/MatrixSpectrum | Models/Instances, ../Inputs/QuaternionSpectrum, JBOrder | Identify square order with operator positivity; functional calculus gives square roots and real diagonalization. Identify `jordanNorm` with the operator norm on real/complex Euclidean space and with the operator norm after the quaternionic complex realization. Prove conjugation isometry, spectral projections, rank-one norm tests, principal compressions and the single-column norm. Work with explicit operators, keeping scoped matrix norms out of instances. | 350 / H |
| Models/MatrixRotations | Models/MatrixSpectrum, Hom, Quadratic | Each classical conjugation used in the reset (SO, U, compact Sp) is an exponential of a sum of inner derivations with total cost ≤200, with the low-rank cases handled as in reset step 3. Use real rotation planes, complex diagonal angles and shifts, and paired quaternionic commutators. Show the sign/permutation action on the diagonal and reduction of an orbit to a diagonal representative. | 340 / H |
| Models/MatrixStates | Models/MatrixSpectrum, Models/SpinGeometry | Rank-one evaluations detect positivity and norm, with r τ(uu*∘x)=u*xu for a unit column. A real quadratic form invariant under the finite group of right complex or quaternion units has a unique Hermitian representing matrix. Prove its symmetric representing operator commutes with the real span of that group. Identify H₂(F) with the spin space on ℝ⊕F by its traceless square, including the low-rank repair reductions. | 220 / M |
| Models/SpinRepresentation | Models/SpinGeometry, Special | Pauli tensor products give spin generators. Extend the vector generators linearly, verify anticommutation implies positivity, isometry and multiplicativity. For m=2k or 2k+1 a unital embedding on nonzero complex H needs dim H≥2ᵏ by commuting pair-products and sign flips. For m=1 a faithful representation of the whole split algebra requires both summands. | 300 / H |
| Models/AlbertRotations | Models/Albert, Models/Instances, Quadratic, Frame, Hom | Identify the trace of Lₓ and the action on all edges. Exponentiate multiplier commutators. Clear a row of a trace-one projection, reduce to a frame stabilizer, and use the orientation and scalar-commutant argument. Prove total cost ≤9π and diagonal orbit representatives as in structural steps 1–4. Feed the Haar average in Resets. | 550 / VH |

### Coordinatization, classification and polynomial identities

| Module | Parents | Contract and proof route | Lines / difficulty |
|---|---|---|---|
| Coordinates/StrongConnection | Frame, Quadratic | Define connection on orthogonal p,q by a half-half witness t²=p+q. For three orthogonal idempotents and two incident links construct the third as twice their product, using (2.84–85). Allow a residual idempotent and work inside the corner of the sum. | 180 / H |
| Coordinates/MatrixUnits | Coordinates/StrongConnection, Hom | Starting with a choice of star at index 1, form tᵢⱼ and sᵢⱼ=tᵢⱼ+∑ₖ≠ᵢ,ⱼpₖ. Derive their tables. Prove U(sᵢⱼ) implements the transposition and the corresponding symmetric group action on ordered edges is determined by endpoints. HOS 2.8.8, 2.8.10–14. | 370 / H |
| Coordinates/Coefficient | Coordinates/MatrixUnits | Coefficients are equivariant families of ordered-edge elements. Evaluation at an edge is a linear equivalence, reversal gives star, and (xy)ᵢⱼ=2xᵢₖ∘yₖⱼ. Endpoint invariance proves independence of the intermediate index. Identify the fixed points of star with the diagonal corner. HOS 2.8.15–18. | 340 / VH |
| Coordinates/Isomorphism | Coordinates/Coefficient, Models/HermMat/Defs | Sum the diagonal and upper-edge maps to give an explicit unital Jordan isomorphism Hᵣ(R)→A, r≥3. Prove multiplicativity using the mixed table, then bijectivity using joint projections (2.8.19). The inverse carries the chosen star to standard units. Coefficient algebras at this level have a unit and bilinear multiplication, possibly nonassociative. | 320 / VH |
| Coordinates/Extension | Coordinates/Isomorphism | An identified old corner of rank ≥3 with chosen real anchors extends over one strongly connected new line after choosing its star link. Restrict ordered families to old indices, show reversal and multiplication commute with restriction, and extend the induced coefficient isomorphism entrywise. Export agreement on the **entire** old corner and both anchors, as in `t2-blocks` step 3. | 260 / H |
| Coordinates/Hurwitz | Models/OctonionNorm | Classify a nonzero quadratic alternative real unital division algebra (2.2.6). Prove two-generated associativity and the Moufang rules. Polarize imaginary squares to obtain the inner product, successively adjoin orthogonal imaginary units to build ℂ, ℍ, 𝕆, then use an associator to rule out the next doubling. For a multiplicative Euclidean norm prove the normalized algebra isomorphism preserves norm by the quadratic equation. | 650 / VH |
| Coordinates/MatrixCoefficients | Coordinates/Isomorphism, Coordinates/Hurwitz | Three rows force alternativity (and nuclear self-adjoint entries), four force associativity by matrix unit tests (2.7.6). Under R_sa=ℝ1 and x* x≠0 for x≠0 derive the quadratic equation and inverse, then identify the involution as conjugation. Export the possible edge dimensions and the rank-four exclusion, HOS 2.7.7–8. | 300 / H |
| Classification | Coordinates/MatrixCoefficients, Spectral, Models/SpinGeometry, Models/Model, Products, Models/Instances, JBOrder | On a minimal frame, strong connection (with equality added) is an equivalence; its class sums are central. Split the corresponding ideals. Identify rank-one components with ℝ, simple rank-two via polarization with Sₘ, and higher rank via coordinates. Package a `ModelSpec` and a unital isometric product-preserving linear equivalence to its `JBModel`. The finite formally real version first supplies the order-unit norm. Empty types of summands cover the zero algebra. | 380 / H |
| Polynomial/Words | Special | Use `FreeAlgebra ℝ (Fin k)` with `Mathlib.Algebra.Star.Free` for word reversal. Represent a Jordan monomial by a binary tree, evaluate by the symmetrized product, and evaluation at model/ambient tuples commutes with the expansion. Track length and the sum of absolute coefficients before collecting like trees. | 160 / M |
| Polynomial/Cohn | Polynomial/Words | Model Cohn 4.2 by spanning each reversal orbit sum on ≤3 letters by Jordan trees of the same degree. Rotate and swap endpoints modulo lower-length expansions. Two positions agree at degree ≥4, so their odd interchange fixes the word; divide by two. General induction gives membership, counting at most (2k−3)(2k+1) moves gives the stated bound up to k=11. Scholium 4.3 is explanatory only for this proof. | 320 / H |
| Polynomial/Glennie | Polynomial/Words, Quadratic | Define G=H(x,y,z)−H(y,x,z) with H={UₓUᵧz,z,2xy}−UₓUᵧU_z(2xy), using twice the usual Jordan triple here. Expand in the free associative algebra and cancel under x↔y. Export degree 8 and coefficient mass ≤324 as separate lemmas. | 200 / M |
| Models/AlbertExceptional | Models/Albert, Models/Instances, Polynomial/Glennie | Evaluate G at x=p₁−p₃, y=(i[12]+j[13]+ℓ[23])/3, z=(1[12]+1[23])/2 using the fixed Cayley–Dickson convention. Prove it equals (kℓ)[13]/27 by exact rational computation with proved coordinate lemmas. Square it to compute its norm. Functoriality and the special identity now exclude any injective Jordan hom into an associative symmetrization, recovering 2.8.5, including nonunital embeddings. | 230 / H |

### Non-Jordan inputs and integration

| Module | Parents | Contract and proof route | Lines / difficulty |
|---|---|---|---|
| ../Inputs/QuaternionSpectrum | ../ForMathlib/Quaternion | Loring Cor. 2.6. A quaternionic normal matrix admits a quaternionic orthonormal basis of right eigenvectors, with eigenvalues in a fixed complex slice. Realize the quaternionic right module over that slice with its commuting antiunitary structure, take a complex eigenvector and split off its invariant quaternionic line and orthogonal complement. Induct. Hermitian eigenvalues are real. | 400 / H |
| ../Inputs/EvenTangentField | — | A continuous even tangent field on a finite-dimensional unit sphere vanishes somewhere. Normalize a putative nonvanishing field, homotope to the identity, and factor through the antipodal quotient, of mod-two degree zero. Include the one-dimensional ambient case. Used by `t2-idempotent`. | 500+ / VH |
| ../Inputs/Adams | — | For n>0 the number of independent tangent fields on Sⁿ⁻¹ is ≤ρ(n)−1 (Adams 1.1). Export the consequence for an everywhere nonsingular bilinear tensor by projecting n−1 independent columns to the tangent spaces. This requires a separate topology development, e.g. the real K-theory obstruction in Adams, and the elementary ρ(n) arithmetic. The corrected composition algebra in the following node step already uses the dimension bound. | thousands / VH |
| ../Inputs/EffrosStormer | Special, JBOrder, ../Ambient/Kadison | Positive unital projection on a JC-algebra ⇒ its range in product P(a∘b) has an isometric Jordan realization. Prove the support-compression identities of Lemma 1.2 in the enveloping JW-algebra, then restrict as in Thm 1.4(1). The finite B(H) specialization uses a maximal-support invariant density and Kadison as in `s-corner`. The general theorem serves the quotient C*-algebra in the qualitative Albert argument. | 700+ / VH |

The non-Jordan input rows are proof projects. A named theorem with a tracked
proof obligation is an interface milestone. Removing its obligation requires
a proof inside Lean. Cohn, Hurwitz and Glennie belong in the Jordan tree
because they deliver algebraic structure or identities used by the proofs.
The approximate arguments, ultraproduct construction, averaging estimates,
and rational local product certificates belong to their consumer layers.
For example, the finite certificate in `t2-effective` step 7 verifies a
specific polynomial test. Its explanatory ideal-search remark uses anchored
coordinatization. The effective bound does not require formalizing that
unbounded search. Likewise the finite Glennie contradiction and the general
positive-projection contradiction provide independent consumers of speciality.

## Decisions and checks for proof workers

* **One carrier and one set of operations.** Lean merges the repeated fields
  when extending the algebraic and analytic parents. The examples in
  `JBAlgebra` check definitional equality of the two projections to the
  module and additive group, the chosen norm, and both routes to the
  multiplication. The model constructor takes a proposition about a supplied
  product, unit and normed space. Its fields for data use those exact
  arguments. A single opaque placeholder of type `UnitalJBAlgebra A` would
  hide the product and norm from reduction.
* **Unitality.** Mathlib has `NonAssocCommRing` and `NonAssocRing`.
  `MulOneClass` adds precisely the distinguished unit required here and
  supplies `one_mul` and `mul_one`. The unital ring classes also require nat
  and int casts. `IsUnital.toNonAssocCommRing` chooses a unit via an
  existence proof, which would lose the concrete matrix and spin reductions.
  In algebra-only theorems use an explicit unit with its laws, or `[One A]`
  with `Std.LawfulIdentity (α := A) (· * ·) 1` for the established product.
  The latter is already synthesized from `MulOneClass`. Introducing a
  second abstract multiplication binder would change the theorem.
* **Exactness and order.** A second bilinear multiplication on a model goes
  into the explicit approximate-map APIs. Order means that the difference
  is a square. Use a named `PartialOrder` locally in proofs and prove
  compatibility with ambient Loewner order in each realization. The
  norm includes the zero space; impose `Nontrivial` for norm-one units,
  nonempty spectra with maxima, and primitive elements. Avoid a global
  finite-formal-reality → normed-space instance that could compete with an
  existing concrete metric. Use finite spectral/order lemmas on raw data
  before appealing to completeness for that norm.
* **Dimensions and universes.** The abstract hierarchy and its endomorphisms
  are universe-polymorphic. The temporary closed case code lives in
  `Type`, the universe of the four actual models. A classification theorem
  for `A : Type u` should return an equivalence across universes to a small
  model. For speciality formulate no-embedding results for every target
  universe. For corner arguments use a finite frame index and arbitrary
  ambient dimension. Restrict finite dimension only where splitting or
  eigenbasis selection needs it.
* **Cost and regressions.** Give tactic proofs a concrete matrix entry or
  tree to normalize. Do linear algebra on small spans, and evaluate the
  exceptional identity at the fixed sparse witness. Expanding general
  symbolic 27-coordinate products or normalizing nested endomorphism
  instances globally is expensive. Compile the four model families, the
  empty product and dependent finite functions, and insist on `rfl` for
  parent paths and the concrete defining formulas. The future Products
  module should infer `UnitalJBAlgebra (JBModel s)` through its reducible
  product. Avoid a shortcut instance with that head, including on the
  reducible name `Albert`.
* **Proof order.** Stabilize the matrix gate and unit hypotheses first, then
  separate raw data, algebraic proofs, finite order norm and model instance
  assembly. In parallelizable parts of the graph, classification and
  coordinatization need only finite frame algebra, whereas general C(a) and
  JB order need completeness. The general order proof cannot use the finite
  classification of a Banach ultraproduct. Track degrees and coefficients
  in polynomial evaluation from the outset; a qualitative polynomial
  membership or exceptionality theorem alone cannot supply an effective
  threshold.

## Polynomial identities: obligations

### Quantitative Cohn expansion

Cohn 1954, Theorem 4.2 (p. 259), puts reversal-fixed elements in the
Jordan algebra generated by fewer than four free generators over a field
of characteristic different from two. Cohn writes the half-sum of a word
and its reverse. Over ℝ the full sum used in the nodes follows by
multiplying by two. Scholium 4.3 gives the four-distinct-letter obstruction.
The cutoff at eleven and the coefficient bound in
`JordanPolynomial.exists_cohn_expansion` are additional assertions from
`t3-linear-general`, step ⟨1⟩4. The complex repair node uses the same
qualitative theorem and gets its numerical bound by a separate determinant
argument. The Lean statement uses the positive-degree part of the unital
free associative algebra. The empty word gives twice the unit and transfers
exactly in step ⟨2⟩4. A unit term for this full reversal sum would have mass
2, whereas the power bound at degree zero is 1.

Write `S(w)` for the full reversal sum and `B = 4000`. Induct strongly on
positive length `k ≤ 11`.

1. For lengths one and two use twice a variable and twice a binary product.
   For length three use the polarized sandwich
   `atb + bta = 2(a ∘ (t ∘ b) + b ∘ (a ∘ t) − t ∘ (a ∘ b))`.
   Each term has three leaves and the mass is at most 6.
2. Expand the sums of consecutive reversal sums for the two moves
   `au ↔ ua` and `aub ↔ bua`. The right sides are `2a ∘ S(u)` and
   `aS(u)b + bS(u)a`, respectively. The induction hypothesis and polarized
   sandwich give a homogeneous polynomial of degree `k` and mass at most
   `6B^(k−1)` for either move, including inverse rotations.
3. For `k ≥ 4`, find two equal letters by pigeonhole on `Fin 3`. Exchange
   their positions by a sequence of `2d−1` adjacent swaps, where `d` is
   their distance. Realize each swap by rotating the pair to the endpoints,
   exchanging endpoints, and rotating back. Each block has odd length and
   costs at most `2k+1` moves. The resulting path is odd, ends at the original
   word, and uses at most `(2k−3)(2k+1) ≤ 483` moves in the required range.
4. Take the alternating sum of the polynomials for the moves. The
   intermediate reversal sums cancel and the endpoints give `2S(w)`.
   Scaling by one half gives mass at most `483 · 6 B^(k−1) / 2 ≤ B^k`.
   Use `lift_expand` and `lift_wordEval` for substitution into the model
   and ambient associative algebras.

### Glennie identity and the Albert evaluation

The tree expansion uses the quadratic representation and the triple
normalization of McCrimmon Definition B.5.2. The degree and mass follow by
composing the bookkeeping lemmas. The special identity uses the associative
sandwich and the triple `abc + cba`, then cancels the associative words as
in Theorem B.5.3. Evaluation commutes with the linear embedding, so the
same identity holds on its domain.

The Albert evaluation belongs in `Models/AlbertExceptional`. For the tuple
in `t3-albert-effective`, compute the three sparse products in the triple
and the nested quadratic action with the fixed Cayley–Dickson convention.
Use the weight `(3,3,2)` in `(x,y,z)` to divide the unscaled value by
`3³ · 2²`. Certify the full value `(kℓ)[13]/27` and square it to obtain
`(p₁+p₃)/729`.
## Algebra and spectra: obligations

The table below tracks proof bodies in the algebra-and-spectra interfaces added after
the core modules. Each row names one Lean theorem. L denotes a short reduction,
M a focused proof, and H a longer algebraic identity or corner calculation.
Hom and Products compile without proof holes. The generated rings, order,
norms, quadratic extension, and Peirce equivalence all specify their operations.
The continuous calculus chooses a witness of a proposition that specifies its
codomain, action on the coordinate, multiplicativity, scalar action, and norm.

Two points affect downstream use.

* A frame refining a prescribed orthogonal system need not diagonalize an arbitrary
  element. In the real symmetric two-by-two matrices take the two coordinate
  projections and the matrix with both off-diagonal entries one and diagonal zero.
  The coordinate frame is already minimal. The spectral theorem refines an initial
  system **on which the element is diagonal**. Independent refinement is available
  for every prescribed system.
* The hypothesis of the finite norm constructor is algebraic. The constructor is
  named and its output norm reduces to the original infimum. In the zero algebra
  every nonnegative radius is admissible and the norm is zero. In the general
  order-unit predicate the infimum ranges over all real radii, so its zero-algebra
  proof also uses Mathlib’s real infimum of the unbounded-below set of all reals.

The initial matrix-gate warning above describes an earlier checkout. At commit
`425c352` the fixed matrix unit uses a unital coefficient ring and the norm
instances already use the closed `HermMat.StandardCase` gate.

### Quadratic

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `quadraticRep_add_apply` | 2.4.16 | L | Expand the three multipliers by bilinearity and collect mixed terms. |
| `triple_mul` | 2.4.20 (2.42) | M | Expand all triple products. Apply the four-slot polarization in Basic with the permutations used in (2.42). |
| `fundamental_formula` | 2.4.18 | H | Apply both sides to a fresh variable. Certify the resulting identity in multidegree (4,2,1) by linear combinations of the polarized Jordan identity substituted into commutative binary trees of that degree. |
| `quadraticRep_mul_self` | 2.4.17 | H | Expand on two generators. Reduce the degree-six identity by substituting products in the polarized Jordan identity and multiplying lower-degree identities by the two generators. |
| `innerDerivation_mul` | 2.4.20 | M | Expand the commutator on a product. Subtract the polarized identities with the two multiplier arguments interchanged. |
| `four_smul_mul_mul` | 2.8.10 (2.84) | M | Use (2.42) with a repeated outside argument and collect the two mixed multipliers by the four-variable polarization. |
| `four_smul_sq_mul` | 2.8.10 (2.85) | L | Specialize (2.84) at equal edge arguments and use the defining formula for the diagonal triple. |
| `quadraticRep_involutive` | 2.4.18, 2.8.6 | M | Use the fundamental formula with middle argument one to get U(s)² = U(s²), then use s² = 1. |
| `quadraticRep_symmetry_mul` | 2.4.17, 2.8.6 | M | Square compression at s² = 1 gives preservation of squares. Polarize over the reals. |

### Frame

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `jointProj_mem` | 2.6.5 (2.70) | M | Use the Peirce cubic on the diagonal. For distinct orthogonal points use commuting multipliers and the one-space of their sum. |
| `sum_jointProj` | 2.6.5 | M | Expand the square of the sum of all multipliers. Separate equal indices and pair the two orders of each strict pair. |
| `jointProj_component` | 2.6.5 | M | Compute eigenvalues on each component. A joint half-space lies in the zero-space at every other point by orthogonality to the sum of the endpoints. |
| `joint_mul_disjoint` | 2.6.5 | M | Group the endpoints of the first pair into an idempotent. The factors belong to its one- and zero-spaces. |
| `joint_mul_incident` | 2.6.5 | M | Apply one-idempotent fusion at each outside endpoint. Use diagonal/half fusion when a pair repeats its endpoint. |
| `joint_mul_same` | 2.6.5 | M | Work in the one-space of the sum of the endpoints. Extreme-space fusion at one endpoint rules out the mixed component. |

### OneGenerated

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `commute_leftMul_powSucc` | 2.4.5 | M | Use (2.35) at the generator and its lower powers to express every multiplier as a polynomial in the commuting multipliers of a and a², as in HOS 2.4.5(ii). |
| `generated_eq_span` | 2.4.5 | M | The power span contains the two generators and is multiplicatively closed by products of powers. Induction puts each power in the generated subalgebra. |
| `generated_assoc` | 2.4.5 | L | Use span induction in each of the three slots and add exponents on the spanning powers. |
| `generated_formallyReal` | 2.9.4(i) | L | Induct on a sum of nonzero squares and coerce to the ambient algebra. Subtype injectivity preserves nonzeroness. |

### Spectral

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `algebraMap_surjective_of_formallyReal` | 2.2.6, 2.9.4(ii) | L | Apply Real.nonempty_algEquiv_or. In the complex branch pull back i² + 1² = 0. |
| `exists_equiv_real_pi` | 2.9.3–4 | M | Apply IsArtinianRing.equivPi using Mathlib’s reducedness instance. Each field factor inherits formal reality by extension by zero in the product. Identify its scalars using the preceding field lemma. |
| `minimal_iff_scalar_corner` | 2.9.4(ii) | H | Apply the finite product-of-fields result to the algebra generated by a corner element with corner unit p. A nontrivial product gives a proper subprojection. For the converse a scalar idempotent has coefficient zero or one. |
| `exists_diagonal` | 2.9.3–4(iii) | M | Pull the coordinate delta idempotents back to the generated algebra and coerce them into the ambient space. |
| `exists_refining_frame` | 2.9.4(iii) | M | Discard zero entries. Split any nonminimal p into q and p−q. Nonzero orthogonal idempotents are linearly independent by multiplication by each idempotent, bounding the number of splits by the dimension. |
| `exists_spectral_frame` | 2.9.4(iii) | L | Refine the initial diagonal system and pull the coefficients back along the fiber map. Reindex its finite sums. |

### SquareCone

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `edge_sq` | 2.9.4(iv) | M | Use fusion inside the corner of p+q and the two scalar corner criteria. Commutation of the edge with its square forces equal coefficients. Formal reality gives the sign and strictness. |
| `compress_sq` | 2.9.4(v) | M | Extend p to a frame by refining the system (p,1−p). Decompose the argument and use fusion to retain only squares of components incident to p. Apply the edge-square lemma. |
| `isSquare_diagonal_iff` | 2.9.4(vi) | L | Compress at each minimal point for necessity. Square the diagonal of coordinate square roots for sufficiency. |
| `isSquare_of_isSumSq` | 2.9.4(vii) | M | Diagonalize the sum. Induct on its square-sum expression to show nonnegativity in each minimal compression. |
| `exists_sub_squares` | 3.1.7 | L | Split the spectral coefficients into positive and negative parts and take coordinate square roots. |
| `finite_unit_bounds` | 3.1.7 | L | Choose a common nonnegative upper bound for the absolute coefficients and use the diagonal square test. |
| `finite_archimedean` | 3.1.7 | L | Use one frame for x and all its scalar shifts. A coefficient bounded above by every positive real is nonpositive. |

### FiniteOrderNorm

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `admissible_diagonal_iff` | 2.9.4(vi), 3.1.7 | L | Expand each scalar unit bound in the frame and apply the diagonal square test twice. |
| `jordanNorm_diagonal` | 3.1.7 | L | Identify the admissible set with the closed upper interval starting at the finite supremum in the nonnegative reals. Its infimum is the endpoint, including for no indices. |
| `jordanNorm_le_iff` | 3.1.7 | L | Choose a spectral frame and combine the admissibility criterion with the supremum formula. |
| `diagonal_sign_convex` | 2.9.4(iii), 3.1.7 | M | Give each sign pattern the product of its one-coordinate weights (1±cᵢ)/2. Sum the independent factors for total mass and each first moment. Orthogonality squares each sign diagonal to one. |
| `jordanNorm_add_le` | 3.1.6–7 | L | Add the two attained order intervals using closure of the square cone under addition. |
| `jordanNorm_smul` | 3.1.7 | L | Use the same frame and multiply all absolute coefficients by the absolute scalar. |
| `eq_zero_of_jordanNorm` | 3.1.7 | L | Every absolute spectral coefficient is bounded above by the zero supremum. |
| `jordanNorm_sq` | 3.1.6 | L | Square a spectral expansion and commute the finite maximum of absolute values with squaring. |
| `jordanNorm_sq_le` | 3.1.6 | M | Use the attained upper bound for the sum of squares. Removing the second positive summand gives an upper bound for the first. |
| `jordanNorm_mul_le` | 3.1.6 | M | Normalize both nonzero inputs. The squares of their half-sum and half-difference lie between zero and one. Their difference is the product and lies between minus one and one. |

### FunctionalCalculus/Closure

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `continuous_jordan_mul` | 3.1.4 | L | Apply the continuous bilinear map criterion to the left multiplier map and the JB product estimate. |
| `mul_mem_closedGenerated` | 3.2.3 | L | Use two-variable closure induction with the product continuity and closed target submodule. |
| `closedGenerated_assoc` | 3.2.3 | M | In three closure inductions take the closed equality locus of the two continuous bracketings and use algebraic associativity on the dense subalgebra. |

### FunctionalCalculus/Complexification

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `complexNorm_bounds` | 3.2.2 (3.2) | L | For the lower bound apply square monotonicity twice. For the upper bound apply the triangle inequality and compare the square root with the sum of the two norms. |
| `complexNorm_mul` | 3.2.2 | M | The sum of squares of the product coordinates factors into the product of the original sums of squares by associativity. Apply the real JB product bound. |
| `complexNorm_add` | 3.2.2 (3.3) | M | Bound the real cross term by the product of the two norms, using that adding the square of the imaginary cross term increases the squared norm. Expand the candidate triangle inequality after squaring. |
| `complexNorm_scalar` | 3.2.2 | L | Expand the rotated coordinates. The mixed products cancel and leave the squared complex modulus times the old sum of squares. |
| `complexNorm_star_mul` | 3.2.2 | L | The imaginary coordinate vanishes and the real coordinate is the sum of squares. Use the JB square norm. |
| `complexified_complete` | 3.2.2 | M | The two coordinate estimates give a uniform equivalence with a product of two copies of the closed subspace. Transfer completeness. |

### FunctionalCalculus

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `range_characterValue` | 3.2.3–4 | M | A real element has real character values since it is self-adjoint. Invertibility of a real shift in the complexification is equivalent to real invertibility by conjugating its unique inverse. Use the Gelfand spectrum theorem. |
| `injective_characterValue` | 3.2.4 | M | Characters agreeing on the generator agree on real polynomials, on their closure by continuity, and then on both coordinates by complex linearity. |
| `exists_realGelfand` | 3.2.2 | M | Restrict gelfandStarTransform and its inverse to the conjugation-fixed subrings. On the source these are the real coordinates, on the target the real-valued functions. |
| `norm_characterValue` | 3.2.2 | L | Use gelfandTransform_isometry on the real axis. The first coordinate inclusion and the inclusion of real functions in complex functions both preserve norms. |
| `exists_continuousCalculus` | 3.2.4 | M | The continuous bijective generator evaluation from the compact character space to the real spectrum is a homeomorphism. Pull back functions and invert the real Gelfand transform. Evaluate on the coordinate. |

### JBOrder/Invertibility

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `quadraticRep_inverse` | 3.2.8–10 | M | In C(a) compute U(a)(c²)=1 for c the inverse. The fundamental formula gives a two-sided inverse for U(a), then U(U(a)c)=U(a)U(c)U(a) identifies it with U(c). |
| `jordanInvertible_iff` | 3.2.8 | M | For the converse a bijective bounded U(a) is bounded below by the Banach inverse theorem. If zero is spectral, normalized bump functions near zero in C(a) contradict that lower bound. |
| `spectrum_continuousCalculus` | 3.2.4, 3.3.3 | M | In C(K) the closed unital algebra generated by f is the pullback of C(f(K)), by real Stone–Weierstrass and compactness. Invert scalar shifts there. |
| `isSquare_iff_spectrum_nonneg` | 3.3.3 | L | Apply spectral mapping to squaring and apply the continuous real square root for the converse. |
| `invertible_of_near_square` | 3.3.4 | M | Conjugate the perturbation by U of the inverse positive square root. Its norm is less than one by the quadratic operator bound. Invert the shift in the singly generated algebra and conjugate back. |
| `square_shift` | 3.3.5 | L | Use the scalar functions s+t and 1/(s+t) on the nonnegative spectrum. Bound the reciprocal by 1/t. |

### JBOrder/Cone

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `isClosed_squares` | 3.3.5 | M | For a convergent sequence of squares, fix a positive scalar shift. The uniform inverse bound and perturbation lemma make the shifted limit invertible. This excludes every negative spectral value. |
| `square_open_at_invertible` | 3.3.6 | M | Apply the perturbation bound to all nonnegative shifts of the invertible square. Their inverse norms are uniformly bounded by its inverse norm. Exclude negative spectrum throughout the resulting ball. |
| `quadraticRep_square_of_invertible` | 3.3.6 | M | Join b to one by its affine segment in C(b) and apply U(a). The path consists of invertibles. The positive parameters form an open and closed subset containing the endpoint. |
| `quadraticRep_invertible_square` | 2.4.17, 3.3.6 | M | Let c be the positive square root of b. U(c)U(a)b is the square of U(c)a. Apply the previous invertible-multiplier result to U(c inverse) on a positive square, first adding a small scalar unit to make that square invertible, then taking the limit. |
| `isSquare_quadraticRep` | 3.3.6 | L | Approximate b by positive invertible scalar shifts and use continuity and closedness. |
| `isSquare_add` | 3.3.7 | M | For each positive shift c of the first square use U of its positive root on the positive invertible shift of one by U of the inverse root applied to the second square. Exclude every negative spectral value of the sum. |
| `squares_salient` | 3.3.7 | L | The spectra of x and −x are opposite. If both are nonnegative then the coordinate has norm zero in the isometric calculus. |

### JBOrder

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `norm_le_iff_square_bounds` | 3.3.10 | L | Apply spectral mapping to the two scalar translates and read the uniform bound on the coordinate. |
| `norm_eq_jordanNorm` | 3.3.10 | L | Replace the defining real set by the closed upper interval at the norm using the interval characterization. |
| `jbOrderUnit` | 3.3.10, 1.2.1 | M | Translate differences in the named order. Use the scalar, closure and interval lemmas to fill the order-unit fields. For the Archimedean limit take t down to zero. Treat the unrestricted infimum separately when the space is zero. |
| `jb_formallyReal` | 2.9.1, 3.3.7 | L | Use Mathlib’s constructor from pointed sums of squares. Salience forces the square summand to vanish and the JB square norm forces its root to vanish. |

### PositiveMap

| Lean declaration | HOS | Difficulty | Suggested proof |
|---|---|---|---|
| `finite_variance` | 2.4.16, 3.3.6 | L | Expand U of b−cᵢ1. Sum the constant, linear and quadratic terms using the resolution of one and the definition of the first moment. |
| `exists_hat_partition` | 3.2.4 and t3-product-free 2.2 | M | Cover the compact set by a closed real interval and use uniformly spaced piecewise-linear hats. On each cell two adjacent weights interpolate the coordinate exactly and the quadratic error is bounded by the squared mesh. |
| `exists_square_partition` | 3.2.4 and t3-product-free 2.2 | L | Apply the isometric calculus to the hat partition. Each nonnegative hat has a continuous square root and the second-moment error retains its norm. |
| `kadison_square` | 3.3.6, 3.3.10 and t3-product-free 2.1–2.2 | M | Map the partitions through the contraction, apply finite variance and positivity of each quadratic summand, and pass to the closed cone as the approximation error tends to zero. |
