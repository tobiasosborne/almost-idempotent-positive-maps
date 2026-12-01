# North star

**Generalise every part of Kitaev's theorem on almost-idempotent quantum channels
(arXiv:2405.02434) from completely positive maps to merely positive maps.**

## Setting

`H` is a finite-dimensional complex Hilbert space, `B(H)` its operators, `B(H)_sa` the hermitian
ones. `Φ : B(H) → B(H)` is linear, **positive** (`X ≥ 0 ⇒ Φ(X) ≥ 0`) and **unital**
(`Φ(1) = 1`), with `‖Φ² − Φ‖ ≤ η` in the norm induced by the operator norm. Every constant below
must be **universal**: independent of `dim H` and of `Φ`.

## What Kitaev proved (the completely positive case)

| | Kitaev's statement | Label in his source |
|---|---|---|
| K1 | The image of the nearby idempotent `Φ̃ = θ(2Φ−1)`, with product `X⋆Y = Φ̃(XY)`, is an `O(η)`-C\*-algebra. | `th_almost_idemp` |
| K2 | Every finite-dimensional `ε`-C\*-algebra is `O(ε)`-isomorphic to a genuine C\*-algebra, dimension-free. | `th_main` |
| K3 | `Φ` factors approximately through a C\*-algebra `B` by completely positive unital maps `Δ, Υ`: `ΔΥ ≈ Φ`, `ΥΔ ≈ 1`, `Υ(Δ(X)Δ(Y)) ≈ XY`, all to `O(η)`. | `th_factorization` |

Complete positivity gives the Schwarz inequality `Φ(X)†Φ(X) ≤ Φ(X†X)` and the Stinespring
dilation. A merely positive map has only **Kadison's inequality** `Φ(a)² ≤ Φ(a²)` for hermitian
`a`. So the natural product is the Jordan product `a∘b = (ab+ba)/2` and the natural target is a
**Jordan algebra** of hermitian operators, not an associative algebra.

## What we will prove (the positive case)

- **N1 — approximate Jordan algebra.** The hermitian part of the image of `Φ̃`, with product
  `a • b = Φ̃(a∘b)`, is an approximate Jordan (JB) algebra with defect `ε(η) → 0` as `η → 0`.
- **N2 — structure theorem.** Every finite-dimensional approximate JB-algebra with defect `ε` is
  `O(ε)`-isomorphic to a genuine finite-dimensional JB-algebra (a direct sum of spin factors,
  hermitian matrices over the reals, complexes and quaternions, and the 27-dimensional
  exceptional algebra).
- **N3 — factorization.** `Φ` factors approximately through a genuine finite-dimensional
  JB-algebra `J` by positive unital maps `Δ : J → B(H)_sa`, `Υ : B(H)_sa → J`, with `ΔΥ ≈ Φ`,
  `ΥΔ ≈ 1` and `Υ(Δ(x)∘Δ(y)) ≈ x∘y`.
- **N4 — rounding to an exact idempotent: the obstruction and what survives.** (Revised
  2026-12-01; see the note below.)
  - **(a) Obstruction.** There is no universal bound: there are positive unital `Φ` on `B(H)`,
    even completely positive ones, with `‖Φ² − Φ‖ → 0` whose distance to every positive unital
    map `E` with `E² = E` on the same `B(H)` stays above a fixed constant.
  - **(b) What survives.** The strongest true positive statements: the commutative (stochastic)
    case with the sharp rate `√η`; a bound at fixed `dim H`; an exact idempotent on an enlarged
    space; and, if one exists, an intrinsic condition on `Φ` that gives a dimension-free rate.

**Note on N4.** The original N4 asked for a positive unital `E` with `E² = E` and `‖Φ − E‖` small,
with a universal bound. Kitaev poses the completely positive version as an open problem (after
his Example in the section on idempotent and almost-idempotent maps). The drafting round found
counterexamples, checked once by an independent model; the completely positive case is also
answered negatively in the literature (`refs/tian-zenodo-22906336/`). The mechanism: the range of
an exact positive unital idempotent is a Jordan algebra that must be represented inside the same
Hilbert space, and the Jordan algebra that `Φ` approximately carries can be too large to fit.

The exact definition of "approximate JB-algebra" and the exact rates (`η` versus `√η`) are part
of the work. Find the true rates; do not assume them.

## Done means

N1–N4 are each **accepted** with universal constants. If one of them is false or out of reach as
stated, done means a proved counterexample or obstruction together with the strongest statement
that is true. A restricted version (extra hypotheses, special Jordan algebras only, a
dimension-dependent constant) is a partial result and is labelled as one.

## What we inherit

- **Kitaev's paper**, local source in `refs/kitaev-2405.02434/`. Trusted, with one correction:
  the stochastic repo found that the diagonal used in the proof of K3 is not central and
  repaired it (see its paper, section "The repaired factorization ledger").
- **The stochastic theorem** (`../almost-idempotent-stochastic-maps`, 4-page paper copied to
  `refs/aism-paper/`): the commutative case of N4. Trusted as an input.
- **The legacy attempt** (`../almost-idempotent-positive-maps-legacy`). A quarry for ideas, not
  a source of truth: nothing in it is trusted until re-proved here. Its list of retracted claims
  (`docs/LEARNINGS.md`) is worth reading before repeating them.
