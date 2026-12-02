# site/engine

A small linear-algebra engine for the figures of the page, the PDF and the film. Plain TypeScript
with erasable syntax only, no dependencies, no build step, no Node APIs outside `*.test.ts`.

Test: `node --test 'site/engine/*.test.ts'` from the repository root. (Node 24 does not accept a
bare directory, `node --test site/engine/`, as a test target: it tries to load it as a module.)

| module | what |
|---|---|
| `complex.ts`, `matrix.ts` | complex numbers; dense complex matrices, product, adjoint, trace, ∘, commutator, ⊗ |
| `eigen.ts` | hermitian eigen-decomposition (complex Jacobi), operator norm, trace norm, PSD test |
| `qubit.ts` | Paulis, Bloch coordinates, Pauli strings |
| `superop.ts` | maps on n×n matrices as n²×n² matrices; Φ² − Φ; Choi matrix; CP test |
| `qubitMaps.ts` | unital qubit maps from a Bloch matrix T; positivity test; presets |
| `defect.ts` | the defect ‖Φ² − Φ‖: exact where proved, otherwise named lower/upper bounds |
| `spectral.ts` | the spectral idempotent P: iteration 3x² − 2x³ and the dictionary series |
| `rangeAlgebra.ts` | a • b = P(a∘b), Jordan-identity defect, associator, basis of the range |
| `peirce.ts` | Peirce decomposition with respect to a projection |
| `spin.ts` | spin factors; the spin counterexample family (k = 4, 5, 6) |
| `simplex.ts` | the simplex channel of the second family, structured form |
| `constants.ts` | the headline constants of the summary, with Lean names |

Facts the tests pin down that differ from what one might expect:

- The transpose is **not** idempotent: Φ² = I, so ‖Φ² − Φ‖ = 2. The positive, unital, exactly
  idempotent, not completely positive preset is symmetrisation X ↦ (X + Xᵀ)/2, Bloch diag(1, 0, 1).
- For the worked example diag(1, 1, 0.06) the Choi matrix has eigenvalues −0.47, 0.47, 0.47, 1.53.
- `blochMapNorm` (proof in `defect.ts`): for a qubit map that kills 1 and acts on Bloch vectors by
  M, ‖L‖ = ‖L‖_sa = the largest singular value of M. So the full defect ‖Φ² − Φ‖ is now exact for
  every unital qubit map (M = T² − T), not only when T² − T has rank one.
- Spin family: the self-adjoint defect is exactly (n − 1)/n² (proof in `spin.ts`), below the proved
  bound 2/n by about a factor 2; the full defect is only bracketed, [numerical lower bound, 2(n−1)/n²],
  and the lower bound already exceeds (n − 1)/n² (k = 4: 0.0659 against 0.0622).
