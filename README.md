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
  compared with the informal ones in `lean/STATEMENTS.md`. To check: `cd lean && scripts/check.sh`.

Restarted 2026-12-01. The earlier attempt is archived at
[almost-idempotent-positive-maps-legacy](https://github.com/tobiasosborne/almost-idempotent-positive-maps-legacy);
the commutative case is proved in
[almost-idempotent-stochastic-maps](https://github.com/tobiasosborne/almost-idempotent-stochastic-maps).
