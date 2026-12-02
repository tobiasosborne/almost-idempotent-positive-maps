# Site data

Data for the web page and the PDF, taken from the repository's own records. Everything here is
generated, except `node-labels.json`.

| File | What it is | Made by |
|---|---|---|
| `proofmap.json` | The lemma graph of `dag.md`: each node's id, plain label, one-line statement, dependencies, status, the headline result it serves, and its Lean counterpart with the evidence for each link. Also the edges, the headlines with their root nodes, and the checks below. | `site/tools/build-proofmap.ts` |
| `node-labels.json` | **Hand-edited.** One plain-language label per node (at most eight words, no node ids, no project slang). | by hand |
| `lean-excerpts.json` | For each of the eight theorems of `lean/AlmostIdempotent/Main.lean`: the verbatim statement (docstring through the end of the statement, proof term omitted), true first and last line, commit. Also the verbatim `#print axioms` block from `lean/STATUS.md`. | `site/tools/build-lean-excerpts.ts` |
| `counts.json` | Node counts by status; Lean files, lines and theorem/lemma declarations. Each number carries its counting rule. | `site/tools/build-counts.ts` |

## Regenerate

Node 24, no dependencies. From the repository root:

```
node site/tools/build-proofmap.ts
node site/tools/build-lean-excerpts.ts
node site/tools/build-counts.ts
node site/tools/check-data.ts        # checks; exits non-zero on failure
```

The scripts refuse to run if `dag.md`, `lean/ARCHITECTURE.md`, `lean/STATUS.md` or anything under
`lean/AlmostIdempotent/` has uncommitted changes, so the data always describes a recorded state.
The commits recorded are the last commits that changed each source (not `HEAD`), so the output
is identical when unrelated commits are made. Running the scripts twice gives byte-identical
files.

`build-lean-excerpts.ts` fails loudly if a theorem name is not found exactly once, if it has no
docstring directly above it, or if the axioms block lacks a line for one of the eight theorems.
`check-data.ts` re-checks the line numbers against the current file.

## How the proof map is derived

- **Status.** Classed by the leading words of the status column (`accepted`, `off path`,
  `superseded`, `draft`, `explored`, …); `statusRaw` keeps the full text. Only `accepted` means
  proved and reviewed. Off-path, superseded, draft and explored nodes are included, so the
  figure can show the dead ends.
- **Dependencies.** Explicit node ids give explicit edges. `n1-*` and `t2-reset-*` give
  *wildcard* edges, kept separately (`dependsOnViaWildcard`) because the row does not say which
  of the matching nodes is meant. The bare token `N2` is an *alias* edge to `t2-effective`, the
  node the Lean statement of `n2` cites. "B-reset" and "B-reset nodes" (in two off-path rows)
  name groups without ids and are left unresolved. Literature and the dictionary are
  `externalInputs`.
- **Headlines and `serves`.** The root nodes of each headline are the node ids that the
  docstring of its Lean theorem in `Main.lean` cites (or its bullet in that file's module
  docstring). One root is added by hand with its source stated: `n1-sharp` (optimality of the
  first theorem's rate; `dag.md` section heading and the summary). A node serves a headline if it
  is reachable from a root along explicit and alias edges. The lower bound is one part of
  `t3-linear-general` and the graph is per node, so only that node is marked as serving the lower
  bound. `jbModel_laws` cites no node. Reachability through wildcard edges only is listed apart
  (`servesOnlyViaWildcardDependencies`).
- **Lean counterpart.** Evidence only:
  - `architecture-table`: the node id is named in the Blueprint column of
    `lean/ARCHITECTURE.md` section 4 (gives a directory, not a file). Wildcards such as `n1-*`,
    `t3-*`, `s-*` do **not** count; they are listed under `architectureWildcardOnly`.
  - `docstring`: a docstring in the file names the node id. When it is the docstring of a
    declaration, that declaration is listed with the citing text. Such a citation usually names
    a step of the node; it means the declaration formalises part of the node, not that it is the
    whole node.
  - `comment`: an ordinary comment names it (none occur at present).
  - `none found`: none of the above. No counterpart is guessed from names.

  Declaration full names come from a simple scanner that tracks `namespace`/`section`/`end`;
  spot-checked, but not produced by Lean itself.

## Caveats and inconsistencies found in the sources

- **Two node-level cycles** in `dag.md`: `t2-albert-reset-structural` ↔ `t2-reset-bijective`
  (both rows say "step-level acyclic") and `t2-effective` ↔ `t2-approx-hurwitz` (the second row
  depends on steps ⟨1⟩2–⟨2⟩1 of `t2-effective`, which lists it as a dependency; both rows now
  say "step-level acyclic"). Edges inside a cycle carry `inCycle: true`; the figure must draw them
  without assuming a DAG.
- `t3-albert-effective` (the explicit threshold for the third theorem) uses `t3-theorem` and
  `t3-linear-general` and is used by no other row of `dag.md`, so it is added by hand as a root
  of the third theorem, with its evidence recorded in `build-proofmap.ts`.
- `t3-repair-comm` is cited by Lean docstrings (`Factorization/Commutative.lean`,
  `Factorization/StateRepair.lean`) but no dependency chain in `dag.md` leads from the third
  theorem to it, so the graph marks it off the route.
- `t2-bounded-dim` and `n1-sharp` are accepted and on a route, but no Lean evidence names them.
  For `n1-sharp` this matches the summary (the optimality of the first theorem's rate is not
  formalised). For `t2-bounded-dim` the dag says `t2-blocks` uses it; the Lean development does
  not cite it.
- Stale wording in `dag.md`: `t2-reset-linf` still says "the open lemma on the critical path"
  (status accepted); `t3-theorem` lists "open input: t2-blocks" (accepted);
  `t3-repair-matrix` says "ℂ, ℍ, linear rate, direct sums open" (covered by later nodes).
- Stale wording in Lean docstrings: `Structure/Links.lean` line 119 "Adams dimension test"
  (Adams was replaced by `t2-approx-hurwitz`); the `## Status` paragraph of `Main.lean` still
  speaks of "the others" resting on something, while `lean/STATUS.md` says all eight are proved.
- The `#print axioms` block is copied from `lean/STATUS.md`; these scripts do not run Lean.
- Twelve rows have no node file (`checks.dagRowsWithoutNodeFile`); their labels are written from
  the `dag.md` row. `t3-linear-general-alt` is written up in
  `nodes/t3-repair-linear-complex-C.tex`.
