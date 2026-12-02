/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.JordanRequirements
public import AlmostIdempotent.Jordan.Models.Instances
public import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# Compact Albert automorphism orbits

## Implementation notes

The square-cone definition of the norm makes its invariance algebraic.
Representing the group by endomorphisms puts it in a finite-dimensional closed ball.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Real homogeneity, using the norm from the normed-space instance. -/
theorem albertNorm_smul (t : ℝ) (x : Albert) : ‖t • x‖ = ‖t‖ * ‖x‖ :=
  @norm_smul ℝ Albert _ _ _ (NormedSpace.toNormSMulClass (𝕜 := ℝ) (E := Albert)) t x

/-- An Albert automorphism preserves the unit by surjectivity. -/
theorem albertAut_one (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y) :
    g 1 = 1 := by
  obtain ⟨x, hx⟩ := g.surjective 1
  simpa only [one_mul, hx, mul_one] using (hg 1 x).symm

/-- Automorphisms preserve the order-unit norm because they preserve squares in both directions. -/
theorem albertAut_norm (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y)
    (x : Albert) : ‖g x‖ = ‖x‖ := by
  have hs (y : Albert) : (∃ z, g y = z * z) ↔ ∃ z, y = z * z := by
    constructor
    · rintro ⟨z, hz⟩
      obtain ⟨w, rfl⟩ := g.surjective z
      exact ⟨w, g.injective (hz.trans (hg w w).symm)⟩
    · rintro ⟨z, rfl⟩
      exact ⟨g z, hg z z⟩
  change jordanNorm (g x) = jordanNorm x
  unfold jordanNorm
  congr 1
  ext t
  simp only [Set.mem_ofPred_eq]
  have h (r : ℝ) : g (r • (1 : Albert)) = r • (1 : Albert) := by
    rw [map_smul, albertAut_one g hg]
  rw [← h t, ← map_sub, ← map_add, hs, hs, h]

/-- The canonical contractive continuous product. -/
noncomputable def albertProduct : Albert →L[ℝ] Albert →L[ℝ] Albert :=
  (LinearMap.mul ℝ Albert).mkContinuous₂ 1
    (fun a b ↦ by simpa using (HermMat.unitalJBLaws (𝕜 := Octonion) (n := 3)).norm_mul_le a b)

/-- Evaluation of the bundled continuous product. -/
@[simp] theorem albertProduct_apply (a b : Albert) : albertProduct a b = a * b := rfl

/-- Endomorphisms representing automorphisms, in the operator norm topology. -/
def albertAutSet : Set (Albert →L[ℝ] Albert) :=
  {T | ∀ a, ‖T a‖ = ‖a‖} ∩ {T | ∀ a b, T (a * b) = T a * T b}

/-- The simultaneous isometry and product constraints are closed. -/
private theorem albertAutSet_closed : IsClosed albertAutSet := by
  unfold albertAutSet
  apply IsClosed.inter
  · rw [Set.ofPred_forall]
    exact isClosed_iInter fun a ↦ isClosed_eq (by fun_prop) continuous_const
  · simp only [Set.ofPred_forall]
    apply isClosed_iInter fun a ↦ isClosed_iInter fun b ↦ ?_
    change IsClosed {T : Albert →L[ℝ] Albert | T (a * b) = albertProduct (T a) (T b)}
    exact isClosed_eq (by fun_prop) (by fun_prop)

/-- Norm preservation puts every member of the closed group in the compact unit ball. -/
theorem albertAutSet_compact : IsCompact albertAutSet := by
  let := albertFinite
  apply (isCompact_closedBall (0 : Albert →L[ℝ] Albert) 1).of_isClosed_subset albertAutSet_closed
  intro T hT
  simpa using T.opNorm_le_bound zero_le_one fun a ↦ (hT.1 a).le.trans (one_mul _).symm.le

/-- Every linear functional attains its maximum on each automorphism orbit. -/
theorem albertAut_max (f : Albert →ₗ[ℝ] ℝ) (x : Albert) :
    ∃ g : Albert ≃ₗ[ℝ] Albert, (∀ a b, g (a * b) = g a * g b) ∧
      ∀ (h : Albert ≃ₗ[ℝ] Albert), (∀ a b, h (a * b) = h a * h b) → f (h x) ≤ f (g x) := by
  let := albertFinite
  have hid : ContinuousLinearMap.id ℝ Albert ∈ albertAutSet := ⟨fun _ ↦ rfl, fun _ _ ↦ rfl⟩
  have hc : Continuous (fun U : Albert →L[ℝ] Albert ↦ f (U x)) :=
    f.continuous_of_finiteDimensional.comp (by fun_prop)
  obtain ⟨T, hT, hmax⟩ := albertAutSet_compact.exists_isMaxOn ⟨_, hid⟩ hc.continuousOn
  have hinj := (AddMonoidHomClass.isometry_of_norm T hT.1).injective
  let g := LinearEquiv.ofBijective T.toLinearMap ⟨hinj, T.toLinearMap.surjective_of_injective hinj⟩
  refine ⟨g, hT.2, fun h hh ↦ ?_⟩
  exact isMaxOn_iff.mp hmax (LinearMap.toContinuousLinearMap h.toLinearMap)
    ⟨albertAut_norm h hh, hh⟩

end AlmostIdempotent.N2
