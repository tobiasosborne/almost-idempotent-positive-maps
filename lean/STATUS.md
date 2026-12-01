# Lean formalisation: status

Updated by the orchestrator at every merge. "proved" = kernel-checked, no `sorry` in the file and
none in anything it imports. Nothing else counts.

## Main theorems

| theorem | file | status | rests on (unproved) |
|---|---|---|---|
| `n1` | `Main.lean` → `N1/Theorem.n1_main` | **PROVED** (2026-12-01; axioms: propext, Classical.choice, Quot.sound) | nothing |
| `n2` | `Main.lean` | statement only | everything below |
| `n3` | `Main.lean` | statement only | everything below |
| `n3_lower_bound` | `Main.lean` | statement only | everything below |
| `side_spin` | `Main.lean` | statement only | everything below |
| `side_simplex` | `Main.lean` | statement only | everything below |

`#print axioms` (via `scripts/check.sh`), current: `n1` depends on `[propext, Classical.choice,
Quot.sound]` only; every other main theorem still on `sorryAx`.

## Modules

| module | kind | state | owner |
|---|---|---|---|
| `ForMathlib/Quaternion` | API | proved | orchestrator |
| `Ambient/Defs` | defs | proved | orchestrator |
| `Ambient/PositiveMap` | proofs | proved | Astra |
| `Ambient/Kadison` | proofs | proved (Kadison inequality) | Astra |
| `ForMathlib/Algebra/Order/Star/Variance` | API | proved | Astra |
| `OrderUnit/Defs` | defs | proved | orchestrator |
| `Approx/Defs` | defs | proved | orchestrator |
| `Constants` | defs | proved | orchestrator |
| `Jordan/Models/JordanNorm` | defs | proved | orchestrator |
| `Jordan/Models/SpinFactor` | defs + instances | proved | Sol |
| `Jordan/Models/Octonion` | defs + instances | proved | Sol |
| `Jordan/Models/HermMat` | defs + instances | sorry (norm axioms only; Jordan library) | orchestrator |
| `Jordan/Models/Model` | defs | proved | orchestrator |
| `N1/Defs` | defs | proved | Sol |
| `N1/Theorem` | assembly of `n1` | proved | Astra |
| `N1/BinomialSeries` | proofs | proved | Sol |
| `N1/Contractivity` | proofs | proved | Astra |
| `N1/SpectralIdempotent` | proofs | proved | Sol |
| `N1/RangeAlgebra` | proofs | proved | Sol |
| `N1/States` | proofs | proved | Sol |
| `N1/WeightedKadison` | proofs | proved | Astra |
| `N1/HoleSquares` | proofs | proved | Sol |
| `N1/HoleMultipliers` | proofs | proved | Astra |
| `N1/Holes` | proofs | proved | Astra |
| `N1/JordanDefect` | proofs | proved | Astra |
| `Main` | statements | sorry | — |

## Inputs (literature results, to be proved like everything else)

None registered yet; each will be a named statement in `Inputs/`.

## Interface authoring in flight

| layer | author | output |
|---|---|---|
| N2 chain (Approx, Resets, Structure) | Astra | `Approx/*`, `Resets/*`, `Structure/*`, `docs/layers/N2.md` |
| N3 + side result | Astra | `Factorization/*`, `SideResult/*`, `Inputs/*`, `docs/layers/N3.md`, `Side.md` |

## Jordan library

Design A adopted (`docs/layers/Jordan.md`; design B discarded). Core interface files merged:
`Jordan/Basic`, `Jordan/JBAlgebra`, `Jordan/Peirce`, `Jordan/Models/Instances` (sorry). The
`HermMat` norm instances are gated by the closed inductive `HermMat.StandardCase`.
