# Lean formalisation: status

Updated by the orchestrator at every merge. "Proved" means kernel-checked with no `sorry` in the
file and none in anything it imports; `#print axioms` (via `scripts/check.sh`) is the authority.
`scripts/SorryLeaves.lean` lists, for each open headline theorem, exactly which `sorry`-carrying
declarations it reaches; this file is driven by its output. Snapshot: 2026-12-02 11:40.

**PHASE B DONE (2026-12-02):** `n3` is on the three standard axioms; every headline theorem is.
The only `sorry`s left are five Track B / Adams statements that no headline theorem reaches.
End-game check (12:35–12:48, main at 52dcdcc): CLEAN build of the project's files from an empty
`lean/.lake/build` (Mathlib cache untouched; old build dir kept as `.lake/build.bak-20261202-123524`)
with `scripts/clean-build.sh`, 7784 jobs, 777 s wall-clock at 10 threads, then CHECK PASSED.

**PHASE A DONE (2026-12-02 11:40):** `n2` is on the three standard axioms; `n3` rests only on
the three classical inputs in the table below; everything builds; CHECK PASSED (d2ef419).

## The plan (user decision 2026-12-02; survives restarts)

* **Phase A (now):** formalise the project's OWN mathematics and iron out kinks. Every leaf that
  is not a restatement of a theorem from the literature gets proved. Done when `n2`, `n3` and
  `side_spin` rest ONLY on the named list of classical inputs below, everything builds and
  `check.sh` passes.
* **Phase B (only after Phase A):** prove the classical inputs.
* Priority of new assignments: Phase A leaves first (Astra), classical inputs last. A classical
  fact needed by a Phase A proof and not yet stated is added as a minimal, exactly cited `sorry`
  theorem under `Inputs/`, and entered in the table below after checking it against the source.
  Running workers are never stopped for a change of priority.
* An estimate that does not close with its stated constant goes to the advisor at once.
* Deleting an unused `sorry` statement: advisor rule of 2026-12-02 (not frozen; reached by no
  headline theorem and the full build passes without it; only the theorem goes; one commit per
  file; one line under "Literature inputs no longer needed").

## Main theorems (`AlmostIdempotent/Main.lean`; the six original statements are signed off and FROZEN)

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

* **PROVED:** `n1`; `side_simplex`; `n3_lower_bound_abstract`; `jbModel_laws` (every `JBModel s`
  satisfies the unital JB laws, so N2/N3 certify a genuine JB-algebra); `n3_lower_bound` (model
  version); `side_spin`; `n2`; `n3` (2026-12-02).
* **Not yet:** none. All eight theorems checked by `check.sh` depend only on
  `[propext, Classical.choice, Quot.sound]` (2026-12-02, after Phase B).

## Open leaves (`scripts/SorryLeaves.lean`, 2026-12-02 11:40) and the resume list

| leaf | reached by | kind | restart from | state |
|---|---|---|---|---|
| ~~`N2.triangleComponentTests`~~ | — | Phase A | — | PROVED 2026-12-02 (constants 160 and 1/5000 close as stated), merged |
| ~~`N2.localFrame` table bounds~~ | — | Phase A | — | PROVED 2026-12-02, merged |
| ~~`N2.movingPair`~~ | — | Phase A | — | PROVED 2026-12-02 (231, 6·10¹⁸ s, localCost + 10¹⁹ close as stated), merged |
| ~~`Factorization.singletonPolynomial`, `realAnchorReadout`~~ | — | Phase A | — | PROVED 2026-12-02 (constants close: 2736, 205200 ≤ 206000, 344, 3096), merged |
| ~~`Inputs.cohn_reversal`~~ | — | classical | — | PROVED 2026-12-02 (Phase B; from the existing three-letter induction `JordanPolynomial.Cohn.bounded` with cutoff `|w|`) |
| ~~`Inputs.lieb_skewInformation_add`~~ | — | classical | — | PROVED 2026-12-02 (Phase B; Wigner–Yanase case via left/right multiplication on Hilbert–Schmidt columns, positive 2×2 blocks and `CFC.sqrt_le_sqrt`) |
| ~~`Inputs.powersStormer_sqrt_sub`~~ | — | classical | — | PROVED 2026-12-02 (Phase B; eigenbasis form of the Powers–Størmer argument) |

Not reached by any headline theorem (Track B, parked): `Structure/Composition/Division`
(`sphereFrameBound_of_adams`), the four `ForMathlib/AlgebraicTopology/EquivariantKTheory` and
`UnitDiskContinuity` files (`t3/topology-loop-determinant`, `t3/prove-cokernel-radial-transport`).

## Classical inputs (Phase B)

| declaration | source | reached by | statement checked against source |
|---|---|---|---|
| `Inputs.cohn_reversal` (`Inputs/Cohn.lean`) | P. M. Cohn, Canad. J. Math. 6 (1954), Thm 4.2 (p. 259), `refs/cohn-1954/paper.pdf`: with < 4 free generators every reversible element of the free associative algebra lies in the special Jordan algebra `J₀` (char ≠ 2) | n3 | yes (2026-12-02, orchestrator): `w + rev w` is reversible; ℝ has char 0; the Lean form takes the degree-`|w|` homogeneous component (Jordan monomials are homogeneous) and evaluates the free identity in an arbitrary real algebra; nonempty word required, as stated |
| `Inputs.lieb_skewInformation_add` (`Inputs/Lieb.lean`) | E. H. Lieb, Adv. Math. 11 (1973), Thm 1 (concavity of `A ↦ Tr K* A^p K A^q`, `p + q ≤ 1`) at `p = q = 1/2` | n3 | yes against the standard statement (source not in `refs/`): `‖[√A, K]‖₂² = 2 Tr K²A − 2 Tr K√AK√A` is convex in `A ≥ 0` and positively homogeneous of degree one, hence subadditive, which is the Lean statement; `K` hermitian, `A, B ≥ 0`, any finite dimension (dimension 0 trivial) |
| `Inputs.powersStormer_sqrt_sub` (`Inputs/PowersStormer.lean`) | R. T. Powers, E. Størmer, Comm. Math. Phys. 16 (1970), Lemma 4.1: `‖√A − √B‖₂² ≤ ‖A − B‖₁` for `A, B ≥ 0` | n3 | yes against the standard statement (source not in `refs/`): the hypothesis is the dual form of `‖A − B‖₁ ≤ c` (for hermitian `A − B`, `‖A − B‖₁ = sup_{‖X‖ ≤ 1, X = X*} |Tr (A − B) X|`), the conclusion is `Tr z*z ≤ c` with `z = √A − √B`; `c ≥ 0` assumed |

## Literature inputs no longer needed

* `Inputs.EffrosStormer.support_commutes`, `support_product`, `projectionRangeJC` (Effros–Størmer
  1979, Lemma 1.2(2), 1.2(3), Thm 1.4(1)): deleted 2026-12-02; `SideResult/Corner/*` proves the
  needed corner facts directly (`side_simplex` on the three standard axioms).
* `N2.exactClassification` as an input (HOS §2.9, Jordan–von Neumann–Wigner): its only use,
  the `ε = 0` case of `n2_main`, is covered by the general branch; the statement is now a PROVED
  corollary of `n2_main` in `Structure/Theorem.lean`.

## Merge log 2026-12-02

`prove-hermmat-norm-laws` (HermMat split into `HermMat/Defs` + `HermMat`, definitions unchanged,
30 signatures identical); `Factorization/LegContraction` (n3_lower_bound); `n2_main` without the
`ε = 0` split; `prove-literature-inputs` (Hanche-Olsen–Størmer rank-two spin, `RankTwo`,
McCrimmon `glennie_special`, Albert Glennie witness: side_spin); `prove-jordan-requirements-1`
(special realization, JB Kadison, Albert facts); `prove-jordan-requirements` (Hurwitz by
Cayley–Dickson doubling); `prove-matrix-resets` (SO(n) rotation-plane normal form);
`prove-albert-resets` (rotation cost 9π closes as stated); `prove-trace-repair-sums` (all nine
trace estimates, constants close as stated; new inputs Lieb, Powers–Størmer); partial merges of
`prove-initial-blocks-local-table` (2586b68) and `prove-column-helpers` (4f1b166, `exact_seed`
supplied, 231 bound proved).

Earlier: merged from snapshots in the 2026-12-01 round: `prove-cycle-decoder-encoder`,
`prove-jb-model-laws`, `prove-jordan-functional-calculus`, `prove-side-result-spin-geometry`,
`abstract-jb-lower-bound`. Renames on main that snapshots must follow: `cornerRounded`,
`idempotentFixed`, `Small.repairBudget_bounds`, `Small.cycleRho_nonneg`.
Superseded snapshots (ignore): `wip/t3/prove-albert-jordan-identity`, `wip/t3/prove-even-tangent-zero`,
`wip/t3/prove-n1-contractivity-1`.

## What is proved (no `sorry` in the file; see `#print axioms` for the transitive picture)

N1 (all of `N1/`), Ambient (positive maps, Kadison), Approx (all), Resets (C-reset chain,
Infinitesimal, Averaging, Spin, DirectSum, Newton, Bijective), Structure (ApproxHurwitz — the
topology-free replacement for Adams, node `t2-approx-hurwitz`, accepted — Links, Composition,
Grid, GridRule, Corners, CornerBounds, MixedProjection, NormTest, Maximal, Components, Assembly,
Anchor, Column, Certificates with all 2,545 replay rows kernel-checked, Threshold), Factorization
(all except RealRepair), SideResult (all), Resets (also Matrix, Albert, AlbertRotations,
JordanRequirements), Structure (also JordanRequirements with Hurwitz, LocalTable, InitialBlocks
except its TriangleTable helper, ColumnCompression/Source), the Jordan library (Basic, Peirce, Hom, Quadratic with the fundamental formula,
Frame, OneGenerated, Spectral, SquareCone, FiniteOrderNorm, Products, FunctionalCalculus, JBOrder,
PositiveMap, Polynomial/{Words, Cohn ≤ 11, CohnRepresents, Glennie}, Models: SpinFactor, SpinJB,
SpinGeometry, Octonion, OctonionNorm, Special, Classical, Albert with its Jordan identity,
ModelLaws), Inputs (EvenTangentField by a cubical mod-2 count, QuaternionSpectrum, HancheOlsenStormer,
McCrimmon, AlbertWitness).

## Findings on the informal side (all resolved)

* `t2-effective` ⟨2⟩2 used Adams's vector-fields theorem; replaced by the accepted node
  `t2-approx-hurwitz` (topology-free n ∈ {1,2,4,8}); thresholds unchanged.
* `t2-effective` certificate: the Lean replay interface omitted that the nonreal first-column
  defining products are exact (step 7.2); fixed; all 2,545 rows kernel-checked; no gap.
* `dictionary.tex`: ‖L‖ = ‖L‖_sa = 1 for positive unital L only when H ≠ {0}; corrected.
* Interface edge cases fixed (none changes a result): `HermMat` needed `star 1 = 1`
  (`NonAssocRing`) and `StarModule ℝ`; `IsJBCase` replaced by the closed `StandardCase`;
  `SideResult.diagonalProduct` needed `0 ≤ r`; Cohn's tetrad statement removed (unused).

## Infrastructure

Cap: 12 cores, 24 GB (user rulings 2026-12-01), slice `aipm-lean.slice`; 5 build slots plus a
reserved slot for pre-merge checks (`AIPM_ORCH=1`); low-priority mode `AIPM_LOWPRI=1`.
Builds by the orchestrator run in the foreground (background tasks die with the session).
