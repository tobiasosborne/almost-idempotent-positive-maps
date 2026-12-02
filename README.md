# almost-idempotent-positive-maps

Generalising Kitaev's theorem on almost-idempotent quantum channels (arXiv:2405.02434) from
completely positive maps to merely positive maps, where the approximate C\*-algebra becomes an
approximate Jordan algebra.

- [`NORTHSTAR.md`](NORTHSTAR.md) — the three statements to prove.
- [`CLAUDE.md`](CLAUDE.md) — how the work is organised.
- `summary/summary.pdf` — the current state in plain language.
- [`lean/`](lean/) — Lean 4 / Mathlib formalisation. N1, N2, N3 (with its lower bound) and both
  side-result families are proved with the stated constants and depend only on Lean's standard
  axioms `[propext, Classical.choice, Quot.sound]`; statements in `lean/AlmostIdempotent/Main.lean`,
  compared with the informal ones in `lean/STATEMENTS.md`. To check it yourself, see below.

Restarted 2026-12-01. The earlier attempt is archived at
[almost-idempotent-positive-maps-legacy](https://github.com/tobiasosborne/almost-idempotent-positive-maps-legacy);
the commutative case is proved in
[almost-idempotent-stochastic-maps](https://github.com/tobiasosborne/almost-idempotent-stochastic-maps).

## Checking the Lean result yourself

You need [elan](https://github.com/leanprover/elan) (the Lean installer), `git` and `curl`.
elan installs the pinned Lean version (`lean/lean-toolchain`) the first time it is needed; in
our tests it was already installed, so that download is not in the times below. Then:

    git clone https://github.com/tobiasosborne/almost-idempotent-positive-maps.git
    cd almost-idempotent-positive-maps
    lean/scripts/verify.sh

The script runs, inside `lean/`, the plain recipe `lake exe cache get` (downloads the pinned
Mathlib and its prebuilt files), `lake build` (compiles the whole project) and
`lake env lean scripts/PrintAxioms.lean` (prints the axioms each main theorem uses). It then
fails if a source file contains `sorry`, `admit`, a new `axiom`, `native_decide`, `unsafe`,
`implemented_by` or `@[extern]`, or if any of the eight main theorems is missing from the
printed list or depends on anything other than `propext`, `Classical.choice`, `Quot.sound`.
If everything passes, the output ends with

    'AlmostIdempotent.n1' depends on axioms: [propext, Classical.choice, Quot.sound]
    ... (the same line for n2, n3, n3_lower_bound, side_spin, side_simplex,
         n3_lower_bound_abstract, jbModel_laws)
    VERIFIED: all 8 main theorems built and checked by Lean; each depends only on propext, Classical.choice, Quot.sound.

and otherwise with a line starting `NOT VERIFIED:` that names what failed. You can also run
the three commands by hand from `lean/`. The project's own files are compiled and checked by
Lean's kernel on your machine; Mathlib's prebuilt files come from Mathlib's official build and
are not rechecked.

Tested on 2026-12-02 in fresh clones on a laptop with 12 cores and 30 GB RAM, with Lean
already installed by elan: the Mathlib download took about 1 minute, the build 15 to 20
minutes (925 s and, for the whole script, 1203 s in two runs), printing the axioms 7 s. The
clone then takes 8.5 GB (7.3 GB of it Mathlib in `lean/.lake/packages`, 1.2 GB the project's
build), plus 0.46 GB of Mathlib's download cache (by default in `~/.cache/mathlib`).

The project's own gate, `cd lean && scripts/check.sh`, runs the same checks (shared code in
`lean/scripts/checks-lib.sh`) but expects this project's machine set-up (a shared Mathlib copy
and a resource limit; `lean/ARCHITECTURE.md`, section 1); use `verify.sh` anywhere else.
