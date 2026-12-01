/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.MonomialTransfer

/-!
# Transfer of the quadratic representation

## Implementation notes
The real and trace repairs and the two-sign assembly use the sharper degree-three bound.
N1 supplies a projected estimate for a hole multiplied by a range element. The forward
distortion is at most 1.01, so the existing N1 coefficient suffices for all three terms
in the associative sandwich identity.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Coefficient in t3-repair-sums (1). -/
def quadraticConst : ℝ := 340

/-- Uₐb in the ordinary Jordan product, dictionary. -/
def quadratic {A : Type*} [AddCommGroup A] [Mul A] (a b : A) := 2 • (a * (a * b)) - (a * a) * b

/-- Insert the spectral projection at the inner node of a three-leaf tree. The N1
one-multiplier estimate is already homogeneous in all three range inputs. -/
private theorem nested_transfer (h : Small v η δ) (a b c : JBModel s) :
    ‖Φ (N1.circ (v a : Op E) (N1.circ (v b : Op E) (v c))) - (v (a * (b * c)) : Op E)‖ ≤
      100 * budget η δ * ‖a‖ * ‖b‖ * ‖c‖ := by
  let A := v a
  let B := v b
  let C := v c
  let q := rangeMul Φ B C - v (b * c)
  let Y := N1.circ (A : Op E) (N1.circ (B : Op E) C)
  let P := spectralIdempotent Φ
  have hv (x : JBModel s) : ‖v x‖ ≤ (11 / 10) * ‖x‖ := by
    apply (h.iso.norm_le x).trans
    gcongr
    linarith [h.budget_bounds.2.1, h.budget_le_hundredth]
  have hsa : IsSelfAdjoint Y := (jordanMul (⟨A, N1.range_sa A⟩ : SA E)
    (jordanMul (⟨B, N1.range_sa B⟩ : SA E) (⟨C, N1.range_sa C⟩ : SA E))).property
  have hY : ‖Y‖ ≤ ‖A‖ * (‖B‖ * ‖C‖) :=
    (N1.circ_norm_le _ _).trans (mul_le_mul_of_nonneg_left (N1.circ_norm_le _ _) (norm_nonneg _))
  have hq : ‖q‖ ≤ δ * ‖b‖ * ‖c‖ := h.iso.map_mul b c
  have he : Y - N1.circ (A : Op E) (rangeMul Φ B C) = N1.circ (A : Op E) (N1.hole B C) := by
    simp only [Y, N1.hole, N1.range_mul_coe h.n1, N1.circ, mul_sub, sub_mul, smul_sub, smul_add]
    abel
  have hsplit : Φ Y - (v (a * (b * c)) : Op E) =
      (Φ Y - P Y) + P (N1.circ (A : Op E) (N1.hole B C)) + (rangeMul Φ A q : Op E) +
        ((rangeMul Φ A (v (b * c)) : Op E) - (v (a * (b * c)) : Op E)) := by
    rw [← he, map_sub]
    simp only [q, map_sub, Submodule.coe_sub, N1.range_mul_coe h.n1, P]
    abel
  let t := budget η δ
  have ht : 0 ≤ t := h.delta_nonneg.trans h.budget_bounds.2.1
  have hη : η ≤ t / 4 := by linarith [h.budget_bounds.1]
  have hρ := h.budget_bounds.2.2
  have h₁ : ‖Φ Y - P Y‖ ≤ t * (‖A‖ * (‖B‖ * ‖C‖)) := by
    rw [norm_sub_rev]
    apply (N1.projection_sub_le_sqrt h.n1 Y hsa).trans
    exact mul_le_mul hρ hY (norm_nonneg _) ht
  have h₂ : ‖P (N1.circ (A : Op E) (N1.hole B C))‖ ≤ 78 * (t / 4) * ‖A‖ * ‖B‖ * ‖C‖ := by
    apply (N1.hole_mul_le h.n1 A B C).trans
    unfold N1.holeMulConst
    gcongr
  have h₃ : ‖rangeMul Φ A q‖ ≤ 2 * ‖A‖ * (t * ‖b‖ * ‖c‖) := by
    apply (N1.range_norm_mul_le h.n1 A q).trans
    have hc : 1 + N1.spectralConst * η ≤ 2 := by
      unfold N1.spectralConst
      linarith [h.budget_bounds.1, h.budget_le_hundredth]
    exact mul_le_mul (mul_le_mul_of_nonneg_right hc (norm_nonneg _))
      (hq.trans (by gcongr; exact h.budget_bounds.2.1)) (norm_nonneg _) (by positivity)
  have h₄ : ‖rangeMul Φ A (v (b * c)) - v (a * (b * c))‖ ≤ t * ‖a‖ * (‖b‖ * ‖c‖) := by
    apply (h.iso.map_mul a (b * c)).trans
    exact mul_le_mul (mul_le_mul_of_nonneg_right h.budget_bounds.2.1 (norm_nonneg _))
      (model_mul_bound _ _) (norm_nonneg _) (by positivity)
  change ‖Φ Y - (v (a * (b * c)) : Op E)‖ ≤ _
  rw [hsplit]
  grw [norm_add_le, norm_add_le, norm_add_le, h₁, h₂]
  change _ + ‖rangeMul Φ A q‖ + ‖rangeMul Φ A (v (b * c)) - v (a * (b * c))‖ ≤ _
  grw [h₃, h₄]
  dsimp only [A, B, C]
  grw [hv a, hv b, hv c]
  change _ ≤ 100 * t * ‖a‖ * ‖b‖ * ‖c‖
  ring_nf
  gcongr
  norm_num

omit [FiniteDimensional ℂ E] in
/-- The diagonal specialization of polarization in an associative envelope. -/
private theorem sandwich_identity (x y : Op E) :
    x * y * x = (2 : ℝ) • N1.circ x (N1.circ x y) - N1.circ y (N1.circ x x) := by
  simp only [N1.circ, mul_smul_comm, smul_mul_assoc, mul_add, add_mul, smul_add,
    smul_smul, mul_assoc]
  module

/-- The sandwich estimate (1) of `t3-repair-sums` ⟨1⟩2 and `t3-repair-matrix` ⟨1⟩3. -/
theorem quadraticTransfer (h : Small v η δ) (p : Signed v) (a b : JBModel s) :
    ‖Φ ((p.D a : Op E) * (p.D b : Op E) * (p.D a : Op E)) - (p.D (quadratic a b) : Op E)‖ ≤
      quadraticConst * budget η δ * ‖a‖ ^ 2 * ‖b‖ := by
  let F (u w z : JBModel s) := Φ (N1.circ (v u : Op E) (N1.circ (v w : Op E) (v z))) -
    (v (u * (w * z)) : Op E)
  have he : Φ ((p.D a : Op E) * (p.D b : Op E) * (p.D a : Op E)) -
      (p.D (quadratic a b) : Op E) = (2 : ℝ) • F a a b - F b a a := by
    simp only [p.forward]
    rw [sandwich_identity]
    simp only [F, quadratic, two_smul, map_add, map_sub, Submodule.coe_add, Submodule.coe_sub,
      mul_comm (a * a) b]
    abel
  rw [he]
  apply (norm_sub_le _ _).trans
  rw [norm_smul]
  have ha := nested_transfer h a a b
  have hb := nested_transfer h b a a
  change ‖F a a b‖ ≤ _ at ha
  change ‖F b a a‖ ≤ _ at hb
  norm_num only [Real.norm_ofNat]
  grw [ha, hb]
  unfold quadraticConst
  have ht := h.delta_nonneg.trans h.budget_bounds.2.1
  nlinarith [mul_nonneg (mul_nonneg ht (sq_nonneg ‖a‖)) (norm_nonneg b)]

end AlmostIdempotent.Factorization
