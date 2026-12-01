# Lean formalisation: status

Updated by the orchestrator at every merge. "proved" = kernel-checked, no `sorry` in the file and
none in anything it imports. Nothing else counts.

## Main theorems

| theorem | file | status | rests on (unproved) |
|---|---|---|---|
| `n1` | `Main.lean` | statement only | everything below |
| `n2` | `Main.lean` | statement only | everything below |
| `n3` | `Main.lean` | statement only | everything below |
| `n3_lower_bound` | `Main.lean` | statement only | everything below |
| `side_spin` | `Main.lean` | statement only | everything below |
| `side_simplex` | `Main.lean` | statement only | everything below |

`#print axioms` (via `scripts/check.sh`), current: every main theorem depends on
`[propext, sorryAx, Classical.choice, Quot.sound]`.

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
| `N1/Theorem` | assembly of `n1` | proved modulo the N1 files below | Astra |
| `N1/BinomialSeries` | 5 sorries | in flight (Astra + Sol, duplicate) | |
| `N1/Contractivity` | 3 sorries | in flight (Astra + Sol, duplicate) | |
| `N1/SpectralIdempotent` | 6 | in flight (Sol) | |
| `N1/RangeAlgebra` | 7 | in flight (Sol) | |
| `N1/States` | 3 | in flight (Sol) | |
| `N1/WeightedKadison` | 7 | in flight (Astra) | |
| `N1/HoleSquares` | 5 | in flight (Sol) | |
| `N1/HoleMultipliers` | 8 | in flight (Astra) | |
| `N1/Holes` | 6 | in flight (Astra) | |
| `N1/JordanDefect` | 8 | in flight (Astra) | |
| `Main` | statements | sorry | — |

## Inputs (literature results, to be proved like everything else)

None registered yet; each will be a named statement in `Inputs/`.

## Interface authoring in flight

| layer | author | output |
|---|---|---|
| N2 chain (Approx, Resets, Structure) | Astra | `Approx/*`, `Resets/*`, `Structure/*`, `docs/layers/N2.md` |
| N3 + side result | Astra | `Factorization/*`, `SideResult/*`, `Inputs/*`, `docs/layers/N3.md`, `Side.md` |
| exact Jordan library | Astra (design A) and Sol (design B), better one adopted | `Jordan/*`, `docs/layers/Jordan*.md` |
