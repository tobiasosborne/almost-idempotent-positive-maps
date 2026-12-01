# End-to-end audit of the proof chain

The project claims proofs of three statements (see `NORTHSTAR.md`): N1, N2, N3. Every lemma ("node") was
written by one prover and accepted by one reviewer. Nobody has yet read the chain as a whole. You are an
independent auditor doing that once. Be adversarial: your job is to find what is wrong, not to confirm.

Working directory: `/home/tobias/Projects/almost-idempotent-positive-maps`.

## What to read
- `NORTHSTAR.md` (targets), `dictionary.tex` (every definition), `dag.md` (the lemma graph and statuses),
  `plan/plan.pdf` (the route), `nodes/<id>.tex` (statements and proofs), `reviews/<id>.md` (what the
  reviewer checked). Literature is in `refs/` (index `refs/README.md`).
- Your assigned nodes are named in your task message. Read their proofs in full. Read the *statements* of
  every node they depend on or feed into.

## What to look for, in this order
1. **A wrong step**: an inference that does not follow, an estimate that fails, a case not covered. If you
   can, exhibit the smallest counterexample, by hand or numerically.
2. **Dimension-freeness**: every constant must be independent of dimensions, ranks, spin dimensions and the
   number of blocks. Look for a hidden sum over coordinates or blocks bounded by the triangle inequality, a
   compactness argument applied where the dimension is not fixed, or a constant that silently depends on
   the algebra.
3. **Interface mismatches**: a lemma used under hypotheses it was not proved under (exact versus
   approximate unit, unital versus non-unital maps, ordered versus norm-only class, a threshold or radius
   not respected, a statement that changed after a dependent proof was accepted).
4. **Ultraproduct transfers** (in the structure-theorem stages): only maps given by explicit uniformly
   bounded formulas, or maps on a fixed finite-dimensional domain, may be transferred back from the limit.
   Flag anything else that is "lifted".
5. **Citations**: every external theorem used must exist in `refs/` and say what the proof needs. Open the
   source and check the statement and its hypotheses.
6. **Circularity** across nodes.

Small numerical experiments are welcome where a claim is testable (for example a linear estimate on small
matrix or spin algebras, checking that a constant does not grow with the size). Say what you ran.

## Rules
Read-only: no edits to any project file, no commits, no agents. Scratch files only under
`audit/scratch-<your-name>/`. Write your report early and extend it as you go.

## Report format (`audit/<your-name>.md`)
First line: `Verdict: SOUND` / `SOUND WITH GAPS` / `BROKEN`, for your assigned part.
Then a table, most serious first:

| ID | Class | Node and step | Finding | How checked |
|---|---|---|---|---|

Classes: `FATAL` (the step is wrong and the lemma may be false as stated), `GAP` (the step is not justified
as written but looks repairable; say how), `MISMATCH`, `CITATION`, `NIT`. One paragraph per FATAL, GAP and
MISMATCH: the claim, why it fails, the smallest example or computation, the suggested repair. End with a
short list of the steps you checked most carefully and found correct, so the reader knows your coverage.
