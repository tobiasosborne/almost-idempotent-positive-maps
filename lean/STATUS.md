# Lean formalisation: status

Updated by the orchestrator at every merge. "Proved" means kernel-checked with no `sorry` in the
file and none in anything it imports; `#print axioms` (via `scripts/check.sh`) is the authority.
Snapshot: 2026-12-02 (campaign resumed; serial workers under the quota rules of the day).
427 Lean files; 22 files still contain `sorry`. `scripts/SorryLeaves.lean` lists, for each open
headline theorem, exactly which `sorry`-carrying declarations it reaches.

## Main theorems (`AlmostIdempotent/Main.lean`; the six original statements are signed off and FROZEN)

`scripts/check.sh` output on `main`:

```
'AlmostIdempotent.n1' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.n2' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'AlmostIdempotent.n3' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'AlmostIdempotent.n3_lower_bound' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.side_spin' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'AlmostIdempotent.side_simplex' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.n3_lower_bound_abstract' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.jbModel_laws' depends on axioms: [propext, Classical.choice, Quot.sound]
CHECK PASSED
```

* **PROVED:** `n1`; `side_simplex`; `n3_lower_bound_abstract` (the lower bound for an ABSTRACT
  finite-dimensional unital JB-algebra, the advisor's preferred form of Difference 7);
  `jbModel_laws` (2026-12-02: every `JBModel s` satisfies the unital JB laws, so N2/N3 in Lean now
  certify a genuine JB-algebra); `n3_lower_bound` (model version, 2026-12-02: the two leg
  contractivity lemmas are now the abstract ones of `Factorization/LegContraction`, instantiated
  at `JBModel s`).
* **Not yet:** `n2` (21 `sorry` leaves), `n3` (34), `side_spin` (2: `Inputs.spinOfTwoMinimal`,
  `Inputs.twoMinimalOfNoThree`, both in `Inputs/HancheOlsenStormer`). `n2` does NOT reach
  `Structure/Composition/Division.sphereFrameBound_of_adams` (checked 2026-12-02).

## Files still containing `sorry` on `main`, and the resume list

Branches are in the main repo; `wip/<branch>` refs (the advisor's snapshots, on origin) hold work
that was uncommitted when the workers stopped. Restart each item from the branch/snapshot named.

| module(s) | `sorry`s | restart from | state | notes |
|---|---|---|---|---|
| Factorization/JordanRequirements, Resets/JordanRequirements | 3 + 4 | `wip/t3/prove-jordan-requirements-1` | all drafted (`encoderContractive`, `decoderContractive` now closed on main — conflicts there resolve in favour of main); snapshot does NOT build | failing modules: `Jordan/Models/MatrixRepresentation` (77:27 unsolved goals, 80:6 type mismatch, 86:24 stuck metavariables) and `Jordan/Models/Albert/TraceInvariant` (26:73, 51:59 unsolved goals; 56:65 linarith fails). Its `Jordan/Models/OperatorJB` had a modifier-order slip (`local noncomputable instance`), fixed in the scratch worktree `orch/verify-wip` only |
| Inputs/McCrimmon, Inputs/HancheOlsenStormer, Inputs/EffrosStormer | 1 + 3 + 3 | `wip/t3/prove-literature-inputs` | drafted; snapshot does NOT build | failing: `Inputs/McCrimmon` (45:2 type mismatch after simplification), `Jordan/Models/RankTwo` (84:74 unsolved goals; needed by HancheOlsenStormer). EffrosStormer: its 3 theorems are unused (Corner is self-contained) and the draft deletes them |
| Inputs/Cohn (`cohn_reversal`, all word lengths) | 1 | — (new) | statement restored | wrongly removed earlier as unused; `Factorization/CycleReadout/Polynomial` needs it for words of every length. The ≤ 11 quantitative form is proved (`Jordan/Polynomial/CohnRepresents`). Needs a proof of Cohn 1954 Thm 4.2 (refs/cohn-1954/) |
| Structure/JordanRequirements | 11 | `t3/prove-jordan-requirements` (2 commits) + `wip/` | 2 sorries left in the draft; HermMat JB norm = max abs. eigenvalue proved | — |
| Factorization/RealRepair (`singletonPolynomial`, `realAnchorReadout`) | 2 | `wip/t3/prove-real-repair-lemmas` | drafted, unbuilt | needs planned `Jordan/Models/MatrixStates`. On main `Small.budget_bounds` was renamed `Small.repairBudget_bounds` (advisor fix) — resolve conflicts in favour of the new names |
| Factorization/TracePairing, TraceRepair | 3 + 6 | `t3/prove-trace-repair-sums` + `wip/` | 1 sorry left in draft | — |
| Resets/Albert, AlbertRotations | 2 + 2 | `t3/prove-albert-resets` (11 commits) + `wip/` | 3 sorries left; Haar averaging and triality kernel-checked | — |
| Resets/Matrix | 3 | `wip/t3/prove-matrix-resets` | 1 sorry left: real orthogonal normal form (rotation planes) for n ≥ 3 | exponentiation and n = 2 done |
| Structure/ColumnCompression (+ Source) | 2 + 1 | `t3/prove-column-helpers` + `wip/` | 2 sorries in draft | snapshot predates the advisor's new `TableInput.exact_seed` field (`Structure/LocalTable.lean`); `localFrame` must now also supply it. On main `cornerFixed` → `idempotentFixed`, `rounded` → `cornerRounded` |
| Structure/InitialBlocks, LocalTable | 3 + 2 | `t3/prove-initial-blocks-local-table` + `wip/` | 1 sorry in draft; 7 helper modules compiled | also predates `exact_seed` |
| Structure/Composition/Division (`sphereFrameBound_of_adams`) | 1 | — | Adams-type bound | off the N2 critical path in the informal proof (replaced by `t2-approx-hurwitz`); still imported, so check `#print axioms` of `n2` after the rest closes; target of Track B |
| Track B topology: ForMathlib/AlgebraicTopology/EquivariantKTheory/{PolynomialIndex, PolynomialLoop, ProjectionClutch}, ForMathlib/Analysis/Complex/Polynomial/UnitDiskContinuity | 4 | `t3/topology-loop-determinant`, `t3/prove-cokernel-radial-transport`, both + `wip/` | loop approximation helpers committed; cokernel projection drafted, unbuilt | low priority; lead's estimate 2,000–6,500 more lines |

Merged 2026-12-02: `prove-hermmat-norm-laws` (HermMat split into `HermMat/Defs` + public
`HermMat`; definitions unchanged, the 30 exported signatures diffed identical against the old
`main`; norm laws and `HermMat.unitalJBLaws` from `RealJordanAlgebra.finiteGroupNorm`); new
`Factorization/LegContraction` (the leg contractivity lemmas, formerly private in
`LowerBoundAbstract`) closes `Factorization.encoderContractive`/`decoderContractive`.
`Resets/JordanRequirements.albertFinite` should now be `inferInstance` (new
`FiniteDimensional ℝ (HermMat 𝕜 n)` instance in `HermMat/Defs`).

Merged from snapshots in the 2026-12-01 round (built and gated): `prove-cycle-decoder-encoder`,
`prove-jb-model-laws`, `prove-jordan-functional-calculus`, `prove-side-result-spin-geometry`,
`abstract-jb-lower-bound`. One more duplicate name fixed on merge: `Small.rho_nonneg` in
`Factorization/CycleReadout/Anchor.lean` renamed `Small.cycleRho_nonneg`.

Superseded snapshots (ignore): `wip/t3/prove-albert-jordan-identity` (certificate route; the
conceptual proof was merged), `wip/t3/prove-even-tangent-zero` (second route; the cubical proof
was merged), `wip/t3/prove-n1-contractivity-1` (duplicate).

## What is proved (no `sorry` in the file; see `#print axioms` for the transitive picture)

N1 (all of `N1/`), Ambient (positive maps, Kadison), Approx (all), Resets (C-reset chain,
Infinitesimal, Averaging, Spin, DirectSum, Newton, Bijective), Structure (ApproxHurwitz — the
topology-free replacement for Adams, node `t2-approx-hurwitz`, accepted — Links, Composition,
Grid, GridRule, Corners, CornerBounds, MixedProjection, NormTest, Maximal, Components, Assembly,
Anchor, Column, Certificates with all 2,545 replay rows kernel-checked, Threshold), Factorization
(all except RealRepair, TracePairing, TraceRepair, JordanRequirements), SideResult (all except via
the inputs above), the Jordan library (Basic, Peirce, Hom, Quadratic with the fundamental formula,
Frame, OneGenerated, Spectral, SquareCone, FiniteOrderNorm, Products, FunctionalCalculus, JBOrder,
PositiveMap, Polynomial/{Words, Cohn ≤ 11, CohnRepresents, Glennie}, Models: SpinFactor, SpinJB,
SpinGeometry, Octonion, OctonionNorm, Special, Classical, Albert with its Jordan identity,
ModelLaws), Inputs (EvenTangentField by a cubical mod-2 count, QuaternionSpectrum).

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
