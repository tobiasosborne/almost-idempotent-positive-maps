/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Model
public import AlmostIdempotent.Jordan.Polynomial.Glennie

/-!
# Glennie’s degree-eight polynomial

## Implementation notes
The explicit binary operation allows evaluation both on the Albert algebra and in an envelope.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

/-- McCrimmon Def. B.5.2 in ordinary Jordan product notation, `refs/mccrimmon-taste/book.pdf`. -/
def glennie {A : Type*} [AddCommGroup A] (m : A → A → A) (x y z : A) :=
  let U a b := 2 • m a (m a b) - m (m a a) b
  let triple a b c := 2 • (m a (m b c) + m c (m a b) - m b (m a c))
  let H a b := triple (U a (U b z)) z (2 • m a b) - U a (U b (U z (2 • m a b)))
  H x y - H y x

/-- Evaluation commutes with any additive map preserving the specified products. -/
theorem map_glennie {A B : Type*} [AddCommGroup A] [AddCommGroup B]
    (m : A → A → A) (n : B → B → B) (f : A →+ B)
    (hm : ∀ a b, f (m a b) = n (f a) (f b)) (x y z : A) :
    f (glennie m x y z) = glennie n (f x) (f y) (f z) := by
  simp only [glennie, map_sub, map_nsmul, map_add, hm]

/-- McCrimmon Thm B.5.3 (p. 470), associative evaluation of G₈,
`refs/mccrimmon-taste/book.pdf`, `t3-albert-effective` ⟨2⟩3. -/
theorem glennie_special {A : Type*} [Ring A] [Algebra ℝ A] (x y z : A) :
    glennie (fun a b : A ↦ (2⁻¹ : ℝ) • (a * b + b * a)) x y z = 0 := by
  have h := JordanPolynomial.eval_glennie_symmMul ![x, y, z]
  simp only [JordanPolynomial.glennie, JordanPolynomial.glennieH,
    JordanPolynomial.eval_add, JordanPolynomial.eval_smul, JordanPolynomial.eval_triple,
    JordanPolynomial.eval_quadratic, JordanPolynomial.eval_mul, JordanPolynomial.eval_var] at h
  simp only [neg_one_smul, ← sub_eq_add_neg, JordanPolynomial.symmMul_apply, two_smul,
    Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
    Matrix.tail_cons] at h
  simpa only [glennie, two_smul] using h

end AlmostIdempotent.Inputs
