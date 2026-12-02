/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Infinitesimal
public import AlmostIdempotent.Resets.Spin.Trace
import Mathlib.Tactic.Module

/-!
# t2-reset-bijective 6

## Implementation notes

Both corrections use the same orthonormal basis. The scalar correction represents half the
scalar cochain by the inner product. The vector correction subtracts its normalized trace,
so the estimate in `Spin.Trace` applies to the residual.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped InnerProductSpace
open SpinFactor

variable {n : ℕ}

/-- Euclidean vector summand in the spin decomposition. -/
private abbrev Vec (n : ℕ) := EuclideanSpace ℝ (Fin n)

/-- Embed the vector summand in the spin factor. -/
private noncomputable def pureVec : Vec n →ₗ[ℝ] SpinFactor n where
  toFun x := ⟨0, x⟩
  map_add' _ _ := by ext1 <;> simp
  map_smul' _ _ := by ext1 <;> simp

/-- The embedding of pure vectors preserves their Euclidean norm. -/
private theorem pureVec_norm (x : Vec n) : ‖pureVec x‖ = ‖x‖ := by
  simp [pureVec, SpinFactor.norm_def]

/-- Linear projection to the vector summand. -/
private noncomputable def vecPart : SpinFactor n →ₗ[ℝ] Vec n where
  toFun x := x.vec
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- Linear projection to the scalar summand. -/
private noncomputable def scalarPart : SpinFactor n →ₗ[ℝ] ℝ where
  toFun x := x.scalar
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- Unit normalization makes the cochain depend only on the vector summands. -/
private theorem restrictPure (B : Product (SpinFactor n)) (hs : ∀ x y, B x y = B y x)
    (he : ∀ x, B 1 x = 0) (X Y : SpinFactor n) : B X Y = B (pureVec X.vec) (pureVec Y.vec) := by
  have splitVec (Z : SpinFactor n) : Z = Z.scalar • 1 + pureVec Z.vec := by
    ext1 <;> simp [pureVec]
  have hr (Z : SpinFactor n) : B Z 1 = 0 := (hs _ _).trans (he Z)
  conv_lhs => rw [splitVec X, splitVec Y]
  simp [he, hr]

/-- On pure inputs the vector component of the Jordan variation is the cubic formed from
the vector part of the cochain. -/
private theorem spinVariation (B : Product (SpinFactor n)) (he : ∀ x, B 1 x = 0)
    (x y : Vec n) :
    (firstVariation B (pureVec x) (pureVec y)).vec =
      spinCubic (((B.compl₁₂ pureVec pureVec).compr₂ vecPart)) x y := by
  have prod (u v : Vec n) : pureVec u * pureVec v = ⟪u, v⟫_ℝ • (1 : SpinFactor n) := by
    ext1 <;> simp [pureVec]
  have scalMul (r : ℝ) (Z : SpinFactor n) : (r • (1 : SpinFactor n)) * Z = r • Z := by
    ext1 <;> simp
  change vecPart (firstVariation B (pureVec x) (pureVec y)) = _
  simp only [firstVariation, prod, scalMul, map_smul, LinearMap.smul_apply, he,
    smul_zero, map_sub, map_add, spinCubic, LinearMap.compr₂_apply, LinearMap.compl₁₂_apply]
  simp [vecPart, pureVec, real_inner_comm]
  abel

/-- Trace normalization kills the contraction of the corrected vector cochain. -/
private theorem traceCorrection (H : Product (Vec n)) (hs : ∀ x y, H x y = H y x)
    {b : ℝ} (hb₀ : 0 ≤ b) (hb : ∀ x y, ‖H x y‖ ≤ b * ‖x‖ * ‖y‖) :
    ∃ (f : Vec n →ₗ[ℝ] ℝ) (V : Product (Vec n)),
      (∀ x, |f x| ≤ b * ‖x‖) ∧ (∀ x y, V x y = H x y - f x • y - f y • x) ∧
      (∀ x y, V x y = V y x) ∧ (∀ x, ∑ i, ⟪EuclideanSpace.basisFun (Fin n) ℝ i,
        V x (EuclideanSpace.basisFun (Fin n) ℝ i)⟫_ℝ = 0) := by
  let v := EuclideanSpace.basisFun (Fin n) ℝ
  let f : Vec n →ₗ[ℝ] ℝ :=
    { toFun := fun x ↦ (∑ i, ⟪v i, H x (v i)⟫_ℝ) / (n + 1)
      map_add' := by intros; simp [inner_add_right, Finset.sum_add_distrib, add_div]
      map_smul' := by intros; simp [real_inner_smul_right, ← Finset.mul_sum]; ring }
  let V : Product (Vec n) := LinearMap.mk₂ ℝ (fun x y ↦ H x y - f x • y - f y • x)
    (by intros; simp; module) (by intros; simp; module)
    (by intros; simp; module) (by intros; simp; module)
  have hc : (0 : ℝ) < n + 1 := by positivity
  refine ⟨f, V, ?_, fun _ _ ↦ rfl, ?_, ?_⟩
  · intro x
    change |(∑ i, ⟪v i, H x (v i)⟫_ℝ) / (n + 1)| ≤ _
    rw [abs_div, abs_of_pos hc, div_le_iff₀ hc]
    calc
      _ ≤ ∑ i, |⟪v i, H x (v i)⟫_ℝ| := Finset.abs_sum_le_sum_abs ..
      _ ≤ ∑ _i : Fin n, b * ‖x‖ := Finset.sum_le_sum fun i _ ↦ by
        simpa [v.orthonormal.norm_eq_one] using (abs_real_inner_le_norm (v i) (H x (v i))).trans
          (mul_le_mul_of_nonneg_left (hb x (v i)) (norm_nonneg _))
      _ ≤ _ := by simp; nlinarith [mul_nonneg hb₀ (norm_nonneg x)]
  · intro x y
    change H x y - _ - _ = H y x - _ - _
    rw [hs x y]
    abel
  · intro x
    have hex := congrArg f (v.sum_repr' x)
    simp only [map_sum, map_smul, smul_eq_mul] at hex
    change (∑ i, ⟪v i, H x (v i) - f x • v i - f (v i) • x⟫_ℝ) = 0
    simp only [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq,
      v.orthonormal.norm_eq_one, one_pow, mul_one, Finset.sum_sub_distrib,
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    simp_rw [mul_comm (f (v _))]
    rw [hex]
    change _ - n * (_ / _) - (_ / _) = (0 : ℝ)
    field_simp
    ring

/-- Represent a symmetric scalar cochain by half of its Riesz operator. -/
private theorem scalarCorrection (h : Vec n →ₗ[ℝ] Vec n →ₗ[ℝ] ℝ) {b : ℝ}
    (hb₀ : 0 ≤ b) (hb : ∀ x y, |h x y| ≤ b * ‖x‖ * ‖y‖) :
    ∃ S : Vec n →ₗ[ℝ] Vec n, (∀ x y, ⟪S x, y⟫_ℝ = h x y / 2) ∧
      ∀ x, ‖S x‖ ≤ b * ‖x‖ := by
  let v := EuclideanSpace.basisFun (Fin n) ℝ
  let S : Vec n →ₗ[ℝ] Vec n :=
    { toFun := fun x ↦ (1 / 2 : ℝ) • ∑ i, h x (v i) • v i
      map_add' := by intros; simp [add_smul, Finset.sum_add_distrib, smul_add]
      map_smul' := by intros; simp [Finset.smul_sum, smul_smul, mul_left_comm] }
  have repr (x y : Vec n) : ⟪S x, y⟫_ℝ = h x y / 2 := by
    have hr := congrArg (h x) (v.sum_repr' y)
    simp only [map_sum, map_smul, smul_eq_mul] at hr
    change ⟪(1 / 2 : ℝ) • _, y⟫_ℝ = _
    simp only [real_inner_smul_left, sum_inner]
    simp_rw [mul_comm (h x (v _))]
    rw [hr]
    ring
  refine ⟨S, repr, fun x ↦ ?_⟩
  have hh := repr x (S x)
  rw [real_inner_self_eq_norm_sq] at hh
  have he := (le_abs_self _).trans (hb x (S x))
  by_contra! hlt
  nlinarith only [hh, he, mul_pos (sub_pos.mpr hlt)
    (lt_of_le_of_lt (mul_nonneg hb₀ (norm_nonneg x)) hlt), sq_nonneg ‖S x‖]

/-- Trace normalization on the Euclidean vector part (t2-reset-bijective 6). -/
theorem spinEstimate (n : ℕ) : LinearEstimate (SpinFactor n) spinK := by
  intro B b D hb₀ hD₀ hs he hb hD
  let P := B.compl₁₂ pureVec pureVec
  let H := P.compr₂ vecPart
  let h := P.compr₂ scalarPart
  have hnorm (x y : Vec n) : |h x y| + ‖H x y‖ ≤ b * ‖x‖ * ‖y‖ := by
    change ‖B (pureVec x) (pureVec y)‖ ≤ _
    calc
      _ ≤ b * ‖pureVec x‖ * ‖pureVec y‖ := hb _ _
      _ = _ := by rw [pureVec_norm, pureVec_norm]
  have hH (x y : Vec n) : H x y = H y x := congrArg SpinFactor.vec (hs _ _)
  have hh (x y : Vec n) : h x y = h y x := congrArg SpinFactor.scalar (hs _ _)
  obtain ⟨f, V, hf, eqV, symV, trV⟩ := traceCorrection H hH hb₀ (fun x y ↦
    (le_add_of_nonneg_left (abs_nonneg _)).trans (hnorm x y))
  obtain ⟨S, repr, hS⟩ := scalarCorrection h hb₀ (fun x y ↦
    (le_add_of_nonneg_right (norm_nonneg _)).trans (hnorm x y))
  have cubic (x y : Vec n) : ‖spinCubic V x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖ := by
    have eqn : spinCubic V x y = spinCubic H x y := by
      simp only [spinCubic, eqV, inner_sub_left, real_inner_smul_left]
      module
    rw [eqn, ← spinVariation B he]
    apply (le_add_of_nonneg_left (abs_nonneg _)).trans
    change ‖firstVariation B (pureVec x) (pureVec y)‖ ≤ _
    calc
      _ ≤ D * ‖pureVec x‖ ^ 3 * ‖pureVec y‖ := hD _ _
      _ = _ := by rw [pureVec_norm, pureVec_norm]
  let T : SpinFactor n →ₗ[ℝ] SpinFactor n :=
    { toFun := fun X ↦ ⟨f X.vec, S X.vec⟩
      map_add' := by intros; ext1 <;> simp
      map_smul' := by intros; ext1 <;> simp }
  refine ⟨T, ?_, ?_, ?_⟩
  · apply SpinFactor.ext <;> simp [T]
  · intro X
    change |f X.vec| + ‖S X.vec‖ ≤ 5 * b * (|X.scalar| + ‖X.vec‖)
    nlinarith [hf X.vec, hS X.vec, mul_nonneg hb₀ (norm_nonneg X.vec),
      mul_nonneg hb₀ (abs_nonneg X.scalar)]
  · intro X Y
    have eqn : B X Y + T (X * Y) - T X * Y - X * T Y = pureVec (V X.vec Y.vec) := by
      rw [restrictPure B hs he X Y]
      apply SpinFactor.ext
      · change h X.vec Y.vec + f (X * Y).vec -
          (f X.vec * Y.scalar + ⟪S X.vec, Y.vec⟫_ℝ) -
          (X.scalar * f Y.vec + ⟪X.vec, S Y.vec⟫_ℝ) = 0
        rw [real_inner_comm (S Y.vec) X.vec, repr, repr, hh Y.vec X.vec]
        simp [SpinFactor.mul_vec]
        ring
      · change H X.vec Y.vec + S (X * Y).vec -
          (f X.vec • Y.vec + Y.scalar • S X.vec) -
          (X.scalar • S Y.vec + f Y.vec • X.vec) = V X.vec Y.vec
        rw [eqV, SpinFactor.mul_vec, map_add, map_smul, map_smul]
        abel
    rw [eqn]
    change ‖pureVec (V X.vec Y.vec)‖ ≤ 5 * D * (|X.scalar| + ‖X.vec‖) * (|Y.scalar| + ‖Y.vec‖)
    rw [pureVec_norm]
    exact (spin_traceFree_bound _ V symV trV hD₀ cubic _ _).trans (by
      gcongr <;> exact le_add_of_nonneg_left (abs_nonneg _))

end AlmostIdempotent.N2
