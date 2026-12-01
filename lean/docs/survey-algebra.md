# Algebra, order, and Jordan support in Mathlib v4.36.0

Paths and line numbers refer to the pinned Mathlib checkout at `~/.cache/aipm-lean/packages-v4.36.0/mathlib`. Entries are source-checked. Selected instance results were also checked with `import Mathlib` through the project's Lake wrapper. “No declaration found” refers to searches of the pinned tree. Suggestions for project-specific constructions are identified as such.

## Jordan identities

Mathlib's recipe for a real Jordan algebra is `[NonUnitalNonAssocCommRing A] [Module ℝ A] [SMulCommClass ℝ A A] [IsScalarTower ℝ A A] [IsCommJordan A]` (`Mathlib/Algebra/Jordan/Basic.lean:29`). The implementation in this directory consists of `Basic.lean`.

- `IsJordan` — `Mathlib/Algebra/Jordan/Basic.lean:81` — Proposition with five polynomial identities for possibly noncommutative multiplication — `[Mul A]`.
- `IsJordan.lmul_comm_rmul` — `Mathlib/Algebra/Jordan/Basic.lean:82` — `(a * b) * a = a * (b * a)` — `[Mul A] [IsJordan A]`.
- `IsJordan.lmul_lmul_comm_lmul` — `Mathlib/Algebra/Jordan/Basic.lean:83` — `(a * a) * (a * b) = a * ((a * a) * b)` — same.
- `IsJordan.lmul_lmul_comm_rmul` — `Mathlib/Algebra/Jordan/Basic.lean:84` — `(a * a) * (b * a) = ((a * a) * b) * a` — same.
- `IsJordan.lmul_comm_rmul_rmul` — `Mathlib/Algebra/Jordan/Basic.lean:85` — `(a * b) * (a * a) = a * (b * (a * a))` — same.
- `IsJordan.rmul_comm_rmul_rmul` — `Mathlib/Algebra/Jordan/Basic.lean:86` — `(b * a) * (a * a) = (b * (a * a)) * a` — same.
- `IsCommJordan`, `IsCommJordan.lmul_comm_rmul_rmul` — `Mathlib/Algebra/Jordan/Basic.lean:89`, `:90` — Single commutative Jordan identity with the same equation as the corresponding `IsJordan` field — `[CommMagma A]`, plus `[IsCommJordan A]` for the field.
- `IsCommJordan.toIsJordan` — `Mathlib/Algebra/Jordan/Basic.lean:94` — Derives the five identities from commutativity and the single axiom — `[CommMagma A] [IsCommJordan A]`.
- `Semigroup.isJordan` — `Mathlib/Algebra/Jordan/Basic.lean:108` — Associative multiplication satisfies the five identities — `[Semigroup A]`.
- `CommSemigroup.isCommJordan` — `Mathlib/Algebra/Jordan/Basic.lean:116` — Commutative associative multiplication satisfies the single identity — `[CommSemigroup A]`.

The next five `[simp]` lemmas use `[NonUnitalNonAssocRing A] [IsJordan A]`. Here `L = AddMonoid.End.mulLeft` and `R = AddMonoid.End.mulRight` are file-local notation, and commutation is in the additive endomorphism ring with composition as multiplication.

- `commute_lmul_rmul` — `Mathlib/Algebra/Jordan/Basic.lean:133` — `Commute (L a) (R a)` — as above.
- `commute_lmul_lmul_sq` — `Mathlib/Algebra/Jordan/Basic.lean:137` — `Commute (L a) (L (a * a))` — as above.
- `commute_lmul_rmul_sq` — `Mathlib/Algebra/Jordan/Basic.lean:141` — `Commute (L a) (R (a * a))` — as above.
- `commute_lmul_sq_rmul` — `Mathlib/Algebra/Jordan/Basic.lean:145` — `Commute (L (a * a)) (R a)` — as above.
- `commute_rmul_rmul_sq` — `Mathlib/Algebra/Jordan/Basic.lean:149` — `Commute (R a) (R (a * a))` — as above.
- `two_nsmul_lie_lmul_lmul_add_eq_lie_lmul_lmul_add` — `Mathlib/Algebra/Jordan/Basic.lean:163` — Two-variable polarization gives `2 • (⁅L a, L (a * b)⁆ + ⁅L b, L (b * a)⁆) = ⁅L (a * a), L b⁆ + ⁅L (b * b), L a⁆` — `[NonUnitalNonAssocCommRing A] [IsCommJordan A]`.
- `two_nsmul_lie_lmul_lmul_add_add_eq_zero` — `Mathlib/Algebra/Jordan/Basic.lean:232` — Twice the cyclic sum `⁅L a, L (b * c)⁆ + ⁅L b, L (c * a)⁆ + ⁅L c, L (a * b)⁆` vanishes — same assumptions. Both polarization results use natural-number smul and a locally installed associative-ring Lie bracket.
- `aux0` — `Mathlib/Algebra/Jordan/Basic.lean:174` — Private expansion of the commutator for `a + b + c` — `[NonUnitalNonAssocCommRing A]`.
- `aux1` — `Mathlib/Algebra/Jordan/Basic.lean:185` — Private distribution of that commutator over the left sum — same.
- `aux2` — `Mathlib/Algebra/Jordan/Basic.lean:200` — Private removal of the square commutators and grouping of cross terms — adds `[IsCommJordan A]`.
- `aux3` — `Mathlib/Algebra/Jordan/Basic.lean:217` — Private reduction to the three cyclic mixed terms using the two-variable identity — same as `aux2`.

## Non-associative rings, scalar actions, and bilinear multiplication

- `CommMagma` — `Mathlib/Algebra/Group/Semigroup.lean:247` — Multiplication with commutativity — extends `Mul`.
- `NonUnitalNonAssocSemiring` — `Mathlib/Algebra/Ring/Defs.lean:119` — Additively commutative monoid with distributive multiplication and absorbing zero — extends `AddCommMonoid`, `Distrib`, and `MulZeroClass`.
- `NonUnitalNonAssocRing` — `Mathlib/Algebra/Ring/Defs.lean:129` — Adds additive inverses — extends `AddCommGroup` and `NonUnitalNonAssocSemiring`.
- `NonAssocRing` — `Mathlib/Algebra/Ring/Defs.lean:135` — Unital non-associative ring with integer casts — extends `NonUnitalNonAssocRing`, `NonAssocSemiring`, and `AddCommGroupWithOne`.
- `NonUnitalNonAssocCommSemiring` — `Mathlib/Algebra/Ring/Defs.lean:212` — Adds multiplicative commutativity — extends `NonUnitalNonAssocSemiring` and `CommMagma`.
- `NonUnitalNonAssocCommRing` — `Mathlib/Algebra/Ring/Defs.lean:392` — Adds multiplicative commutativity to the non-unital ring — extends `NonUnitalNonAssocRing` and `NonUnitalNonAssocCommSemiring`.
- `NonAssocCommRing` — `Mathlib/Algebra/Ring/Defs.lean:399` — Unital commutative non-associative ring — extends `NonAssocRing`, `NonUnitalNonAssocCommRing`, and `NonAssocCommSemiring`.
- `IsUnital.toNonAssocRing`, `IsUnital.toNonAssocCommRing` — `Mathlib/Algebra/Ring/Defs.lean:567`, `:573` — Explicit constructors using the two-sided identity supplied by `IsUnital` — respective non-unital ring class and `[IsUnital A]`.
- `Algebra` — `Mathlib/Algebra/Algebra/Defs.lean:94` — Scalar action with a central unital ring homomorphism — `[CommSemiring R] [Semiring A]`; `Semiring A` includes associative multiplication (`Mathlib/Algebra/Ring/Defs.lean:141`).
- `Module` — `Mathlib/Algebra/Module/Defs.lean:54` — Scalar action on the additive structure — `[Semiring R] [AddCommMonoid A]`.
- `IsScalarTower` — `Mathlib/Algebra/Group/Action/Defs.lean:208` — `(r • a) • b = r • (a • b)`, giving linearity in the first factor when the internal action is multiplication — `[SMul R A] [SMul A A]` for this specialization.
- `SMulCommClass` — `Mathlib/Algebra/Group/Action/Defs.lean:146` — `r • (a • b) = a • (r • b)`, giving linearity in the second factor with the same internal action — `[SMul R A] [SMul A A]`.
- `NonUnitalAlgHom` — `Mathlib/Algebra/Algebra/NonUnitalHom.lean:56` — Bundles additivity, multiplication and scalar compatibility; notation `A →ₙₐ[R] B` or `A →ₛₙₐ[φ] B` — scalar monoids and a `MonoidHom` `φ`, both targets `NonUnitalNonAssocSemiring`, and the two scalar actions.
- `LinearMap.mulLeft` — `Mathlib/Algebra/Module/LinearMap/Defs.lean:1018` — `a` gives the map `b ↦ a * b` — `[Semiring R] [NonUnitalNonAssocSemiring A] [Module R A] [SMulCommClass R A A]`.
- `LinearMap.mulRight` — `Mathlib/Algebra/Module/LinearMap/Defs.lean:1043` — `b` gives the map `a ↦ a * b` — same base assumptions with `[IsScalarTower R A A]` for the action law.
- `LinearMap.mul`, `LinearMap.mul'` — `Mathlib/Algebra/Algebra/Bilinear.lean:39`, `:43` — Curried bilinear multiplication and its lift from the tensor product — `[CommSemiring R] [NonUnitalNonAssocSemiring A] [Module R A] [SMulCommClass R A A] [IsScalarTower R A A]`. The tensor version has scoped notation `μ[R]` in `RingTheory.LinearMap`.
- `NormedRing`, `NonUnitalNormedRing`, `NormedAlgebra` — `Mathlib/Analysis/Normed/Ring/Basic.lean:84`, `:68`, `Mathlib/Analysis/Normed/Module/Basic.lean:271` — Existing normed multiplicative structures require associative multiplication — extend `Ring`, extend `NonUnitalRing), and assume `[SeminormedRing A]` with `[NormedField 𝕜]`, respectively. `NormedSpace 𝕜 A` (`Mathlib/Analysis/Normed/Module/Basic.lean:37`) only requires the normed field and a seminormed additive commutative group on `A` to state the class.

## Symmetrized associative algebras

- `SymAlg` — `Mathlib/Algebra/Symmetrized.lean:42` — Type synonym with postfix `Aˢʸᵐ` — any type.
- `SymAlg.sym`, `SymAlg.unsym` — `Mathlib/Algebra/Symmetrized.lean:53`, `:59` — Inverse type equivalences — any type.
- `SymAlg.sym_mul_sym`, `SymAlg.unsym_mul` — `Mathlib/Algebra/Symmetrized.lean:171`, `:168` — Compute the product as `⅟(2 : A) * (a * b + b * a)` in the original type — `[Add A] [Mul A] [One A] [OfNat A 2] [Invertible (2 : A)]`.
- `SymAlg` operation instances — `Mathlib/Algebra/Symmetrized.lean:126`, `:128`, `:130`, `:133`, `:137`, `:139` — Transfer `One`, `Add`, `Sub`, `Inv`, and external `SMul R A` pointwise and define a symmetrized `Mul`; `Zero` and `Neg` come from `@[to_additive]` on `One` and `Inv` — each underlying operation, plus the assumptions above for `Mul`.
- `SymAlg.addCommSemigroup`, `SymAlg.addMonoid`, `SymAlg.addGroup`, `SymAlg.addCommMonoid`, `SymAlg.addCommGroup` — `Mathlib/Algebra/Symmetrized.lean:207`, `:210`, `:213`, `:217`, `:220` — Transport the corresponding additive structure — corresponding class on `A`.
- `SymAlg.instModule` — `Mathlib/Algebra/Symmetrized.lean:223` — Transfers the external module structure — `[Semiring R] [AddCommMonoid A] [Module R A]`.
- `SymAlg.invOf_sym` — `Mathlib/Algebra/Symmetrized.lean:235` — Invertibility of `a` transfers to `sym a` by the instance at line 226 — `[Mul A] [AddMonoidWithOne A] [Invertible (2 : A)] [Invertible a]`.
- `SymAlg.nonAssocSemiring` — `Mathlib/Algebra/Symmetrized.lean:240` — The new product distributes and has the original unit — `[Semiring A] [Invertible (2 : A)]`.
- `SymAlg.instNonAssocRingOfInvertibleOfNat`, `SymAlg.instCommMagmaOfInvertibleOfNat`, `SymAlg.instIsCommJordan` — `Mathlib/Algebra/Symmetrized.lean:264`, `:281`, `:284` — Provide the non-associative ring, commutative magma and Jordan identity — `[Ring A] [Invertible (2 : A)]`.
- `SymAlg.unsym_mul_self`, `SymAlg.sym_mul_self` — `Mathlib/Algebra/Symmetrized.lean:270`, `:274` — The old and new squaring operations agree under the equivalences — `[Semiring A] [Invertible (2 : A)]`.

The file supplies the full additive and multiplicative ingredients for a special Jordan algebra. The pointwise scalar action needs additional compatibility proofs with the new product. There is no `Pow`, power-associativity, star, norm, or order instance defined in this file. The symmetrized ring and commutativity can be bundled with the `IsMulCommutative` scope.

## Power associativity, idempotents, and Peirce theory

- `NatPowAssoc` — `Mathlib/Algebra/Group/NatPowAssoc.lean:45` — Mixin for `npow_add`, `npow_zero`, and `npow_one` — `[MulOneClass A] [Pow A ℕ]`.
- `npow_mul_assoc`, `npow_mul_comm`, `npow_mul` — `Mathlib/Algebra/Group/NatPowAssoc.lean:68`, `:72`, `:75` — Same-base associativity, commutativity and powers of powers — adds `[NatPowAssoc A]`.
- `Monoid.PowAssoc` — `Mathlib/Algebra/Group/NatPowAssoc.lean:114` — Supplies `NatPowAssoc` for standard monoid powers — `[Monoid A]`.
- `PNatPowAssoc` — `Mathlib/Algebra/Group/PNatPowAssoc.lean:45` — Positive-natural-power mixin with `ppow_add` and `ppow_one` — `[Mul A] [Pow A ℕ+]`.
- `ppow_mul_assoc`, `ppow_mul_comm`, `ppow_mul` — `Mathlib/Algebra/Group/PNatPowAssoc.lean:62`, `:66`, `:69` — Positive-power versions of the same laws — adds `[PNatPowAssoc A]`.
- `Pi.instNatPowAssoc`, `Prod.instNatPowAssoc` — `Mathlib/Algebra/Group/NatPowAssoc.lean:98`, `:104` — Pointwise power associativity — each factor has the multiplication, unit, powers, and mixin.
- `Pi.instPNatPowAssoc`, `Prod.instPNatPowAssoc` — `Mathlib/Algebra/Group/PNatPowAssoc.lean:80`, `:85` — Positive-power counterparts — each factor has multiplication, positive powers, and the mixin.
- `Polynomial.smeval_mul`, `Polynomial.smeval_comp` — `Mathlib/Algebra/Polynomial/Smeval.lean:265`, `:277` — Multiplicativity and composition of scalar polynomial evaluation — `[Semiring R] [NonAssocSemiring S] [Module R S] [Pow S ℕ] [NatPowAssoc S] [IsScalarTower R S S] [SMulCommClass R S S]`.
- `IsIdempotentElem`, `IsIdempotentElem.eq` — `Mathlib/Algebra/Group/Idempotent.lean:37`, `:48` — Predicate `a * a = a` and its equation — `[Mul A]`.
- `IsIdempotentElem.one_sub`, `IsIdempotentElem.one_sub_iff`, `IsIdempotentElem.mul_one_sub_self`, `IsIdempotentElem.one_sub_mul_self` — `Mathlib/Algebra/Ring/Idempotent.lean:31`, `:35`, `:39`, `:43` — Complementary idempotents are orthogonal — `[NonAssocRing A]`.
- `IsIdempotentElem.add`, `IsIdempotentElem.add_iff` — `Mathlib/Algebra/Ring/Idempotent.lean:94`, `:101` — Sum of two idempotents is idempotent when `a * b + b * a = 0`; converse under additive cancellation — `[NonUnitalNonAssocSemiring A]`, with `[IsCancelAdd A]` for the iff.
- `IsIdempotentElem.sub` — `Mathlib/Algebra/Ring/Idempotent.lean:110` — Difference is idempotent when both products equal the subtracted idempotent — `[NonUnitalNonAssocRing A]`.
- `IsStarProjection` — `Mathlib/Algebra/Star/StarProjection.lean:29` — Bundles idempotence and self-adjointness — `[Mul A] [Star A]).
- `Module.End.eigenspace` — `Mathlib/LinearAlgebra/Eigenspace/Basic.lean:423` — Eigenspace as a submodule, suitable for the left multiplication operator of an idempotent — `[CommRing R] [AddCommGroup M] [Module R M]`.

No Jordan-to-power-associativity instance, Peirce polynomial or decomposition, primitive Jordan idempotent, Jordan frame, or JB-algebra declaration was found. The power mixins assume the exponentiation operations are already defined.

## Self-adjoint parts and star orders

- `IsSelfAdjoint`, `isSelfAdjoint_iff` — `Mathlib/Algebra/Star/SelfAdjoint.lean:49`, `:77` — Predicate `star x = x` — `[Star A]`.
- `selfAdjoint.addSubmonoid`, `selfAdjoint`, `selfAdjoint.mem_iff` — `Mathlib/Algebra/Star/SelfAdjoint.lean:382`, `:388`, `:411` — Fixed points as an additive submonoid or subgroup; coerces to the subtype of fixed points — `[StarAddMonoid A]` and `[AddMonoid A]` or `[AddGroup A]` respectively.
- `StarModule` — `Mathlib/Algebra/Star/Basic.lean:421` — Law `star (r • a) = star r • star a` — `[Star R] [Star A] [SMul R A]`.
- `IsSelfAdjoint.smul` — `Mathlib/Algebra/Star/SelfAdjoint.lean:359` — Preserves fixed points when the scalar is self-adjoint — `[Star R] [Star A] [SMul R A] [StarModule R A]`.
- `selfAdjoint.submodule` — `Mathlib/Algebra/Star/Module.lean:139` — Fixed-point submodule over a trivially starred scalar ring — `[Semiring R] [StarMul R] [TrivialStar R] [AddCommMonoid A] [Module R A] [StarAddMonoid A] [StarModule R A]`.
- `selfAdjoint.instModuleSubtypeMemAddSubgroupOfStarModule` — `Mathlib/Algebra/Star/SelfAdjoint.lean:559` — Scalar module structure directly on the subgroup's element type — `[Semiring R] [Star R] [TrivialStar R] [AddCommGroup A] [StarAddMonoid A] [Module R A] [StarModule R A]`.
- `selfAdjointPart`, `StarModule.decomposeProdAdjoint` — `Mathlib/Algebra/Star/Module.lean:172`, `:243` — Projection `x ↦ ⅟2 • (x + star x)` and the linear equivalence with the product of the self- and skew-adjoint parts — same base assumptions as `selfAdjoint.submodule` with `[AddCommGroup A] [Invertible (2 : R)]`.
- `selfAdjoint.val_one`, `selfAdjoint.val_pow` — `Mathlib/Algebra/Star/SelfAdjoint.lean:439`, `:455` — The subtype has `1` and powers inherited from its ambient associative ring — `[Ring A] [StarRing A]`. The ambient multiplication restricts through the instance at line 464 when `[NonUnitalCommRing A]`.
- `Subtype.partialOrder` — `Mathlib/Order/Basic.lean:838` — Pointwise restriction of the ambient order to fixed points, so `x ≤ y` is definitionally `(x : A) ≤ (y : A)` — `[PartialOrder A]`.
- `AddSubgroup.toIsOrderedAddMonoid` — `Mathlib/Algebra/Group/Subgroup/Order.lean:84` (via `to_additive`) — Restricts ordered addition to the subtype — `[AddCommGroup A] [Preorder A] [IsOrderedAddMonoid A]`.
- `instNormedSpaceSubtypeMemAddSubgroupSelfAdjointOfTrivialStarOfStarModule` — `Mathlib/Analysis/CStarAlgebra/Basic.lean:74` — Uses the ambient norm on the self-adjoint part — `[NormedField 𝕜] [NormedSpace 𝕜 A] [Star 𝕜] [TrivialStar 𝕜] [StarModule 𝕜 A]` with the ambient seminormed additive and star structures.
- `StarOrderedRing`, `StarOrderedRing.nonneg_iff` — `Mathlib/Algebra/Order/Star/Basic.lean:77`, `:143` — Characterizes `x ≤ y` by `y = x + p` with `p` in the additive submonoid generated by the elements `star s * s`; specializes to `0 ≤ x` — `[NonUnitalSemiring A] [PartialOrder A] [StarRing A]`, plus `[StarOrderedRing A]` for the lemma.
- `StarOrderedRing.of_nonneg_iff`, `StarOrderedRing.of_nonneg_iff'` — `Mathlib/Algebra/Order/Star/Basic.lean:162`, `:177` — Build the mixin from translation monotonicity and a nonnegativity characterization by sums of star squares or single star squares respectively — `[NonUnitalRing A] [PartialOrder A] [StarRing A]`.
- `IsSelfAdjoint.of_nonneg`, `IsSelfAdjoint.mul_self_nonneg` — `Mathlib/Algebra/Order/Star/Basic.lean:202`, `:221` — Nonnegative elements are self-adjoint, and self-adjoint squares are nonnegative — `[NonUnitalSemiring A] [PartialOrder A] [StarRing A] [StarOrderedRing A]`.
- `SelfAdjointDecompose` — `Mathlib/Algebra/Order/Star/Basic.lean:89` — Every self-adjoint element is a difference of two nonnegative elements — `[AddGroup A] [Star A] [PartialOrder A]`.
- `IsSelfAdjoint.le_algebraMap_norm_self`, `IsSelfAdjoint.neg_algebraMap_norm_le_self` — `Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Order.lean:183`, `:191` — Bound a self-adjoint element by `± algebraMap ℝ A ‖a‖` — `[CStarAlgebra A] [PartialOrder A] [StarOrderedRing A]`.

The ambient star order and the subgroup order are available for the real and complex matrix cases with the matrix order scope. For `selfAdjoint (Matrix (Fin 3) (Fin 3) ℂ)`, the probe synthesized the induced `PartialOrder`, `IsOrderedAddMonoid`, and real `NormedSpace` with the L²-operator norm scope. It found the ambient `IsOrderedModule ℝ` instance but the subtype needs its scalar monotonicity proof. The noncommutative self-adjoint subtype needs closure under the symmetrized product and a separate Jordan ring structure. Its inherited natural powers alone give no `MulOneClass`.

## Ordered modules and order units

- `IsOrderedAddMonoid` — `Mathlib/Algebra/Order/Monoid/Defs.lean:26` — Addition preserves the order — `[AddCommMonoid E] [Preorder E]`.
- `PosSMulMono` — `Mathlib/Algebra/Order/Module/Defs.lean:144` — `a • ·` is monotone for `0 ≤ a` — `[SMul R E] [Zero R] [Preorder R] [Preorder E]`.
- `SMulPosMono` — `Mathlib/Algebra/Order/Module/Defs.lean:189` — `· • x` is monotone for `0 ≤ x` — same except `[Zero E]` takes the place of `[Zero R]`.
- `IsOrderedModule`, `IsStrictOrderedModule` — `Mathlib/Algebra/Order/Module/Defs.lean:231`, `:235` — Combine the two nonnegative monotonicity or the two positive strict monotonicity laws — `[SMul R E] [Preorder R] [Preorder E] [Zero R] [Zero E]`. The algebraic module laws are separate.
- `IsOrderedSMul` — `Mathlib/Algebra/Order/AddTorsor.lean:66` — Both arguments of smul are monotone without a positivity premise — `[LE R] [LE E] [SMul R E]`. The bare names `OrderedSMul` and `OrderedModule` had no matches in the pinned Mathlib tree.
- `instIsOrderedModule` — `Mathlib/Algebra/Order/Star/Basic.lean:422` — Orders the ambient star module via closure of the star-square cone under the scalar action — `[Semiring R] [NonUnitalSemiring A]`, star rings with star orders on both types, and `[Module R A] [StarModule R A] [IsScalarTower R A A] [SMulCommClass R A A]`.
- `Archimedean` — `Mathlib/Algebra/Order/Archimedean/Defs.lean:32` — Every strictly positive `y` has a natural multiple dominating any given `x` — `[AddCommMonoid E] [PartialOrder E]`.
- `gauge`, `gaugeSeminorm` — `Mathlib/Analysis/Convex/Gauge.lean:56`, `:520` — Minkowski functional `sInf {r | 0 < r ∧ x ∈ r • s}` and the bundled seminorm for balanced, convex, absorbent sets — `[AddCommGroup E] [Module ℝ E]`, with `[RCLike 𝕜] [Module 𝕜 E] [IsScalarTower ℝ 𝕜 E]` for the bundled version.

No dedicated order-unit space, Archimedean order-unit axiom, or order-unit norm was found. Mathlib's `Archimedean` quantifies over every strictly positive element, whereas an Archimedean order unit concerns positivity under arbitrarily small perturbations by a chosen unit. The project can use the gauge of `Set.Icc (-e) e` and prove the needed interval and norm properties.

## Cones

- `ConvexCone` — `Mathlib/Geometry/Convex/Cone/Basic.lean:59` — Carrier closed under addition and strictly positive scalars; may be empty — `[Semiring R] [PartialOrder R] [AddCommMonoid E] [SMul R E]`.
- `ConvexCone.hull` — `Mathlib/Geometry/Convex/Cone/Basic.lean:133` — Infimum of the cones containing the set — same.
- `ConvexCone.map`, `ConvexCone.comap` — `Mathlib/Geometry/Convex/Cone/Basic.lean:198`, `:221` — Image and preimage along a linear map — `[Semiring R] [PartialOrder R]`, additive commutative monoids and `R`-modules on both types.
- `ConvexCone.Pointed`, `ConvexCone.Salient` — `Mathlib/Geometry/Convex/Cone/Basic.lean:277`, `:298` — Contains zero, and contains no nonzero vector together with its negative, respectively — adds `[AddCommGroup E]` for salience.
- `ConvexCone.toPreorder`, `ConvexCone.toPartialOrder`, `ConvexCone.to_isOrderedAddMonoid` — `Mathlib/Geometry/Convex/Cone/Basic.lean:321`, `:328`, `:339` — Use `x ≤ y ↔ y - x ∈ C` — base cone assumptions with `[AddCommGroup E]`, pointedness for reflexivity and salience for antisymmetry.
- `ConvexCone.IsReproducing` — `Mathlib/Geometry/Convex/Cone/Basic.lean:393` — Every vector is a difference of two cone elements — `[Semiring R] [PartialOrder R] [AddCommGroup E] [Module R E]`.
- `PointedCone` — `Mathlib/Geometry/Convex/Cone/Pointed.lean:32` — Abbreviation for `Submodule (Nonneg R) E`, with zero and closure under nonnegative scalar multiplication — `[Semiring R] [PartialOrder R] [IsOrderedRing R] [AddCommMonoid E] [Module R E]`.
- `PointedCone.positive`, `PointedCone.mem_positive` — `Mathlib/Geometry/Convex/Cone/Pointed.lean:301`, `:306` — The cone of nonnegative elements and its membership criterion — adds `[PartialOrder E] [IsOrderedAddMonoid E] [PosSMulMono R E]`.
- `PointedCone.to_isOrderedModule` — `Mathlib/Geometry/Convex/Cone/Pointed.lean:336` — Proves ordered smul from a pointed cone and the difference-membership characterization of the existing order — `[Ring R] [PartialOrder R] [IsOrderedRing R] [AddCommGroup E] [PartialOrder E] [IsOrderedAddMonoid E] [Module R E]`.
- `PointedCone.salient_iff_inter_neg_eq_singleton` — `Mathlib/Geometry/Convex/Cone/Pointed.lean:379` — Salience says the cone intersects its negative only at zero — base pointed-cone assumptions with `[AddCommGroup E]`.
- `PointedCone.dual` — `Mathlib/Geometry/Convex/Cone/Dual.lean:49` — Dual cone to a set relative to `p : E →ₗ[R] F →ₗ[R] R` — `[CommSemiring R] [PartialOrder R] [IsOrderedRing R]` with additive commutative monoids and `R`-modules on `E` and `F`.
- `ProperCone`, `ProperCone.toPointedCone` — `Mathlib/Analysis/Convex/Cone/Basic.lean:60`, `:69` — `ClosedSubmodule (Nonneg R) E` and its forgetful map — pointed-cone assumptions plus `[TopologicalSpace E]`.
- `ProperCone.positive` — `Mathlib/Analysis/Convex/Cone/Basic.lean:148` — Closed cone of nonnegative elements — proper-cone assumptions plus `[PartialOrder E] [IsOrderedAddMonoid E] [PosSMulMono R E] [OrderClosedTopology E]`.

In this API, a pointed cone contains zero, and a proper cone is a closed pointed cone. For an antisymmetric cone order, salience is an additional condition. The square cones and their Jordan-algebra closure and order-unit properties are project work.

## Positive and completely positive maps

- `OrderHom`, `OrderHomClass` — `Mathlib/Order/Hom/Basic.lean:81` and its `OrderHomClass` declaration — Bundled monotone maps `E →o F` and a morphism class for monotonicity — preorders for `OrderHom`, with the relations and a `FunLike` instance for the morphism class.
- `PositiveLinearMap` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:32` — Bundles a `LinearMap` and an `OrderHom`, written `E →ₚ[R] F` (line 40) — `[Semiring R]`, additive commutative monoid, partial order, and `R`-module on both types.
- `PositiveLinearMap.toOrderHom`, `PositiveLinearMap.toLinearMap`, `PositiveLinearMap.ofClass` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:32`, `:50` — Forget the linear or order structure, or bundle a map satisfying both — base assumptions with `FunLike`, `LinearMapClass`, and `OrderHomClass` for `ofClass`.
- `PositiveLinearMap.mk₀` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:206` — Construct from a linear map taking nonnegative elements to nonnegative elements by applying it to `y - x` — `[Semiring R]`, ordered additive commutative groups, and `R`-modules on both types, with `[IsOrderedAddMonoid]`.
- `OrderHomClass.of_addMonoidHom` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:58` — Upgrades a nonnegativity-preserving class of additive homomorphisms to a monotone class — `FunLike`, `AddMonoidHomClass`, and `[AddGroup] [LE] [AddRightMono]` on both types.
- `PositiveLinearMap.id`, `PositiveLinearMap.comp` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:95`, `:103` — Identity and composition — base assumptions on the relevant types. Pointwise addition and the additive commutative monoid instance (lines 163 and 193) additionally use `[IsOrderedAddMonoid F]`.
- `PositiveLinearMap.exists_norm_apply_le` — `Mathlib/Analysis/CStarAlgebra/PositiveLinearMap.lean:63` — Uniform operator bound for positive complex-linear maps — non-unital C⋆-algebras, partial orders and star orders on both types.
- `CompletelyPositiveMap` — `Mathlib/Analysis/CStarAlgebra/CompletelyPositiveMap.lean:51` — Complex-linear map preserving nonnegativity entrywise on `CStarMatrix (Fin k) (Fin k) A` for every `k` — `[NonUnitalCStarAlgebra] [PartialOrder] [StarOrderedRing]` on both types. The notation `A →CP B` is in scope `CStarAlgebra` (line 73).
- `CompletelyPositiveMapClass`, `OrderHomClass.of_map_cstarMatrix_nonneg` — `Mathlib/Analysis/CStarAlgebra/CompletelyPositiveMap.lean:66`, `:97` — The class encodes matrix nonnegativity for `FunLike` maps; with `LinearMapClass` it gives `OrderHomClass` via the size-one case — same ambient C⋆ assumptions.
- `CompletelyPositiveMap.map_cstarMatrix_nonneg` — `Mathlib/Analysis/CStarAlgebra/CompletelyPositiveMap.lean:133` — Matrix nonnegativity preservation for arbitrary finite index type — same ambient assumptions plus `[Fintype n]`.
- `NonUnitalStarAlgHomClass.instCompletelyPositiveMapClass` — `Mathlib/Analysis/CStarAlgebra/CompletelyPositiveMap.lean:153` — Non-unital star algebra homomorphisms are completely positive — same ambient assumptions with `FunLike`, `NonUnitalAlgHomClass`, and `StarHomClass`.

The generic `PositiveLinearMap` applies to real ordered Jordan spaces once their orders are installed. The CP declarations use complex C⋆-algebras; no CP API for real Jordan order-unit spaces was found.
