/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Normed.Polarization
public import AlmostIdempotent.Resets.Albert.DiagonalAction
public import AlmostIdempotent.Resets.Albert.Extension
public import AlmostIdempotent.Resets.AlbertRotations

/-!
# Correction of invariant Albert cochains

## Implementation notes

The trace extension agrees with the diagonal correction. Equivariance transfers its
estimate to all repeated inputs by diagonalization, and real polarization gives the
estimate on independent inputs.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- An invariant cochain has a trace correction controlled by its diagonal restriction. -/
theorem albertInvariantCorrection (C : Product Albert) {b D : ℝ} (hD : 0 ≤ D)
    (hs : ∀ x y, C x y = C y x) (he : ∀ x, C 1 x = 0)
    (hb : ∀ x y, ‖C x y‖ ≤ b * ‖x‖ * ‖y‖)
    (hd : ∀ x y, ‖firstVariation C x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    (hc : ∀ (g : Albert ≃ₗ[ℝ] Albert), (∀ x y, g (x * y) = g x * g y) →
      ∀ x y, C (g x) (g y) = g (C x y)) :
    ∃ V : Albert →ₗ[ℝ] Albert, V 1 = 0 ∧ (∀ x, ‖V x‖ ≤ 2 * b * ‖x‖) ∧
      ∀ x y, ‖C x y - coboundary V x y‖ ≤ 8 * D * ‖x‖ * ‖y‖ := by
  obtain ⟨B, hB, hπ⟩ := albertRestrict C hc
  have hinj :=
    (show Function.LeftInverse albertEntries albertDiag from albertEntries_diag).injective
  obtain ⟨U, hUe, hUb, hUπ, hUd⟩ := diagonalCorrection B
    (fun x y ↦ hinj (by rw [hB, hB, hs]))
    (fun x ↦ hinj (by rw [hB, albertDiag_one, he, map_zero]))
    (fun x y ↦ by simpa [← hB] using hb (albertDiag x) (albertDiag y))
    (fun x y ↦ by
      have hh : albertDiag (firstVariation B x y) =
          firstVariation C (albertDiag x) (albertDiag y) := by
        simp only [firstVariation, map_sub, map_add, hB, albertDiag_mul]
      simpa [← hh] using hd (albertDiag x) (albertDiag y)) hπ
  obtain ⟨V, hV, hVg⟩ := albertExtend U hUπ
  have diag (x : Albert) : ∃ (g : Albert ≃ₗ[ℝ] Albert) (v : Diag 3),
      (∀ a b, g (a * b) = g a * g b) ∧ albertDiag v = g x := by
    obtain ⟨g, hg, hh⟩ := diagonalizeAlbert x
    exact ⟨g, _, hg, albertDiag_entries hh⟩
  refine ⟨V, by rw [← albertDiag_one, hV, hUe, map_zero], fun x ↦ ?_, ?_⟩
  · obtain ⟨g, v, hg, hv⟩ := diag x
    rw [← albertAut_norm g hg (V x), ← hVg g hg, ← albertAut_norm g hg x, ← hv, hV,
          albertDiag_norm, albertDiag_norm]
    exact hUb v
  · let P := C - differential (LinearMap.mul ℝ Albert) V
    have hP (x y : Albert) : P x y = C x y - coboundary V x y := rfl
    have hsym (x y : Albert) : P x y = P y x := by
      simp only [hP, coboundary, hs y x, mul_comm y x, mul_comm (V y) x, mul_comm y (V x)]
      abel
    have hsq (x : Albert) : ‖P x x‖ ≤ (4 * D) * ‖x‖ * ‖x‖ := by
      obtain ⟨g, v, hg, hv⟩ := diag x
      have hgP : g (P x x) = P (g x) (g x) := by
        simp only [hP, coboundary, map_sub, ← hc g hg, ← hVg g hg, hg]
      rw [← albertAut_norm g hg (P x x), hgP, ← albertAut_norm g hg x, ← hv, albertDiag_norm]
      have h := hUd v v
      rw [← albertDiag_norm (B v v - coboundary U v v)] at h
      simpa only [hP, coboundary, map_sub, hB, ← hV, albertDiag_mul] using h
    intro x y
    change ‖P x y‖ ≤ _
    have bound : ‖P x y‖ ≤ 2 * (4 * D) * ‖x‖ * ‖y‖ :=
      LinearMap.norm_le_two_mul_of_diagonal P hsym (by positivity) hsq x y
    rwa [show 2 * (4 * D) = 8 * D by ring] at bound

end AlmostIdempotent.N2
