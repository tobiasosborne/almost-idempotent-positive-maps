/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Inputs.Cohn
public import AlmostIdempotent.Jordan.Polynomial.Cohn

/-!
# Bounded reversal sums under substitution

## Implementation notes

Relabel the binary constructors in the free-algebra certificate to use the monomial type
of the factorization interface. This preserves the evaluation, degrees and coefficient list.
-/

@[expose] public section

namespace AlmostIdempotent

variable {ι A : Type*}

/-- Read a polynomial tree as an input monomial. -/
private def inputTree : JordanMonomial ι → Inputs.Monomial ι
  | .var i => .var i
  | .mul l r => .fork (inputTree l) (inputTree r)

/-- Relabelling the constructors preserves the number of leaves. -/
private theorem inputTree_degree (t : JordanMonomial ι) : (inputTree t).degree = t.degree := by
  induction t <;> simp [inputTree, JordanMonomial.degree, Inputs.Monomial.degree, *]

/-- Relabelling the constructors commutes with substitution for any binary operation. -/
private theorem inputTree_eval (m : A → A → A) (a : ι → A) (t : JordanMonomial ι) :
    (inputTree t).eval m a = t.eval m a := by
  induction t <;> simp [inputTree, JordanMonomial.eval, Inputs.Monomial.eval, *]

/-- The quantitative Cohn expansion evaluated in arbitrary associative real algebras. -/
theorem cohn_represents_bounded (w : List (Fin 3)) (h : w ≠ []) (hk : w.length ≤ 11) :
    ∃ ts, Inputs.Represents w ts ∧ (∀ t ∈ ts, t.2.degree = w.length) ∧
      (ts.map fun t ↦ |t.1|).sum ≤ 4000 ^ w.length := by
  obtain ⟨p, hd, hm, he⟩ := JordanPolynomial.exists_cohn_expansion w
    (List.length_pos_iff.mpr h) hk
  refine ⟨p.terms.map (fun t ↦ (t.1, inputTree t.2)), ?_, ?_, ?_⟩
  · intro B _ _ a
    have hv := JordanPolynomial.eval_eq_wordEval_add_reverse a he
    simpa [JordanPolynomial.wordEval, JordanPolynomial.eval, List.map_map, Function.comp_def,
      inputTree_eval, JordanPolynomial.symmMul_apply] using hv.symm
  · intro t ht
    obtain ⟨s, hs, rfl⟩ := List.mem_map.mp ht
    exact (inputTree_degree _).trans (hd s hs)
  · simpa [List.map_map, Function.comp_def, JordanPolynomial.coeffMass,
      JordanPolynomial.cohnCoeffBase] using hm

end AlmostIdempotent
