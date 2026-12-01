/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.SpinFactor
public import AlmostIdempotent.Jordan.JBAlgebra

/-!
# Spin-factor spectral geometry

## Implementation notes

The two spectral projections use a normalized direction when the vector part is nonzero.
-/

@[expose] public section

namespace AlmostIdempotent.SpinFactor

variable {m : ℕ}

/-- The Jordan identity for the spin product. -/
theorem jordan_identity (x y : SpinFactor m) :
    (x * y) * (x * x) = x * (y * (x * x)) := by
  apply SpinFactor.ext
  · simp only [mul_scalar, mul_vec, inner_add_left, inner_add_right, real_inner_smul_left,
      real_inner_smul_right, real_inner_comm y.vec x.vec]
    ring
  · simp only [mul_scalar, mul_vec, inner_add_right, real_inner_smul_right,
      real_inner_comm y.vec x.vec, smul_add]
    module

/-- Square in scalar and vector coordinates. -/
theorem square (x : SpinFactor m) :
    x * x = ⟨x.scalar ^ 2 + ‖x.vec‖ ^ 2, (2 * x.scalar) • x.vec⟩ := by
  apply SpinFactor.ext
  · simp [pow_two]
  · simp [two_mul, add_smul]

/-- The fixed spin product and module form a real Jordan algebra. -/
noncomputable instance : RealJordanAlgebra (SpinFactor m) where
  mul := (· * ·)
  mul_comm x y := by apply SpinFactor.ext <;> simp [mul_comm, add_comm, real_inner_comm]
  left_distrib x y z := by
    apply SpinFactor.ext <;> simp [inner_add_right, mul_add, add_smul, smul_add] <;> abel
  right_distrib x y z := by
    apply SpinFactor.ext <;> simp [inner_add_left, add_mul, add_smul, smul_add] <;> abel
  mul_zero x := by apply SpinFactor.ext <;> simp
  zero_mul x := by apply SpinFactor.ext <;> simp
  smul_assoc t x y := by
    change (t • x) * y = t • (x * y)
    apply SpinFactor.ext <;> simp [real_inner_smul_left, mul_add, mul_assoc, smul_add,
      smul_smul, mul_comm y.scalar t]
  smul_comm t x y := by
    change t • (x * y) = x * (t • y)
    apply SpinFactor.ext <;> simp [real_inner_smul_right, mul_add, mul_left_comm,
      smul_add, smul_smul, mul_comm t x.scalar]
  lmul_comm_rmul_rmul := jordan_identity

/-- The fixed spin unit acts identically on both sides. -/
noncomputable instance : MulOneClass (SpinFactor m) where
  one_mul x := by apply SpinFactor.ext <;> simp
  mul_one x := by apply SpinFactor.ext <;> simp

/-- Polarization recovers the spin product. -/
theorem polarization (x y : SpinFactor m) :
    (x + y) * (x + y) - x * x - y * y = (2 : ℝ) • (x * y) := by
  rw [add_mul, mul_add, mul_add, mul_comm y x, two_smul]
  abel

/-- The positive spectral projection in a unit direction. -/
noncomputable def projection (u : EuclideanSpace ℝ (Fin m)) : SpinFactor m :=
  ⟨1 / 2, (2⁻¹ : ℝ) • u⟩

/-- A unit direction gives a nonzero idempotent. -/
theorem projection_idempotent (u : EuclideanSpace ℝ (Fin m)) (hu : ‖u‖ = 1) :
    projection u ≠ 0 ∧ projection u * projection u = projection u := by
  constructor
  · intro h
    have := congrArg scalar h
    norm_num [projection] at this
  · apply SpinFactor.ext
    · norm_num [projection, norm_smul, hu]
    · simp only [mul_vec, projection, smul_smul]
      module

/-- The Peirce one-space of a spin spectral projection is its real span. -/
theorem projection_mul_eq_self_iff (u : EuclideanSpace ℝ (Fin m)) (hu : ‖u‖ = 1)
    (x : SpinFactor m) : projection u * x = x ↔ ∃ t : ℝ, x = t • projection u := by
  constructor
  · intro h
    refine ⟨2 * x.scalar, ?_⟩
    have hv := congrArg vec h
    change (1 / 2 : ℝ) • x.vec + x.scalar • ((2⁻¹ : ℝ) • u) = x.vec at hv
    apply SpinFactor.ext
    · simp [projection]; ring
    · simp only [smul_vec, projection]
      linear_combination (norm := module) (-2 : ℝ) • hv
  · rintro ⟨t, rfl⟩
    rw [mul_smul_comm, (projection_idempotent u hu).2]

/-- Spectral decomposition into orthogonal complementary projections. For a scalar element
the eigenvalues coincide and one projection can vanish. -/
theorem spectral_decomposition (x : SpinFactor m) :
    ∃ p q : SpinFactor m, p * p = p ∧ q * q = q ∧ p * q = 0 ∧ p + q = 1 ∧
      x = (x.scalar + ‖x.vec‖) • p + (x.scalar - ‖x.vec‖) • q := by
  by_cases hv : x.vec = 0
  · refine ⟨1, 0, by simp, by simp, by simp, by simp, ?_⟩
    apply SpinFactor.ext <;> simp [hv]
  let u := ‖x.vec‖⁻¹ • x.vec
  have hu : ‖u‖ = 1 := by simp [u, norm_smul, hv]
  have hi : inner ℝ u u = 1 := by simp [hu]
  let p : SpinFactor m := ⟨1 / 2, (2⁻¹ : ℝ) • u⟩
  let q : SpinFactor m := ⟨1 / 2, (-2⁻¹ : ℝ) • u⟩
  refine ⟨p, q, ?_, ?_, ?_, ?_, ?_⟩
  all_goals apply SpinFactor.ext
  all_goals simp only [mul_scalar, mul_vec, add_scalar, add_vec, smul_scalar, smul_vec,
    zero_scalar, zero_vec, one_scalar, one_vec, p, q, real_inner_smul_left, real_inner_smul_right,
    hi, smul_smul]
  all_goals try first | (solve | ring) | (solve | module)
  rw [← add_smul]
  have hr : (x.scalar + ‖x.vec‖) * 2⁻¹ + (x.scalar - ‖x.vec‖) * -2⁻¹ = ‖x.vec‖ := by ring
  rw [hr]
  simp [u, hv]

private theorem square_spectral_sum {p q : SpinFactor m} (hp : p * p = p) (hq : q * q = q)
    (hpq : p * q = 0) (a b : ℝ) :
    (a • p + b • q) * (a • p + b • q) = a ^ 2 • p + b ^ 2 • q := by
  simp only [add_mul, mul_add, smul_mul_assoc, mul_smul_comm, hp, hq, hpq, mul_comm q p,
    smul_zero, zero_add, add_zero, smul_smul, sq]

/-- The cone of squares is the Lorentz cone. -/
theorem exists_square_iff (x : SpinFactor m) :
    (∃ y, y * y = x) ↔ ‖x.vec‖ ≤ x.scalar := by
  constructor
  · rintro ⟨y, rfl⟩
    rw [square, norm_smul, Real.norm_eq_abs, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
    nlinarith [sq_nonneg (|y.scalar| - ‖y.vec‖), sq_abs y.scalar]
  · intro hx
    obtain ⟨p, q, hp, hq, hpq, _, he⟩ := spectral_decomposition x
    refine ⟨√(x.scalar + ‖x.vec‖) • p + √(x.scalar - ‖x.vec‖) • q, ?_⟩
    rw [square_spectral_sum hp hq hpq, Real.sq_sqrt (by linarith [norm_nonneg x.vec]),
      Real.sq_sqrt (by linarith)]
    exact he.symm

/-- Every Lorentz-positive element has a Lorentz-positive square root. -/
theorem exists_positive_square_root (x : SpinFactor m) (hx : ‖x.vec‖ ≤ x.scalar) :
    ∃ y : SpinFactor m, ‖y.vec‖ ≤ y.scalar ∧ y * y = x := by
  obtain ⟨p, q, hp, hq, hpq, _, he⟩ := spectral_decomposition x
  let a := √(x.scalar + ‖x.vec‖)
  let b := √(x.scalar - ‖x.vec‖)
  refine ⟨a • p + b • q, (exists_square_iff _).mp ⟨√a • p + √b • q, ?_⟩, ?_⟩
  · rw [square_spectral_sum hp hq hpq, Real.sq_sqrt (Real.sqrt_nonneg _),
      Real.sq_sqrt (Real.sqrt_nonneg _)]
  · rw [square_spectral_sum hp hq hpq, Real.sq_sqrt (by linarith [norm_nonneg x.vec]),
      Real.sq_sqrt (by linarith)]
    exact he.symm

/-- The normalized trace pairing in spin coordinates. -/
theorem trace_pairing (x y : SpinFactor m) :
    (x * y).scalar = x.scalar * y.scalar + inner ℝ x.vec y.vec := rfl

/-- The spectral radius is the given spin norm, including in dimension zero. -/
theorem norm_eq_max_abs (x : SpinFactor m) :
    ‖x‖ = max |x.scalar + ‖x.vec‖| |x.scalar - ‖x.vec‖| := by
  rw [norm_def, max_def]
  split_ifs <;> grind [abs_le, abs_of_nonneg, abs_of_nonpos, norm_nonneg x.vec]

/-- The closed-form spin norm satisfies all three JB norm laws in every dimension. -/
theorem jbNorm : IsJBNorm (SpinFactor m) where
  norm_mul_le x y := by
    rw [norm_def, mul_vec, mul_scalar, norm_def x, norm_def y]
    have h := add_le_add (abs_add_le (x.scalar * y.scalar) (inner ℝ x.vec y.vec))
      (norm_add_le (x.scalar • y.vec) (y.scalar • x.vec))
    simp only [abs_mul, norm_smul, Real.norm_eq_abs] at h
    linarith [abs_real_inner_le_norm x.vec y.vec]
  norm_sq x := by
    rw [norm_def, square, norm_smul, Real.norm_eq_abs, abs_mul, norm_def,
      abs_of_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _))]
    nlinarith [sq_abs x.scalar, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
  norm_sq_le x y := by
    have cone (z : SpinFactor m) := (exists_square_iff (z * z)).mp ⟨z, rfl⟩
    have hx := (norm_nonneg _).trans (cone x)
    have hy := (norm_nonneg _).trans (cone y)
    rw [norm_def, norm_def, add_scalar, add_vec, abs_of_nonneg hx, abs_of_nonneg (add_nonneg hx hy)]
    have h := norm_sub_le ((x * x).vec + (y * y).vec) (y * y).vec
    rw [add_sub_cancel_right] at h
    linarith [cone y]

/-- The spin-factor laws on the fixed operations and complete finite-dimensional space. -/
theorem modelLaws (m : ℕ) : UnitalJBAlgebra.Laws (SpinFactor m) where
  toIsJBNorm := jbNorm
  toCompleteSpace := by
    let e : SpinFactor m ≃ₗ[ℝ] ℝ × EuclideanSpace ℝ (Fin m) :=
      { equivProd m with map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
    let : FiniteDimensional ℝ (SpinFactor m) := e.symm.finiteDimensional
    exact FiniteDimensional.completeSpace ℝ _
  mul_comm := mul_comm
  mul_add := mul_add
  mul_smul _ _ _ := mul_smul_comm _ _ _
  one_mul := one_mul
  jordan_identity := jordan_identity

end AlmostIdempotent.SpinFactor
