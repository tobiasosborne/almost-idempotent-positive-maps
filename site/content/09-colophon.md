# Colophon

## Author

{author}

## Sources

- A. Kitaev, *Almost-idempotent quantum channels and approximate C\*-algebras*, arXiv:2405.02434 (version 2). The completely positive case: Theorem 12.1 (the approximate C\*-algebra), Theorem 2.3 (closeness to a genuine C\*-algebra), Theorem 12.3 (the factorisation); Proposition 3.1 (the exact idempotent near an almost-idempotent element); the question about a nearby idempotent channel, section 1.2.
- E. G. Effros and E. Størmer, *Positive projections and Jordan structure in operator algebras*, Mathematica Scandinavica 45 (1979), 127–138: the fixed points of a positive unital idempotent form a Jordan algebra on a subspace of the same space. The formalisation proves the facts it needs directly.
- C. Tian, *Almost-idempotent quantum channels need not be close to idempotent channels*, Zenodo, doi:10.5281/zenodo.22906336 (2026): the negative answer to Kitaev's question for completely positive idempotents.
- H. Hanche-Olsen and E. Størmer, *Jordan Operator Algebras*: JB-algebras, spin factors and the finite-dimensional classification of Jordan, von Neumann and Wigner (1934).
- P. M. Cohn, *On homomorphic images of special Jordan algebras*, Canadian Journal of Mathematics 6 (1954), Theorem 4.2, used for the third theorem and proved in the formalisation.
- The commutative case, where Φ is a stochastic matrix and an exactly idempotent stochastic matrix within a constant times √η does exist: github.com/tobiasosborne/almost-idempotent-stochastic-maps.
- The plain-text summary of the results, with every statement in full: `summary/summary.pdf` in the repository.

## Repository

github.com/tobiasosborne/almost-idempotent-positive-maps

The formal statements are in `lean/AlmostIdempotent/Main.lean`; `lean/STATEMENTS.md` compares them line by line with the informal ones, and `lean/STATUS.md` records the axioms each result depends on.

## Checking the proofs yourself

The repository's instruction is

    cd lean && scripts/check.sh

The script builds the development with Lean's build tool, Lake; fails if any file contains an unproved statement (`sorry`), declares a new axiom, or uses `native_decide`; and then runs `scripts/PrintAxioms.lean`, which prints the axioms each main theorem depends on. For every main theorem the printed list should be `propext`, `Classical.choice`, `Quot.sound` and nothing else. Nothing is taken on trust except Lean's small core and these three axioms.

As written, the script expects the project's own machine set-up (`scripts/setup-worktree.sh`: a shared copy of Mathlib and a resource limit for the build). The Lean and Mathlib versions are pinned in `lean/lean-toolchain` and `lean/lake-manifest.json`.

## Design

The design takes its cue from Karel Martens's overprinted monoprints. Type: Jost, Commissioner and Cutive Mono.
