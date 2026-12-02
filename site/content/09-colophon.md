# Colophon

## Author

{author}

## Sources

- A. Kitaev, *Almost-idempotent quantum channels and approximate C\*-algebras*, arXiv:2405.02434 (version 2). The completely positive case: Theorem 12.1 (the approximate C\*-algebra), Theorem 2.3 (closeness to a genuine C\*-algebra), Theorem 12.3 (the factorisation); Proposition 3.1 (the exact idempotent near an almost-idempotent element); the question about a nearby idempotent channel, section 1.2.
- E. G. Effros and E. Størmer, *Positive projections and Jordan structure in operator algebras*, Mathematica Scandinavica 45 (1979), 127–138: the fixed points of a positive unital idempotent P form a Jordan algebra under the product P(a∘b), on a subspace of the same space. The formalisation proves the facts it needs directly.
- C. Tian, *Almost-idempotent quantum channels need not be close to idempotent channels*, Zenodo, doi:10.5281/zenodo.22906336 (2026): the negative answer to Kitaev's question for completely positive idempotents, by the simplex channel that is this page's second family.
- H.-E. Li, L. Lin and M. Ragone, *Quantum Markov State Models for Metastable Dynamics*, arXiv:2609.40214 (2026), Proposition C.4: the same channel, far from every completely positive idempotent.
- H. Hanche-Olsen and E. Størmer, *Jordan Operator Algebras*: JB-algebras, spin factors and the finite-dimensional classification of Jordan, von Neumann and Wigner (1934).
- P. M. Cohn, *On homomorphic images of special Jordan algebras*, Canadian Journal of Mathematics 6 (1954), Theorem 4.2, used for the third theorem and proved in the formalisation.
- The commutative case, where Φ is a stochastic matrix and an exactly idempotent stochastic matrix within a constant times √η does exist: github.com/tobiasosborne/almost-idempotent-stochastic-maps.
- The summary of the results in plain words: `summary/summary.pdf` in the repository.

## Repository

github.com/tobiasosborne/almost-idempotent-positive-maps

The formal statements are in `lean/AlmostIdempotent/Main.lean`; `lean/STATEMENTS.md` compares them line by line with the informal ones, and `lean/STATUS.md` records the axioms each result depends on.

## Checking the proofs yourself

You need elan, the Lean installer (github.com/leanprover/elan), together with `git` and `curl`. Then:

    git clone https://github.com/tobiasosborne/almost-idempotent-positive-maps.git
    cd almost-idempotent-positive-maps
    lean/scripts/verify.sh

The script downloads the pinned version of Mathlib, Lean's mathematics library, with its prebuilt files (`lake exe cache get`); builds the whole development with Lean's build tool, Lake (`lake build`); and runs `scripts/PrintAxioms.lean`, which prints the axioms each of the eight main theorems depends on. It fails if any file contains an unproved statement (`sorry`), declares a new axiom, or uses `native_decide`, and it fails if any main theorem depends on an axiom other than `propext`, `Classical.choice` and `Quot.sound`. If everything passes, its last line is

    VERIFIED: all 8 main theorems built and checked by Lean; each depends only on propext, Classical.choice, Quot.sound.

and otherwise a line beginning `NOT VERIFIED:` that says what failed. Every file of this project is checked by Lean's kernel on your machine; beyond that, what is trusted is Lean's small core, these three axioms and Mathlib, whose prebuilt files are downloaded from Mathlib's official build rather than rechecked.

This was run in fresh clones on 2 December 2026, on a laptop with 12 cores and 30 GB of memory that already had Lean installed: about 1 minute of download and 15 to 20 minutes of building, after which the clone took 8.5 GB of disk, plus 0.46 GB of downloaded Mathlib files in Mathlib's cache folder (by default `~/.cache/mathlib`). The Lean and Mathlib versions are pinned in `lean/lean-toolchain` and `lean/lake-manifest.json`. The project's own gate, `lean/scripts/check.sh`, applies the same checks on the project's machine set-up.

## Design

The design takes its cue from Karel Martens's overprinted monoprints. Type: Jost, Commissioner and Cutive Mono, with Noto Sans Math for mathematics and Noto Sans Mono for Lean code.
