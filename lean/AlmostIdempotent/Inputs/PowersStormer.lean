/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.DiagonalOperator
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.TraceDual
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.TraceSum
public import Mathlib.Analysis.InnerProductSpace.Spectrum
public import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Basic

/-!
# The Powers–Størmer square-root inequality

## Implementation notes

The trace norm of a hermitian difference is expressed by duality against hermitian tests.

The proof is the eigenvector form of the argument of Powers and Størmer. Let `z = √a - √b`, with
orthonormal eigenbasis `v i` and eigenvalues `μ i`, and test against the sign operator
`X = ∑ i, sign (μ i) • |v i⟩⟨v i|`, which is hermitian of norm at most one. For a unit eigenvector
`v` with eigenvalue `μ`, put `u = √a v`, `w = √b v`, so `u = w + μ v`; then
`⟪v, (a - b) v⟫ = ‖u‖² - ‖w‖² = 2 μ re ⟪v, w⟫ + μ²`, and positivity of `re ⟪v, w⟫` and of
`re ⟪v, u⟫ = re ⟪v, w⟫ + μ` gives `sign μ * ⟪v, (a - b) v⟫ ≥ μ²`. Summing over the eigenbasis,
`tr (z⋆ z) = ∑ μ i ^ 2 ≤ re tr ((a - b) X) ≤ c`.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

open scoped InnerProductSpace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- Powers and Størmer, *Free states of the canonical anticommutation relations* (1970),
Lemma 4.1, with the trace-norm upper bound given in dual form. -/
theorem powersStormer_sqrt_sub (a b : E →L[ℂ] E) (ha : 0 ≤ a) (hb : 0 ≤ b) {c : ℝ} (hc₀ : 0 ≤ c)
    (hc : ∀ X : selfAdjoint (E →L[ℂ] E),
      |ContinuousLinearMap.reTraceLinear ((a - b) * X.val)| ≤ c * ‖X‖) :
    let z := CFC.sqrt a - CFC.sqrt b
    ContinuousLinearMap.reTraceLinear (star z * z) ≤ c := by
  intro z
  have hp0 : 0 ≤ CFC.sqrt a := CFC.sqrt_nonneg a
  have hq0 : 0 ≤ CFC.sqrt b := CFC.sqrt_nonneg b
  have hpa : CFC.sqrt a * CFC.sqrt a = a := CFC.sqrt_mul_sqrt_self a ha
  have hqb : CFC.sqrt b * CFC.sqrt b = b := CFC.sqrt_mul_sqrt_self b hb
  have hpP := ContinuousLinearMap.nonneg_iff_isPositive.mp hp0
  have hqP := ContinuousLinearMap.nonneg_iff_isPositive.mp hq0
  have hz : IsSelfAdjoint z := hp0.isSelfAdjoint.sub hq0.isSelfAdjoint
  have hzs : (z : E →ₗ[ℂ] E).IsSymmetric :=
    ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp hz
  let e := hzs.eigenvectorBasis rfl
  let μ := hzs.eigenvalues rfl
  have he : ∀ i, z (e i) = (μ i : ℂ) • e i := hzs.apply_eigenvectorBasis rfl
  -- the sign operator of `z`
  let σ : Fin (Module.finrank ℂ E) → ℝ := fun i ↦ if 0 ≤ μ i then 1 else -1
  let X : selfAdjoint (E →L[ℂ] E) := ⟨e.realDiagonal σ, e.isSelfAdjoint_realDiagonal σ⟩
  have hXn : ‖X‖ ≤ 1 :=
    e.norm_realDiagonal_le_one σ fun i ↦ by simp only [σ]; split_ifs <;> norm_num
  have hre : ∀ (r : ℝ) (x : ℂ), RCLike.re ((r : ℂ) * x) = r * RCLike.re x :=
    fun r x ↦ Complex.re_ofReal_mul r x
  have lhs : ∀ i, RCLike.re ⟪e i, (star z * z) (e i)⟫_ℂ = μ i ^ 2 := by
    intro i
    rw [hz.star_eq, mul_apply_eq_comp, he, map_smul, he, smul_smul, inner_smul_right,
      inner_self_eq_norm_sq_to_K, e.orthonormal.1 i]
    simp [sq]
  have key : ∀ i, μ i ^ 2 ≤ RCLike.re ⟪e i, ((a - b) * X.val) (e i)⟫_ℂ := by
    intro i
    have huw : CFC.sqrt a (e i) = CFC.sqrt b (e i) + (μ i : ℂ) • e i := by
      rw [← he]; simp [z]
    set v := e i
    have hv : ‖v‖ = 1 := e.orthonormal.1 i
    set u := CFC.sqrt a v
    set w := CFC.sqrt b v
    have hA : RCLike.re ⟪v, a v⟫_ℂ = ‖u‖ ^ 2 := by
      rw [← hpa, mul_apply_eq_comp, ← ContinuousLinearMap.adjoint_inner_left,
        ← ContinuousLinearMap.star_eq_adjoint, hp0.isSelfAdjoint.star_eq, inner_self_eq_norm_sq]
    have hB : RCLike.re ⟪v, b v⟫_ℂ = ‖w‖ ^ 2 := by
      rw [← hqb, mul_apply_eq_comp, ← ContinuousLinearMap.adjoint_inner_left,
        ← ContinuousLinearMap.star_eq_adjoint, hq0.isSelfAdjoint.star_eq, inner_self_eq_norm_sq]
    have hu0 : 0 ≤ RCLike.re ⟪v, u⟫_ℂ := hpP.re_inner_nonneg_right v
    have hw0 : 0 ≤ RCLike.re ⟪v, w⟫_ℂ := hqP.re_inner_nonneg_right v
    have hvu : RCLike.re ⟪v, u⟫_ℂ = RCLike.re ⟪v, w⟫_ℂ + μ i := by
      rw [huw, inner_add_right, inner_smul_right, inner_self_eq_norm_sq_to_K, hv]
      simp
    have hnorm : ‖u‖ ^ 2 = ‖w‖ ^ 2 + 2 * μ i * RCLike.re ⟪v, w⟫_ℂ + μ i ^ 2 := by
      rw [huw, norm_add_sq (𝕜 := ℂ), inner_smul_right, norm_smul, hv, hre,
        inner_re_symm (𝕜 := ℂ) w v, Complex.norm_real, Real.norm_eq_abs, mul_one, sq_abs]
      ring
    have hX : ((a - b) * X.val) v = (σ i : ℂ) • (a v - b v) := by
      rw [mul_apply_eq_comp]
      change (a - b) (e.realDiagonal σ v) = _
      rw [OrthonormalBasis.realDiagonal_apply_self, map_smul]
      rfl
    rw [hX, inner_smul_right, inner_sub_right, hre, map_sub, hA, hB, hnorm]
    simp only [σ]
    split_ifs with h
    · nlinarith
    · nlinarith
  calc ContinuousLinearMap.reTraceLinear (star z * z) = ∑ i, μ i ^ 2 := by
        rw [ContinuousLinearMap.reTraceLinear_eq_sum_inner _ e]
        exact Finset.sum_congr rfl fun i _ ↦ lhs i
    _ ≤ ContinuousLinearMap.reTraceLinear ((a - b) * X.val) := by
        rw [ContinuousLinearMap.reTraceLinear_eq_sum_inner _ e]
        exact Finset.sum_le_sum fun i _ ↦ key i
    _ ≤ |ContinuousLinearMap.reTraceLinear ((a - b) * X.val)| := le_abs_self _
    _ ≤ c * ‖X‖ := hc X
    _ ≤ c * 1 := by gcongr
    _ = c := mul_one c

end AlmostIdempotent.Inputs
