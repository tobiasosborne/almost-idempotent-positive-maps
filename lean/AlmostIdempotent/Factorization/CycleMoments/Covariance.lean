/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.CycleMoments.Sampling

/-!
# Moving a hermitian matrix across a column covariance

## Implementation notes

On each column the real matrix of left multiplication by a hermitian matrix is symmetric.
Expanding just one argument of the test bilinear map lets us move a factor to its other
argument, even when the map takes values in an arbitrary real module.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.CycleMoments

open Matrix

variable {F : Type*} [Ring F] [StarRing F] [Algebra ℝ F] [StarModule ℝ F] {m r d : ℕ}
variable {A : Type*} [AddCommGroup A] [Module ℝ A]

omit [StarModule ℝ F] in
/-- Covariance moves a hermitian multiplier from one argument to the other on a fixed column. -/
theorem column_covariance (u : PhaseBasis F d) (b : HermMat F r)
    (Q : Matrix (Fin r) (Fin m) F →ₗ[ℝ] Matrix (Fin r) (Fin m) F →ₗ[ℝ] A)
    (j : Fin m) :
    let e := fun p : Fin r × Fin d ↦ Matrix.single p.1 j (u.basis p.2)
    ∑ p, Q (b.val * (b.val * e p)) (e p) = ∑ p, Q (b.val * e p) (b.val * e p) := by
  classical
  intro e
  let c (p q : Fin r × Fin d) := u.basis.repr (b.val q.1 p.1 * u.basis p.2) q.2
  have hc (p q) : c p q = c q p := by
    simp only [c, u.transpose (b.val q.1 p.1), b.isHermitian.apply]
  have expand (p) : b.val * e p = ∑ q, c p q • e q := by
    ext a l
    by_cases hj : l = j
    · subst l
      simp [e, c, Fintype.sum_prod_type, Matrix.sum_apply, Matrix.single_apply,
        u.basis.sum_repr]
    · simp [e, c, Matrix.sum_apply, hj, Ne.symm hj]
  calc
    _ = ∑ p, ∑ q, c p q • Q (b.val * e q) (e p) := by
      apply Finset.sum_congr rfl
      intro p _
      conv_lhs => rw [expand p, Matrix.mul_sum]
      simp [Matrix.mul_smul, LinearMap.sum_apply]
    _ = ∑ q, ∑ p, c q p • Q (b.val * e q) (e p) := by
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun q _ ↦ Finset.sum_congr rfl fun p _ ↦ by rw [hc p q]
    _ = _ := by
      apply Finset.sum_congr rfl
      intro q _
      simpa using (congrArg (Q (b.val * e q)) (expand q)).symm

omit [StarModule ℝ F] in
/-- Summing a bilinear expression over the sampler leaves just the diagonal entries in
the real coordinate columns. -/
theorem sum_sample (u : PhaseBasis F d) (hr : m ≤ r) [NeZero r]
    (Q : Matrix (Fin r) (Fin m) F →ₗ[ℝ] Matrix (Fin r) (Fin m) F →ₗ[ℝ] A) :
    ∑ j : Fin d, ∑ t : Fin r, ∑ ε : Fin m → Bool,
        Q (sample u hr t j ε) (sample u hr t j ε) =
      (Fintype.card (Fin m → Bool) : ℝ) • ∑ l : Fin m, ∑ p : Fin r × Fin d,
        Q (single p.1 l (u.basis p.2)) (single p.1 l (u.basis p.2)) := by
  classical
  simp only [sample, sum_sign_bilinear, ← Finset.smul_sum]
  congr 1
  simp_rw [Finset.sum_comm (γ := Fin r) (α := Fin m)]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro l _
  rw [Fintype.sum_prod_type, Finset.sum_comm (γ := Fin r) (α := Fin d)]
  exact Finset.sum_congr rfl fun k _ ↦
    Equiv.sum_comp (Equiv.addRight (Fin.castLE hr l))
      (fun a ↦ Q (single a l (u.basis k)) (single a l (u.basis k)))

/-- The averaged quadratic test on bO equals the bilinear test on (b²O,O). -/
theorem sample_covariance (u : PhaseBasis F d) (hr : m ≤ r) [NeZero r] (b : HermMat F r)
    (Q : Matrix (Fin r) (Fin m) F →ₗ[ℝ] Matrix (Fin r) (Fin m) F →ₗ[ℝ] A) :
    let O := fun p : Fin d × Fin r × (Fin m → Bool) ↦ sample u hr p.2.1 p.1 p.2.2
    ∑ p, Q ((b * b).val * O p) (O p) = ∑ p, Q (b.val * O p) (b.val * O p) := by
  classical
  intro O
  let B := mulLeftLinearMap (Fin m) ℝ b.val
  have hsq : (b * b).val = b.val * b.val := by rw [HermMat.mul_val]; module
  simp only [hsq, Matrix.mul_assoc, O, Fintype.sum_prod_type]
  have hl := sum_sample u hr (Q.compl₁₂ (B.comp B) LinearMap.id)
  have hr' := sum_sample u hr (Q.compl₁₂ B B)
  simp only [LinearMap.compl₁₂_apply, LinearMap.comp_apply, LinearMap.id_apply,
    B, mulLeftLinearMap_apply] at hl hr'
  rw [hl, hr']
  exact congrArg (fun x : A ↦ (Fintype.card (Fin m → Bool) : ℝ) • x)
    (Finset.sum_congr rfl fun j _ ↦ column_covariance u b Q j)

end AlmostIdempotent.Factorization.CycleMoments
