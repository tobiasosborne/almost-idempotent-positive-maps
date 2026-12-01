# Brief for node reviewers

Repo: /home/tobias/Projects/almost-idempotent-positive-maps (shared checkout). Read NORTHSTAR.md,
CLAUDE.md, dictionary.tex, the node file nodes/<id>.tex, and the node files / references it depends on
(refs/, read the cited theorem yourself). Do not edit anything except reviews/<id>.md. No commits.

Check every step: is the claim true, is the justification sufficient, are constants explicit and
independent of dimension, does the statement match what dag.md says the node is for (note
any weakening). Try small counterexamples numerically where useful (python3/numpy/scipy).

Write reviews/<id>.md:
```
# Review of <id> — round <1|2>
Verdict: ACCEPT | FIX NEEDED | REJECT      (round 2: only ACCEPT or REJECT)
## Gaps (numbered; each: the step, what is wrong or missing, what would fix it)
## Nits
## Checked (what you verified, incl. numerics)
```
Round 1: ACCEPT only if only nits remain. Round 2 is final: ACCEPT if only nits remain, else REJECT.
For round 2 append a new section to the existing file; do not delete round 1.
Reply with the verdict line and the gap titles.
