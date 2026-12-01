/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Commutative.Signed

/-!
# Comparing repaired diagonal maps with the signed maps

## Implementation notes

The product estimate compares the two inputs separately and then uses the signed range-product
bound. This avoids an additional Kadison argument on the diagonal algebra.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {n : ℕ} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}

/-- The signed inverse converts the projected product error into an ordinary model error. -/
private theorem inverseProduct (h : N1.Hypotheses Φ η) (hδ : 0 ≤ δ) (ht : η + δ < 1 / 32)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap)
    (x y : Fin n → ℝ) :
    ‖diagonalInverse v (jordanMul (diagonalForward v x) (diagonalForward v y)) - x * y‖ ≤
      2 * δ * ‖x‖ * ‖y‖ := by
  let z := jordanMul (diagonalForward v x) (diagonalForward v y)
  have he : (v (diagonalInverse v z) : Op E) = (rangeMul Φ (v x) (v y) : Op E) :=
    ((diagonalIdentities h v).1 z).trans (N1.range_mul_coe h _ _).symm
  have hη := h.nonneg
  apply le_of_mul_le_mul_left _ (show 0 < 1 - δ by linarith)
  calc
    _ ≤ ‖v (diagonalInverse v z - x * y)‖ := hv.norm_ge _
    _ = ‖(rangeMul Φ (v x) (v y) : Op E) - (v (x * y) : Op E)‖ := by
      rw [map_sub]
      change ‖(v (diagonalInverse v z) : Op E) - _‖ = _
      rw [he]
    _ ≤ δ * ‖x‖ * ‖y‖ := hv.map_mul x y
    _ ≤ _ := by
      have hh : δ ≤ (1 - δ) * (2 * δ) := by
        nlinarith [mul_nonneg hδ (show 0 ≤ 1 / 2 - δ by linarith)]
      calc
        _ ≤ ((1 - δ) * (2 * δ)) * ‖x‖ * ‖y‖ := by gcongr
        _ = _ := by ring

/-- Subtract one argument at a time in the ambient bilinear product. -/
private theorem subJordanBound (a b c d : SA E) :
    ‖jordanMul a b - jordanMul c d‖ ≤ ‖a - c‖ * ‖b‖ + ‖c‖ * ‖b - d‖ := by
  change ‖N1.circ (a : Op E) b - N1.circ (c : Op E) d‖ ≤ _
  rw [show N1.circ (a : Op E) b - N1.circ (c : Op E) d =
      N1.circ ((a : Op E) - (c : Op E)) b + N1.circ (c : Op E) ((b : Op E) - (d : Op E)) by
    simp only [N1.circ, sub_mul, mul_sub, smul_add, smul_sub]; abel]
  exact (norm_add_le _ _).trans (add_le_add (N1.circ_norm_le _ _) (N1.circ_norm_le _ _))

/-- Compare the two arguments of the repaired product and apply the signed product bound. -/
private theorem diagonalProductError (h : N1.Hypotheses Φ η) (hδ : 0 ≤ δ) (ht : η + δ < 1 / 32)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap)
    (D : (Fin n → ℝ) →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] (Fin n → ℝ))
    (hD : Close (20 * (η + δ)) D (diagonalForward v))
    (hT : Close (5 * (η + δ)) T (diagonalInverse v))
    (hnA : ∀ x, ‖diagonalForward v x‖ ≤ 25 / 24 * ‖x‖) (hnD : ∀ x, ‖D x‖ ≤ 5 / 3 * ‖x‖)
    (hnT : ∀ X, ‖T X‖ ≤ 4 / 3 * ‖X‖) (x y : Fin n → ℝ) :
    ‖T (jordanMul (D x) (D y)) - x * y‖ ≤ 84 * (η + δ) * ‖x‖ * ‖y‖ := by
  let A := diagonalForward v
  let U := diagonalInverse v
  let s := η + δ
  have hη := h.nonneg
  have hs : 0 ≤ s := add_nonneg hη hδ
  let z := jordanMul (A x) (A y)
  let w := jordanMul (D x) (D y)
  have hw : ‖w - z‖ ≤ (20 * s * (5 / 3) + 25 / 24 * (20 * s)) * ‖x‖ * ‖y‖ := by
    calc
      _ ≤ ‖D x - A x‖ * ‖D y‖ + ‖A x‖ * ‖D y - A y‖ := subJordanBound ..
      _ ≤ (20 * s * ‖x‖) * (5 / 3 * ‖y‖) + (25 / 24 * ‖x‖) * (20 * s * ‖y‖) := by
        exact add_le_add (mul_le_mul (hD _) (hnD _) (norm_nonneg _) (by positivity))
          (mul_le_mul (hnA _) (hD _) (norm_nonneg _) (by positivity))
      _ = _ := by ring
  have hz : ‖z‖ ≤ (25 / 24 * ‖x‖) * (25 / 24 * ‖y‖) :=
    (N1.circ_norm_le _ _).trans (mul_le_mul (hnA _) (hnA _) (norm_nonneg _) (by positivity))
  calc
    _ ≤ ‖T w - T z‖ + ‖T z - x * y‖ := norm_sub_le_norm_sub_add_norm_sub ..
    _ ≤ ‖T (w - z)‖ + (‖T z - U z‖ + ‖U z - x * y‖) := by
      rw [map_sub]; exact add_le_add le_rfl (norm_sub_le_norm_sub_add_norm_sub ..)
    _ ≤ 4 / 3 * ((20 * s * (5 / 3) + 25 / 24 * (20 * s)) * ‖x‖ * ‖y‖) +
        (5 * s * ((25 / 24 * ‖x‖) * (25 / 24 * ‖y‖)) + 2 * δ * ‖x‖ * ‖y‖) :=
      add_le_add ((hnT _).trans (mul_le_mul_of_nonneg_left hw (by norm_num)))
        (add_le_add ((hT _).trans (mul_le_mul_of_nonneg_left hz (by positivity)))
          (inverseProduct h hδ ht v hv x y))
    _ ≤ _ := by
      change _ ≤ 84 * s * ‖x‖ * ‖y‖
      nlinarith only [mul_nonneg (mul_nonneg hs (norm_nonneg x)) (norm_nonneg y),
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right
          (show δ ≤ s by dsimp [s]; linarith) (norm_nonneg x)) (norm_nonneg y)]

/-- The three estimates follow from the signed identities and the two repair distances. -/
theorem diagonalErrors (h : N1.Hypotheses Φ η) (hδ : 0 ≤ δ) (ht : η + δ < 1 / 32)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap)
    (D : (Fin n → ℝ) →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] (Fin n → ℝ))
    (hD : Close (20 * (η + δ)) D (diagonalForward v))
    (hT : Close (5 * (η + δ)) T (diagonalInverse v)) :
    Close (84 * (η + δ)) (fun X ↦ D (T X)) (onSA h.positive) ∧
    Close (84 * (η + δ)) (fun x ↦ T (D x)) id ∧
    ∀ x y, ‖T (jordanMul (D x) (D y)) - x * y‖ ≤ 84 * (η + δ) * ‖x‖ * ‖y‖ := by
  let A := diagonalForward v
  let U := diagonalInverse v
  let s := η + δ
  have hη := h.nonneg
  have hs : 0 ≤ s := add_nonneg hη hδ
  have hnA (x) : ‖A x‖ ≤ (25 / 24) * ‖x‖ :=
    (hv.norm_le x).trans (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x))
  have hnD (x) : ‖D x‖ ≤ (5 / 3) * ‖x‖ := by
    calc
      _ ≤ ‖D x - A x‖ + ‖A x‖ := norm_le_norm_sub_add _ _
      _ ≤ (20 * s + 25 / 24) * ‖x‖ := by
        rw [add_mul]; exact add_le_add (hD x) (hnA x)
      _ ≤ _ := mul_le_mul_of_nonneg_right (by dsimp [s]; linarith) (norm_nonneg x)
  have hnT (X) : ‖T X‖ ≤ (4 / 3) * ‖X‖ := by
    calc
      _ ≤ ‖T X - U X‖ + ‖U X‖ := norm_le_norm_sub_add _ _
      _ ≤ (5 * s + (1 + 5 * s)) * ‖X‖ := by
        rw [add_mul]; exact add_le_add (hT X) (diagonalInverseBound h hδ ht v hv X)
      _ ≤ _ := mul_le_mul_of_nonneg_right (by dsimp [s]; linarith) (norm_nonneg X)
  refine ⟨fun X ↦ ?_, fun x ↦ ?_, fun x y ↦ ?_⟩
  · have hproj : ‖A (U X) - onSA h.positive X‖ ≤ 4 * η * ‖X‖ := by
      change ‖(diagonalForward v (diagonalInverse v X) : Op E) - Φ X‖ ≤ _
      rw [(diagonalIdentities h v).1 X]
      exact N1.projection_sub_le h _ X.property
    calc
      _ ≤ ‖D (T X) - A (T X)‖ + ‖A (T X) - onSA h.positive X‖ :=
        norm_sub_le_norm_sub_add_norm_sub ..
      _ ≤ ‖D (T X) - A (T X)‖ + (‖A (T X - U X)‖ + ‖A (U X) - onSA h.positive X‖) := by
        rw [map_sub]; exact add_le_add le_rfl (norm_sub_le_norm_sub_add_norm_sub ..)
      _ ≤ 20 * s * ((4 / 3) * ‖X‖) + (25 / 24 * (5 * s * ‖X‖) + 4 * η * ‖X‖) :=
        add_le_add ((hD _).trans (mul_le_mul_of_nonneg_left (hnT _) (by positivity)))
          (add_le_add ((hnA _).trans (mul_le_mul_of_nonneg_left (hT _) (by norm_num))) hproj)
      _ ≤ _ := by
        change _ ≤ 84 * s * ‖X‖
        nlinarith only [mul_nonneg hs (norm_nonneg X),
          mul_le_mul_of_nonneg_right (show η ≤ s by dsimp [s]; linarith) (norm_nonneg X)]
  · calc
      _ ≤ ‖T (D x) - T (A x)‖ + ‖T (A x) - x‖ := norm_sub_le_norm_sub_add_norm_sub ..
      _ ≤ (4 / 3) * (20 * s * ‖x‖) + 5 * s * ((25 / 24) * ‖x‖) := by
        rw [← map_sub]
        apply add_le_add ((hnT _).trans (mul_le_mul_of_nonneg_left (hD _) (by norm_num)))
        have hh := (hT (A x)).trans (mul_le_mul_of_nonneg_left (hnA x) (by positivity))
        simpa only [A, (diagonalIdentities h v).2] using hh
      _ ≤ _ := by change _ ≤ 84 * s * ‖x‖; nlinarith only [mul_nonneg hs (norm_nonneg x)]
  · exact diagonalProductError h hδ ht v hv D T hD hT hnA hnD hnT x y

end AlmostIdempotent.Factorization
