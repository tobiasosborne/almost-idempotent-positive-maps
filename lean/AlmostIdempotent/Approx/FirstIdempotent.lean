/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.ClassUnit
import AlmostIdempotent.Inputs.EvenTangentField
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Topology.Algebra.Module.FiniteDimensionBilinear
import Mathlib.Tactic.Module

/-!
# A nontrivial idempotent (t2-idempotent)

## Implementation notes

Euclidean coordinates on a complement of the unit line give the auxiliary sphere.
After splitting the unit, both norm estimates follow directly from idempotence.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The projected square is radial at some nonzero point of a positive-dimensional subspace. -/
private theorem exists_projected_square [FiniteDimensional ℝ A] (m : Product A)
    (V : Submodule ℝ A) (P : A →ₗ[ℝ] V) (hd : 0 < Module.finrank ℝ V) :
    ∃ v : V, v ≠ 0 ∧ ∃ β : ℝ, P (m v v) = β • v := by
  let E := EuclideanSpace ℝ (Fin (Module.finrank ℝ V))
  let c : V ≃ₗ[ℝ] E :=
    (Module.finBasis ℝ V).equivFun.trans (WithLp.linearEquiv 2 ℝ _).symm
  let Q (x : E) := c (P (m (c.symm x) (c.symm x)))
  have hc : Continuous (fun x : E ↦ (c.symm x : A)) :=
    continuous_subtype_val.comp c.symm.toLinearMap.continuous_of_finiteDimensional
  have hQ : Continuous Q := c.toLinearMap.continuous_of_finiteDimensional.comp
    (P.continuous_of_finiteDimensional.comp
      (m.toContinuousBilinearMap.continuous₂.comp₂ hc hc))
  let F (x : E) := Q x - inner ℝ (Q x) x • x
  have hF : Continuous F := hQ.sub ((hQ.inner (𝕜 := ℝ) continuous_id).smul continuous_id)
  have heven (x : E) : F (-x) = F x := by simp [F, Q]
  have htan (x : E) (hx : x ∈ Metric.sphere (0 : E) 1) : inner ℝ (F x) x = 0 := by
    simp [F, inner_sub_left, real_inner_smul_left,
      mem_sphere_zero_iff_norm.mp hx]
  obtain ⟨x, hx, hz⟩ := Inputs.exists_eq_zero_of_even_tangent (V := E)
    (by simpa [E] using hd) F hF.continuousOn (fun x _ ↦ heven x) htan
  have hn : x ≠ 0 := by rintro rfl; simp at hx
  refine ⟨c.symm x, by simpa using hn, inner ℝ (Q x) x, c.injective ?_⟩
  simpa only [map_smul, c.apply_symm_apply] using (sub_eq_zero.mp hz : Q x = _)

/-- The even tangent field supplies a nonscalar quadratic element (t2-idempotent 1). -/
theorem existsQuadratic {m : Product A} {e : A} [FiniteDimensional ℝ A]
    (he : e ≠ 0) (hd : 1 < Module.finrank ℝ A) :
    ∃ v : A, v ∉ Submodule.span ℝ {e} ∧ ∃ α β : ℝ, m v v = α • e + β • v := by
  let L := Submodule.span ℝ {e}
  obtain ⟨V, hV⟩ := L.exists_isCompl
  let P := V.projectionOnto L hV.symm
  have hdim := Submodule.finrank_add_eq_of_isCompl hV
  rw [show Module.finrank ℝ L = 1 from finrank_span_singleton he] at hdim
  obtain ⟨v, hv, β, hβ⟩ := exists_projected_square m V P (by omega)
  have hPv : P v = v := Submodule.projectionOnto_apply_left hV.symm v
  have mem : m v v - β • (v : A) ∈ L := (Submodule.projectionOnto_apply_eq_zero_iff hV.symm).mp
    (by change P _ = 0; rw [map_sub, map_smul, hβ, hPv, sub_self])
  obtain ⟨α, hα⟩ := Submodule.mem_span_singleton.mp mem
  refine ⟨v, fun h ↦ hv (hPv.symm.trans
    (Submodule.projectionOnto_apply_of_mem_right hV.symm h)),
    α, β, ?_⟩
  rw [hα, sub_add_cancel]

/-- At the splitting radius, a nonzero square cannot be cancelled by another square. -/
private theorem square_add_ne_zero {m : Product A} {e y : A} {ε : ℝ}
    (ha : IsNormApproxJB ε m e) (hε : ε ≤ splitRadius) (hy : y ≠ 0) (z : A) :
    m y y + m z z ≠ 0 := by
  intro h
  have hz : m z z = -m y y := eq_neg_of_add_eq_zero_right h
  have h₁ := ha.norm_sq_ge y
  have h₂ := ha.norm_sq_ge z
  rw [hz, norm_neg] at h₂
  have h₃ := ha.norm_sq_le_norm_add y z
  rw [h, norm_zero, zero_add] at h₃
  change ε ≤ 1 / 4 at hε
  nlinarith only [h₁, h₂, h₃, sq_pos_of_pos (norm_pos_iff.mpr hy), sq_nonneg ‖z‖,
    mul_le_mul_of_nonneg_right hε (sq_nonneg ‖y‖),
    mul_le_mul_of_nonneg_right hε (sq_nonneg ‖z‖)]

/-- Completing the square and ruling out a negative scalar (t2-idempotent 2). -/
theorem existsSymmetry {m : Product A} {e : A} {ε : ℝ} (ha : IsNormApproxJB ε m e)
    (hu : UnitAction m e) (hε : ε ≤ splitRadius) (hd : 1 < Module.finrank ℝ A) :
    ∃ s : A, s ∉ Submodule.span ℝ {e} ∧ m s s = e := by
  let := ha.finiteDimensional
  have he : e ≠ 0 := by
    rintro rfl
    have h := ha.norm_unit
    norm_num at h
    change ε ≤ 1 / 4 at hε
    linarith
  obtain ⟨v, hv, α, β, h⟩ := existsQuadratic (m := m) he hd
  let y := v - (β / 2) • e
  let κ := α + β ^ 2 / 4
  have he' := Submodule.mem_span_singleton_self (R := ℝ) e
  have hy : y ∉ Submodule.span ℝ {e} := by
    intro hy
    apply hv
    simpa [y] using (Submodule.span ℝ {e}).add_mem hy
      ((Submodule.span ℝ {e}).smul_mem (β / 2) he')
  have hyy : m y y = κ • e := by
    simp only [y, map_sub, LinearMap.sub_apply, map_smul, LinearMap.smul_apply,
      h, ha.comm v e, hu v, hu e]
    dsimp [κ]
    module
  have hκ : 0 < κ := by
    by_contra! hκ
    let z := Real.sqrt (-κ) • e
    apply square_add_ne_zero (y := y) ha hε (fun h ↦ hy (by simp [h])) z
    rw [hyy]
    simp only [z, map_smul, LinearMap.smul_apply, hu e, smul_smul, ← add_smul,
      ← sq, Real.sq_sqrt (neg_nonneg.mpr hκ), add_neg_cancel, zero_smul]
  have ht := Real.sqrt_pos.2 hκ
  refine ⟨(Real.sqrt κ)⁻¹ • y, fun hs ↦ hy ?_, ?_⟩
  · simpa [smul_smul, ht.ne'] using (Submodule.span ℝ {e}).smul_mem (Real.sqrt κ) hs
  · simp only [map_smul, LinearMap.smul_apply, hyy, smul_smul]
    have hc : (Real.sqrt κ)⁻¹ * ((Real.sqrt κ)⁻¹ * κ) = 1 := by
      field_simp
      nlinarith [Real.sq_sqrt hκ.le]
    rw [hc, one_smul]

/-- The product and lower square estimates bound the norm of every nonzero idempotent. -/
private theorem idempotent_norm_bounds {m : Product A} {e r : A} {ε : ℝ}
    (ha : IsNormApproxJB ε m e) (hε : ε ≤ splitRadius) (hr : r ≠ 0) (hs : m r r = r) :
    (1 + ε)⁻¹ ≤ ‖r‖ ∧ ‖r‖ ≤ 1 + 4 / 3 * ε := by
  have hr' := norm_pos_iff.mpr hr
  have h₀ := (abs_nonneg _).trans ha.norm_unit
  have hl := ha.norm_mul_le r r
  have hh := ha.norm_sq_ge r
  rw [hs] at hl hh
  have low : 1 ≤ (1 + ε) * ‖r‖ := le_of_mul_le_mul_right (by simpa using hl) hr'
  have high : (1 - ε) * ‖r‖ ≤ 1 := by
    apply le_of_mul_le_mul_right _ hr'
    nlinarith only [hh]
  change ε ≤ 1 / 4 at hε
  constructor
  · rw [← one_div, div_le_iff₀ (by linarith : 0 < 1 + ε), mul_comm]
    exact low
  · apply le_of_mul_le_mul_left (a := 1 - ε) _ (by linarith)
    nlinarith only [high, mul_le_mul_of_nonneg_right hε h₀]

/-- Orthogonal splitting of the unit with control of the two norms (t2-idempotent 3). -/
theorem splitUnit {m : Product A} {e : A} {ε : ℝ} (ha : IsNormApproxJB ε m e)
    (hu : UnitAction m e) (hε : ε ≤ splitRadius) (hd : 1 < Module.finrank ℝ A) :
    ∃ p q : A, p ≠ 0 ∧ q ≠ 0 ∧ p + q = e ∧ m p p = p ∧ m q q = q ∧ m p q = 0 ∧
      ∀ r ∈ [p, q], (1 + ε)⁻¹ ≤ ‖r‖ ∧ ‖r‖ ≤ 1 + 4 / 3 * ε := by
  obtain ⟨s, hs, hss⟩ := existsSymmetry ha hu hε hd
  let p := (1 / 2 : ℝ) • (e + s)
  let q := e - p
  have he := Submodule.mem_span_singleton_self (R := ℝ) e
  have hp : p ≠ 0 := by
    intro h
    have h' : e + s = 0 := (smul_eq_zero.mp h).resolve_left (by norm_num)
    exact hs (by rw [eq_neg_of_add_eq_zero_right h']; exact (Submodule.span ℝ {e}).neg_mem he)
  have hq : q ≠ 0 := by
    intro h
    have h' : e = p := sub_eq_zero.mp h
    have h'' : s = e := by
      calc
        s = (2 : ℝ) • p - e := by dsimp [p]; module
        _ = e := by rw [← h']; module
    exact hs (h'' ▸ he)
  have hpp : m p p = p := by
    simp only [p, map_smul, LinearMap.smul_apply, map_add, LinearMap.add_apply,
      ha.comm s e, hu s, hu e, hss]
    module
  have hpe : m p e = p := (ha.comm p e).trans (hu p)
  have hpq : m p q = 0 := by simp [q, hpe, hpp]
  have hqq : m q q = q := by simp [q, hu e, hu p, hpp, hpe]
  refine ⟨p, q, hp, hq, by simp [q], hpp, hqq, hpq, ?_⟩
  intro r hr
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
  rcases hr with rfl | rfl
  · exact idempotent_norm_bounds ha hε hp hpp
  · exact idempotent_norm_bounds ha hε hq hqq

end AlmostIdempotent.N2
