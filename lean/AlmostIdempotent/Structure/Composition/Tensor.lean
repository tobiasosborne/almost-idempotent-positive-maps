/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Composition.Correction
public import AlmostIdempotent.Structure.Composition.Gram
public import AlmostIdempotent.Structure.Composition.Multipliers
public import AlmostIdempotent.Structure.Composition.Orthogonality

/-!
# Correction in an orthonormal basis

The polar factor of the first multiplier identifies output and input coordinates.
The remaining normalized multipliers are corrected as Clifford generators.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped RealInnerProductSpace
open NormedSpace

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]

/-- Passing from squared norm error to singular-value error costs at most one. -/
private theorem abs_sub_one_of_sq {x u : ℝ} (hx : 0 ≤ x) (h : |x ^ 2 - 1| ≤ u) : |x - 1| ≤ u := by
  have he : |x ^ 2 - 1| = |x - 1| * (x + 1) := by
    rw [← abs_of_nonneg (by linarith : 0 ≤ x + 1), ← abs_mul]
    congr 1; ring
  rw [he] at h
  nlinarith [mul_nonneg (abs_nonneg (x - 1)) hx]

/-- Correct all multipliers in the prescribed orthonormal basis and transport them
back through the isometry supplied by the first multiplier. -/
theorem correct_tensor_in_basis {n : ℕ} (hn : n ≤ 7) (b : OrthonormalBasis (Fin (n + 1)) ℝ V)
    (B : Product V) {u : ℝ} (hu : 0 ≤ u) (hs : polarSmall * u + u < 1 / 2)
    (hb : ∀ x y, ‖x‖ = 1 → ‖y‖ = 1 → |‖B x y‖ ^ 2 - 1| ≤ u) :
    ∃ M : Product V, (∀ x y, ‖M x y‖ = ‖x‖ * ‖y‖) ∧
      ∀ x y, ‖M x y - B x y‖ ≤ polarFactor * u * ‖x‖ * ‖y‖ := by
  let D (i : Fin (n + 1)) := (B (b i)).toContinuousLinearMap
  have hu₁ : u < 1 := by unfold polarSmall at hs; linarith
  have hd (i) (x : V) (hx : ‖x‖ = 1) : |‖D i x‖ - 1| ≤ u :=
    abs_sub_one_of_sq (norm_nonneg _) (hb _ _ (b.orthonormal.norm_eq_one i) hx)
  have hD (i) : ‖D i‖ ≤ 2 := by
    apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
    intro x
    by_cases hx : x = 0
    · simp [hx]
    have h := (abs_le.mp (hd i (NormedSpace.normalize x) (norm_normalize hx))).2
    have he : ‖D i x‖ = ‖x‖ * ‖D i (NormedSpace.normalize x)‖ := by
      conv_lhs => rw [← norm_smul_normalize x, map_smul, norm_smul, norm_norm]
    rw [he, mul_comm]
    exact mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg _)
  have hGram (i j : Fin (n + 1)) (hij : i ≠ j) :
      ‖star (D i) * D j + star (D j) * D i‖ ≤ 2 * u :=
    tensor_gram_cross B hu hb (b.orthonormal.norm_eq_one i) (b.orthonormal.norm_eq_one j)
      (b.orthonormal.2 hij)
  obtain ⟨K, -, -, hU, hmove⟩ := exists_polar_clm (D 0) hu hu₁ (hd 0)
  let U := D 0 * K
  have hleft : star U * U = 1 := U.norm_map_iff_adjoint_comp_self.mp hU
  have hinj : Function.Injective U.toLinearMap := by
    apply LinearMap.ker_eq_bot.mp
    apply LinearMap.ker_eq_bot'.mpr
    intro x hx
    apply norm_eq_zero.mp
    change U x = 0 at hx
    calc
      ‖x‖ = ‖U x‖ := (hU x).symm
      _ = 0 := by rw [hx, norm_zero]
  have hsurj := LinearMap.injective_iff_surjective.mp hinj
  have hright : U * star U = 1 := by
    ext x
    obtain ⟨y, rfl⟩ := hsurj x
    have hh := congrArg (fun F : V →L[ℝ] V ↦ U (F y)) hleft
    exact hh
  have hstar (y : V) : ‖star U y‖ = ‖y‖ := by
    apply (star U).norm_map_iff_adjoint_comp_self.mpr _ y
    change star (star U) * star U = 1
    rwa [star_star]
  let A (i : Fin n) := star U * D i.succ
  have hAi (i) : ‖A i‖ ≤ 2 := by
    apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
    intro x
    change ‖star U (D i.succ x)‖ ≤ _
    rw [hstar]
    exact ((D i.succ).le_opNorm x).trans (mul_le_mul_of_nonneg_right (hD _) (norm_nonneg _))
  have hAs (i) : ‖A i + star (A i)‖ ≤ 6 * u := by
    let Y := D i.succ
    have he : A i + star (A i) = star (U - D 0) * Y +
        (star (D 0) * Y + star Y * D 0) + star Y * (U - D 0) := by
      simp only [A, Y, star_mul, star_star, star_sub, sub_mul, mul_sub]; abel
    rw [he]
    apply (norm_add_le ..).trans
    apply (add_le_add (norm_add_le ..) (norm_mul_le ..)).trans
    apply (add_le_add (add_le_add (norm_mul_le ..) le_rfl) le_rfl).trans
    simp only [norm_star]
    change _ ≤ 6 * u
    linarith [hGram 0 i.succ (Fin.succ_ne_zero i).symm,
      mul_le_mul hmove (hD i.succ) (norm_nonneg _) hu,
      mul_le_mul (hD i.succ) hmove (norm_nonneg _) (by norm_num : (0 : ℝ) ≤ 2)]
  have hAc (i j : Fin n) (hij : i < j) : ‖A i * A j + A j * A i‖ ≤ 26 * u := by
    have hpair (s t : Fin n) : star (A s) * A t = star (D s.succ) * D t.succ := by
      simp only [A, star_mul, star_star, mul_assoc]
      rw [← mul_assoc U, hright, one_mul]
    have he : A i * A j + A j * A i =
        (A i + star (A i)) * A j + (A j + star (A j)) * A i -
        (star (D i.succ) * D j.succ + star (D j.succ) * D i.succ) := by
      rw [← hpair, ← hpair, add_mul, add_mul]; abel
    rw [he]
    apply (norm_sub_le ..).trans
    apply (add_le_add (norm_add_le ..) le_rfl).trans
    apply (add_le_add (add_le_add (norm_mul_le ..) (norm_mul_le ..)) le_rfl).trans
    linarith [hGram _ _ (Fin.succ_inj.not.mpr hij.ne),
      mul_le_mul (hAs i) (hAi j) (norm_nonneg _) (by positivity),
      mul_le_mul (hAs j) (hAi i) (norm_nonneg _) (by positivity)]
  obtain ⟨J, hg, ha⟩ := Clifford.correct_generators hn A hu hs hAs hAi
    (fun i x hx ↦ by change |‖star U (D i.succ x)‖ - 1| ≤ u; rw [hstar]; exact hd _ _ hx) hAc
  let P (i : Fin (n + 1)) : V →L[ℝ] V := U * Fin.cons (α := fun _ ↦ V →L[ℝ] V) 1 J i
  apply tensor_of_orthogonal_multipliers (by omega) b B (fun i ↦ (P i).toLinearMap) hu
  · intro i j y
    exact (U.inner_map_map_iff_adjoint_comp_self.mpr hleft _ _).trans
      (clifford_inner J (fun i ↦ (hg i).1) ha i j y)
  · intro i y
    refine Fin.cases ?_ (fun j ↦ ?_) i
    · change ‖U ((1 : V →L[ℝ] V) y) - D 0 y‖ ≤ _
      apply ((U - D 0).le_opNorm y).trans
      gcongr
      linarith
    · have hundo : U * A j = D j.succ := by
        change U * (star U * D j.succ) = _
        rw [← mul_assoc, hright, one_mul]
      change ‖U (J j y) - D j.succ y‖ ≤ _
      rw [← hundo]
      change ‖U (J j y) - U (A j y)‖ ≤ _
      rw [← map_sub, show ∀ x, ‖U x‖ = ‖x‖ from hU]
      exact ((J j - A j).le_opNorm y).trans
        (mul_le_mul_of_nonneg_right (hg j).2 (norm_nonneg _))

end AlmostIdempotent.N2
