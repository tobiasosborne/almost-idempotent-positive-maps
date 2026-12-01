# Brief for node provers (read this, then your task)

Repo: /home/tobias/Projects/almost-idempotent-positive-maps (shared checkout, many agents at once).
Read: NORTHSTAR.md, CLAUDE.md, plan/plan.pdf (source plan/plan.tex), dictionary.tex, dag.md.
The drafts plan/drafts/astra-*.md (and their working files in plan/scratch/) are raw material, NOT
trusted. Literature in refs/ (index refs/README.md); read a source before citing it, cite by theorem /
equation number, never quote from memory.

## Output
- Write ONLY the file(s) your task names (nodes/<id>.tex or explore/<name>.md), plus scratch under
  scratch/<your-task-name>/ if you run numerics (python3, numpy, scipy available).
- Write the file EARLY (statement + proof skeleton within your first stretch of work) and extend it
  as you go, so partial work survives.
- Do not edit dag.md, dictionary.tex, plan/, NORTHSTAR.md, council/, summary/, or anyone else's file.
  Do not commit or push.

## Node file format (nodes/<id>.tex) — compiled by nodes/main.tex, macros in nodes/macros.tex
```
\nodehead{<id>}{<title>}{draft}{<dependencies: node ids, dictionary entries, refs with theorem numbers>}
\begin{statement} ...precise statement, all constants explicit... \end{statement}
\begin{proof}
\step{1}{1} Claim. \pf justification naming earlier steps / nodes / dictionary entries / references.
\step{2}{1} sub-claim ... \pf ...
...
\qedstep{1} \pf ...
\end{proof}
\begin{remark} (optional) what is NOT proved, weaker-than-drafted outcomes, rates. \end{remark}
```
No \documentclass, no preamble, no new macros (use \newcommand only if unavoidable, inside the file,
with a name prefixed by your node id letters). Plain amsmath. Must compile inside nodes/main.tex
(test: cd nodes && pdflatex -interaction=nonstopmode main.tex).
Use the notation of dictionary.tex; do not redefine its terms. If you need a new definition, state it
in a remark at the top headed "Proposed dictionary entry" and the orchestrator will move it.

## Standards (CLAUDE.md rule 3 and "the one thing that matters")
- Hierarchical Lamport proof; every step justified; constants tracked explicitly and shown to be
  independent of dim H, of Φ, and of the algebra.
- Re-derive every step of a draft. If a drafted claim is false or only yields something weaker, SAY SO
  in the file and prove the strongest true statement. A confident wrong proof is the worst outcome;
  a precise "this step fails because ..." is a good outcome.
- Stopping point: the node file contains a complete proof of the (possibly corrected) statement, or a
  clear account of exactly where and why it fails. Then stop and reply with 5–10 lines: the final
  statement proved, constants, and any deviation from the plan.

## Changes after council round 1 (apply them)
- N2 is proved for the NORM-ONLY class (dictionary.tex, "norm-only ε-JB-algebra": approximate unit,
  no order). The ordered class is the output of N1 and the setting of N3.
- No recursion on corners of corners (errors compound like C^k ε). As in Kitaev's Stage 1, every corner
  is taken in the WHOLE algebra relative to images of a freshly reset inclusion. Hence Peirce splitting
  is needed for δ-idempotents (‖p²−p‖ ≤ δ), with bounds C(ε+δ).
- Inclusions may be NON-UNITAL (v(1_J) a δ-idempotent): corner inclusions must be covered.
- Error reset: a LOCAL reset (displacement O(δ)) is impossible for spin domains — drafted obstruction in
  explore/reset-linearise.md (δ = π/k² inclusions of S_{2k} at distance ≥ 1/k from every exact one).
  For ℓ_∞^n domains the local one-step form (displacement O(δ), residual O(δ²+ε)) is still the target.
- Council files (read-only, useful hints): council/r1-*.md, council/LEDGER.md, council/scratch-*/.
- Constants must be universal; a recursion depth or number of blocks must never enter a constant.
