/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.CycleMoments.Gram
public import AlmostIdempotent.Factorization.CycleReadout.Polynomial
public import Mathlib.LinearAlgebra.TensorProduct.Basic

/-!
# Signed and positive rectangular sandwiches

## Implementation notes
The universal tensor-valued second moment handles ambient operators in arbitrary universes.
The joint Jordan realization identifies model sandwiches on a supported block.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Formula (4) defines a positive real linear map on the whole block whenever its
middle operator is positive. Testing the universal tensor-valued bilinear form first
allows the ambient Hilbert space to lie in any universe. -/
theorem ColumnDistribution.positiveSandwich
    {F : Type} [Ring F] [StarRing F] [Algebra ℝ F] [StarModule ℝ F] {m r : ℕ}
    (o : ColumnDistribution F m r) (Z : Matrix (Fin r) (Fin m) F →ₗ[ℝ] Op E)
    (hp : IsPositiveMap Φ) (M : Op E) (hM : 0 ≤ M) :
    ∃ D : HermMat F r →ₗ[ℝ] SA E, EncPos D ∧ ∀ b : HermMat F r,
      (D (b * b) : Op E) = (o.count : ℝ)⁻¹ • ∑ i,
        Φ (Z (b.val * o.sample i) * M * star (Z (b.val * o.sample i))) := by
  let V := Matrix (Fin r) (Fin m) F
  let Q : V →ₗ[ℝ] V →ₗ[ℝ] Op E :=
    LinearMap.mk₂ ℝ (fun x y ↦ Φ (Z x * M * star (Z y)))
      (by intros; simp [add_mul]) (by intros; simp [Φ.map_smul_of_tower])
      (by intros; simp [mul_add]) (by intros; simp [Φ.map_smul_of_tower])
  obtain ⟨L, hL⟩ := o.second_moment (TensorProduct ℝ V V) (TensorProduct.mk ℝ V V)
  let D := realPart.comp ((TensorProduct.lift Q).comp L)
  have he (b : HermMat F r) : (D (b * b) : Op E) = (o.count : ℝ)⁻¹ • ∑ i,
      Φ (Z (b.val * o.sample i) * M * star (Z (b.val * o.sample i))) := by
    let x := (o.count : ℝ)⁻¹ • ∑ i,
      Φ (Z (b.val * o.sample i) * M * star (Z (b.val * o.sample i)))
    have hx : 0 ≤ x := smul_nonneg (by positivity)
      (Finset.sum_nonneg fun i _ ↦ hp _ (star_right_conjugate_nonneg hM _))
    change (realPart ((TensorProduct.lift Q) (L (b * b))) : Op E) = _
    rw [hL, map_smul, map_sum]
    exact (IsSelfAdjoint.of_nonneg hx).coe_realPart
  refine ⟨D, fun b ↦ ?_, he⟩
  change (0 : Op E) ≤ (D (b * b) : Op E)
  rw [he]
  exact smul_nonneg (by positivity)
    (Finset.sum_nonneg fun i _ ↦ hp _ (star_right_conjugate_nonneg hM _))

/-- On the anchor projection, the selected part gives exactly the model Gram matrix. -/
theorem RectLift.gram_eq {F : Type*} [Ring F] [StarRing F] [Norm F] [Algebra ℝ F]
    [StarModule ℝ F] {m r : ℕ} (a : RectLift F m r) (C : Matrix (Fin r) (Fin m) F) :
    let Z := cycleZ a.b.val (a.lift C).val
    Z * (columnGram a.V).val * Z.conjTranspose = (columnGram C).val := by
  intro Z
  change Z * (a.V * a.V.conjTranspose) * Z.conjTranspose = C * C.conjTranspose
  have he : Z * a.V = C := a.recovers C
  rw [← Matrix.mul_assoc, he, Matrix.mul_assoc, ← Matrix.conjTranspose_mul, he]

/-- The sandwich in the abstract model realization is the image of the concrete Gram
matrix. Cohn's three-letter identity applies simultaneously to the two evaluations. -/
theorem RectLift.realized_gram {F : Type} [Ring F] [StarRing F] [Norm F] [Algebra ℝ F]
    [StarModule ℝ F] {m r : ℕ} (a : RectLift F m r) (C : Matrix (Fin r) (Fin m) F)
    {A : Type} [Ring A] [Algebra ℝ A] [StarRing A] [StarModule ℝ A]
    (j : HermMat F r →ₗ[ℝ] A) (hj : ∀ x, IsSelfAdjoint (j x))
    (hm : ∀ x y, j (x * y) = (2⁻¹ : ℝ) • (j x * j y + j y * j x)) :
    j (columnGram C) = orientedSandwich (j a.b) (j (a.lift C)) (j (columnGram a.V)) true := by
  let k : HermMat F r →ₗ[ℝ] Matrix (Fin r) (Fin r) F :=
    { toFun := HermMat.val, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  obtain ⟨q, hq, hk⟩ := orientedSandwich_pair j k hj (fun x ↦ x.isHermitian.eq) hm
    HermMat.mul_val a.b (a.lift C) (columnGram a.V) true
  have he : q = columnGram C := by
    apply HermMat.ext
    refine hk.trans ?_
    simp only [orientedSandwich, ite_true, Matrix.star_eq_conjTranspose,
      Matrix.conjTranspose_conjTranspose, k, LinearMap.coe_mk, AddHom.coe_mk]
    exact a.gram_eq C
  rwa [he] at hq

/-- The reverse transfer bound for one column sample before shifting the middle
operator. The factorization on the anchor identifies its model value without imposing
an associative-product condition on the special realization. -/
theorem RectLift.encoderTransfer {F : Type} [Ring F] [StarRing F] [Norm F] [Algebra ℝ F]
    [StarModule ℝ F] {m r : ℕ} (a : RectLift F m r) (h : Small v η δ) (hs : s.albert = 0)
    (ht : 0 < budget η δ) (p : Signed v) (ι : HermMat F r →ₗ[ℝ] JBModel s)
    (hι : ∀ x y, ι (x * y) = ι x * ι y) (hb : ‖ι a.b‖ ≤ 1) (C : Matrix (Fin r) (Fin m) F) :
    let W := cycleZ (p.D (ι a.b) : Op E) (p.D (ι (a.lift C)) : Op E)
    ‖Φ (W * (p.D (ι (columnGram a.V)) : Op E) * star W) - (p.D (ι (columnGram C)) : Op E)‖ ≤
      sandwichConst * budget η δ * ‖ι (a.lift C)‖ ^ 2 * ‖ι (columnGram a.V)‖ := by
  obtain ⟨n, j, h₁, hn, hm⟩ := specialRealization hs
  let k := (selfAdjoint.submodule ℝ (Op (EuclideanSpace ℂ (Fin n)))).subtype.comp (j.comp ι)
  have hk (x) : IsSelfAdjoint (k x) := (j (ι x)).property
  have hkm (x y) : k (x * y) = (2⁻¹ : ℝ) • (k x * k y + k y * k x) := by
    change (j (ι (x * y))).val = _
    rw [hι, hm]
    rfl
  have he := a.realized_gram C k hk hkm
  obtain ⟨q, hq, hbound⟩ := sandwichTransfer h ht p j h₁ hn hm (ι a.b) (ι (a.lift C))
    (ι (columnGram a.V)) hb true
  have hinj : Function.Injective j := by
    intro x y heq
    apply sub_eq_zero.mp
    apply norm_eq_zero.mp
    rw [← hn, map_sub, heq, sub_self, norm_zero]
  have hq' : q = ι (columnGram C) := hinj (Subtype.ext (hq.trans he.symm))
  simpa only [ite_true, star_star, hq'] using hbound

end AlmostIdempotent.Factorization
