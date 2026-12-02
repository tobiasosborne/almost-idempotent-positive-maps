# Lean formalisation: status

"Proved" means kernel-checked; `#print axioms` (via `scripts/check.sh`) is the authority.
Last end-to-end check: clean build of the project's files from an empty `lean/.lake/build`
(Mathlib cache untouched) with `scripts/clean-build.sh`, 7736 jobs, 787 s at 10 threads, then
CHECK PASSED (2026-12-02, e001bf4). The earlier end-to-end check was at 52dcdcc (7784 jobs, 777 s);
the unused Adams side library was removed between the two.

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
`jbModel_laws` (every model `JBModel s` satisfies the unital JB laws). The linter set is clean
and the build has no warnings. There is no `sorry` anywhere in `lean/`; `SORRY_ALLOWLIST` is empty.

## The Adams side library (removed from `main`, 2026-12-02, user decision)

An earlier route to N2 used Adams's vector-fields theorem; the elementary argument
`Structure/ApproxHurwitz` (node `t2-approx-hurwitz`) replaced it. The unfinished library towards
Adams's theorem (equivariant K-theory of polynomial loops; five unproved statements, used by no
headline theorem) was removed from `main`. It is kept on the branches
`archive/adams-side-library` (the last state on `main`, also the tag
`lean-headline-theorems-proved`), `archive/adams-loop-determinant` and
`archive/adams-cokernel-transport` (two workers' unfinished drafts).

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
