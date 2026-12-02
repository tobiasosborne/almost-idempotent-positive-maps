/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.PiL2
public import Mathlib.Topology.Semicontinuity.Basic
public import Mathlib.Analysis.Normed.Module.Convex

/-!
# A common fixed point for linear isometries of a compact convex set

## Implementation notes

Choose Euclidean coordinates and minimize the supremum of the squared Euclidean norm
over each orbit. Uniform equivalence of the two norms makes the minimum unique by the
parallelogram identity. No topological group structure is required on the acting maps.
-/

@[expose] public section

open Set

namespace Convex

/-- A nonempty compact convex set in a finite-dimensional real normed space, preserved
by a semigroup of linear isometries, contains a common fixed point. -/
theorem exists_fixed_linear_isometries {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [FiniteDimensional ℝ V] {s : Set V} (hs : Convex ℝ s) (hc : IsCompact s) (hne : s.Nonempty)
    {G : Set (V →L[ℝ] V)} (hneG : G.Nonempty)
    (hcomp : ∀ g ∈ G, ∀ h ∈ G, g.comp h ∈ G) (hg : ∀ g ∈ G, ∀ x, ‖g x‖ = ‖x‖)
    (hpres : ∀ g ∈ G, MapsTo g s s) : ∃ x ∈ s, ∀ g ∈ G, g x = x := by
  let e : V ≃L[ℝ] EuclideanSpace ℝ (Fin (Module.finrank ℝ V)) :=
    (LinearEquiv.ofFinrankEq _ _ (by simp)).toContinuousLinearEquiv
  have : Nonempty G := hneG.to_subtype
  let f := fun x : V ↦ ⨆ g : G, ‖e (g.val x)‖ ^ 2
  have hb (x : V) : BddAbove (range fun g : G ↦ ‖e (g.val x)‖ ^ 2) := by
    refine ⟨(‖e.toContinuousLinearMap‖ * ‖x‖) ^ 2, ?_⟩
    rintro _ ⟨g, rfl⟩
    exact pow_le_pow_left₀ (norm_nonneg _) (by
      rw [← hg _ g.prop x]
      exact e.toContinuousLinearMap.le_opNorm (g.val x)) 2
  have hsc : LowerSemicontinuous f := lowerSemicontinuous_ciSup hb fun g ↦
    (((e.continuous.comp g.val.continuous).norm).pow 2).lowerSemicontinuous
  obtain ⟨x, hx, hmin⟩ := (hsc.lowerSemicontinuousOn s).exists_isMinOn hne hc
  refine ⟨x, hx, fun g hG ↦ ?_⟩
  let y := g x
  have hy : y ∈ s := hpres g hG hx
  have hfy : f y ≤ f x := by
    apply ciSup_le
    intro k
    exact le_ciSup (hb x) (⟨k.val.comp g, hcomp _ k.prop _ hG⟩ : G)
  by_contra hne'
  let d := ‖x - y‖ / (‖e.symm.toContinuousLinearMap‖ + 1)
  have hepos : 0 < ‖e.symm.toContinuousLinearMap‖ + 1 := by positivity
  have hd : 0 < d := div_pos (norm_pos_iff.mpr (sub_ne_zero.mpr (Ne.symm hne'))) hepos
  have hd' (k : G) : d ≤ ‖e (k.val x) - e (k.val y)‖ := by
    rw [← map_sub, ← map_sub]
    apply (div_le_iff₀ hepos).mpr
    have hh := e.symm.toContinuousLinearMap.le_opNorm (e (k.val (x - y)))
    change ‖e.symm (e (k.val (x - y)))‖ ≤ _ at hh
    rw [e.symm_apply_apply, hg _ k.prop] at hh
    nlinarith [norm_nonneg (e (k.val (x - y)))]
  let z := (2⁻¹ : ℝ) • (x + y)
  have hz : z ∈ s := by
    simpa only [z, smul_add] using hs hx hy (a := (2⁻¹ : ℝ)) (b := 2⁻¹)
      (by norm_num) (by norm_num) (by norm_num)
  have hgap : f z ≤ f x - d ^ 2 / 4 := by
    apply ciSup_le
    intro k
    have hh := parallelogram_law_with_norm ℝ (e (k.val x)) (e (k.val y))
    have h₁ := le_ciSup (hb x) k
    have h₂ := (le_ciSup (hb y) k).trans hfy
    have h₃ := pow_le_pow_left₀ hd.le (hd' k) 2
    change ‖e (k.val ((2⁻¹ : ℝ) • (x + y)))‖ ^ 2 ≤ _
    rw [map_smul, map_smul, map_add, map_add, norm_smul]
    rw [show ‖(2⁻¹ : ℝ)‖ = 2⁻¹ by norm_num]
    nlinarith
  have hh : f x ≤ f z := (isMinOn_iff.mp hmin) z hz
  linarith [sq_pos_of_pos hd]

/-- Bounds for affine evaluations extend from any set to its closed convex hull. -/
theorem norm_sub_le_on_closedHull {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [FiniteDimensional ℝ V] [NormedAddCommGroup W] [NormedSpace ℝ W]
    {s : Set V} (L : V →ₗ[ℝ] W) (w : W) {r : ℝ} (h : ∀ x ∈ s, ‖L x - w‖ ≤ r)
    {x : V} (hx : x ∈ closure (convexHull ℝ s)) : ‖L x - w‖ ≤ r := by
  let t := L ⁻¹' Metric.closedBall w r
  have hc : Convex ℝ t := (convex_closedBall w r).linear_preimage L
  have hcl : IsClosed t := Metric.isClosed_closedBall.preimage L.continuous_of_finiteDimensional
  have hh := closure_minimal (convexHull_min (fun z hz ↦ show z ∈ t from
    Metric.mem_closedBall.mpr (by simpa only [dist_eq_norm] using h z hz)) hc) hcl hx
  exact (dist_eq_norm (L x) w) ▸ Metric.mem_closedBall.mp hh

/-- A fixed point of the projected orbit can be lifted to a point of the closed
convex hull of any bounded family of witnesses over that orbit. -/
theorem exists_fixed_in_lifted_closedHull {V W I : Type*}
    [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]
    [NormedAddCommGroup W] [NormedSpace ℝ W] [FiniteDimensional ℝ W] [Nonempty I]
    (A : I → V →L[ℝ] V) (u : I → V) (v : I → W) {b c : ℝ}
    (hu : ∀ i, ‖u i‖ ≤ b) (hv : ∀ i, ‖v i‖ ≤ c) (hiso : ∀ i x, ‖A i x‖ = ‖x‖)
    (hcomp : ∀ i j, ∃ k, (A i).comp (A j) = A k)
    (horbit : ∀ i j, ∃ k, A i (u j) = u k) :
    ∃ z ∈ closure (convexHull ℝ (range fun i ↦ (u i, v i))), ∀ i, A i z.1 = z.1 := by
  let s := closure (convexHull ℝ (range u))
  let t := closure (convexHull ℝ (range fun i ↦ (u i, v i)))
  have ht : IsCompact t := by
    apply Metric.isCompact_of_isClosed_isBounded isClosed_closure
    apply Bornology.IsBounded.closure
    apply isBounded_convexHull.mpr
    apply (Metric.isBounded_closedBall (x := 0) (r := max b c)).subset
    rintro _ ⟨i, rfl⟩
    simpa [Metric.mem_closedBall, dist_eq_norm, Prod.norm_def] using max_le_max (hu i) (hv i)
  have hc : Convex ℝ s := (convex_convexHull ℝ _).closure
  have hproj : s ⊆ Prod.fst '' t := by
    apply closure_minimal _ (ht.image continuous_fst).isClosed
    apply convexHull_min _ (show Convex ℝ (Prod.fst '' t) from
      (convex_convexHull ℝ _).closure.linear_image (LinearMap.fst ℝ V W))
    rintro _ ⟨i, rfl⟩
    exact ⟨_, subset_closure (subset_convexHull ℝ _ (mem_range_self i)), rfl⟩
  have hcs : IsCompact s := (ht.image continuous_fst).of_isClosed_subset isClosed_closure hproj
  have hne : s.Nonempty := (range_nonempty u).mono ((subset_convexHull ℝ _).trans subset_closure)
  obtain ⟨x, hx, hfix⟩ := hc.exists_fixed_linear_isometries hcs hne (range_nonempty A)
    (fun _ ⟨i, hi⟩ _ ⟨j, hj⟩ ↦ by
      subst_vars
      obtain ⟨k, hk⟩ := hcomp i j
      exact ⟨k, hk.symm⟩)
    (fun _ ⟨i, hi⟩ ↦ hi ▸ hiso i) (by
      rintro _ ⟨i, rfl⟩
      apply Set.MapsTo.closure _ (A i).continuous
      apply Set.mapsTo_iff_image_subset.mpr
      rw [show A i '' convexHull ℝ (range u) = _ from (A i).toLinearMap.image_convexHull _]
      apply convexHull_mono
      rintro _ ⟨_, ⟨j, rfl⟩, rfl⟩
      obtain ⟨k, hk⟩ := horbit i j
      exact ⟨k, hk.symm⟩)
  obtain ⟨z, hz, rfl⟩ := hproj hx
  exact ⟨z, hz, fun i ↦ hfix _ (mem_range_self i)⟩

end Convex
