# Colophon

## Author

{author}

## Sources

- A. Kitaev, *Almost-idempotent quantum channels and approximate C\*-algebras*, arXiv:2405.02434 (v2): the completely positive case — Theorems 12.1 (approximate C\*-algebra), 2.3 (closeness to a genuine C\*-algebra), 12.3 (factorisation), Proposition 3.1 (exact spectral idempotent), and §1.2 (nearby idempotent channel question).
- E. G. Effros and E. Størmer, *Positive projections and Jordan structure in operator algebras*, Mathematica Scandinavica 45 (1979), 127–138: fixed points of a positive unital idempotent form a Jordan algebra on a subspace of the same space; the formalisation proves the facts it needs directly.
- C. Tian, *Almost-idempotent quantum channels need not be close to idempotent channels*, Zenodo, doi:10.5281/zenodo.22906336 (2026): negative answer to Kitaev's question for completely positive idempotents.
- H. Hanche-Olsen and E. Størmer, *Jordan Operator Algebras*: JB-algebras, spin factors, and the Jordan–von Neumann–Wigner (1934) finite-dimensional classification.
- P. M. Cohn, *On homomorphic images of special Jordan algebras*, Canadian Journal of Mathematics 6 (1954), Theorem 4.2: used for the third theorem and proved in Lean.
- Commutative case (stochastic matrices, where an exact idempotent stochastic matrix within O(√η) does exist): github.com/tobiasosborne/almost-idempotent-stochastic-maps.
- Full written summary: `summary/summary.pdf`.

## Repository

github.com/tobiasosborne/almost-idempotent-positive-maps

Formal statements: `lean/AlmostIdempotent/Main.lean`; line-by-line comparison with informal statements: `lean/STATEMENTS.md`; axioms per result: `lean/STATUS.md`.

## Checking the proofs yourself

Requires elan (github.com/leanprover/elan), `git` and `curl`:

    git clone https://github.com/tobiasosborne/almost-idempotent-positive-maps.git
    cd almost-idempotent-positive-maps
    lean/scripts/verify.sh

The script fetches the pinned Mathlib cache (`lake exe cache get`), builds the development (`lake build`), and runs `scripts/PrintAxioms.lean`. It fails on any `sorry`, custom axiom, `native_decide`, or axiom outside `propext`, `Classical.choice`, `Quot.sound`. Passing output ends with

    VERIFIED: all 8 main theorems built and checked by Lean; each depends only on propext, Classical.choice, Quot.sound.

and failure with `NOT VERIFIED:` and the reason. Lean's kernel checks every project file locally; trusted inputs are Lean's core, the three axioms, and Mathlib's downloaded prebuilt files (not rechecked).

Tested in fresh clones on 2 December 2026 (12-core, 30 GB laptop, Lean pre-installed): ~1 min download, 15–20 min build, 8.5 GB clone plus 0.46 GB in `~/.cache/mathlib`. Versions are pinned in `lean/lean-toolchain` and `lean/lake-manifest.json`; `lean/scripts/check.sh` runs the same checks on the project's local set-up.

## Design

Cue: Karel Martens's overprinted monoprints. Typefaces: Jost, Commissioner and Cutive Mono.
