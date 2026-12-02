/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
public import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Data.List.Induction
import Mathlib.Tactic.Module
import Mathlib.Tactic.Linarith

/-!
# The product of two real hyperplane reflections

## Implementation notes

Orthogonalize the second unit normal against the first. In the resulting plane the
matrix entries determine a principal angle, with an absolute bound of pi.
-/

@[expose] public section

namespace Submodule

open scoped InnerProductSpace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- In a bounded Cartan–Dieudonné word one can omit zero normals. The determinant
records the parity of the resulting word. -/
theorem exists_nonzero_reflection_word (A : E ≃ₗᵢ[ℝ] E) :
    ∃ L : List E, L.length ≤ Module.finrank ℝ E ∧ (∀ u ∈ L, u ≠ 0) ∧
      A = (L.map fun u ↦ (ℝ ∙ u)ᗮ.reflection).prod ∧
      LinearMap.det A.toLinearMap = (-1 : ℝ) ^ L.length := by
  classical
  let R (u : E) := (ℝ ∙ u)ᗮ.reflection
  have r₀ : R 0 = 1 := by
    ext x
    exact reflection_mem_subspace_eq_self (by simp)
  have filter (L : List E) : ((L.filter (· ≠ 0)).map R).prod = (L.map R).prod := by
    induction L with
    | nil => rfl
    | cons x L h =>
      by_cases hx : x = 0
      · subst x
        simpa [r₀] using h
      · simpa [hx] using congrArg (R x * ·) h
  have det (L : List E) (hn : ∀ u ∈ L, u ≠ 0) :
      LinearMap.det (L.map R).prod.toLinearMap = (-1 : ℝ) ^ L.length := by
    induction L with
    | nil =>
      change LinearMap.det (1 : Module.End ℝ E) = (-1 : ℝ) ^ 0
      simp
    | cons u L ih =>
      have h := ih (fun v hv ↦ hn v (List.mem_cons_of_mem _ hv))
      have d : LinearMap.det (R u).toLinearMap = -1 := by
        rw [show (R u) = (ℝ ∙ u)ᗮ.reflection from rfl, det_reflection, orthogonal_orthogonal,
          finrank_span_singleton (hn u (by simp)), pow_one]
      change LinearMap.det ((R u).toLinearMap * (L.map R).prod.toLinearMap) =
        (-1 : ℝ) ^ (L.length + 1)
      rw [map_mul, d, h, pow_succ, mul_comm]
  obtain ⟨L, hl, hA⟩ := A.reflections_generate_dim
  let l := L.filter (· ≠ 0)
  have hn : ∀ u ∈ l, u ≠ 0 := by intro u h; simpa [l] using (List.mem_filter.mp h).2
  have eq : A = (l.map R).prod := hA.trans (filter L).symm
  exact ⟨l, (List.length_filter_le _ _).trans hl, hn, eq, eq ▸ det l hn⟩

/-- An orientation-preserving isometry is the ordered product of at most half the
dimension many pairs of reflections with nonzero normals. -/
theorem exists_paired_reflection_word (A : E ≃ₗᵢ[ℝ] E) (hd : LinearMap.det A.toLinearMap = 1) :
    ∃ L : List (E × E), 2 * L.length ≤ Module.finrank ℝ E ∧
      (∀ p ∈ L, p.1 ≠ 0 ∧ p.2 ≠ 0) ∧
      A = (L.map fun p ↦ (ℝ ∙ p.1)ᗮ.reflection * (ℝ ∙ p.2)ᗮ.reflection).prod := by
  let R (u : E) := (ℝ ∙ u)ᗮ.reflection
  have pairup (l : List E) (he : Even l.length) (hn : ∀ u ∈ l, u ≠ 0) :
      ∃ L : List (E × E), 2 * L.length = l.length ∧ (∀ p ∈ L, p.1 ≠ 0 ∧ p.2 ≠ 0) ∧
        (l.map R).prod = (L.map fun p ↦ R p.1 * R p.2).prod := by
    induction l using List.twoStepInduction with
    | nil => exact ⟨[], rfl, by simp, rfl⟩
    | singleton x => simp at he
    | cons_cons x y l ih _ =>
      have he' : Even l.length := by
        obtain ⟨k, hk⟩ := he
        exact ⟨k - 1, by simp only [List.length_cons] at hk; omega⟩
      obtain ⟨L, hL, hnL, hp⟩ := ih he' (fun u hu ↦ hn u (by simp [hu]))
      refine ⟨(x, y) :: L, by simp only [List.length_cons]; omega, ?_, ?_⟩
      · intro p h
        rcases List.mem_cons.mp h with rfl | h
        · exact ⟨hn _ (by simp), hn _ (by simp)⟩
        · exact hnL p h
      · simp only [List.map_cons, List.prod_cons, hp, mul_assoc]
  obtain ⟨l, hl, hn, hA, hs⟩ := exists_nonzero_reflection_word A
  have he := (neg_one_pow_eq_one_iff_even (by norm_num : (-1 : ℝ) ≠ 1)).mp (hs.symm.trans hd)
  obtain ⟨L, hL, hnL, hp⟩ := pairup l he hn
  exact ⟨L, hL.le.trans hl, hnL, hA.trans hp⟩

omit [FiniteDimensional ℝ E] in
/-- Reflection through the hyperplane with unit normal subtracts twice its normal component. -/
private theorem apply_reflect_unit (p : E) (hp : ‖p‖ = 1) (x : E) :
    (ℝ ∙ p)ᗮ.reflection x = x - (2 * ⟪p, x⟫_ℝ) • p := by
  rw [reflection_orthogonal_apply, reflection_singleton_apply, hp]
  simp only [two_smul, neg_sub]
  module

omit [FiniteDimensional ℝ E] in
/-- Two nonzero hyperplane normals give either the identity or a single plane rotation
through an angle of absolute value at most pi. -/
theorem reflection_pair_principal {a b : E} (ha : a ≠ 0) (hb : b ≠ 0) :
    let A := (ℝ ∙ a)ᗮ.reflection * (ℝ ∙ b)ᗮ.reflection
    A = 1 ∨ ∃ (u v : E) (t : ℝ), ‖u‖ = 1 ∧ ‖v‖ = 1 ∧ ⟪u, v⟫_ℝ = 0 ∧ |t| ≤ Real.pi ∧
      A u = Real.cos t • u - Real.sin t • v ∧ A v = Real.sin t • u + Real.cos t • v ∧
      ∀ x, ⟪u, x⟫_ℝ = 0 → ⟪v, x⟫_ℝ = 0 → A x = x := by
  let u := ‖a‖⁻¹ • a
  let q := ‖b‖⁻¹ • b
  have hu : ‖u‖ = 1 := by simp [u, norm_smul, norm_ne_zero_iff.mpr ha]
  have hq : ‖q‖ = 1 := by simp [q, norm_smul, norm_ne_zero_iff.mpr hb]
  have au : ℝ ∙ a = ℝ ∙ u :=
    (span_singleton_smul_eq (inv_ne_zero (norm_ne_zero_iff.mpr ha)).isUnit a).symm
  have bq : ℝ ∙ b = ℝ ∙ q :=
    (span_singleton_smul_eq (inv_ne_zero (norm_ne_zero_iff.mpr hb)).isUnit b).symm
  have reflCongr (P Q : Submodule ℝ E) [Pᗮ.HasOrthogonalProjection] [Qᗮ.HasOrthogonalProjection]
      (h : P = Q) : Pᗮ.reflection = Qᗮ.reflection := by subst Q; rfl
  have ra := reflCongr _ _ au
  have rb := reflCongr _ _ bq
  let d := ⟪u, q⟫_ℝ
  let w := q - d • u
  have uu : ⟪u, u⟫_ℝ = 1 := by rw [real_inner_self_eq_norm_sq, hu, one_pow]
  by_cases hw : w = 0
  · have eq : q = d • u := sub_eq_zero.mp hw
    have nd : d ≠ 0 := by intro h; simp [eq, h] at hq
    left
    have line : ℝ ∙ q = ℝ ∙ u := eq ▸ span_singleton_smul_eq nd.isUnit u
    rw [ra, rb, reflCongr _ _ line, reflection_mul_reflection]
  let r := ‖w‖
  let v := r⁻¹ • w
  have hr : r ≠ 0 := norm_ne_zero_iff.mpr hw
  have hv : ‖v‖ = 1 := by simp [v, r, norm_smul, norm_ne_zero_iff.mpr hw]
  have vv : ⟪v, v⟫_ℝ = 1 := by rw [real_inner_self_eq_norm_sq, hv, one_pow]
  have uv : ⟪u, v⟫_ℝ = 0 := by
    simp [v, w, real_inner_smul_right, inner_sub_right, d, hu]
  have vu : ⟪v, u⟫_ℝ = 0 := (real_inner_comm _ _).trans uv
  have qeq : q = d • u + r • v := by
    rw [show r • v = w by rw [show v = r⁻¹ • w from rfl, smul_smul, mul_inv_cancel₀ hr, one_smul]]
    dsimp [w]; abel
  have unit : d ^ 2 + r ^ 2 = 1 := by
    have h := real_inner_self_eq_norm_sq q
    rw [hq, one_pow, qeq] at h
    simpa only [inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right,
      uv, vu, uu, vv, pow_two, mul_zero, mul_one, add_zero, zero_add] using h
  let c : ℂ := ⟨2 * d ^ 2 - 1, 2 * d * r⟩
  have cn : ‖c‖ = 1 := by
    have h := Complex.sq_norm c
    rw [Complex.normSq_apply] at h
    change ‖c‖ ^ 2 = (2 * d ^ 2 - 1) * (2 * d ^ 2 - 1) + (2 * d * r) * (2 * d * r) at h
    nlinarith only [h, congrArg (fun z : ℝ ↦ 4 * d ^ 2 * z) unit, norm_nonneg c]
  have cos : Real.cos c.arg = 2 * d ^ 2 - 1 := by
    simpa [cn, c] using Complex.norm_mul_cos_arg c
  have sin : Real.sin c.arg = 2 * d * r := by
    simpa [cn, c] using Complex.norm_mul_sin_arg c
  let Ru := (ℝ ∙ u)ᗮ.reflection
  let Rq := (ℝ ∙ q)ᗮ.reflection
  have ru : Ru u = -u := by rw [apply_reflect_unit u hu, uu]; module
  have rv : Ru v = v := by rw [apply_reflect_unit u hu, uv, mul_zero, zero_smul, sub_zero]
  have qu : ⟪q, u⟫_ℝ = d := real_inner_comm _ _
  have qv : ⟪q, v⟫_ℝ = r := by rw [qeq]; simp [inner_add_left, real_inner_smul_left, uv, hv]
  right
  refine ⟨u, v, c.arg, hu, hv, uv, Complex.abs_arg_le_pi _, ?_, ?_, ?_⟩
  · rw [ra, rb]
    change Ru (Rq u) = _
    rw [apply_reflect_unit q hq, qu, map_sub, ru, map_smul, qeq, map_add,
      map_smul Ru d u, map_smul Ru r v, ru, rv, cos, sin]
    module
  · rw [ra, rb]
    change Ru (Rq v) = _
    rw [apply_reflect_unit q hq, qv, map_sub, rv, map_smul, qeq, map_add,
      map_smul Ru d u, map_smul Ru r v, ru, rv, cos, sin]
    rw [show 2 * d ^ 2 - 1 = 1 - 2 * r ^ 2 by linarith]
    module
  · intro x ux vx
    rw [ra, rb]
    change Ru (Rq x) = _
    have qx : ⟪q, x⟫_ℝ = 0 := by rw [qeq]; simp [inner_add_left, real_inner_smul_left, ux, vx]
    rw [apply_reflect_unit q hq, qx, mul_zero, zero_smul, sub_zero,
      apply_reflect_unit u hu, ux, mul_zero, zero_smul, sub_zero]

end Submodule
