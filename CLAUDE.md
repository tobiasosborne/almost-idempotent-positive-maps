# How we work

Read `NORTHSTAR.md` first. This file is the whole process. Keep it short; do not add ceremony.

## The one thing that matters

A confident, plausible, wrong claim is the only real failure. Never write that something is
proved unless its node is `accepted`. Say "open", "sketch" or "failed" when that is the truth.

## Layout

| Path | What it is |
|---|---|
| `NORTHSTAR.md` | The target. Changed only by the user or the advisor. |
| `plan/plan.tex` | The argument plan: 3–5 pages, high-level Lamport-style bullets, with a fallback for every step that might fail. |
| `dictionary.tex` | Every notation and definition, each stated exactly once. |
| `dag.md` | The lemma graph: one row per node (id, one-line statement, depends-on, status, prover). |
| `nodes/<id>.tex` | One file per node: the statement and its proof. |
| `reviews/<id>.md` | The review verdicts for that node. |
| `summary/summary.tex` | The human-readable summary, always current, compiled with `pdflatex`. |
| `refs/` | Local copies of the literature (not tracked; see `refs/README.md`). |
| `lean/` | The Lean 4 formalisation (see the section below). |

## Rules

1. **Dictionary.** A term or symbol is defined once, in `dictionary.tex`. Nodes and the summary
   use it; they do not redefine it. If a definition must change, change it there and check what
   depends on it.
2. **DAG.** Work is segmented by `dag.md`. A node is a real lemma that a strong prover handles in
   one sitting, not a micro-step. Tens of nodes, not hundreds. One node, one file.
3. **Lamport proofs.** Every proof is a hierarchical structured proof: numbered steps `⟨1⟩1`,
   `⟨1⟩2`, …, each with its claim and a justification naming the earlier steps, nodes, dictionary
   entries or references it uses; sub-steps `⟨2⟩k` where a step is not immediate; a final QED
   step. Constants are tracked explicitly and shown to be dimension-free.
4. **Review: at most two rounds.** The reviewer is a different model from the prover. Round 1
   returns a verdict with concrete gaps. The prover fixes them. Round 2 is final: **accept** if
   only nits remain, **reject** otherwise. No third round. A rejected node goes to the advisor,
   who restates it, splits it, or reroutes the plan around it.
5. **Summary.** `summary/summary.tex` is updated whenever a node changes status. It must be
   readable by an MSc physics student with no access to this repo: every term defined on first
   use, no project slang, no node ids used as vocabulary, no shorthand. It says plainly what is
   proved, what is open, and what failed.

## Node status

`open` → `draft` (proof written) → `accepted` or `rejected`. `input` marks a result taken from the
literature or the stochastic repo; it names the source and the theorem number.

## References

Read the local source in `refs/` before citing it, and cite by theorem or equation number. If a
needed source is not there, fetch it (arXiv) or say so. Do not quote theorems from memory.

## Who does what

- **Advisor** (Claude Fable 5.2): keeps the goal coherent, owns `NORTHSTAR.md`, rules on rejected
  nodes and on changes of plan.
- **Orchestrator** (Claude Opus 5.5): runs the day-to-day work — dispatches provers and
  reviewers, keeps `dag.md`, the dictionary and the summary current, commits and pushes.
- **Prover** (GPT-6.2 Astra, effort `xhigh`): the canonical prover.
- **Reviewer** (Claude Opus 5.5, effort `xhigh`): reviews Astra's proofs. Gemini 4 Neon was the
  backup prover and reviewer; it is paused (2026-12-01, quota) until the user says otherwise.
- **Council**: the argument plan goes through at most three council rounds before proving
  starts. Individual nodes do not go to council.

## Lean formalisation (`lean/`)

The informal proofs in `nodes/` are the blueprint; `lean/ARCHITECTURE.md` is the design and the
module map. The Lean kernel replaces proof review, so the two-round review rule does not apply
there. What still needs a second pair of eyes is whether a formal *statement* says what the
informal one says: the advisor signs off the statements of the main theorems.

- No `sorry`, no new `axiom`, no `native_decide`, no weakening of a statement to make it provable.
  Unproved inputs live only in the places `lean/ARCHITECTURE.md` names, and are listed in
  `lean/STATUS.md` with the output of `#print axioms` for each main theorem.
- Mathlib conventions throughout: its naming and style, docstrings, no `autoImplicit`, small
  files, reuse of existing Mathlib structures before defining new ones, and no instance diamonds.
- If formalising a step shows the informal proof is wrong or incomplete, stop and tell the
  advisor. That is a result, not an obstacle.
- Workers: GPT-6.2 Astra and GPT-6.2 Sol write the Lean. The orchestrator scopes each task to
  one module with fixed imports and fixed statements, and merges only what builds.

## Housekeeping

Commit small and often on `main` and push. No hooks, no gates, no issue tracker. The summary PDF
is committed alongside its source.
