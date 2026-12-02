/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Albert.Cochain
public import Mathlib.Analysis.Convex.Topology
public import AlmostIdempotent.Resets.Averaging
import Mathlib.Analysis.Normed.Module.Convex
import Mathlib.Tactic.Module
import Mathlib.Tactic.LinearCombination
import Mathlib.Topology.Maps.Proper.Basic

/-!
# Constraints on the convex hull of a cochain orbit

## Implementation notes

The correction witnesses for a single orbit point need not be continuous
in the automorphism. The space of possible corrections is a compact ball
cut by the equation at the unit.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open Set Metric

/-- A pointwise linear test uniformly bounded on the orbit obeys the same bound on its hull. -/
theorem albertHull_test {S : Set AlbertCochain} {C : AlbertCochain}
    (hC : C ∈ closedConvexHull ℝ S) (f : AlbertCochain →ₗ[ℝ] Albert) {r : ℝ}
    (h : ∀ F ∈ S, ‖f F‖ ≤ r) : ‖f C‖ ≤ r := by
  let := albertFinite
  have hs : S ⊆ f ⁻¹' closedBall 0 r := by
    intro x hx
    exact mem_closedBall_zero_iff.mpr (h x hx)
  have hh := closedConvexHull_min hs ((convex_closedBall _ _).linear_preimage f)
    (isClosed_closedBall.preimage f.continuous_of_finiteDimensional) hC
  exact mem_closedBall_zero_iff.mp hh

/-- Coboundary witnesses and their uniform bounds persist on the closed convex hull. -/
theorem albertHull_correction (B : Product Albert) {S : Set AlbertCochain} {C : AlbertCochain}
    (hC : C ∈ closedConvexHull ℝ S) {t r : ℝ} (ht : 0 ≤ t)
    (h : ∀ F ∈ S, ∃ T : Albert →ₗ[ℝ] Albert, T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ t * ‖x‖) ∧
      ∀ x y, ‖B x y + coboundary T x y - F x y‖ ≤ r * ‖x‖ * ‖y‖) :
    ∃ T : Albert →ₗ[ℝ] Albert, T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ t * ‖x‖) ∧
      ∀ x y, ‖B x y + coboundary T x y - C x y‖ ≤ r * ‖x‖ * ‖y‖ := by
  let := albertFinite
  let K := closedBall (0 : Albert →L[ℝ] Albert) t ∩ {T | T 1 = 0}
  have hK : IsCompact K := (isCompact_closedBall _ _).inter_right
    (isClosed_eq (by fun_prop) continuous_const)
  let : CompactSpace K := isCompact_iff_compactSpace.mp hK
  let P (p : AlbertCochain × K) := ∀ x y, ‖B x y + coboundary p.2.val.toLinearMap x y - p.1 x y‖ ≤
    r * ‖x‖ * ‖y‖
  let L : Set AlbertCochain := Prod.fst '' {p | P p}
  have hL : IsClosed L := by
    apply isClosedMap_fst_of_compactSpace
    simp only [P, Set.ofPred_forall]
    apply isClosed_iInter fun x ↦ isClosed_iInter fun y ↦ ?_
    unfold coboundary
    change IsClosed {p : AlbertCochain × K | ‖B x y + (p.2.val (x * y) -
      albertProduct (p.2.val x) y - albertProduct x (p.2.val y)) - p.1 x y‖ ≤ _}
    exact isClosed_le (by fun_prop) continuous_const
  have conv : Convex ℝ L := by
    rintro _ ⟨⟨F, U⟩, hF, rfl⟩ _ ⟨⟨G, V⟩, hG, rfl⟩ a d ha hd had
    have mem : a • U.val + d • V.val ∈ K := ⟨convex_closedBall _ _ U.prop.1 V.prop.1 ha hd had,
      by
        change a • U.val 1 + d • V.val 1 = 0
        rw [show U.val 1 = 0 from U.prop.2, show V.val 1 = 0 from V.prop.2, smul_zero,
          smul_zero, add_zero]⟩
    refine ⟨(a • F + d • G, ⟨_, mem⟩), fun x y ↦ ?_, rfl⟩
    let loss (T : Albert →L[ℝ] Albert) (H : AlbertCochain) :=
      B x y + coboundary T.toLinearMap x y - H x y
    have eq : loss (a • U.val + d • V.val) (a • F + d • G) =
        a • loss U.val F + d • loss V.val G := by
      unfold loss coboundary
      simp only [ContinuousLinearMap.coe_coe, add_apply,
        smul_apply, add_mul, mul_add, smul_mul_assoc, mul_smul_comm]
      have hB : a • B x y + d • B x y = B x y := by rw [← add_smul, had, one_smul]
      linear_combination (norm := module) -hB
    change ‖loss _ _‖ ≤ _
    rw [eq]
    calc
      _ ≤ ‖a • loss U.val F‖ + ‖d • loss V.val G‖ := norm_add_le _ _
      _ ≤ a * (r * ‖x‖ * ‖y‖) + d * (r * ‖x‖ * ‖y‖) := by
        simp only [albertNorm_smul, Real.norm_of_nonneg ha, Real.norm_of_nonneg hd]
        exact add_le_add (mul_le_mul_of_nonneg_left (hF x y) ha)
          (mul_le_mul_of_nonneg_left (hG x y) hd)
      _ = _ := by rw [← add_mul, had, one_mul]
  have sub : S ⊆ L := by
    intro F hF
    obtain ⟨T, he, hb, hr⟩ := h F hF
    let U := LinearMap.toContinuousLinearMap T
    have hu : U ∈ K := ⟨by simpa using U.opNorm_le_bound ht hb, he⟩
    exact ⟨(F, ⟨U, hu⟩), hr, rfl⟩
  obtain ⟨⟨F, U⟩, hU, rfl⟩ := closedConvexHull_min sub conv hL hC
  have hn : ‖U.val‖ ≤ t := by simpa [mem_closedBall] using U.prop.1
  exact ⟨U.val.toLinearMap, U.prop.2, fun x ↦ (U.val.le_opNorm _).trans
    (mul_le_mul_of_nonneg_right hn (norm_nonneg x)), hU⟩

end AlmostIdempotent.N2
