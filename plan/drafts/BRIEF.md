# Common brief for plan drafters

Repository: /home/tobias/Projects/almost-idempotent-positive-maps (shared checkout; other agents work here at the same time).

## Goal
Propose a proof architecture ("argument plan") for the four target statements N1–N4 in NORTHSTAR.md:
generalise Kitaev's almost-idempotent-channels theorem (arXiv:2405.02434) from completely positive
unital maps Φ on B(H), ‖Φ²−Φ‖ ≤ η, to merely positive unital maps; the C*-algebra becomes a
Jordan (JB) algebra. All constants must be universal (independent of dim H and Φ).

## Read first
1. NORTHSTAR.md (the target), CLAUDE.md (working rules: never claim proved what is not proved).
2. Kitaev's LaTeX source refs/kitaev-2405.02434/approximate_algebras.tex. Key labels:
   th_idemp_structure (l.318), th_main (l.460), th_main_ext (l.1538), th_almost_idemp (l.2192),
   th_factorization (l.2730). Read the proofs, not just the statements.
3. The proved commutative case: refs/aism-paper/main.tex (4 pages; note its section on the repaired
   factorization ledger: Kitaev's diagonal in th_factorization is not central and was repaired).
   Full stochastic repo: /home/tobias/Projects/almost-idempotent-stochastic-maps.
4. Other local literature: refs/README.md (Hanche-Olsen–Størmer "Jordan Operator Algebras" in refs/hos/,
   Effros–Størmer on positive projections, Blecher–Neal, Idel's thesis, ...). Read a source before citing
   it; cite by theorem/equation number; never quote a theorem from memory as if verbatim.
5. Quarry, NOT trusted: the legacy attempt /home/tobias/Projects/almost-idempotent-positive-maps-legacy
   (retracted claims: docs/LEARNINGS.md — read it; claimed N1-type proof:
   agent-B/theory/theorem-B-algebraic-bridge.md and report/sections/06-bridge-theorem.tex; its definition
   of an ε-JB algebra: definitions/def-eps-jb-algebra.md). Nothing there is trusted until re-proved.

## What the draft must contain
1. The chain of key lemmas for N1, N2, N3, N4 (a DAG in prose: statement, depends-on).
2. For each of Kitaev's steps: does it carry over to the Jordan/positive setting, does it break, and
   what replaces it.
3. A precise proposed definition of "approximate JB-algebra" (defect ε), with justification.
4. Expected rates (η vs √η vs worse) for each of N1–N4, with evidence.
5. Risk of each step (low/medium/high) and a fallback for every risky step, saying what the final
   theorem degrades to if the fallback is used.
6. Real mathematics on the hard steps: attempt the proofs, find the obstruction, run small numerical
   experiments (python3 with numpy 1.26 / scipy 1.11 is available; no cvxpy). Tag every claim:
   **[PROVED]** (you wrote a complete argument, included or in your scratch dir),
   **[NUMERICS]** (checked numerically; say how), **[CITED]** (with source and theorem number, after
   reading it), **[GUESS]** (heuristic/expectation). Never blur these.

## Open questions from the advisor (questions, NOT conclusions — settle what you can, with evidence)
(a) Is the defect in N1 of order η or only √η for merely positive maps? (The legacy repo claimed √η in
    general and η only under complete positivity; unverified.)
(b) Which parts reduce to Kitaev's theorems (e.g. for special Jordan algebras, decomposable maps, through
    an enveloping C*-algebra), and which genuinely need new arguments?
(c) For N2: is there a workable analogue of Kitaev's diagonal/averaging error reduction for Jordan
    algebras, including spin factors and the exceptional algebra? Is a softer route (compactness or
    ultraproduct, giving a dimension-free but non-explicit modulus) available as a fallback?
(d) Can the approximate Jordan algebra coming from a positive map on B(H) be close to the exceptional
    algebra at all, or is the special (operator) case enough for N1, N3, N4?
(e) For N4: what is the right route to an exactly idempotent positive unital map, and what rate does it
    cost? (Commutative case: sharp rate √η.)

## Rules
- Write ONLY your output file (given below) plus scratch files under plan/scratch/<your-name>/.
- Do NOT read other drafters' files in plan/drafts/ (independence matters). Do NOT commit or push.
- Markdown. Aim for 4–12 pages of substance; mathematics in LaTeX-style inline notation is fine.
- End with a section "Top risks and what I would do first".
- A confident plausible wrong claim is the worst possible output. Say "open", "sketch", "guess" freely.
