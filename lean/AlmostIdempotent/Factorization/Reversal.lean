/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Inputs.Cohn
public import AlmostIdempotent.Jordan.Polynomial.Cohn

/-!
# Quantitative three-letter reversal

## Implementation notes
The quantitative Cohn expansion uses Jordan polynomial trees. Translating its trees to
the input interface preserves their degrees, evaluations and coefficients.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

/-- Reversal mass growth in ⟨1⟩4. -/
def reversalGrowth : ℝ := 4000

/-- Translate a polynomial tree into the syntax used in the transfer estimates. -/
private def inputTree {ι : Type*} : JordanMonomial ι → Inputs.Monomial ι
  | .var i => .var i
  | .mul l r => .fork (inputTree l) (inputTree r)

/-- Translation preserves the number of leaves. -/
private theorem inputTree_degree {ι : Type*} (t : JordanMonomial ι) :
    (inputTree t).degree = t.degree := by
  induction t with
  | var i => rfl
  | mul l r hl hr => exact congrArg₂ (· + ·) hl hr

/-- Translation preserves evaluation in any explicit product. -/
private theorem inputTree_eval {ι A : Type*} (m : A → A → A) (a : ι → A) (t : JordanMonomial ι) :
    (inputTree t).eval m a = t.eval m a := by
  induction t with
  | var i => rfl
  | mul l r hl hr => exact congrArg₂ m hl hr

/-- Rotation and endpoint-exchange estimate, `t3-linear-general` ⟨1⟩4. -/
theorem boundedReversal (w : List (Fin 3)) (h : w ≠ []) (hk : w.length ≤ 11) :
    ∃ ts, Inputs.Represents w ts ∧ (∀ t ∈ ts, t.2.degree = w.length) ∧
      (ts.map fun t ↦ |t.1|).sum ≤ reversalGrowth ^ w.length := by
  obtain ⟨p, hd, hc, he⟩ := JordanPolynomial.exists_cohn_expansion w
    (List.length_pos_iff.mpr h) hk
  let f (t : ℝ × JordanMonomial (Fin 3)) := (t.1, inputTree t.2)
  refine ⟨p.terms.map f, ?_, ?_, ?_⟩
  · intro A _ _ a
    have hh := (JordanPolynomial.eval_eq_wordEval_add_reverse a he).symm
    simpa only [JordanPolynomial.eval, JordanPolynomial.wordEval, JordanPolynomial.symmMul_apply,
      List.map_map, Function.comp_def, f, inputTree_eval] using hh
  · intro t ht
    obtain ⟨u, hu, rfl⟩ := List.mem_map.mp ht
    exact (inputTree_degree u.2).trans (hd u hu)
  · simpa only [List.map_map, Function.comp_def, f, JordanPolynomial.coeffMass,
      JordanPolynomial.cohnCoeffBase, reversalGrowth] using hc

end AlmostIdempotent.Factorization
