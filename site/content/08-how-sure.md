# How sure we are

## Lead

The three theorems, the lower bound and both counterexample families were checked by a computer proof assistant, with the constants and thresholds stated on this page.

## Authorship

An AI model that had not written the formal statements compared them with the informal ones. The written proofs were produced and reviewed by AI models. AI models also wrote the formal proofs of the eight theorems, and Lean checked those. No human mathematician has checked either yet.

## Body

A proof assistant accepts a proof only after checking that every step follows from the axioms by the rules of logic. We used Lean 4 with its library Mathlib. The classical theorems used were proved in Lean, not assumed.

Not formalised: that the first theorem's rate η cannot be improved (proved on paper only); that the second counterexample family is entanglement breaking, meaning that on half of an entangled pair it leaves an unentangled state (not needed); Adams's theorem on vector fields on spheres (not used).

## Caption

The proof map: the {lemmas} lemmas of the written proof, one per row of its lemma table, each joined to the lemmas it uses, which lie to its left; the {theorems} squares at the right are the theorems stated in Lean, joined to the lemmas Main.lean cites for them.

## Caption tall

The proof map: the {lemmas} lemmas of the written proof, one per row of its lemma table, each joined to the lemmas it uses, which lie above it; the {theorems} squares at the foot are the theorems stated in Lean, numbered as in the list, joined to the lemmas Main.lean cites for them. Dead ends lie in the quieter columns.

## Key

How to read: square, ink and green in register, a theorem proved in Lean from the three axioms; disc, ink and green in register, a lemma named by a Lean docstring or the formalisation's architecture table, so part of it, not necessarily all, is formalised; ink ring alone, proved on paper and reviewed, named by no Lean file; thin ring, not reviewed, dropped from the final route, or superseded; dashed ring, a search for a counterexample or a lower bound, no theorem claimed; line, uses; dotted line, uses a whole family of lemmas named together; bowed line, two lemmas that each use part of the other, without a circle at the level of steps.

## Labels

- `bandN1`: `first theorem`
- `bandN2`: `second theorem`
- `bandN3`: `third theorem`
- `bandSide`: `side result`
- `bandCount`: `{k} of the {n} lemmas on its route named in Lean`
- `offRoute`: `dead ends: off the final route`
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
- `checked`: `Lean check recorded {date}, commit {commit}.`
- `verify`: `lean/scripts/check.sh fails unless each of the eight theorems depends on these three axioms only; lean/scripts/verify.sh repeats the whole check from a fresh clone in about twenty minutes. Mathlib's prebuilt files are downloaded, not rechecked.`
- `theoremsTitleShort`: `The eight theorems`
- `showStatement`: `The statement, verbatim`
- `showPrintAxioms`: `The output of #print axioms`
- `printTitle`: `Three states: what the first, second and third theorems rest on, drawn heavy.`

## Axioms

- `propext`: `propositional extensionality: two equivalent statements are equal.`
- `QuotSound`: `a rule for forming quotients, sets of equivalence classes.`
- `ClassicalChoice`: `the axiom of choice.`

## Readout line

- `lemmas`: `lemmas (rows of the lemma table)`
- `accepted`: `proved on paper and reviewed`
- `lean`: `named in the Lean development`
- `theorems`: `theorems proved in Lean`

## Readouts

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
