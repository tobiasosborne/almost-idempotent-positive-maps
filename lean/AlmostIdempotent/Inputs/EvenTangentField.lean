/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Topology.EvenBoundary
public import Mathlib.Analysis.InnerProductSpace.Basic
public import Mathlib.Analysis.Normed.Module.FiniteDimension
public import Mathlib.Analysis.Normed.Module.Normalize
public import Mathlib.Topology.MetricSpace.Pseudo.Defs

/-!
# Even tangent fields on spheres vanish

A continuous tangent field `F` on the unit sphere of a nonzero finite-dimensional real inner
product space which is *even* (`F (-v) = F v`) has a zero. This is the topological input of
node `t2-idempotent`, step ⟨2⟩2. The proof uses a mod-two index on a cubical grid.

## Implementation notes

Use a linear coordinate system to parametrize the cube. Interpolate between the radial
vector near the origin and the tangent field on the boundary. Orthogonality ensures that
the origin would be the only zero if the tangent field never vanished.
-/

@[expose] public section

open NormedSpace Filter Metric
open scoped Topology

namespace AlmostIdempotent.Inputs

/-- **Even tangent fields vanish.** -/
theorem exists_eq_zero_of_even_tangent {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] (hV : 0 < Module.finrank ℝ V)
    (F : V → V) (hF : ContinuousOn F (Metric.sphere 0 1))
    (heven : ∀ v ∈ Metric.sphere (0 : V) 1, F (-v) = F v)
    (htan : ∀ v ∈ Metric.sphere (0 : V) 1, inner ℝ (F v) v = 0) :
    ∃ v ∈ Metric.sphere (0 : V) 1, F v = 0 := by
  classical
  by_contra! hno
  let ι := Fin (Module.finrank ℝ V)
  let : Nonempty ι := ⟨⟨0, hV⟩⟩
  let e : V ≃L[ℝ] (ι → ℝ) := (Module.finBasis ℝ V).equivFun.toContinuousLinearEquiv
  let w (x : ι → ℝ) := normalize (e.symm x)
  have hw {x : ι → ℝ} (hx : x ≠ 0) : w x ∈ sphere (0 : V) 1 := by
    simpa [w, mem_sphere_zero_iff_norm] using norm_normalize (show e.symm x ≠ 0 by simpa)
  let a (x : ι → ℝ) := min 1 (2 * (1 - ‖x‖))
  let b (x : ι → ℝ) := max 0 (‖x‖ - 1 / 2)
  let G (x : ι → ℝ) := e (a x • e.symm x + b x • F (w x))
  have hc (x : ι → ℝ) (hx : x ≠ 0) : ContinuousAt G x := by
    have hu : e.symm x ≠ 0 := by simpa
    have hwc : ContinuousAt w x := by
      exact (e.symm.continuous.continuousAt.norm.inv₀ (norm_ne_zero_iff.mpr hu)).smul
        e.symm.continuous.continuousAt
    have hfw : ContinuousAt (fun y ↦ F (w y)) x :=
      Filter.Tendsto.comp (hF _ (hw hx)) (tendsto_nhdsWithin_iff.mpr
        ⟨hwc, Filter.mem_of_superset (isOpen_ne.mem_nhds hx) fun _ hy ↦ hw hy⟩)
    apply e.continuous.continuousAt.comp
    exact ((show ContinuousAt a x by dsimp [a]; fun_prop).smul e.symm.continuous.continuousAt).add
      ((show ContinuousAt b x by dsimp [b]; fun_prop).smul hfw)
  have hid : G =ᶠ[𝓝 0] id := by
    have hb : ∀ᶠ x : ι → ℝ in 𝓝 0, ‖x‖ < 1 / 2 :=
      continuous_norm.continuousAt.eventually_lt continuousAt_const (by simp)
    filter_upwards [hb] with x hx
    have ha : a x = 1 := min_eq_left (by linarith)
    have hbx : b x = 0 := max_eq_left (sub_nonpos.mpr hx.le)
    simp [G, ha, hbx]
  have he (x : ι → ℝ) (hx : ‖x‖ = 1) : G x = G (-x) := by
    have hn : x ≠ 0 := by rintro rfl; simp at hx
    have hneg : w (-x) = -w x := by simp [w]
    simp [G, a, b, hx, hneg, heven _ (hw hn)]
  obtain ⟨x, hx, hball, hzero⟩ := CubicalParity.exists_ne_zero_of_even_boundary G hc hid he
  have hz : a x • e.symm x + b x • F (w x) = 0 := e.injective (by simpa [G] using hzero)
  have ht : inner ℝ (F (w x)) (e.symm x) = 0 := by
    calc
      _ = inner ℝ (F (w x)) (‖e.symm x‖ • w x) := by rw [show ‖e.symm x‖ • w x = _ from
        norm_smul_normalize (e.symm x)]
      _ = 0 := by rw [real_inner_smul_right, htan _ (hw hx), mul_zero]
  have hi := congrArg (fun z ↦ inner ℝ z (e.symm x)) hz
  simp only [inner_add_left, real_inner_smul_left, real_inner_self_eq_norm_sq, ht, mul_zero,
    add_zero, inner_zero_left] at hi
  have hu : e.symm x ≠ 0 := by simpa
  have ha : a x = 0 := (mul_eq_zero.mp hi).resolve_right (pow_ne_zero _ (norm_ne_zero_iff.mpr hu))
  have hnorm : ‖x‖ = 1 := by
    dsimp [a] at ha
    rcases min_choice (1 : ℝ) (2 * (1 - ‖x‖)) with h | h <;> linarith
  have hb : b x ≠ 0 := by norm_num [b, hnorm]
  rw [ha, zero_smul, zero_add] at hz
  exact hno _ (hw hx) ((smul_eq_zero.mp hz).resolve_left hb)

end AlmostIdempotent.Inputs
