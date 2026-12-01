# Algebra, order, and Jordan support in Mathlib v4.36.0

Paths and line numbers refer to the pinned Mathlib checkout at `~/.cache/aipm-lean/packages-v4.36.0/mathlib`. Entries are source-checked. Selected instance results were also checked with `import Mathlib` through the project's Lake wrapper. “No declaration found” refers to searches of the pinned tree. Project-specific integration suggestions are marked UNVERIFIED where the construction was outside the probes.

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
- `Algebra` — `Mathlib/Algebra/Algebra/Defs.lean:94` — Scalar action with a central unital ring homomorphism — `[CommSemiring R] [Semiring A]`. `Semiring A` includes associative multiplication (`Mathlib/Algebra/Ring/Defs.lean:141`).
- `Module` — `Mathlib/Algebra/Module/Defs.lean:54` — Scalar action on the additive structure — `[Semiring R] [AddCommMonoid A]`.
- `IsScalarTower` — `Mathlib/Algebra/Group/Action/Defs.lean:208` — `(r • a) • b = r • (a • b)`, giving linearity in the first factor when the internal action is multiplication — `[SMul R A] [SMul A A]` for this specialization.
- `SMulCommClass` — `Mathlib/Algebra/Group/Action/Defs.lean:146` — `r • (a • b) = a • (r • b)`, giving linearity in the second factor with the same internal action — `[SMul R A] [SMul A A]`.
- `NonUnitalAlgHom` — `Mathlib/Algebra/Algebra/NonUnitalHom.lean:56` — Bundles additivity, multiplication and scalar compatibility with notation `A →ₙₐ[R] B` or `A →ₛₙₐ[φ] B` — scalar monoids and a `MonoidHom` `φ`, both targets `NonUnitalNonAssocSemiring`, and the two scalar actions.
- `LinearMap.mulLeft` — `Mathlib/Algebra/Module/LinearMap/Defs.lean:1018` — `a` gives the map `b ↦ a * b` — `[Semiring R] [NonUnitalNonAssocSemiring A] [Module R A] [SMulCommClass R A A]`.
- `LinearMap.mulRight` — `Mathlib/Algebra/Module/LinearMap/Defs.lean:1043` — `b` gives the map `a ↦ a * b` — same base assumptions with `[IsScalarTower R A A]` for the action law.
- `LinearMap.mul`, `LinearMap.mul'` — `Mathlib/Algebra/Algebra/Bilinear.lean:39`, `:43` — Curried bilinear multiplication and its lift from the tensor product — `[CommSemiring R] [NonUnitalNonAssocSemiring A] [Module R A] [SMulCommClass R A A] [IsScalarTower R A A]`. The tensor version has scoped notation `μ[R]` in `RingTheory.LinearMap`.
- `NormedRing`, `NonUnitalNormedRing`, `NormedAlgebra` — `Mathlib/Analysis/Normed/Ring/Basic.lean:84`, `:68`, `Mathlib/Analysis/Normed/Module/Basic.lean:271` — Existing normed multiplicative structures require associative multiplication — extend `Ring`, extend `NonUnitalRing`, and assume `[SeminormedRing A]` with `[NormedField 𝕜]`, respectively. `NormedSpace 𝕜 A` (`Mathlib/Analysis/Normed/Module/Basic.lean:37`) only requires the normed field and a seminormed additive commutative group on `A` to state the class.

## Symmetrized associative algebras

- `SymAlg` — `Mathlib/Algebra/Symmetrized.lean:42` — Type synonym with postfix `Aˢʸᵐ` — any type.
- `SymAlg.sym`, `SymAlg.unsym` — `Mathlib/Algebra/Symmetrized.lean:53`, `:59` — Inverse type equivalences — any type.
- `SymAlg.sym_mul_sym`, `SymAlg.unsym_mul` — `Mathlib/Algebra/Symmetrized.lean:171`, `:168` — Compute the product as `⅟(2 : A) * (a * b + b * a)` in the original type — `[Add A] [Mul A] [One A] [OfNat A 2] [Invertible (2 : A)]`.
- `SymAlg.instNontrivial`, `SymAlg.instInhabited`, `SymAlg.instSubsingleton`, `SymAlg.instUnique`, `SymAlg.instIsEmpty` — `Mathlib/Algebra/Symmetrized.lean:110`, `:113`, `:116`, `:119`, `:122` — Transport the corresponding type-level instances — corresponding class on `A`.
- `SymAlg.instOne`, `SymAlg.instZero`, `SymAlg.instAdd`, `SymAlg.instSub`, `SymAlg.instInv`, `SymAlg.instNeg`, `SymAlg.instSMul` — `Mathlib/Algebra/Symmetrized.lean:126`, `:128`, `:130`, `:137`, `:139` — Transfer the underlying operations, with `Zero` and `Neg` generated by `to_additive` on `One` and `Inv` — corresponding operation on `A`.
- `SymAlg.instMulOfAddOfInvertibleOfNat` — `Mathlib/Algebra/Symmetrized.lean:133` — Defines the symmetrized multiplication — `[Add A] [Mul A] [One A] [OfNat A 2] [Invertible (2 : A)]`.
- `SymAlg.addCommSemigroup`, `SymAlg.addMonoid`, `SymAlg.addGroup`, `SymAlg.addCommMonoid`, `SymAlg.addCommGroup` — `Mathlib/Algebra/Symmetrized.lean:207`, `:210`, `:213`, `:217`, `:220` — Transport the corresponding additive structure — corresponding class on `A`.
- `SymAlg.instModule` — `Mathlib/Algebra/Symmetrized.lean:223` — Transfers the external module structure — `[Semiring R] [AddCommMonoid A] [Module R A]`.
- `SymAlg.instInvertibleCoeEquivSym`, `SymAlg.invOf_sym` — `Mathlib/Algebra/Symmetrized.lean:226`, `:235` — Invertibility of `a` transfers to `sym a` with `⅟(sym a) = sym (⅟a)` — `[Mul A] [AddMonoidWithOne A] [Invertible (2 : A)] [Invertible a]`.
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
- `IsIdempotentElem.add`, `IsIdempotentElem.add_iff` — `Mathlib/Algebra/Ring/Idempotent.lean:94`, `:101` — Sum of two idempotents is idempotent when `a * b + b * a = 0`, with a converse under additive cancellation — `[NonUnitalNonAssocSemiring A]`, with `[IsCancelAdd A]` for the iff.
- `IsIdempotentElem.sub` — `Mathlib/Algebra/Ring/Idempotent.lean:110` — Difference is idempotent when both products equal the subtracted idempotent — `[NonUnitalNonAssocRing A]`.
- `IsStarProjection` — `Mathlib/Algebra/Star/StarProjection.lean:29` — Bundles idempotence and self-adjointness — `[Mul A] [Star A]`.
- `Module.End.eigenspace` — `Mathlib/LinearAlgebra/Eigenspace/Basic.lean:423` — Eigenspace as a submodule, suitable for the left multiplication operator of an idempotent — `[CommRing R] [AddCommGroup M] [Module R M]`.

No Jordan-to-power-associativity instance, Peirce polynomial or decomposition, primitive Jordan idempotent, Jordan frame, or JB-algebra declaration was found. The power mixins assume the exponentiation operations are already defined.

## Self-adjoint parts and star orders

- `IsSelfAdjoint`, `isSelfAdjoint_iff` — `Mathlib/Algebra/Star/SelfAdjoint.lean:49`, `:77` — Predicate `star x = x` — `[Star A]`.
- `selfAdjoint.addSubmonoid`, `selfAdjoint`, `selfAdjoint.mem_iff` — `Mathlib/Algebra/Star/SelfAdjoint.lean:382`, `:388`, `:411` — Fixed points as an additive submonoid or subgroup that coerces to the fixed-point subtype — `[StarAddMonoid A]` and `[AddMonoid A]` or `[AddGroup A]` respectively.
- `StarModule` — `Mathlib/Algebra/Star/Basic.lean:421` — Law `star (r • a) = star r • star a` — `[Star R] [Star A] [SMul R A]`.
- `IsSelfAdjoint.smul` — `Mathlib/Algebra/Star/SelfAdjoint.lean:359` — Preserves fixed points when the scalar is self-adjoint — `[Star R] [Star A] [SMul R A] [StarModule R A]`.
- `selfAdjoint.submodule` — `Mathlib/Algebra/Star/Module.lean:139` — Fixed-point submodule over a trivially starred scalar ring — `[Semiring R] [StarMul R] [TrivialStar R] [AddCommMonoid A] [Module R A] [StarAddMonoid A] [StarModule R A]`.
- `selfAdjoint.instModuleSubtypeMemAddSubgroupOfStarModule` — `Mathlib/Algebra/Star/SelfAdjoint.lean:559` — Scalar module structure directly on the subgroup's element type — `[Semiring R] [Star R] [TrivialStar R] [AddCommGroup A] [StarAddMonoid A] [Module R A] [StarModule R A]`.
- `selfAdjointPart`, `StarModule.decomposeProdAdjoint` — `Mathlib/Algebra/Star/Module.lean:172`, `:243` — Projection `x ↦ ⅟2 • (x + star x)` and the linear equivalence with the product of the self- and skew-adjoint parts — same base assumptions as `selfAdjoint.submodule` with `[AddCommGroup A] [Invertible (2 : R)]`.
- `selfAdjoint.val_one`, `selfAdjoint.val_pow` — `Mathlib/Algebra/Star/SelfAdjoint.lean:439`, `:455` — The subtype has `1` and powers inherited from its ambient associative ring — `[Ring A] [StarRing A]`. The ambient multiplication restricts through the instance at line 464 when `[NonUnitalCommRing A]`.
- `Subtype.partialOrder` — `Mathlib/Order/Basic.lean:838` — Pointwise restriction of the ambient order to fixed points, so `x ≤ y` is definitionally `(x : A) ≤ (y : A)` — `[PartialOrder A]`.
- `AddSubgroup.toIsOrderedAddMonoid` — `Mathlib/Algebra/Group/Subgroup/Order.lean:84` (via `to_additive`) — Restricts ordered addition to the subtype — `[AddCommGroup A] [Preorder A] [IsOrderedAddMonoid A]`.
- `instNormedSpaceSubtypeMemAddSubgroupSelfAdjointOfTrivialStarOfStarModule` — `Mathlib/Analysis/CStarAlgebra/Basic.lean:74` — Uses the ambient norm on the self-adjoint part — `[NormedField 𝕜] [NormedSpace 𝕜 A] [Star 𝕜] [TrivialStar 𝕜] [StarModule 𝕜 A]` with `[SeminormedAddCommGroup A] [StarAddMonoid A]`.
- `StarOrderedRing`, `StarOrderedRing.nonneg_iff` — `Mathlib/Algebra/Order/Star/Basic.lean:77`, `:143` — Characterizes `x ≤ y` by `y = x + p` with `p` in the additive submonoid generated by the elements `star s * s`, including the specialization `0 ≤ x` — `[NonUnitalSemiring A] [PartialOrder A] [StarRing A]`, plus `[StarOrderedRing A]` for the lemma.
- `StarOrderedRing.of_nonneg_iff`, `StarOrderedRing.of_nonneg_iff'` — `Mathlib/Algebra/Order/Star/Basic.lean:162`, `:177` — Build the mixin from translation monotonicity and a nonnegativity characterization by sums of star squares or single star squares respectively — `[NonUnitalRing A] [PartialOrder A] [StarRing A]`.
- `IsSelfAdjoint.of_nonneg`, `IsSelfAdjoint.mul_self_nonneg` — `Mathlib/Algebra/Order/Star/Basic.lean:202`, `:221` — Nonnegative elements are self-adjoint, and self-adjoint squares are nonnegative — `[NonUnitalSemiring A] [PartialOrder A] [StarRing A] [StarOrderedRing A]`.
- `SelfAdjointDecompose` — `Mathlib/Algebra/Order/Star/Basic.lean:89` — Every self-adjoint element is a difference of two nonnegative elements — `[AddGroup A] [Star A] [PartialOrder A]`.
- `IsSelfAdjoint.le_algebraMap_norm_self`, `IsSelfAdjoint.neg_algebraMap_norm_le_self` — `Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Order.lean:183`, `:191` — Bound a self-adjoint element by `± algebraMap ℝ A ‖a‖` — `[CStarAlgebra A] [PartialOrder A] [StarOrderedRing A]`.

The ambient star order and the subgroup order are available for the real and complex matrix cases with the matrix order scope. For `selfAdjoint (Matrix (Fin 3) (Fin 3) ℂ)`, the probe synthesized the induced `PartialOrder`, `IsOrderedAddMonoid`, and real `NormedSpace` with the L²-operator norm scope. The ambient `IsOrderedModule ℝ` instance synthesized. A two-field proof that applies the ambient smul inequalities to the subtype coercions also typechecked. The noncommutative self-adjoint subtype needs closure under the symmetrized product and a separate Jordan ring structure. Its inherited natural powers alone give no `MulOneClass`.

## Ordered modules and order units

- `IsOrderedAddMonoid` — `Mathlib/Algebra/Order/Monoid/Defs.lean:26` — Addition preserves the order — `[AddCommMonoid E] [Preorder E]`.
- `PosSMulMono` — `Mathlib/Algebra/Order/Module/Defs.lean:144` — `a • ·` is monotone for `0 ≤ a` — `[SMul R E] [Zero R] [Preorder R] [Preorder E]`.
- `SMulPosMono` — `Mathlib/Algebra/Order/Module/Defs.lean:189` — `· • x` is monotone for `0 ≤ x` — same except `[Zero E]` takes the place of `[Zero R]`.
- `IsOrderedModule`, `IsStrictOrderedModule` — `Mathlib/Algebra/Order/Module/Defs.lean:231`, `:235` — Combine the two nonnegative monotonicity or the two positive strict monotonicity laws — `[SMul R E] [Preorder R] [Preorder E] [Zero R] [Zero E]`. The algebraic module laws are separate.
- `IsOrderedModule.of_smul_nonneg` — `Mathlib/Algebra/Order/Module/Defs.lean:898` — Derives ordered smul from preservation of nonnegativity in both arguments — `[Ring R] [AddCommGroup E] [Module R E]` with partial orders and `IsOrderedAddMonoid` on both types.
- `IsOrderedSMul` — `Mathlib/Algebra/Order/AddTorsor.lean:66` — Both arguments of smul are monotone without a positivity premise — `[LE R] [LE E] [SMul R E]`. The bare names `OrderedSMul` and `OrderedModule` had no matches in the pinned Mathlib tree.
- `instIsOrderedModule` — `Mathlib/Algebra/Order/Star/Basic.lean:422` — Orders the ambient star module via closure of the star-square cone under the scalar action — `[Semiring R] [NonUnitalSemiring A]`, star rings with star orders on both types, and `[Module R A] [StarModule R A] [IsScalarTower R A A] [SMulCommClass R A A]`.
- `Archimedean` — `Mathlib/Algebra/Order/Archimedean/Defs.lean:32` — Every strictly positive `y` has a natural multiple dominating any given `x` — `[AddCommMonoid E] [PartialOrder E]`.
- `gauge`, `gaugeSeminorm` — `Mathlib/Analysis/Convex/Gauge.lean:56`, `:520` — Minkowski functional `sInf {r | 0 < r ∧ x ∈ r • s}` and the bundled seminorm for balanced, convex, absorbent sets — `[AddCommGroup E] [Module ℝ E]`, with `[RCLike 𝕜] [Module 𝕜 E] [IsScalarTower ℝ 𝕜 E]` for the bundled version.

No dedicated order-unit space, Archimedean order-unit axiom, or order-unit norm was found. Mathlib's `Archimedean` quantifies over every strictly positive element, whereas an Archimedean order unit concerns positivity under arbitrarily small perturbations by a chosen unit. UNVERIFIED project integration would use the gauge of `Set.Icc (-e) e` and prove the needed interval and norm properties.

## Cones

- `ConvexCone` — `Mathlib/Geometry/Convex/Cone/Basic.lean:59` — Carrier closed under addition and strictly positive scalars and can be empty — `[Semiring R] [PartialOrder R] [AddCommMonoid E] [SMul R E]`.
- `ConvexCone.hull` — `Mathlib/Geometry/Convex/Cone/Basic.lean:133` — Infimum of the cones containing the set — same.
- `ConvexCone.map`, `ConvexCone.comap` — `Mathlib/Geometry/Convex/Cone/Basic.lean:198`, `:221` — Image and preimage along a linear map — `[Semiring R] [PartialOrder R]`, additive commutative monoids and `R`-modules on both types.
- `ConvexCone.Pointed`, `ConvexCone.Salient` — `Mathlib/Geometry/Convex/Cone/Basic.lean:277`, `:298` — Contains zero, and contains no nonzero vector together with its negative, respectively — adds `[AddCommGroup E]` for salience.
- `ConvexCone.toPreorder`, `ConvexCone.toPartialOrder`, `ConvexCone.to_isOrderedAddMonoid` — `Mathlib/Geometry/Convex/Cone/Basic.lean:321`, `:328`, `:339` — Use `x ≤ y ↔ y - x ∈ C` — base cone assumptions with `[AddCommGroup E]`, pointedness for reflexivity and salience for antisymmetry.
- `ConvexCone.IsReproducing` — `Mathlib/Geometry/Convex/Cone/Basic.lean:393` — Every vector is a difference of two cone elements — `[Semiring R] [PartialOrder R] [AddCommGroup E] [Module R E]`.
- `PointedCone` — `Mathlib/Geometry/Convex/Cone/Pointed.lean:32` — Abbreviation for `Submodule (Nonneg R) E`, with zero and closure under nonnegative scalar multiplication — `[Semiring R] [PartialOrder R] [IsOrderedRing R] [AddCommMonoid E] [Module R E]`.
- `PointedCone.toConvexCone` — `Mathlib/Geometry/Convex/Cone/Pointed.lean:105` — Forgets the restricted-scalar submodule structure to a convex cone — same pointed-cone assumptions.
- `ConvexCone.positive` — `Mathlib/Geometry/Convex/Cone/Basic.lean:559` — Nonnegative elements as a convex cone — `[Semiring R] [PartialOrder R] [AddCommMonoid E] [PartialOrder E] [IsOrderedAddMonoid E] [Module R E] [PosSMulMono R E]`.
- `PointedCone.positive`, `PointedCone.mem_positive` — `Mathlib/Geometry/Convex/Cone/Pointed.lean:301`, `:306` — The cone of nonnegative elements and its membership criterion — adds `[PartialOrder E] [IsOrderedAddMonoid E] [PosSMulMono R E]`.
- `PointedCone.to_isOrderedModule` — `Mathlib/Geometry/Convex/Cone/Pointed.lean:336` — Proves ordered smul from a pointed cone and the difference-membership characterization of the existing order — `[Ring R] [PartialOrder R] [IsOrderedRing R] [AddCommGroup E] [PartialOrder E] [IsOrderedAddMonoid E] [Module R E]`.
- `PointedCone.salient_iff_inter_neg_eq_singleton` — `Mathlib/Geometry/Convex/Cone/Pointed.lean:379` — Salience says the cone intersects its negative only at zero — base pointed-cone assumptions with `[AddCommGroup E]`.
- `PointedCone.dual` — `Mathlib/Geometry/Convex/Cone/Dual.lean:49` — Dual cone to a set relative to `p : E →ₗ[R] F →ₗ[R] R` — `[CommSemiring R] [PartialOrder R] [IsOrderedRing R]` with additive commutative monoids and `R`-modules on `E` and `F`.
- `ProperCone`, `ProperCone.toPointedCone` — `Mathlib/Analysis/Convex/Cone/Basic.lean:60`, `:69` — `ClosedSubmodule (Nonneg R) E` and its forgetful map — pointed-cone assumptions plus `[TopologicalSpace E]`.
- `ProperCone.positive` — `Mathlib/Analysis/Convex/Cone/Basic.lean:148` — Closed cone of nonnegative elements — proper-cone assumptions plus `[PartialOrder E] [IsOrderedAddMonoid E] [PosSMulMono R E] [OrderClosedTopology E]`.

In this API, a pointed cone contains zero, and a proper cone is a closed pointed cone. For an antisymmetric cone order, salience is an additional condition. The square cones and their Jordan-algebra closure and order-unit properties are project work.

## Positive and completely positive maps

- `OrderHom`, `OrderHomClass` — `Mathlib/Order/Hom/Basic.lean:81`, `:123` — Bundled monotone maps `E →o F` and a morphism class for monotonicity — preorders for `OrderHom`, with the relations and a `FunLike` instance for the morphism class.
- `PositiveLinearMap` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:32` — Bundles a `LinearMap` and an `OrderHom`, written `E →ₚ[R] F` (line 40) — `[Semiring R]`, additive commutative monoid, partial order, and `R`-module on both types.
- `PositiveLinearMap.toOrderHom`, `PositiveLinearMap.toLinearMap`, `PositiveLinearMap.ofClass` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:32`, `:50` — Project to the underlying order hom or linear map, or bundle a map satisfying both — base assumptions with `FunLike`, `LinearMapClass`, and `OrderHomClass` for `ofClass`.
- `PositiveLinearMap.mk₀` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:206` — Construct from a linear map taking nonnegative elements to nonnegative elements by applying it to `y - x` — `[Semiring R]`, ordered additive commutative groups, and `R`-modules on both types, with `[IsOrderedAddMonoid]`.
- `OrderHomClass.of_addMonoidHom` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:58` — Upgrades a nonnegativity-preserving class of additive homomorphisms to a monotone class — `FunLike`, `AddMonoidHomClass`, and `[AddGroup] [LE] [AddRightMono]` on both types.
- `PositiveLinearMap.id`, `PositiveLinearMap.comp` — `Mathlib/Algebra/Order/Module/PositiveLinearMap.lean:95`, `:103` — Identity and composition — base assumptions on the relevant types. Pointwise addition and the additive commutative monoid instance (lines 163 and 193) additionally use `[IsOrderedAddMonoid F]`.
- `PositiveLinearMap.exists_norm_apply_le` — `Mathlib/Analysis/CStarAlgebra/PositiveLinearMap.lean:63` — Uniform operator bound for positive complex-linear maps — non-unital C⋆-algebras, partial orders and star orders on both types.
- `CompletelyPositiveMap` — `Mathlib/Analysis/CStarAlgebra/CompletelyPositiveMap.lean:51` — Complex-linear map whose entrywise amplification preserves nonnegativity on `CStarMatrix (Fin k) (Fin k) A` for every `k` — `[NonUnitalCStarAlgebra] [PartialOrder] [StarOrderedRing]` on both types. The notation `A →CP B` is in scope `CStarAlgebra` (line 73).
- `CStarMatrix`, `CStarMatrix.instPartialOrder`, `CStarMatrix.instStarOrderedRing` — `Mathlib/Analysis/CStarAlgebra/CStarMatrix.lean:45`, `:804`, `:806` — Matrix synonym with its own spectral and star orders for square matrices — `[Fintype n] [NonUnitalCStarAlgebra A]` for these order instances.
- `CompletelyPositiveMapClass`, `OrderHomClass.of_map_cstarMatrix_nonneg` — `Mathlib/Analysis/CStarAlgebra/CompletelyPositiveMap.lean:66`, `:97` — The class encodes matrix nonnegativity for `FunLike` maps. With `LinearMapClass` it gives `OrderHomClass` via the size-one case — same ambient C⋆ assumptions.
- `CompletelyPositiveMap.map_cstarMatrix_nonneg` — `Mathlib/Analysis/CStarAlgebra/CompletelyPositiveMap.lean:133` — Matrix nonnegativity preservation for arbitrary finite index type — same ambient assumptions plus `[Fintype n]`.
- `NonUnitalStarAlgHomClass.instCompletelyPositiveMapClass` — `Mathlib/Analysis/CStarAlgebra/CompletelyPositiveMap.lean:153` — Non-unital star algebra homomorphisms are completely positive — same ambient assumptions with `FunLike`, `NonUnitalAlgHomClass`, and `StarHomClass`.

The generic `PositiveLinearMap` applies to real ordered Jordan spaces once their orders are installed. The CP declarations use complex C⋆-algebras. No CP API for real Jordan order-unit spaces was found.

## Quaternions, Cayley–Dickson, and the Albert algebra

- `QuaternionAlgebra` — `Mathlib/Algebra/Quaternion.lean:65` — Four coordinates `re`, `imI`, `imJ`, `imK` with notation `ℍ[R,a,b,c]` or `ℍ[R,a,c]` when `b = 0`. The algebra has `i² = a + b*i` and `j² = c` — no classes to form the four-coordinate type.
- `Quaternion` — `Mathlib/Algebra/Quaternion.lean:684` — Abbreviation for parameters `(-1, 0, -1)`. The `ℍ[R]` notation (line 688) and real `ℍ` (`Mathlib/Analysis/Quaternion.lean:36`) are in scope `Quaternion` — `[Zero R] [One R] [Neg R]` for the abbreviation.
- `QuaternionAlgebra.instRing`, `QuaternionAlgebra.instAlgebra` — `Mathlib/Algebra/Quaternion.lean:437`, `:454` — Associative ring and central scalar algebra on the four-coordinate type — `[CommRing R]`, with `[CommSemiring S] [Algebra S R]` for the `S`-algebra.
- `QuaternionAlgebra.basisOneIJK`, `Quaternion.finrank_eq_four` — `Mathlib/Algebra/Quaternion.lean:517`, `:931` — Basis indexed by `Fin 4`, giving the expected dimension — `[CommRing R]`, with `[StrongRankCondition R]` for the dimension statement.
- `QuaternionAlgebra.instStarQuaternionAlgebra`, `QuaternionAlgebra.instStarRing` — `Mathlib/Algebra/Quaternion.lean:576`, `:601` — Conjugation is `(r + b*i, -i, -j, -k)` in coordinates, with the usual conjugation when `b = 0` — `[CommRing R]`.
- `Quaternion.star_smul` — `Mathlib/Algebra/Quaternion.lean:968` — Quaternion conjugation commutes with coordinatewise smul — `[CommRing R] [Monoid S] [DistribMulAction S R]`. Default synthesis of `StarModule ℝ ℍ` failed. A local instance using this lemma and `star_trivial` enabled the real module on self-adjoint quaternion matrices.
- `Quaternion.star_eq_self` — `Mathlib/Algebra/Quaternion.lean:982` — Fixed quaternions have only the real coordinate — `[CommRing R] [NoZeroDivisors R] [CharZero R]`.
- `Quaternion.normSq`, `Quaternion.normSq_def'` — `Mathlib/Algebra/Quaternion.lean:1008`, `:1018` — Multiplicative map with zero `ℍ[R] →*₀ R`, given by `(q * star q).re` or the sum of four coordinate squares — `[CommRing R]`.
- `Quaternion.normSq_eq_zero`, `Quaternion.normSq_nonneg` — `Mathlib/Algebra/Quaternion.lean:1071`, `:1082` — Positive definiteness of the squared norm — `[CommRing R] [LinearOrder R] [IsStrictOrderedRing R]`.
- `Quaternion.instInv`, `Quaternion.instDivisionRing` — `Mathlib/Algebra/Quaternion.lean:1149`, `:1170` — Inverse `(normSq q)⁻¹ • star q` and the division ring laws — `[Field R] [LinearOrder R] [IsStrictOrderedRing R]`.
- `Quaternion.instInnerProductSpaceReal`, `Quaternion.normSq_eq_norm_mul_self`, `Quaternion.norm_star` — `Mathlib/Analysis/Quaternion.lean:60`, `:63`, `:80` — Real inner product and Euclidean norm from the four coordinates, with the norm invariant under conjugation — real `ℍ`.
- `Quaternion.instNormedDivisionRingReal`, `Quaternion.instNormedAlgebraReal`, `Quaternion.instCStarRingReal`, `Quaternion.instCompleteSpaceReal` — `Mathlib/Analysis/Quaternion.lean:89`, `:93`, `:96`, `:198` — Normed division ring, real normed algebra, C⋆-ring identity and completeness — real `ℍ`.
- `Quaternion.linearIsometryEquivTuple` — `Mathlib/Analysis/Quaternion.lean:162` — Linear isometry with `EuclideanSpace ℝ (Fin 4)` — real `ℍ`.
- `Quaternion.dualNumberEquiv` — `Mathlib/Algebra/DualQuaternion.lean:38` — Equivalence between quaternion algebras over dual numbers and dual numbers over quaternions — `[CommRing R]`.

No Cayley–Dickson construction, octonion type, composition-algebra API for this construction, or Albert algebra was found. Octonions appear in comments in `Mathlib/Algebra/Jordan/Basic.lean:62`, `Mathlib/Algebra/Polynomial/Smeval.lean:175`, `Mathlib/Algebra/Ring/Identities.lean:62`, and `Mathlib/Topology/Homotopy/HSpaces.lean:43`. A probe found no default `PartialOrder ℍ` or star order on square quaternion matrices.

## Hermitian matrices and matrix order and norms

- `Matrix.conjTranspose`, `Matrix.conjTranspose_apply` — `Mathlib/LinearAlgebra/Matrix/ConjTranspose.lean:42`, `:139` — `(Aᴴ) i j = star (A j i)` with `ᴴ` scoped to `Matrix` (line 46) — `[Star α]`.
- `Matrix.instStar`, `Matrix.star_eq_conjTranspose` — `Mathlib/LinearAlgebra/Matrix/ConjTranspose.lean:417`, `:419` — On square matrices, `star A = Aᴴ` — `[Star α]`.
- `Matrix.conjTranspose_conjTranspose`, `Matrix.conjTranspose_add`, `Matrix.conjTranspose_smul` — `Mathlib/LinearAlgebra/Matrix/ConjTranspose.lean:144`, `:263`, `:284` — Involution, preservation of addition and scalar action with scalar star — `[InvolutiveStar α]`, `[AddMonoid α] [StarAddMonoid α]`, and `[Star R] [Star α] [SMul R α] [StarModule R α]` respectively.
- `Matrix.instStarModule` — `Mathlib/LinearAlgebra/Matrix/ConjTranspose.lean:433` — Pointwise scalar action with the conjugate-transpose star law — `[Star R] [Star α] [SMul R α] [StarModule R α]`.
- `Matrix.conjTranspose_mul`, `Matrix.instStarRing` — `Mathlib/LinearAlgebra/Matrix/ConjTranspose.lean:348`, `:437` — Adjoint reverses the order of matrix products, giving the square-matrix star ring — `[Fintype n] [NonUnitalNonAssocSemiring α] [StarRing α]`, with `n` the summed index.
- `Matrix.nonUnitalNonAssocRing`, `Matrix.instNonAssocRing`, `Matrix.instRing` — `Mathlib/Data/Matrix/Mul.lean:532`, `:540`, `:544` — Square matrices inherit a non-unital non-associative ring, unital non-associative ring, or associative ring from the entries — `[Fintype n]`, the corresponding entry class, and `[DecidableEq n]` for the unital structures.
- `Matrix.instAlgebra` — `Mathlib/Data/Matrix/Basic.lean:242` — Central scalar action on square matrices over an associative algebra — `[CommSemiring R] [Semiring α] [Algebra R α] [Fintype n] [DecidableEq n]`.
- `Matrix.IsHermitian`, `Matrix.isHermitian_iff_isSelfAdjoint`, `Matrix.IsHermitian.isSelfAdjoint` — `Mathlib/LinearAlgebra/Matrix/Hermitian.lean:44`, `:51`, `:54` — Predicate `Aᴴ = A` and equivalence with the ambient fixed-point predicate — `[Star α]`. In particular this definition applies to quaternion entries.
- `Matrix.IsHermitian.ext`, `Matrix.IsHermitian.apply`, `Matrix.IsHermitian.ext_iff`, `Matrix.IsHermitian.submatrix` — `Mathlib/LinearAlgebra/Matrix/Hermitian.lean:59`, `:62`, `:65`, `:101` — Entrywise criterion `star (A j i) = A i j` and preservation by principal submatrices — `[Star α]`.
- `Matrix.IsHermitian.add`, `Matrix.IsHermitian.sub`, `Matrix.IsHermitian.smul` — `Mathlib/LinearAlgebra/Matrix/Hermitian.lean:216`, `:249`, `:259` — Closure under addition, subtraction and self-adjoint scalars — `[AddMonoid α] [StarAddMonoid α]`, `[AddGroup α] [StarAddMonoid α]`, or `[Star R] [Star α] [SMul R α] [StarModule R α]`, respectively.
- `Matrix.isHermitian_mul_conjTranspose_self`, `Matrix.isHermitian_conjTranspose_mul_self`, `Matrix.isHermitian_conjTranspose_mul_mul`, `Matrix.isHermitian_mul_mul_conjTranspose` — `Mathlib/LinearAlgebra/Matrix/Hermitian.lean:293`, `:297`, `:302`, `:307` — Hermitian Gram products and conjugation by rectangular matrices — `[NonUnitalSemiring α] [StarRing α]` and finite summed indices.
- `Matrix.IsHermitian.commute_iff`, `Matrix.IsHermitian.pow` — `Mathlib/LinearAlgebra/Matrix/Hermitian.lean:311`, `:342` — Product of two Hermitian matrices is Hermitian iff they commute, and powers of one Hermitian matrix are Hermitian — `[Fintype n] [StarRing α]`, with `[NonUnitalSemiring α]` for the iff and `[Semiring α] [DecidableEq n]` for powers.
- `Matrix.IsHermitian.inv` — `Mathlib/LinearAlgebra/Matrix/Hermitian.lean:360` — Hermitian preservation under the library matrix inverse — `[CommRing α] [StarRing α] [Fintype n] [DecidableEq n]`.
- `Matrix.fromBlocks`, `Matrix.fromBlocks_conjTranspose`, `Matrix.fromBlocks_multiply` — `Mathlib/Data/Matrix/Block.lean:45`, `:138`, `:221` — Assemble a two-by-two block matrix with sum indices, take its adjoint, and multiply blocks — no algebraic assumptions for assembly, `[Star α]` for adjoint, and `[NonUnitalNonAssocSemiring α]` with the two finite inner index types for products.
- `Matrix.blockDiagonal`, `Matrix.blockDiagonal'` — `Mathlib/Data/Matrix/Block.lean:336`, `:577` — Block diagonals on product indices or dependent sum indices — `[Zero α]` and decidable equality of the block index.
- `Matrix.IsHermitian.fromBlocks`, `Matrix.isHermitian_fromBlocks_iff` — `Mathlib/LinearAlgebra/Matrix/Hermitian.lean:157`, `:165` — Hermitian diagonals and adjoint off-diagonal blocks characterize Hermitian block matrices — `[InvolutiveStar α]`.
- `Matrix.isHermitian_blockDiagonal'_iff`, `Matrix.isHermitian_blockDiagonal_iff` — `Mathlib/LinearAlgebra/Matrix/Hermitian.lean:195`, `:201` — Block diagonal is Hermitian iff each diagonal block is Hermitian — `[AddMonoid α] [StarAddMonoid α] [DecidableEq n]` with block index `n`.
- `Matrix.PosSemidef` — `Mathlib/LinearAlgebra/Matrix/PosDef.lean:62` — Hermitian with nonnegative quadratic form on all finitely supported vectors — `[Ring α] [PartialOrder α] [StarRing α]`.
- `Matrix.instPreOrder`, `Matrix.instPartialOrder`, `Matrix.nonneg_iff_posSemidef` — `Mathlib/Analysis/Matrix/Order.lean:45`, `:75`, `:56` — Loewner order via `(B - A).PosSemidef` — `[RCLike 𝕜]`, with instances scoped to `MatrixOrder`.
- `Matrix.instStarOrderedRing` — `Mathlib/Analysis/Matrix/Order.lean:111` — Star order for Loewner-ordered matrices — `[RCLike 𝕜] [Fintype n]` in `MatrixOrder`.
- `Matrix.IsHermitian.eigenvalues`, `Matrix.IsHermitian.eigenvectorBasis`, `Matrix.IsHermitian.spectral_theorem` — `Mathlib/Analysis/Matrix/Spectrum.lean:67`, `:71`, `:143` — Real eigenvalues, orthonormal eigenbasis and unitary diagonalization — `[RCLike 𝕜] [Fintype n] [DecidableEq n]` and a proof of Hermitian symmetry.
- `Matrix.normedAddCommGroup`, `Matrix.frobeniusNormedAddCommGroup`, `Matrix.linftyOpNormedAddCommGroup` — `Mathlib/Analysis/Matrix/Normed.lean:209`, `:562`, `:274` — Maximum entry norm, Frobenius norm, or maximum row sum of entry norms, in `Matrix.Norms.Elementwise`, `Matrix.Norms.Frobenius`, or `Matrix.Norms.Operator` — finite row and column types and `[NormedAddCommGroup α]`.
- `Matrix.instL2OpNormedAddCommGroup`, `Matrix.instL2OpNormedRing` — `Mathlib/Analysis/CStarAlgebra/Matrix.lean:189`, `:275` — Operator norm from the Euclidean vector spaces, in scope `Matrix.Norms.L2Operator` — `[RCLike 𝕜]`, finite row and column indices and decidable equality of the column index. Its square-matrix `NormedRing` was synthesized over both `ℝ` and `ℂ`.

The generic matrix ring, conjugate transpose and Hermitian identities apply over quaternions. The cited Loewner order, L² matrix operator norm and spectral theorem use `RCLike`. The real, complex and quaternion Hermitian Jordan products still need to be installed on the corresponding fixed-point types.

## Clifford algebras and spin factors

- `EuclideanSpace`, `EuclideanSpace.norm_eq` — `Mathlib/Analysis/InnerProductSpace/PiL2.lean:113`, `:160` — `PiLp 2 (n → 𝕜)` with the Euclidean norm — `[RCLike 𝕜] [Fintype n]` for the norm formula. Use `n = Fin m` for the vector part of a spin factor.
- `CliffordAlgebra`, `CliffordAlgebra.ι`, `CliffordAlgebra.ι_sq_scalar` — `Mathlib/LinearAlgebra/CliffordAlgebra/Basic.lean:71`, `:111`, `:119` — Tensor-algebra quotient with a linear generator map and relations `ι Q x * ι Q x = algebraMap R _ (Q x)` — `[CommRing R] [AddCommGroup M] [Module R M]`, and `Q : QuadraticForm R M`.
- `CliffordAlgebra.lift` — `Mathlib/LinearAlgebra/CliffordAlgebra/Basic.lean:136` — Extends linear maps that satisfy the squares relation to algebra homomorphisms — Clifford assumptions and `[Semiring A] [Algebra R A]` on the target.
- `CliffordAlgebra.ι_mul_ι_add_swap` — `Mathlib/LinearAlgebra/CliffordAlgebra/Basic.lean:263` — Symmetric product of generators is the scalar image of `QuadraticMap.polar Q x y` — same Clifford assumptions.
- `CliffordAlgebra.involute`, `CliffordAlgebra.reverse`, `CliffordAlgebra.reverseOpEquiv` — `Mathlib/LinearAlgebra/CliffordAlgebra/Conjugation.lean:45`, `:96`, `:85` — Grade involution, linear word reversal fixing generators, and reversal packaged as an algebra equivalence to the opposite algebra — same Clifford assumptions.
- `CliffordAlgebra.instStarRing`, `CliffordAlgebra.star_ι` — `Mathlib/LinearAlgebra/CliffordAlgebra/Star.lean:35`, `:49` — Default star is `reverse ∘ involute` and negates generators — same Clifford assumptions.
- `spinGroup` — `Mathlib/LinearAlgebra/CliffordAlgebra/SpinGroup.lean:293` — Submonoid defined using the even part of the Clifford algebra and the pin group — same Clifford assumptions.

No Jordan spin factor or its order and norm was found. An UNVERIFIED project construction would use `ℝ × EuclideanSpace ℝ (Fin m)` with the real inner product for the scalar part of the Jordan product. The Clifford anticommutator identity is available for a special-Jordan realization.

## Free algebras, reversal, and polynomial identities

- `FreeMagma`, `FreeMagma.of`, `FreeMagma.lift` — `Mathlib/Algebra/Free.lean:78`, `:79`, `:132` — Binary product trees with leaves in the generator type and a lift of any generator map to a multiplicative map `→ₙ*` — `[Mul A]` on the target for the lift.
- `FreeNonUnitalNonAssocAlgebra`, `FreeNonUnitalNonAssocAlgebra.of` — `Mathlib/Algebra/FreeNonUnitalNonAssocAlgebra.lean:62`, `:69` — Non-unital, non-associative free object as `R[FreeMagma X]` with the singleton generators — `[Semiring R]`.
- `FreeNonUnitalNonAssocAlgebra.lift`, `FreeNonUnitalNonAssocAlgebra.hom_ext` — `Mathlib/Algebra/FreeNonUnitalNonAssocAlgebra.lean:77`, `:102` — Universal equivalence with maps of generators and extensionality — `[Semiring R] [NonUnitalNonAssocSemiring A] [Module R A] [IsScalarTower R A A] [SMulCommClass R A A]` in the section.
- `FreeAlgebra`, `FreeAlgebra.ι`, `FreeAlgebra.instAlgebra` — `Mathlib/Algebra/FreeAlgebra.lean:167`, `:305`, `:262` — Quotient of formal expressions with a generator map and an associative algebra structure — `[CommSemiring R]` for `FreeAlgebra R X`, with `[CommRing R]` giving a `Ring` (line 294).
- `FreeAlgebra.lift`, `FreeAlgebra.hom_ext`, `FreeAlgebra.induction` — `Mathlib/Algebra/FreeAlgebra.lean:368`, `:441`, `:538` — Universal extension to `→ₐ[R]`, hom equality on generators, and induction using scalars, generators, products and sums — `[CommSemiring R]`, with `[Semiring A] [Algebra R A]` for the homomorphism target.
- `FreeAlgebra.equivMonoidAlgebraFreeMonoid`, `FreeAlgebra.basisFreeMonoid` — `Mathlib/Algebra/FreeAlgebra.lean:451`, `Mathlib/LinearAlgebra/FreeAlgebra.lean:36` — Algebra equivalence with finitely supported linear combinations of words and the corresponding word basis — `[CommSemiring R]`.
- `FreeMonoid.reverse`, `FreeMonoid.reverse_of`, `FreeMonoid.reverse_mul`, `FreeMonoid.reverse_reverse` — `Mathlib/Algebra/FreeMonoid/Basic.lean:484`, `:489`, `:493`, `:498` — Word reversal fixes generators, reverses products and is involutive — any generator type.
- `FreeMonoid.instStarMul`, `FreeMonoid.star_of` — `Mathlib/Algebra/Star/Free.lean:28`, `:34` — Word reversal as multiplicative star, fixing generators — any generator type.
- `FreeAlgebra.instStarRing`, `FreeAlgebra.star_ι`, `FreeAlgebra.star_algebraMap`, `FreeAlgebra.starHom` — `Mathlib/Algebra/Star/Free.lean:49`, `:67`, `:70`, `:74` — Reverses products and fixes generators and coefficients, and bundles this as an algebra equivalence to the opposite algebra — `[CommSemiring R]`. `IsSelfAdjoint` therefore expresses reversal invariance here.
- `RingCon`, `ringConGen`, `RingCon.Quotient` — `Mathlib/RingTheory/Congruence/Defs.lean:37`, `:61`, `:190` — Congruence for addition and multiplication, generation from a relation, and quotient — `[Add A] [Mul A]`. The quotient inherits `NonUnitalNonAssocRing` (line 454) or `NonUnitalNonAssocCommRing` (line 459) when the ambient ring has it.
- `ModuleCon`, `ModuleCon.Quotient` — `Mathlib/Algebra/Module/Congruence/Defs.lean:31`, `:80` — Additive and scalar congruence with quotient — `[Add A] [SMul R A]`. The quotient inherits the module given `[Semiring R] [AddCommMonoid A] [Module R A]` (line 132).

No Jordan quotient of the free non-associative algebra, free special Jordan algebra, or tree reversal on `FreeMagma` or `FreeNonUnitalNonAssocAlgebra` was found. Cohn's theorem on reversible elements and Jordan polynomials, and Glennie's identity, have no declarations in the pinned-tree search. The existing `FreeAlgebra` star provides the reversal and fixed-point predicate needed to formulate Cohn's theorem.

## Products, functions, and wrapper transport

- `Pi.nonUnitalNonAssocRing`, `Pi.nonAssocRing`, `Pi.commMagma` — `Mathlib/Algebra/Ring/Pi.lean:79`, `:86`, `Mathlib/Algebra/Group/Pi/Basic.lean:52` — Pointwise instances for dependent functions — each factor supplies the corresponding class.
- `Prod.instNonUnitalNonAssocRing`, `Prod.instNonAssocRing`, `Prod.commMagma` — `Mathlib/Algebra/Ring/Prod.lean:78`, `:87`, `Mathlib/Algebra/Group/Prod.lean:73` — Componentwise instances — both factors supply the corresponding class.
- `CommMagma.to_isCommutative`, `IsMulCommutative.instNonUnitalNonAssocCommRing`, `IsMulCommutative.instNonAssocCommRing` — `Mathlib/Algebra/Group/Semigroup.lean:271`, `Mathlib/Algebra/Ring/Defs.lean:471`, `:515` — Convert commutativity to a property and use it to bundle a non-associative commutative ring — respective ring structure and `[IsMulCommutative A]` for the last two, in scope `IsMulCommutative`. Probes needed this scope to synthesize the commutative non-unital class on products and function spaces over generic non-associative commutative rings.
- `Pi.module`, `Prod.instModule` — `Mathlib/Algebra/Module/Pi.lean:43`, `Mathlib/Algebra/Module/Prod.lean:24` — Same scalar ring acts on all coordinates — `[Semiring R]` and an additive commutative monoid and `R`-module on each factor.
- `Pi.normedAddCommGroup`, `Pi.norm_def` — `Mathlib/Analysis/Normed/Group/Constructions.lean:518`, `:334` (via `to_additive`) — Supremum norm `↑(Finset.univ.sup fun i => ‖f i‖₊)`, zero for an empty index — `[Fintype ι]` and normed additive commutative groups on the factors for the instance.
- `Prod.normedAddCommGroup`, `Prod.norm_def` — `Mathlib/Analysis/Normed/Group/Constructions.lean:310` (via `to_additive`), `:255` — Maximum norm `max ‖p.1‖ ‖p.2‖` — normed additive commutative groups on both factors for the instance, only `[Norm]` on both for the formula.
- `Function.Injective.commMagma` — `Mathlib/Algebra/Group/InjSurj.lean:60` — Pull back commutativity along an injective multiplicative function — `[Mul S] [CommMagma A]`.
- `Function.Injective.addCommGroup` — `Mathlib/Algebra/Group/InjSurj.lean:294` (via `to_additive`) — Pull back additive group laws along the projection of a wrapper — `[AddCommGroup A]` and operations and preservation for `0`, `+`, `-`, subtraction, `ℕ`- and `ℤ`-smul on the wrapper.
- `Function.Injective.nonUnitalNonAssocRing`, `Function.Injective.nonUnitalNonAssocCommRing` — `Mathlib/Algebra/Ring/InjSurj.lean:156`, `:239` — Pull back non-unital ring laws, including commutativity in the second constructor — corresponding class on `A` and wrapper operations and preservation for `0`, `+`, `*`, negation, subtraction, `ℕ`- and `ℤ`-smul.
- `Function.Injective.nonAssocRing`, `Function.Injective.nonAssocCommRing` — `Mathlib/Algebra/Ring/InjSurj.lean:176`, `:259` — Unital variants — corresponding unital class on `A` and the same operation data with `1`, `NatCast` and `IntCast` added. No natural exponentiation required.
- `Function.Injective.module` — `Mathlib/Algebra/Module/Defs.lean:85` — Pull back module laws from `f : S →+ A` and a scalar preservation equation — `[Semiring R] [AddCommMonoid S] [AddCommMonoid A] [SMul R S] [Module R A]`.
- `AddEquiv.module`, `Equiv.smulCommClass`, `Equiv.isScalarTower` — `Mathlib/Algebra/Module/TransferInstance.lean:52`, `Mathlib/Algebra/Group/Action/TransferInstance.lean:38`, `:49` — Transport actions and their laws using equivalences — the corresponding ambient module or action classes. The `Equiv` lemmas use the actions transported by the equivalence.
- `Function.Injective.isOrderedAddMonoid` — `Mathlib/Algebra/Order/Monoid/Basic.lean:31` (via `to_additive`) — Transfer ordered addition along a map that preserves addition and preserves and reflects order — additive commutative monoids and preorders on both types, ordered-addition mixin on the target.
- `invertibleOfNonzero`, `Invertible.map` — `Mathlib/Algebra/GroupWithZero/Invertible.lean:53`, `Mathlib/Algebra/Group/Invertible/Basic.lean:135` — Construct an inverse witness for a nonzero element and transport an inverse witness along a unit-preserving multiplicative map — group with zero for the first, `MulOneClass` on both types and a `MonoidHomClass` for the second.

## Missing (must be built)

- The real Jordan and JB interfaces, including the norm axioms and completeness, Jordan powers and proofs of power associativity, quadratic representations, Peirce spaces and multiplication rules, primitive idempotents, and Jordan frames.
- Ordered real Jordan spaces, including generating and salient square cones, the chosen order unit and its Archimedean axiom, and the order-unit norm or its identification with a given norm. The generic positive linear maps can then use the installed orders.
- The spin factors with their Lorentz cones and norms, and the special Jordan structures on real, complex and quaternion Hermitian matrices. The quaternion case also needs its positivity, norm and spectral results.
- Cayley–Dickson doubling, real octonions and their conjugation and norm laws, and the 27-dimensional Albert algebra with its Jordan identity and JB structure.
- Free Jordan and free special Jordan algebras and their universal properties, the precise Cohn reversal theorem needed by the project, and the formulation and proof of Glennie's identity.

## Pitfalls

- `SymAlg` uses an actual `Invertible (2 : A)` instance on the ambient ring. Synthesis of this instance failed for the probed quaternion matrices and real free algebra. Install a local real inverse witness and map it along `algebraMap ℝ A` using `(Invertible.map (algebraMap ℝ A) (2 : ℝ)).copy 2 (map_ofNat _ _).symm` before elaborating statements with `IsCommJordan Aˢʸᵐ`. Keep the same witness across definitions using the symmetrized product.
- `LinearMap.mulLeft` and `LinearMap.mulRight` depend on the indicated scalar-action laws. Check that the selected `SMul A A` uses the Jordan product and that the module laws and the pulled-back additive operations use the same `ℕ`- and `ℤ`-actions. The `IsUnital.toNonAssocRing` constructors are intended for proofs and can create poor definitional equalities with a chosen explicit unit.
- The fixed-point type has ambient order and norm, and its additive structure is already provided by `selfAdjoint`. Build the Jordan ring with these same additive operations. A conventionally defined product on one wrapper can be transported by a multiplication-preserving map into the appropriate symmetrization.
- Open `MatrixOrder` for Loewner order and the intended single `Matrix.Norms.*` scope for analysis. On bare `Matrix`, multiple norm structures compete. For the self-adjoint subtype, ensure `≤` is induced from the intended ambient order.
- A finite function type has the coordinate sup norm and a product has the maximum of the two norms. The spin-factor vector part calls for the Euclidean norm. An order-unit norm on the full spin factor needs its own norm data.
- The bundled commutative non-associative classes can be derived locally using `open scoped IsMulCommutative`. A single bundled instance on a project wrapper avoids competing paths through its additive, ring and `CommMagma` instances.
- `ConvexCone.Pointed` records zero membership. Check salience separately when constructing the partial order, and check closedness when using `ProperCone`. The additive closure in `StarOrderedRing` is `AddSubmonoid.closure`.
- Import `Mathlib.Algebra.Star.Free` explicitly when using free-algebra word reversal. In the Clifford algebra, use `CliffordAlgebra.reverse` when the required reversal fixes generators.
