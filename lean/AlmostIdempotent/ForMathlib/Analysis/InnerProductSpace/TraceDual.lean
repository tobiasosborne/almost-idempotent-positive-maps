/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.Trace
public import Mathlib.Analysis.InnerProductSpace.Positive
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional
public import Mathlib.LinearAlgebra.Dual.Lemmas

/-!
# Real trace duality on hermitian operators

## Implementation notes

Testing the trace functional on rank-one positive operators detects positivity and hence
injectivity. Equality of finite dimensions gives a density for every real functional.
-/

@[expose] public section

namespace ContinuousLinearMap

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)
local notation "S" => (selfAdjoint B)

/-- Unnormalized real trace of a complex endomorphism as a real-linear functional. -/
noncomputable def reTraceLinear : B →ₗ[ℝ] ℝ :=
  Complex.reLm.comp (((LinearMap.trace ℂ E).restrictScalars ℝ).comp (coeLM ℝ))

/-- The real trace pairing restricted to two hermitian arguments. -/
noncomputable def selfAdjointTracePairing : S →ₗ[ℝ] Module.Dual ℝ S where
  toFun a := {
    toFun := fun b ↦ reTraceLinear (a.val * b.val)
    map_add' := fun x y ↦ by simp [mul_add]
    map_smul' := fun t x ↦ by simp [Algebra.mul_smul_comm] }
  map_add' a b := by ext x; simp [add_mul]
  map_smul' t a := by ext x; simp [Algebra.smul_mul_assoc]

/-- Positivity of the representing operator follows by testing rank-one operators. -/
theorem nonneg_of_selfAdjointTracePairing_nonneg (a : S)
    (h : ∀ b : S, 0 ≤ b → 0 ≤ selfAdjointTracePairing a b) : 0 ≤ a.val := by
  refine nonneg_iff_isPositive.mpr (isPositive_def'.mpr ⟨a.property, fun x ↦ ?_⟩)
  let p := InnerProductSpace.rankOne ℂ x x
  have hp := InnerProductSpace.isPositive_rankOne_self (𝕜 := ℂ) x
  have hx := h ⟨p, hp.isSelfAdjoint⟩ (nonneg_iff_isPositive.mpr hp)
  change 0 ≤ (LinearMap.trace ℂ E ((a.val.comp p).toLinearMap)).re at hx
  rw [show a.val.comp p = InnerProductSpace.rankOne ℂ (a.val x) x from
    InnerProductSpace.comp_rankOne .., InnerProductSpace.trace_rankOne] at hx
  change 0 ≤ (inner ℂ (a.val x) x).re
  exact hx.trans_eq (inner_re_symm (𝕜 := ℂ) x (a.val x))

/-- Hermitian endomorphisms represent all real functionals on hermitian endomorphisms. -/
theorem selfAdjointTracePairing_surjective :
    Function.Surjective (selfAdjointTracePairing (E := E)) := by
  let : FiniteDimensional ℝ S := inferInstanceAs (FiniteDimensional ℝ (selfAdjoint.submodule ℝ B))
  apply (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
    Subspace.dual_finrank_eq.symm).mp
  apply (LinearMap.ker_eq_bot).mp
  rw [LinearMap.ker_eq_bot']
  intro a ha
  have hn := nonneg_of_selfAdjointTracePairing_nonneg a (fun b _ ↦ by simp [ha])
  have hm := nonneg_of_selfAdjointTracePairing_nonneg (-a) (fun b _ ↦ by simp [ha])
  exact Subtype.ext (le_antisymm (neg_nonneg.mp hm) hn)

end ContinuousLinearMap
