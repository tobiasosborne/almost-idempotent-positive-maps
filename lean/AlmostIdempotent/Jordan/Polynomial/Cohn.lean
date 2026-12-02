/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Polynomial.Cohn.Induction

/-!
# Quantitative Cohn expansion on three letters

## Implementation notes

The word is a list of positions in `Fin 3`, with unused positions allowed. Cohn's
Theorem 4.2 gives qualitative membership. The degree and coefficient mass required
for the sandwich estimate come from the finite induction in `t3-linear-general`.
-/

@[expose] public section

namespace AlmostIdempotent.JordanPolynomial

variable {ι : Type*}

/-- Quantitative Cohn expansion of the reversal sum of a positive-length word on three letters. -/
theorem exists_cohn_expansion (w : List (Fin 3)) (hw : 0 < w.length) (hmax : w.length ≤ 11) :
    ∃ p : JordanPolynomial (Fin 3),
      p.IsHomogeneous w.length ∧ p.coeffMass ≤ cohnCoeffBase ^ w.length ∧
        p.expand = wordEval (FreeAlgebra.ι ℝ) w + wordEval (FreeAlgebra.ι ℝ) w.reverse := by
  exact Cohn.bounded w hw hmax

/-- An expansion of a reversal sum evaluates to that same sum at any associative tuple. -/
theorem eval_eq_wordEval_add_reverse {A : Type*} [Ring A] [Algebra ℝ A] (v : ι → A)
    {p : JordanPolynomial ι} {w : List ι}
    (h : p.expand = wordEval (FreeAlgebra.ι ℝ) w + wordEval (FreeAlgebra.ι ℝ) w.reverse) :
    p.eval (fun a b => symmMul a b) v = wordEval v w + wordEval v w.reverse := by
  rw [← lift_expand, h, map_add, lift_wordEval, lift_wordEval]

end AlmostIdempotent.JordanPolynomial
