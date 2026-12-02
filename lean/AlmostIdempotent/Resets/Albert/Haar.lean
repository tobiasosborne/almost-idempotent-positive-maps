/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Albert.Cochain
public import AlmostIdempotent.ForMathlib.Analysis.Convex.Barycentre
import Mathlib.Topology.Algebra.Group.Units
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap

/-!
# Haar averaging on Albert cochains

## Implementation notes

The group is the units of the compact endomorphism monoid with its subspace
topology. The normalized Haar average belongs to the closed convex hull of
the orbit, so witnesses for coboundaries need no measurable selection.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open MeasureTheory Set ContinuousLinearMap

/-- Isometric multiplicative endomorphisms form a compact submonoid. -/
private def autMonoid : Submonoid (Albert →L[ℝ] Albert) where
  carrier := albertAutSet
  one_mem' := ⟨fun _ ↦ rfl, fun _ _ ↦ rfl⟩
  mul_mem' {F G} hF hG := ⟨fun x ↦ (hF.1 (G x)).trans (hG.1 x), fun x y ↦
    (congrArg F (hG.2 x y)).trans (hF.2 _ _)⟩

/-- Evaluation at two fixed inputs is continuous linear in a cochain. -/
private noncomputable def cochainApply (x y : Albert) : AlbertCochain →L[ℝ] Albert :=
  (ContinuousLinearMap.apply ℝ Albert y).comp
    (ContinuousLinearMap.apply ℝ (Albert →L[ℝ] Albert) x)

/-- The closed convex hull of an Albert cochain orbit contains an invariant cochain. -/
theorem albertHaar (B : AlbertCochain) :
    ∃ C : AlbertCochain,
      C ∈ closedConvexHull ℝ {F | ∃ g : Albert ≃ₗ[ℝ] Albert, (∀ a b, g (a * b) = g a * g b) ∧
        ∀ x y, F (g x) (g y) = g (B x y)} ∧
      ∀ (g : Albert ≃ₗ[ℝ] Albert), (∀ a b, g (a * b) = g a * g b) →
        ∀ x y, C (g x) (g y) = g (C x y) := by
  let := albertFinite
  let G := ↥autMonoid.units
  let : CompactSpace G :=
    isCompact_iff_compactSpace.mp (autMonoid.units_isCompact albertAutSet_compact)
  let : MeasurableSpace G := borel G
  let : BorelSpace G := ⟨rfl⟩
  let K : TopologicalSpace.PositiveCompacts G := ⟨⟨univ, isCompact_univ⟩, by simp⟩
  let μ := Measure.haarMeasure K
  let : IsProbabilityMeasure μ := ⟨Measure.haarMeasure_self (K₀ := K)⟩
  let A (g : G) : Albert →L[ℝ] Albert := g.val.val
  let orbit (g : G) := albertConjugate (A g) (A g⁻¹) B
  have act (g : G) (x y : Albert) : orbit g x y = A g (B (A g⁻¹ x) (A g⁻¹ y)) := rfl
  have Amul (g h : G) (x : Albert) : A (g * h) x = A g (A h x) := rfl
  have Ainv (g : G) (x : Albert) : A g⁻¹ (A g x) = x := by rw [← Amul, inv_mul_cancel]; rfl
  have contA : Continuous A := Units.continuous_val.comp continuous_subtype_val
  let flipAlg : AlbertCochain →ₗ[ℝ] AlbertCochain :=
    { toFun := ContinuousLinearMap.flip, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  have flip_cont : Continuous (fun F : AlbertCochain ↦ F.flip) :=
    flipAlg.continuous_of_finiteDimensional
  have comp_cont := (compL ℝ Albert Albert Albert).continuous
  have contO : Continuous orbit := by
    unfold orbit albertConjugate bilinearComp
    fun_prop
  obtain ⟨C, hC, observables⟩ := Continuous.exists_barycentre (E := AlbertCochain)
    (F := Albert) μ (f := orbit) contO
  have eval (x y : Albert) : C x y = ∫ g, orbit g x y ∂μ := observables (cochainApply x y)
  refine ⟨C, (closedConvexHull ℝ).monotone ?_ hC, ?_⟩
  · rintro _ ⟨g, rfl⟩
    let e := (ContinuousLinearEquiv.ofUnit g.val).toLinearEquiv
    refine ⟨e, g.property.1.2, fun x y ↦ ?_⟩
    change orbit g (A g x) (A g y) = _
    rw [act, Ainv, Ainv]
    rfl
  · intro e he x y
    have hei (u v : Albert) : e.symm (u * v) = e.symm u * e.symm v := by
      apply e.injective
      simp [he]
    let g : G := ⟨e.toContinuousLinearEquiv.toUnit,
      ⟨⟨albertAut_norm e he, he⟩, ⟨albertAut_norm e.symm hei, hei⟩⟩⟩
    change C (A g x) (A g y) = A g (C x y)
    rw [eval, eval, ← (A g).integral_comp_comm]
    · rw [← integral_mul_left_eq_self (fun h ↦ orbit h (A g x) (A g y)) g]
      apply integral_congr_ae
      filter_upwards with h
      simp only [act, mul_inv_rev, Amul, Ainv]
    · have hcont : Continuous fun h ↦ orbit h x y := (cochainApply x y).continuous.comp contO
      exact hcont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

end AlmostIdempotent.N2
