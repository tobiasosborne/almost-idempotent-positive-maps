/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.Spectrum
public import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.LinearAlgebra.Eigenspace.Minpoly
import Mathlib.LinearAlgebra.Lagrange

/-!
# Quantitative polar correction on a real Euclidean space

Interpolate the reciprocal square root on the finite spectrum of the Gram
operator. Its polynomial expression preserves all commuting operators.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped RealInnerProductSpace
open Polynomial

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]

omit [FiniteDimensional ℝ V] in
/-- Parseval for a real orthonormal family on a finite index type. -/
private theorem norm_sq_orthogonal_sum {ι : Type*} [Fintype ι]
    {v : ι → V} (hv : Orthonormal ℝ v) (c : ι → ℝ) :
    ‖∑ i, c i • v i‖ ^ 2 = ∑ i, c i ^ 2 := by
  rw [← real_inner_self_eq_norm_sq, hv.inner_sum]
  simp [sq]

/-- The polar multiplier of an approximate isometry differs by at most its maximum
singular-value displacement. Its right correction is a self-adjoint polynomial in
the Gram operator, so it commutes with every symmetry preserving that operator. -/
theorem exists_polar_multiplier (A : Module.End ℝ V) {r : ℝ} (hr : r < 1)
    (hA : ∀ x, ‖x‖ = 1 → |‖A x‖ - 1| ≤ r) :
    ∃ K : Module.End ℝ V, IsSelfAdjoint K ∧ (∀ L, Commute L (A.adjoint * A) → Commute L K) ∧
      (∀ x, ‖(A * K) x‖ = ‖x‖) ∧ ∀ x, ‖(A * K) x - A x‖ ≤ r * ‖x‖ := by
  classical
  by_cases hn : Module.finrank ℝ V = 0
  · have := (Module.finrank_zero_iff.mp hn)
    exact ⟨1, IsSelfAdjoint.one _, fun _ _ ↦ Commute.one_right _,
      fun x ↦ congrArg norm (Subsingleton.elim _ x),
      fun x ↦ by simp [Subsingleton.elim x 0]⟩
  let G := A.adjoint * A
  have hG : G.IsSymmetric := A.isSymmetric_adjoint_mul_self
  let b := hG.eigenvectorBasis rfl
  let l := hG.eigenvalues rfl
  let s (i : Fin (Module.finrank ℝ V)) := ‖A (b i)‖
  have hb (i) : G (b i) = l i • b i := hG.apply_eigenvectorBasis rfl i
  have hs (i) := hA (b i) (b.orthonormal.norm_eq_one i)
  have hs₀ (i) : 0 < s i := by
    have := (abs_le.mp (hs i)).1
    dsimp [s]
    linarith
  have hr₀ : 0 ≤ r := (abs_nonneg _).trans (hs ⟨0, Nat.pos_of_ne_zero hn⟩)
  have hg (i j) : ⟪A (b i), A (b j)⟫ = l i * (if i = j then 1 else 0) := by
    rw [← A.adjoint_inner_left]
    change ⟪G (b i), b j⟫ = _
    rw [hb, real_inner_smul_left, orthonormal_iff_ite.mp b.orthonormal]
  have hl (i) : s i ^ 2 = l i := by simpa [s, real_inner_self_eq_norm_sq] using hg i i
  let p := Lagrange.interpolate (Finset.univ.image l) id fun t : ℝ ↦ (Real.sqrt t)⁻¹
  let K := aeval G p
  have hK (i) : K (b i) = (s i)⁻¹ • b i := by
    rw [show K (b i) = p.eval (l i) • b i from Module.End.aeval_apply_of_mem_apply_eq_smul (hb i)]
    have he := Lagrange.eval_interpolate_at_node (fun t : ℝ ↦ (Real.sqrt t)⁻¹)
      (v := id) (Set.injOn_id _) (Finset.mem_image_of_mem l (Finset.mem_univ i))
    simpa [p, ← hl i, Real.sqrt_sq (hs₀ i).le] using congrArg (· • b i) he
  let v (i : Fin (Module.finrank ℝ V)) : V := (s i)⁻¹ • A (b i)
  have hv : Orthonormal ℝ v := by
    rw [orthonormal_iff_ite]
    intro i j
    simp only [v, real_inner_smul_left, real_inner_smul_right, hg]
    split_ifs with h
    · subst j
      rw [← hl]
      field_simp [(hs₀ i).ne']
    · ring
  have hJ (i) : (A * K) (b i) = v i := by
    simp [hK, v]
  have hexp (M : Module.End ℝ V) (x : V) :
      M x = ∑ i, ⟪b i, x⟫ • M (b i) := by
    conv_lhs => rw [← b.sum_repr' x]
    simp
  refine ⟨K, ?_, ?_, ?_, ?_⟩
  · change K.adjoint = K
    apply Eq.symm
    apply (LinearMap.eq_adjoint_iff_basis b.toBasis b.toBasis _ _).mpr
    intro i j
    simp only [OrthonormalBasis.coe_toBasis, hK, real_inner_smul_left, real_inner_smul_right,
      orthonormal_iff_ite.mp b.orthonormal]
    split_ifs with h
    · subst j; rfl
    · simp
  · intro L hL
    change Commute L (aeval G p)
    induction p using Polynomial.induction_on' with
    | add f g hf hg => simpa only [map_add] using hf.add_right hg
    | monomial n c =>
      rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, aeval_C, map_pow, aeval_X]
      have hh : Commute L (algebraMap ℝ _ c) := (Algebra.commutes c L).symm
      exact hh.mul_right (hL.pow_right n)
  · intro x
    have hsquare : ‖(A * K) x‖ ^ 2 = ‖x‖ ^ 2 := by
      rw [hexp (A * K) x]
      simp_rw [hJ]
      rw [norm_sq_orthogonal_sum hv, b.sum_sq_inner_right]
    exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp hsquare
  · intro x
    have hdiff : (A * K) x - A x = ∑ i, (⟪b i, x⟫ * (1 - s i)) • v i := by
      rw [hexp (A * K) x, hexp A x, ← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro i _
      have hscale : A (b i) = s i • v i := by simp [v, smul_smul, (hs₀ i).ne']
      rw [hJ, hscale, smul_smul ⟪b i, x⟫ (s i) (v i), ← sub_smul]
      congr 1; ring
    have hsq : ‖(A * K) x - A x‖ ^ 2 ≤ (r * ‖x‖) ^ 2 := by
      rw [hdiff, norm_sq_orthogonal_sum hv, mul_pow, ← b.sum_sq_inner_right, Finset.mul_sum]
      apply Finset.sum_le_sum
      intro i _
      have hle : |1 - s i| ≤ r := by rw [abs_sub_comm]; exact hs i
      rw [mul_pow, mul_comm (r ^ 2)]
      apply mul_le_mul_of_nonneg_left _ (sq_nonneg _)
      simpa using pow_le_pow_left₀ (abs_nonneg _) hle 2
    exact (sq_le_sq₀ (norm_nonneg _) (mul_nonneg hr₀ (norm_nonneg _))).mp hsq

/-- The polar multiplier in the continuous endomorphism algebra. -/
theorem exists_polar_clm (A : V →L[ℝ] V) {r : ℝ} (hr₀ : 0 ≤ r) (hr : r < 1)
    (hA : ∀ x, ‖x‖ = 1 → |‖A x‖ - 1| ≤ r) :
    ∃ K : V →L[ℝ] V, IsSelfAdjoint K ∧ (∀ L, Commute L (star A * A) → Commute L K) ∧
      (∀ x, ‖(A * K) x‖ = ‖x‖) ∧ ‖A * K - A‖ ≤ r := by
  let C := Module.End.toContinuousLinearMap (𝕜 := ℝ) V
  have hstar (S : Module.End ℝ V) : C (star S) = star (C S) := S.adjoint_toContinuousLinearMap
  obtain ⟨K, hK, hc, hnorm, hdiff⟩ := exists_polar_multiplier A.toLinearMap hr hA
  refine ⟨C K, ?_, ?_, hnorm, ContinuousLinearMap.opNorm_le_bound _ hr₀ hdiff⟩
  · exact (hstar K).symm.trans (congrArg C hK)
  · intro L hL
    have hh := hL.map C.symm
    have hG : C.symm (star A * A) = A.toLinearMap.adjoint * A.toLinearMap := by
      apply C.injective
      rw [C.apply_symm_apply, map_mul, ← LinearMap.star_eq_adjoint, hstar]
      rfl
    rw [hG] at hh
    simpa using (hc (C.symm L) hh).map C

end AlmostIdempotent.N2
