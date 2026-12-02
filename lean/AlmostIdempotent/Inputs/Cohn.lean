/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

import AlmostIdempotent.Jordan.Polynomial.Cohn
public import Mathlib.Algebra.Algebra.Basic
public import Mathlib.Basic.Real.Basic

/-!
# Three-generator reversible words

## Implementation notes
Polynomial identities are represented by evaluations for arbitrary real associative algebras.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

/-- Bracketed Jordan monomials, as used in `t3-linear-general` ⟨1⟩3–4. -/
inductive Monomial (ι : Type*) where
  | var (i : ι)
  | fork (l r : Monomial ι)

/-- Number of generator occurrences. -/
def Monomial.degree {ι : Type*} : Monomial ι → ℕ
  | .var _ => 1
  | .fork l r => l.degree + r.degree

/-- Interpretation for an explicit binary product. -/
def Monomial.eval {ι A : Type*} (m : A → A → A) (a : ι → A) : Monomial ι → A
  | .var i => a i
  | .fork l r => m (l.eval m a) (r.eval m a)

/-- Reversal-sum identity in free letters after evaluation in an associative real algebra. -/
def Represents {ι : Type} (w : List ι) (ts : List (ℝ × Monomial ι)) : Prop :=
  ∀ (A : Type) [Ring A] [Algebra ℝ A] (a : ι → A),
    (w.map a).prod + (w.reverse.map a).prod =
      (ts.map fun t ↦ t.1 • t.2.eval (fun x y ↦ (2⁻¹ : ℝ) • (x * y + y * x)) a).sum

/-- Cohn, Thm 4.2 (p. 259), nonempty homogeneous reversible-word specialization over ℝ,
`refs/cohn-1954/paper.pdf`: for every nonempty word `w` in three letters, `w + rev(w)` is a
homogeneous Jordan polynomial of degree `|w|`. Used (for words of every length) in
`Factorization/CycleReadout/Polynomial.lean`, `t3-linear-general` ⟨1⟩4. The three-letter induction
supplies a homogeneous certificate with the word's own length as its cutoff. -/
theorem cohn_reversal (w : List (Fin 3)) (hw : w ≠ []) :
    ∃ ts, Represents w ts ∧ ∀ t ∈ ts, t.2.degree = w.length := by
  obtain ⟨p, hd, _, he⟩ := JordanPolynomial.Cohn.bounded w (List.length_pos_iff.mpr hw) le_rfl
  -- Evaluating a polynomial tree at the input constructors just relabels its nodes.
  let tree (t : JordanMonomial (Fin 3)) := t.eval Monomial.fork Monomial.var
  refine ⟨p.terms.map (fun t ↦ (t.1, tree t.2)), ?_, ?_⟩
  · intro A _ _ a
    let m (x y : A) := (2⁻¹ : ℝ) • (x * y + y * x)
    have eval_tree (t : JordanMonomial (Fin 3)) : (tree t).eval m a = t.eval m a :=
      JordanMonomial.map_eval _ m Monomial.var (Monomial.eval m a) (fun _ _ ↦ rfl) t
    have hv := JordanPolynomial.eval_eq_wordEval_add_reverse a he
    change _ = (List.map (fun (t : ℝ × Monomial (Fin 3)) ↦ t.1 • t.2.eval m a) _).sum
    simp only [List.map_map, Function.comp_def, eval_tree]
    exact hv.symm
  · intro t ht
    obtain ⟨s, hs, rfl⟩ := List.mem_map.mp ht
    have degree_tree (u : JordanMonomial (Fin 3)) : (tree u).degree = u.degree := by
      induction u <;> simp_all [tree, JordanMonomial.eval, Monomial.degree, JordanMonomial.degree]
    exact (degree_tree _).trans (hd s hs)

end AlmostIdempotent.Inputs
