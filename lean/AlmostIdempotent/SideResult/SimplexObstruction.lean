/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexObstruction.Associator
public import AlmostIdempotent.SideResult.SimplexObstruction.Rank

/-!
# Associator obstruction for the simplex channel

## Implementation notes
Associators use the ordinary operator Jordan product only after faithful compression.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped CStarAlgebra

/-- Compare n independent coordinates with a corner of dimension ≤ n−1, QED. -/
theorem simplexSeparated {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n)
    {P : Mat (n - 1) →ₗ[ℂ] Mat (n - 1)} (h : Inputs.Projection P)
    (Ψ : Mat (n - 1) →CP Mat (n - 1)) (hΨ : ∀ X, Ψ X = p.A (p.B X)) :
    Separated simplexGap Ψ P := by
  by_contra hsep
  have hn₀ : 0 < n - 1 := by omega
  obtain ⟨t, _, ht, hnear⟩ := near_of_not_separated hn₀ Ψ.toLinearMap P hsep
  have hc : Near t (fun X ↦ p.A (p.B X)) P := by
    intro X
    change ‖p.A (p.B X) - P X‖ ≤ t * ‖X‖
    rw [← hΨ]
    exact hnear X
  obtain ⟨d, _, hd, ⟨C⟩⟩ := cornerExists hn₀ h
  have hr := C.equiv.finrank_eq.symm.trans (simplexRank hn p h ht hc)
  have hc' : ∀ a b : C.image, Commute (a.val : Mat d) (b.val : Mat d) := by
    intro a b
    by_contra hnc
    obtain ⟨u, z, hu, hz, he⟩ := assocWitness C.image C.one_mem C.mul_mem ⟨a, b, hnc⟩
    have ha := simplexAssoc hn p h C ht hc u u z hu hu hz
    rw [he, mul_one] at ha
    have h₄ : (4 : ℝ) / n ≤ 1 / 64 := by
      have hreal : (256 : ℝ) ≤ n := by exact_mod_cast hn
      apply (div_le_iff₀ (by linarith : 0 < (n : ℝ))).mpr
      linarith
    unfold simplexGap at ht
    linarith
  have hdim := commutingDimension C.image hc'
  omega

end AlmostIdempotent.SideResult
