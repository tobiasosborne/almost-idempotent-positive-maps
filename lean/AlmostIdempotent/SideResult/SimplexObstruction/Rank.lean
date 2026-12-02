/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexConstruction

/-!
# Rank stability for a projection near the simplex channel

## Implementation notes

The explicit rank-`n` projection and the competing positive projection restrict to injections
on each other's hermitian ranges. This argument uses only their distance on hermitians.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- Close projections restrict to injections from each fixed space to the other. -/
private theorem finrank_eq_of_close {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [FiniteDimensional ℝ V] (S : Submodule ℝ V) (Q : V →ₗ[ℝ] V) (R : V →ₗ[ℝ] S)
    (hQ : ∀ x, Q (Q x) = Q x) (hR : ∀ x : S, (R x).val = x.val)
    {c : ℝ} (hc : c < 1) (close : ∀ x, ‖Q x - (R x).val‖ ≤ c * ‖x‖) :
    Module.finrank ℝ S = Module.finrank ℝ (LinearMap.range Q) := by
  have vanish (x : V) (hx : ‖x‖ ≤ c * ‖x‖) : x = 0 := by
    by_contra hne
    exact (not_lt_of_ge hx) (by simpa using mul_lt_mul_of_pos_right hc (norm_pos_iff.mpr hne))
  let F := R.comp (LinearMap.range Q).subtype
  let G := Q.rangeRestrict.comp S.subtype
  have hF : Function.Injective F := by
    apply (injective_iff_map_eq_zero _).2
    rintro ⟨x, y, rfl⟩ hx
    apply Subtype.ext
    apply vanish
    have hz : (R (Q y)).val = 0 := congrArg Subtype.val hx
    simpa only [hQ, hz, sub_zero] using close (Q y)
  have hG : Function.Injective G := by
    apply (injective_iff_map_eq_zero _).2
    intro x hx
    apply Subtype.ext
    apply vanish
    have hz : Q x = 0 := congrArg Subtype.val hx
    simpa only [hz, hR, zero_sub, norm_neg] using close x
  exact le_antisymm (LinearMap.finrank_le_finrank_of_injective hG)
    (LinearMap.finrank_le_finrank_of_injective hF)

/-- Rank stability under a perturbation of norm < 1, `s-simplex` ⟨1⟩3. -/
theorem simplexRank {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n) {P : Mat (n - 1) →ₗ[ℂ] Mat (n - 1)}
    (h : Inputs.Projection P) {t : ℝ} (ht : t < simplexGap) (hc : Near t (fun X ↦ p.A (p.B X)) P) :
    Module.finrank ℝ (fixed P) = n := by
  obtain ⟨Q, hQ, hdim, he⟩ := simplexProjection hn p
  have : FiniteDimensional ℝ (Herm (n - 1)) :=
    inferInstanceAs (FiniteDimensional ℝ (selfAdjoint.submodule ℝ (Mat (n - 1))))
  let R := fixedProjection h
  have hn' : 256 ≤ (n : ℝ) := by exact_mod_cast hn
  have hc' : 2 / ((n : ℝ) - 2) + t < 1 := by
    have := (div_le_iff₀ (by linarith : 0 < (n : ℝ) - 2)).mpr
      (show 2 ≤ 1 / 64 * ((n : ℝ) - 2) by linarith)
    unfold simplexGap at ht
    linarith
  have close (x : Herm (n - 1)) :
      ‖Q x - (R x).val‖ ≤ (2 / ((n : ℝ) - 2) + t) * ‖x‖ := by
    change ‖(Q x : Mat _) - P x‖ ≤ _
    rw [add_mul]
    exact (norm_sub_le_norm_sub_add_norm_sub _ (p.A (p.B x)) _).trans
      (add_le_add (he x) (hc x))
  exact (finrank_eq_of_close (fixed P) Q R hQ (fun x ↦ Subtype.ext x.property) hc' close).trans hdim

end AlmostIdempotent.SideResult
