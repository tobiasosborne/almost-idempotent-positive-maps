/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Polynomial.Words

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

/-- Evaluate an associative word in its listed order, with the empty word evaluating to one. -/
def wordEval {A : Type*} [Monoid A] (v : ι → A) (w : List ι) : A :=
  (w.map v).prod

/-- The empty word evaluates to the multiplicative identity. -/
@[simp]
theorem wordEval_nil {A : Type*} [Monoid A] (v : ι → A) : wordEval v [] = 1 := rfl

/-- Prepending a letter is left multiplication by the corresponding entry. -/
@[simp]
theorem wordEval_cons {A : Type*} [Monoid A] (v : ι → A) (i : ι) (w : List ι) :
    wordEval v (i :: w) = v i * wordEval v w := rfl

/-- Concatenation of words evaluates to the ordinary associative product. -/
@[simp]
theorem wordEval_append {A : Type*} [Monoid A] (v : ι → A) (w u : List ι) :
    wordEval v (w ++ u) = wordEval v w * wordEval v u := by
  simp [wordEval]

/-- Substitution in a free associative word evaluates it in the target algebra. -/
theorem lift_wordEval {A : Type*} [Ring A] [Algebra ℝ A] (v : ι → A) (w : List ι) :
    FreeAlgebra.lift ℝ v (wordEval (FreeAlgebra.ι ℝ) w) = wordEval v w := by
  induction w with
  | nil => simp
  | cons i w ih => simp only [wordEval_cons, map_mul, FreeAlgebra.lift_ι_apply, ih]

/-- On words, the star of the free algebra reverses the order of the letters. -/
theorem star_wordEval (w : List ι) :
    star (wordEval (FreeAlgebra.ι ℝ) w) = wordEval (FreeAlgebra.ι ℝ) w.reverse := by
  induction w with
  | nil => simp
  | cons i w ih => simp [List.reverse_cons, ih]

/-- The base for the exponential coefficient-mass estimate in the sandwich argument. -/
def cohnCoeffBase : ℝ := 4000

/-- Quantitative Cohn expansion of the reversal sum of a positive-length word on three letters. -/
theorem exists_cohn_expansion (w : List (Fin 3)) (hw : 0 < w.length) (hmax : w.length ≤ 11) :
    ∃ p : JordanPolynomial (Fin 3),
      p.IsHomogeneous w.length ∧ p.coeffMass ≤ cohnCoeffBase ^ w.length ∧
        p.expand = wordEval (FreeAlgebra.ι ℝ) w + wordEval (FreeAlgebra.ι ℝ) w.reverse := by
  sorry

/-- An expansion of a reversal sum evaluates to that same sum at any associative tuple. -/
theorem eval_eq_wordEval_add_reverse {A : Type*} [Ring A] [Algebra ℝ A] (v : ι → A)
    {p : JordanPolynomial ι} {w : List ι}
    (h : p.expand = wordEval (FreeAlgebra.ι ℝ) w + wordEval (FreeAlgebra.ι ℝ) w.reverse) :
    p.eval (fun a b => symmMul a b) v = wordEval v w + wordEval v w.reverse := by
  rw [← lift_expand, h, map_add, lift_wordEval, lift_wordEval]

end AlmostIdempotent.JordanPolynomial
