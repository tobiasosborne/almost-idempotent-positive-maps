# How sure we are

## Lead

The three theorems, the lower bound and both counterexample families were checked by a computer proof assistant, with the constants and thresholds stated on this page.

## Authorship

An AI model that had not written the formal statements compared them with the informal ones. The written proofs were produced and reviewed by AI models. AI models also wrote the formal proofs of the eight theorems, and Lean checked those. No human mathematician has checked either yet.

## Body

A proof assistant accepts a proof only after checking that every step follows from the axioms by the rules of logic. We used Lean 4 with its library Mathlib. The check rests on the three standard axioms listed beside the theorems. The classical theorems used were proved in Lean, not assumed.

Not formalised: that the first theorem's rate η cannot be improved (proved on paper only); that the second counterexample family is entanglement breaking, meaning that on half of an entangled pair it leaves an unentangled state (not needed); Adams's theorem on vector fields on spheres (not used).

## Caption

The proof map. Each mark is one of the {lemmas} lemmas of the written proof, one per row of its lemma table, joined to the lemmas it uses, which lie to its left. Rows are grouped by the theorem a lemma is listed under; dead ends lie in the quieter rows. The squares are the {theorems} theorems stated in Lean, each joined to the lemmas that Main.lean cites for its result.

## Caption tall

The proof map. Each mark is one of the {lemmas} lemmas of the written proof, one per row of its lemma table, joined to the lemmas it uses, which lie above it. Columns are grouped by the theorem a lemma is listed under; dead ends lie in the quieter columns. The squares are the {theorems} theorems stated in Lean, numbered as in the list, each joined to the lemmas that Main.lean cites for its result.

## Key

How to read: square, ink and green in register, a theorem proved in Lean from the three axioms; disc, ink and green in register, a lemma that a Lean docstring or the formalisation's architecture table names, which usually means part of it, not necessarily all, is formalised there; ink ring alone, proved on paper and reviewed, and no Lean file names it; thin ring, written but not reviewed, dropped from the final route, or superseded; dashed ring, a search for a counterexample or a lower bound, no theorem claimed; line, uses; dotted line, uses a whole family of lemmas named together; bowed line, two lemmas that each use part of the other, without a circle at the level of steps (as the lemma table records); crosses in register, the theorems on this sheet are checked by Lean.

## Labels

- `bandN1`: `listed under the first theorem`
- `bandN2`: `listed under the second theorem`
- `bandN3`: `listed under the third theorem`
- `bandSide`: `listed under the side result`
- `n1`: `first theorem`
- `n2`: `second theorem`
- `n3`: `third theorem`
- `n3LowerBound`: `lower bound`
- `n3LowerBoundAbstract`: `lower bound, any JB-algebra`
- `sideSpin`: `first counterexample family`
- `sideSimplex`: `second counterexample family`
- `jbModelLaws`: `the model algebras are JB-algebras`
- `mapTitle`: `the proof map, from the first lemmas (left) to the theorems stated in Lean (right)`
- `mapHint`: `Press or focus a mark to read it; Escape clears.`
- `mapTitleTall`: `the proof map, from the first lemmas (top) to the theorems stated in Lean (bottom)`
- `theoremsTitle`: `The eight theorems of lean/AlmostIdempotent/Main.lean`
- `lines`: `lines {first}–{last}`
- `statementTitle`: `{lean}, verbatim from {file}, lines {first}–{last}; the proof term after := is omitted`
- `axiomsTitle`: `The three axioms`
- `printAxiomsTitle`: `The output of #print axioms for the eight theorems, as recorded in {file}, lines {first}–{last}`
- `checked`: `Last end-to-end check recorded there: {date}, commit {commit}.`
- `development`: `The development: {files} Lean files under lean/AlmostIdempotent, {lines} non-blank lines (comments included), {decls} declarations introduced by theorem or lemma.`
- `printTitle`: `Three states: what the first, second and third theorems rest on, drawn heavy.`

## Axioms

- `propext`: `propositional extensionality: two equivalent statements are equal.`
- `QuotSound`: `a rule for forming quotients, sets of equivalence classes.`
- `ClassicalChoice`: `the axiom of choice.`

## Readout line

- `lemmas`: `lemmas (rows of the lemma table)`
- `accepted`: `proved on paper and reviewed`
- `lean`: `named in the Lean development`
- `dropped`: `unreviewed, dropped or superseded`
- `searches`: `searches, no theorem claimed`
- `theorems`: `theorems proved in Lean`
- `axioms`: `axioms`

## Readouts

- `none`: `Nothing is pressed. The marks with green are named in the Lean development; the ink rings alone are proved on paper only.`
- `stAccepted`: `proved on paper and reviewed`
- `stDraft`: `written, not reviewed`
- `stOffPath`: `dropped from the final route`
- `stOffPathDraft`: `dropped from the final route; written, not reviewed`
- `stSuperseded`: `superseded by later lemmas`
- `stExplored`: `a search; no theorem claimed`
- `lemmaHead`: `{label}: {status}; {route}.`
- `routeServes`: `on the route to the {list}`
- `routeNone`: `not on the route to any headline result`
- `uses`: `Uses: {list}.`
- `usesNone`: `Uses no other lemma of the map.`
- `usesFamily`: `Uses, as a family: {list}.`
- `inputs`: `Cites from the literature: {list}.`
- `leanDecl`: `Lean: cited in the docstrings of {n} declarations in {m} files, for example {name} ({file}, line {line}); each formalises part of the lemma, not necessarily all of it.`
- `leanDeclOne`: `Lean: cited in the docstring of {name} ({file}, line {line}), which formalises part of the lemma, not necessarily all of it.`
- `leanFiles`: `Lean: named in the documentation of {m} files, for example {file}; no single declaration cites it.`
- `leanArch`: `The architecture table of the formalisation places it in {path}.`
- `leanHeadline`: `Main.lean cites it for {names}.`
- `leanNone`: `Lean: no declaration, file or entry of the architecture table names this lemma.`
- `theoremHead`: `{plain}: {lean}, {file}, lines {first}–{last}. Proved in Lean on the three axioms.`
- `theoremRests`: `Through the joins it rests on {n} lemmas of the map; {k} of them are named in the Lean development.`
- `theoremNoRoots`: `Its docstring cites no lemma of the map; it checks the definitions of the model algebras.`
- `and`: ` and `
