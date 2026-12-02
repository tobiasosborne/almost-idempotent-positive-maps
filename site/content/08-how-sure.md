# What is checked

## Lead

The three theorems, the lower bound and both counterexample families were checked by a proof assistant, with the constants and thresholds stated here.

## Authorship

An AI model that had not written the formal statements compared them with the informal ones. The written proofs were produced and reviewed by AI models. AI models also wrote the formal proofs of the eight theorems, and Lean checked those. No human mathematician has checked either yet.

## Body

A proof assistant accepts a proof only when every step follows from the axioms by logic. The formalisation uses Lean 4 and Mathlib; every classical theorem it uses is proved in Lean, not assumed.

Not formalised: optimality of the first theorem's rate η (proved on paper only); that the second counterexample family is entanglement breaking, leaving no entanglement on half of a pair (not needed); Adams's theorem on vector fields on spheres (not used).

## Caption

The {lemmas} written lemmas (one per table row), joined to what they use to the left; the {theorems} squares are the theorems in Main.lean, joined to the lemmas it cites.

## Caption tall

The {lemmas} written lemmas (one per table row), joined to what they use above; the {theorems} squares at the foot are the numbered theorems in Main.lean, joined to the lemmas it cites.

## Key

How to read: square, theorem proved in Lean (three axioms only); disc, lemma named in Lean (part, not necessarily all, formalised); ink ring alone, proved on paper and reviewed, not named in Lean; thin ring, unreviewed, off-route, or superseded; dashed ring, search only, no theorem claimed; line, uses; dotted line, uses a named family; bowed line, mutual reference without a step-level circle.

## Labels

- `bandN1`: `first theorem`
- `bandN2`: `second theorem`
- `bandN3`: `third theorem`
- `bandSide`: `side result`
- `bandCount`: `{k} of {n} route lemmas named in Lean`
- `offRoute`: `dead ends: off the final route`
- `n1`: `first theorem`
- `n2`: `second theorem`
- `n3`: `third theorem`
- `n3LowerBound`: `lower bound`
- `n3LowerBoundAbstract`: `lower bound, any JB-algebra`
- `sideSpin`: `first counterexample family`
- `sideSimplex`: `second counterexample family`
- `jbModelLaws`: `the model algebras are JB-algebras`
- `mapTitle`: `proof map: first lemmas (left) to Lean theorems (right)`
- `mapHint`: `Press or focus a mark to read it; Escape clears.`
- `mapTitleTall`: `proof map: first lemmas (top) to Lean theorems (bottom)`
- `theoremsTitle`: `The eight theorems of lean/AlmostIdempotent/Main.lean`
- `lines`: `lines {first}–{last}`
- `statementTitle`: `{lean}, verbatim from {file}, lines {first}–{last} (proof omitted)`
- `axiomsTitle`: `The three axioms`
- `printAxiomsTitle`: `#print axioms output for the eight theorems ({file}, lines {first}–{last})`
- `checked`: `Lean check recorded {date}, commit {commit}.`
- `verify`: `lean/scripts/check.sh fails unless all eight theorems use only these three axioms; lean/scripts/verify.sh reruns the check from a fresh clone (~20 min), downloading prebuilt Mathlib files rather than rechecking them.`
- `theoremsTitleShort`: `The eight theorems`
- `showStatement`: `The statement, verbatim`
- `showPrintAxioms`: `The output of #print axioms`
- `printTitle`: `Three states: what the first, second and third theorems rest on, drawn heavy.`

## Axioms

- `propext`: `propositional extensionality: two equivalent statements are equal.`
- `QuotSound`: `a rule for forming quotients, sets of equivalence classes.`
- `ClassicalChoice`: `the axiom of choice.`

## Readout line

- `lemmas`: `lemmas (table rows)`
- `accepted`: `proved on paper, reviewed`
- `lean`: `named in Lean`
- `theorems`: `theorems proved in Lean`

## Readouts

- `stAccepted`: `proved on paper and reviewed`
- `stDraft`: `written, not reviewed`
- `stOffPath`: `dropped from the final route`
- `stOffPathDraft`: `dropped from the final route; unreviewed`
- `stSuperseded`: `superseded`
- `stExplored`: `search only; no theorem claimed`
- `lemmaHead`: `{label}: {status}; {route}.`
- `routeServes`: `on the route to the {list}`
- `routeNone`: `not on any headline route`
- `uses`: `Uses: {list}.`
- `usesNone`: `Uses no other map lemma.`
- `usesFamily`: `Uses as a family: {list}.`
- `inputs`: `Literature cited: {list}.`
- `leanDecl`: `Lean: cited by {n} declarations in {m} files, e.g. {name} ({file}, line {line}); part, not necessarily all, formalised.`
- `leanDeclOne`: `Lean: cited by {name} ({file}, line {line}); part, not necessarily all, formalised.`
- `leanFiles`: `Lean: named in {m} files, e.g. {file}; no single declaration cites it.`
- `leanArch`: `Architecture table places it in {path}.`
- `leanHeadline`: `Main.lean cites it for {names}.`
- `leanNone`: `Lean: not named by any declaration, file or architecture entry.`
- `theoremHead`: `{plain}: {lean}, {file}, lines {first}–{last}. Proved in Lean on the three axioms.`
- `theoremRests`: `Rests on {n} map lemmas ({k} named in Lean).`
- `theoremNoRoots`: `Cites no map lemma; checks the model-algebra definitions.`
- `and`: ` and `
