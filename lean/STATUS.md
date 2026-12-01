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
| `Ambient/PositiveMap` | interface | sorry (5 lemmas) | — |
| `Ambient/Kadison` | interface | sorry | — |
| `OrderUnit/Defs` | defs | proved | orchestrator |
| `Approx/Defs` | defs | proved | orchestrator |
| `Constants` | defs | proved | orchestrator |
| `Jordan/Models/JordanNorm` | defs | proved | orchestrator |
| `Jordan/Models/SpinFactor` | defs + instance obligations | sorry (norm axioms) | — |
| `Jordan/Models/Octonion` | defs + instance obligations | sorry (ring/star axioms) | — |
| `Jordan/Models/HermMat` | defs + instance obligations | sorry (closure, norm axioms) | — |
| `Jordan/Models/Model` | defs | proved | orchestrator |
| `N1/Defs` | defs + linearity obligations | sorry | — |
| `Main` | statements | sorry | — |

## Inputs (literature results, to be proved like everything else)

None registered yet; each will be a named statement in `Inputs/`.
