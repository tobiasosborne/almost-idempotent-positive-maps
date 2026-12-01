/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import Mathlib.Analysis.CStarAlgebra.GelfandNaimarkSegal

/-!
# States and their quadratic seminorms

## Implementation notes

A state is a normalized Mathlib positive linear functional. Unit vector states recover the
Rayleigh quotients. The quotient at the zero vector is bounded by the supplied nonnegative bound,
which also handles the zero-dimensional space.
-/

@[expose] public section

namespace AlmostIdempotent.N1

open scoped ComplexOrder

variable (E : Type*) [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

/-- Normalized positive complex functionals on the operator algebra (n1-holes, preamble). -/
abbrev State := {ρ : B →ₚ[ℂ] ℂ // ρ 1 = 1}

variable {E}

/-- Real part of a state evaluation, equal to its real value on hermitians (n1-holes, preamble). -/
noncomputable def expect (ρ : State E) (x : B) : ℝ := (ρ.val x).re

/-- State seminorm on all operators, including nonhermitian products (n1-holes ⟨1⟩3). -/
noncomputable def stateSeminorm (ρ : State E) (x : B) : ℝ :=
  Real.sqrt (expect ρ (star x * x))

/-- The state obtained by precomposition with a unital positive map (n1-weighted-kadison ⟨1⟩1). -/
noncomputable def pullState {Φ : B →ₗ[ℂ] B} (hp : IsPositiveMap Φ) (hu : Φ 1 = 1)
    (ρ : State E) : State E :=
  ⟨ρ.val.comp (PositiveLinearMap.mk₀ Φ hp), by change ρ.val (Φ 1) = 1; rw [hu, ρ.property]⟩

omit [FiniteDimensional ℂ E] in
/-- Real state evaluations are monotone in the Loewner order. -/
private theorem expect_mono (ρ : State E) : Monotone (expect ρ) :=
  fun _ _ h ↦ Complex.re_le_re (ρ.val.monotone h)

omit [FiniteDimensional ℂ E] in
/-- A normalized state takes the value `r` on the real scalar operator `r • 1`. -/
private theorem expect_algebraMap (ρ : State E) (r : ℝ) :
    expect ρ (algebraMap ℝ B r) = r := by
  rw [expect, Algebra.algebraMap_eq_smul_one, PositiveLinearMap.map_smul_of_tower, ρ.property,
    Complex.smul_re, Complex.one_re, smul_eq_mul, mul_one]

/-- Contractivity of a state on hermitians (n1-holes preamble). -/
theorem expect_abs_le (ρ : State E) {x : B} (hx : IsSelfAdjoint x) :
    |expect ρ x| ≤ ‖x‖ := by
  refine abs_le.mpr ⟨?_, ?_⟩
  · calc
      -‖x‖ = expect ρ (algebraMap ℝ B (-‖x‖)) := (expect_algebraMap ρ _).symm
      _ ≤ expect ρ x := expect_mono ρ (by
        simpa only [map_neg] using hx.neg_algebraMap_norm_le_self)
  · simpa only [expect_algebraMap] using expect_mono ρ hx.le_algebraMap_norm_self

/-- The normalized positive functional `a ↦ ⟪v, a v⟫` associated with a unit vector. -/
private noncomputable def vectorState (v : E) (hv : ‖v‖ = 1) : State E := by
  let f := (innerSL ℂ v).comp (ContinuousLinearMap.apply ℂ E v)
  refine ⟨PositiveLinearMap.mk₀ f.toLinearMap ?_, ?_⟩
  · intro a ha
    exact (ContinuousLinearMap.nonneg_iff_isPositive.mp ha).inner_nonneg_right v
  · change inner ℂ v v = 1
    simp [inner_self_eq_norm_sq_to_K, hv]

omit [FiniteDimensional ℂ E] in
/-- The expectation in a unit vector state is the Rayleigh quotient at that vector. -/
private theorem expect_vectorState (v : E) (hv : ‖v‖ = 1) (x : B) :
    expect (vectorState v hv) x = x.rayleighQuotient v := by
  change (inner ℂ v (x v)).re = _
  rw [ContinuousLinearMap.rayleighQuotient, ContinuousLinearMap.reApplyInnerSelf_apply, hv]
  simpa only [one_pow, div_one, RCLike.re_eq_complex_re] using inner_re_symm (𝕜 := ℂ) v (x v)

/-- Hermitian norm recovered by normalized positive functionals (n1-holes preamble). -/
theorem norm_le_of_states {x : B} (hx : IsSelfAdjoint x) {c : ℝ} (hc : 0 ≤ c)
    (h : ∀ ρ : State E, |expect ρ x| ≤ c) :
    ‖x‖ ≤ c := by
  rw [x.norm_eq_iSup_rayleighQuotient (ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp hx)]
  refine ciSup_le fun v ↦ ?_
  by_cases hv : v = 0
  · simpa only [hv, ContinuousLinearMap.rayleighQuotient_apply_zero, abs_zero] using hc
  · let t : ℂ := (‖v‖ : ℂ)⁻¹
    have ht : t ≠ 0 := by simp [t, hv]
    have hunit : ‖t • v‖ = 1 := by
      simp [t, norm_smul, hv]
    rw [← x.rayleigh_smul v ht, ← expect_vectorState (t • v) hunit x]
    exact h (vectorState (t • v) hunit)

/-- Triangle inequality for the state seminorm (n1-holes preamble). -/
theorem stateSeminorm_add_le (ρ : State E) (x y : B) :
    stateSeminorm ρ (x + y) ≤ stateSeminorm ρ x + stateSeminorm ρ y := by
  exact norm_add_le (ρ.val.toPreGNS x) (ρ.val.toPreGNS y)

/-- Domination by the operator norm (n1-holes ⟨2⟩2). -/
theorem stateSeminorm_le_norm (ρ : State E) (x : B) :
    stateSeminorm ρ x ≤ ‖x‖ := by
  refine Real.sqrt_le_iff.mpr ⟨norm_nonneg _, ?_⟩
  simpa only [expect_algebraMap] using expect_mono ρ (CStarAlgebra.star_mul_le_algebraMap_norm_sq x)

end AlmostIdempotent.N1
