/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Assembly

/-!
# N2 from the effective stages

This module is independent of the headline declarations.
-/

@[expose] public section

namespace AlmostIdempotent

open N2

/-- Effective structure theorem (t2-effective QED). -/
theorem n2_main {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    (m : A →ₗ[ℝ] A →ₗ[ℝ] A) (e : A) {ε : ℝ} (hε₀ : 0 ≤ ε) (hε : ε ≤ n2Threshold)
    (hA : IsNormApproxJB ε m e) :
    ∃ (s : ModelSpec) (v : JBModel s ≃ₗ[ℝ] A),
      IsApproxIncl (resetConstB * ε) (fun x y : JBModel s ↦ x * y) (1 : JBModel s)
        (fun x y ↦ m x y) e v.toLinearMap := by
  obtain ⟨hεu, hh, hδ₀, hδ⟩ := finalTests hε₀ hε
  let := hA.finiteDimensional
  obtain ⟨_, hu, hn⟩ := normalizeUnit hA hεu
  obtain ⟨r, d, hr, hm⟩ := maximalDiagonal (normalizeDefect hA hεu) hu hn hh
    (mul_le_mul_of_nonneg_left hε (by norm_num [workFactor]))
  obtain ⟨s, root⟩ := assembleComponents d hm hr
  obtain ⟨v, hv⟩ := restoreOriginal hA hεu s (rootReset d hr s root)
  obtain ⟨w, hw, _⟩ := bijectiveReset hA s v hv hδ hδ₀
  exact ⟨s, w, hw⟩

/-- Exact defect zero: every finite-dimensional norm-only `0`-JB-algebra is isometrically
isomorphic to a model (HOS Def. 3.1.4 and §2.9; t2-effective preamble). Proved as the case
`ε = 0` of `n2_main`, not from the classification theorem. -/
theorem N2.exactClassification {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    (m : Product A) (e : A) (ha : IsNormApproxJB 0 m e) :
    ∃ s : ModelSpec, Models (JBModel s) 0 m e := by
  obtain ⟨s, v, hv⟩ := n2_main m e le_rfl (by unfold n2Threshold; positivity) ha
  exact ⟨s, v, by simpa using hv⟩

end AlmostIdempotent
