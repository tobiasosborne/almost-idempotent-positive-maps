# Lean formalisation: status

"Proved" means kernel-checked; `#print axioms` (via `scripts/check.sh`) is the authority.
Last end-to-end check: clean build of the project's files from an empty `lean/.lake/build`
(Mathlib cache untouched) with `scripts/clean-build.sh`, 7784 jobs, 777 s at 10 threads, then
CHECK PASSED (2026-12-02, 52dcdcc); `scripts/check.sh` re-run on every later commit to `main`.

## Main theorems (`AlmostIdempotent/Main.lean`; statements signed off, see `STATEMENTS.md`)

`scripts/check.sh` output on `main`:

```
'AlmostIdempotent.n1' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.n2' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.n3' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.n3_lower_bound' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.side_spin' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.side_simplex' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.n3_lower_bound_abstract' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.jbModel_laws' depends on axioms: [propext, Classical.choice, Quot.sound]
CHECK PASSED
```

All eight are **PROVED**: `n1`, `n2`, `n3`, `n3_lower_bound` (model version),
`n3_lower_bound_abstract` (any finite-dimensional JB-algebra), `side_spin`, `side_simplex`,
`jbModel_laws` (every model `JBModel s` satisfies the unital JB laws). The linter set is clean;
the only build warnings are the five "declaration uses `sorry`" below.

## Unused `sorry` statements (awaiting the user's decision)

Reached by no headline theorem (`scripts/SorryLeaves.lean`); their files are in `SORRY_ALLOWLIST`.
They belong to the Adams route to N2, which the elementary argument `Structure/ApproxHurwitz`
(node `t2-approx-hurwitz`) replaced. Whether to finish or delete them is the user's call.

| declaration | file |
|---|---|
| `N2.sphereFrameBound_of_adams` | `Structure/Composition/Division.lean` |
| `PolynomialIndex.exists_cokernelProjection` | `ForMathlib/AlgebraicTopology/EquivariantKTheory/PolynomialIndex.lean` |
| `PolynomialLoop.SignSymbol.exists_polynomialLoop` | `ForMathlib/AlgebraicTopology/EquivariantKTheory/PolynomialLoop.lean` |
| `ProjectionClutch.DiskProjection.exists_symbol` | `ForMathlib/AlgebraicTopology/EquivariantKTheory/ProjectionClutch.lean` |
| `UnitDiskContinuity.continuousOn_unitDiskFactor_det` | `ForMathlib/Analysis/Complex/Polynomial/UnitDiskContinuity.lean` |

Related branches (kept): `t3/topology-loop-determinant`, `t3/prove-cokernel-radial-transport`.

## Classical inputs: all PROVED inside the formalisation

Stated as separate theorems and checked against the source before they were proved:

| declaration | source | reached by | statement checked against source |
|---|---|---|---|
| `Inputs.cohn_reversal` (`Inputs/Cohn.lean`), PROVED | P. M. Cohn, Canad. J. Math. 6 (1954), Thm 4.2 (p. 259), `refs/cohn-1954/paper.pdf`: with < 4 free generators every reversible element of the free associative algebra lies in the special Jordan algebra `J₀` (char ≠ 2) | n3 | yes (2026-12-02, orchestrator): `w + rev w` is reversible; ℝ has char 0; the Lean form takes the degree-`|w|` homogeneous component (Jordan monomials are homogeneous) and evaluates the free identity in an arbitrary real algebra; nonempty word required, as stated |
| `Inputs.lieb_skewInformation_add` (`Inputs/Lieb.lean`), PROVED | E. H. Lieb, Adv. Math. 11 (1973), Thm 1 (concavity of `A ↦ Tr K* A^p K A^q`, `p + q ≤ 1`) at `p = q = 1/2` | n3 | yes against the standard statement (source not in `refs/`): `‖[√A, K]‖₂² = 2 Tr K²A − 2 Tr K√AK√A` is convex in `A ≥ 0` and positively homogeneous of degree one, hence subadditive, which is the Lean statement; `K` hermitian, `A, B ≥ 0`, any finite dimension (dimension 0 trivial) |
| `Inputs.powersStormer_sqrt_sub` (`Inputs/PowersStormer.lean`), PROVED | R. T. Powers, E. Størmer, Comm. Math. Phys. 16 (1970), Lemma 4.1: `‖√A − √B‖₂² ≤ ‖A − B‖₁` for `A, B ≥ 0` | n3 | yes against the standard statement (source not in `refs/`): the hypothesis is the dual form of `‖A − B‖₁ ≤ c` (for hermitian `A − B`, `‖A − B‖₁ = sup_{‖X‖ ≤ 1, X = X*} |Tr (A − B) X|`), the conclusion is `Tr z*z ≤ c` with `z = √A − √B`; `c ≥ 0` assumed |

Proved where they are used (no separate input statement): Hanche-Olsen–Størmer rank-two facts
(`Inputs/HancheOlsenStormer`, `Jordan/Models/RankTwo`); Jordan identity of the Albert algebra
(`Jordan/Models/Albert`); Hurwitz's theorem by Cayley–Dickson doubling
(`Structure/JordanRequirements/Composition`); Glennie's identity in special Jordan algebras
(McCrimmon; `Inputs/McCrimmon`, `Jordan/Polynomial/Glennie`) and its failure in the Albert algebra
(`Inputs/AlbertWitness`); Kadison's inequality for JB-algebras (`Jordan/PositiveMap`); the real
orthogonal normal form (`ForMathlib/Analysis/Matrix/OrthogonalRotations` and neighbours); the
quaternionic spectral theorem (`Inputs/QuaternionSpectrum`); even tangent fields on spheres vanish
(`Inputs/EvenTangentField`, cubical mod-2 count); the Effros–Størmer corner facts
(`SideResult/Corner`).

## Literature inputs no longer needed

* `Inputs.EffrosStormer.support_commutes`, `support_product`, `projectionRangeJC` (Effros–Størmer
  1979, Lemma 1.2(2), 1.2(3), Thm 1.4(1)): deleted 2026-12-02; `SideResult/Corner/*` proves the
  needed corner facts directly (`side_simplex` on the three standard axioms).
* `N2.exactClassification` as an input (HOS §2.9, Jordan–von Neumann–Wigner): its only use,
  the `ε = 0` case of `n2_main`, is covered by the general branch; the statement is now a PROVED
  corollary of `n2_main` in `Structure/Theorem.lean`.

## Findings on the informal side (all resolved)

* `t2-effective` ⟨2⟩2 used Adams's vector-fields theorem; replaced by the accepted node
  `t2-approx-hurwitz` (topology-free n ∈ {1,2,4,8}); thresholds unchanged.
* `t2-effective` certificate: the Lean replay interface omitted that the nonreal first-column
  defining products are exact (step 7.2); fixed; all 2,545 rows kernel-checked; no gap.
* `dictionary.tex`: ‖L‖ = ‖L‖_sa = 1 for positive unital L only when H ≠ {0}; corrected.
* Interface edge cases fixed (none changes a result): `HermMat` needed `star 1 = 1`
  (`NonAssocRing`) and `StarModule ℝ`; `IsJBCase` replaced by the closed `StandardCase`;
  `SideResult.diagonalProduct` needed `0 ≤ r`; Cohn's tetrad statement removed (unused).
