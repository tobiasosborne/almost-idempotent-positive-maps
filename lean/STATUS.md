# Lean formalisation: status

Updated by the orchestrator at every merge. "Proved" means kernel-checked with no `sorry` in the
file and none in anything it imports; `#print axioms` (via `scripts/check.sh`) is the authority.
Snapshot: 2026-12-01 evening, after the Codex quota ran out (all Astra/Sol workers stopped).
423 Lean files, 56,180 lines; 25 files still contain `sorry` (24 real ones plus a stale word in a
`Main.lean` docstring).

## Main theorems (`AlmostIdempotent/Main.lean`; the six original statements are signed off and FROZEN)

`scripts/check.sh` output on `main`:

```
'AlmostIdempotent.n1' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.n2' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'AlmostIdempotent.n3' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'AlmostIdempotent.n3_lower_bound' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'AlmostIdempotent.side_spin' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'AlmostIdempotent.side_simplex' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.n3_lower_bound_abstract' depends on axioms: [propext, Classical.choice, Quot.sound]
'AlmostIdempotent.jbModel_laws' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
CHECK PASSED
```

* **PROVED:** `n1`; `side_simplex`; `n3_lower_bound_abstract` (the lower bound for an ABSTRACT
  finite-dimensional unital JB-algebra, the advisor's preferred form of Difference 7; added to
  `Main.lean` after sign-off without touching the frozen statements).
* **Not yet:** `n2`, `n3`, `n3_lower_bound` (model version), `side_spin`, and the advisor's
  required `jbModel_laws` (`UnitalJBAlgebra.Laws (JBModel s)` for all `s`). `jbModel_laws` is
  proved from the component laws and rests only on the hermitian-matrix norm laws
  (`Jordan/Models/HermMat.lean`, `Instances.lean`). Until it is sorry-free, N2/N3 in Lean say
  "close to / factors through `JBModel s`"; "genuine JB-algebra" is NOT certified.
* `Main.lean`'s module docstring still says "All proofs here are `sorry`" (stale; left for the
  advisor, since Main is frozen).

## Files still containing `sorry` on `main`, and the resume list

Branches are in the main repo; `wip/<branch>` refs (the advisor's snapshots, on origin) hold work
that was uncommitted when the workers stopped. Restart each item from the branch/snapshot named.

| module(s) | `sorry`s | restart from | state | notes |
|---|---|---|---|---|
| Factorization/JordanRequirements, Resets/JordanRequirements | 5 + 4 | `wip/t3/prove-jordan-requirements-1` | all 9 drafted; snapshot does NOT build | failing modules: `Jordan/Models/MatrixRepresentation` (77:27 unsolved goals, 80:6 type mismatch, 86:24 stuck metavariables) and `Jordan/Models/Albert/TraceInvariant` (26:73, 51:59 unsolved goals; 56:65 linarith fails). Its `Jordan/Models/OperatorJB` had a modifier-order slip (`local noncomputable instance`), fixed in the scratch worktree `orch/verify-wip` only |
| Inputs/McCrimmon, Inputs/HancheOlsenStormer, Inputs/EffrosStormer | 1 + 3 + 3 | `wip/t3/prove-literature-inputs` | drafted; snapshot does NOT build | failing: `Inputs/McCrimmon` (45:2 type mismatch after simplification), `Jordan/Models/RankTwo` (84:74 unsolved goals; needed by HancheOlsenStormer). EffrosStormer: its 3 theorems are unused (Corner is self-contained) and the draft deletes them |
| Inputs/Cohn (`cohn_reversal`, all word lengths) | 1 | — (new) | statement restored | wrongly removed earlier as unused; `Factorization/CycleReadout/Polynomial` needs it for words of every length. The ≤ 11 quantitative form is proved (`Jordan/Polynomial/CohnRepresents`). Needs a proof of Cohn 1954 Thm 4.2 (refs/cohn-1954/) |
| Structure/JordanRequirements | 11 | `t3/prove-jordan-requirements` (2 commits) + `wip/` | 2 sorries left in the draft; HermMat JB norm = max abs. eigenvalue proved | — |
| Jordan/Models/HermMat (norm laws), Instances (HermMat laws) | 6 + 1 | `wip/t3/prove-hermmat-norm-laws` | 7 sorries in draft; refactor of HermMat into Defs + public file in progress; 30-signature / `rfl` checks prepared | this is the last dependency of `jbModel_laws` |
| Factorization/RealRepair (`singletonPolynomial`, `realAnchorReadout`) | 2 | `wip/t3/prove-real-repair-lemmas` | drafted, unbuilt | needs planned `Jordan/Models/MatrixStates`. On main `Small.budget_bounds` was renamed `Small.repairBudget_bounds` (advisor fix) — resolve conflicts in favour of the new names |
| Factorization/TracePairing, TraceRepair | 3 + 6 | `t3/prove-trace-repair-sums` + `wip/` | 1 sorry left in draft | — |
| Resets/Albert, AlbertRotations | 2 + 2 | `t3/prove-albert-resets` (11 commits) + `wip/` | 3 sorries left; Haar averaging and triality kernel-checked | — |
| Resets/Matrix | 3 | `wip/t3/prove-matrix-resets` | 1 sorry left: real orthogonal normal form (rotation planes) for n ≥ 3 | exponentiation and n = 2 done |
| Structure/ColumnCompression (+ Source) | 2 + 1 | `t3/prove-column-helpers` + `wip/` | 2 sorries in draft | snapshot predates the advisor's new `TableInput.exact_seed` field (`Structure/LocalTable.lean`); `localFrame` must now also supply it. On main `cornerFixed` → `idempotentFixed`, `rounded` → `cornerRounded` |
| Structure/InitialBlocks, LocalTable | 3 + 2 | `t3/prove-initial-blocks-local-table` + `wip/` | 1 sorry in draft; 7 helper modules compiled | also predates `exact_seed` |
| Structure/Composition/Division (`sphereFrameBound_of_adams`) | 1 | — | Adams-type bound | off the N2 critical path in the informal proof (replaced by `t2-approx-hurwitz`); still imported, so check `#print axioms` of `n2` after the rest closes; target of Track B |
| Track B topology: ForMathlib/AlgebraicTopology/EquivariantKTheory/{PolynomialIndex, PolynomialLoop, ProjectionClutch}, ForMathlib/Analysis/Complex/Polynomial/UnitDiskContinuity | 4 | `t3/topology-loop-determinant`, `t3/prove-cokernel-radial-transport`, both + `wip/` | loop approximation helpers committed; cokernel projection drafted, unbuilt | low priority; lead's estimate 2,000–6,500 more lines |

Merged from snapshots in this round (built and gated): `prove-cycle-decoder-encoder`,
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
