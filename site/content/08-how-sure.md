# How sure we are

## Lead

The three theorems, the lower bound and both counterexample families were checked by a computer proof assistant, with the constants and thresholds stated on this page.

## Body

A proof assistant accepts a proof only after checking that every step follows from the axioms by the rules of logic. We used Lean 4 with its library Mathlib. The check rests on three standard axioms: propositional extensionality, that equivalent statements are equal; a rule for forming quotients, sets of equivalence classes; and the axiom of choice. The classical theorems used were proved in Lean, not assumed.

Not formalised: that the first theorem's rate η cannot be improved (proved on paper only); that the second counterexample family is entanglement breaking, meaning that on half of an entangled pair it leaves an unentangled state (not needed); Adams's theorem on vector fields on spheres (not used).

An AI model that had not written the formal statements compared them with the informal ones. The proofs were written and reviewed by AI models and checked by Lean. No human mathematician has checked them yet.

## Caption

The proof map. Each mark is one lemma of the written proof, joined by a line to the lemmas it uses. A lemma whose content lies inside the machine-checked development registers exactly and is printed in green. A lemma proved on paper only is printed in black, without the green impression. The slug line at the foot carries the three axioms, the commit that was checked and the date of the check.

## Key

How to read: green, in register, checked by Lean; black alone, proved on paper and reviewed, not machine-checked.

## Readouts

- `lemma`: `{lemmaTitle}: {statement}. Uses: {uses}. Lean: {leanName}.`
- `lemmaPaperOnly`: `{lemmaTitle}: {statement}. Proved on paper and reviewed; not formalised.`
- `axioms`: `Each main theorem depends on the axioms propext, Quot.sound and Classical.choice, and on nothing else.`
- `slug`: `Checked {date}, commit {commit}. Axioms: propext, Quot.sound, Classical.choice.`
