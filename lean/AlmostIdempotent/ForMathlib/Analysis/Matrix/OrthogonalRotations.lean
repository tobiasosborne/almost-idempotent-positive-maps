/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Matrix.RotationPlanes

/-!
# Rotation-plane logarithms for the real special orthogonal group

## Implementation notes

The indexing involution describes the real invariant planes and the fixed axes.
-/

@[expose] public section

noncomputable section

open scoped Matrix

namespace Matrix

/-- In dimension at least three, split off invariant two-planes and pair axes in
the even-dimensional minus-one eigenspace. This spectral decomposition is the
remaining input to the real matrix logarithm. -/
theorem exists_rotation_planes_of_two_lt {n : ℕ} (hn : 2 < n)
    (U : Matrix (Fin n) (Fin n) ℝ) (hu : U * U.transpose = 1) (hd : U.det = 1) :
    ∃ (Q : unitary (Matrix (Fin n) (Fin n) ℝ)) (p : Fin n → Fin n) (t : Fin n → ℝ),
      Function.Involutive p ∧ (∀ i, t (p i) = -t i) ∧ (∀ i, |t i| ≤ Real.pi) ∧
        U = Q.val * rotationPlanes p t * Q.val.conjTranspose := by
  sorry

/-- Rotation-plane form for a real special orthogonal matrix. The skew block on each
plane uses the principal angle. -/
theorem exists_rotation_plane_logarithm {n : ℕ} (U : Matrix (Fin n) (Fin n) ℝ)
    (hu : U * U.transpose = 1) (hd : U.det = 1) :
    ∃ (Q : unitary (Matrix (Fin n) (Fin n) ℝ)) (p : Fin n → Fin n) (t : Fin n → ℝ),
      Function.Involutive p ∧ (∀ i, t (p i) = -t i) ∧ (∀ i, |t i| ≤ Real.pi) ∧
        U = Q.val * NormedSpace.exp (of fun i j ↦ if p i = j then t i else 0) *
          Q.val.conjTranspose := by
  obtain ⟨Q, p, t, hp, ht, hb, h⟩ :
      ∃ (Q : unitary (Matrix (Fin n) (Fin n) ℝ)) (p : Fin n → Fin n) (t : Fin n → ℝ),
        Function.Involutive p ∧ (∀ i, t (p i) = -t i) ∧ (∀ i, |t i| ≤ Real.pi) ∧
          U = Q.val * rotationPlanes p t * Q.val.conjTranspose := by
    by_cases hn : 2 < n
    · exact exists_rotation_planes_of_two_lt hn U hu hd
    obtain ⟨p, t, hp, ht, hb, h⟩ := exists_rotation_planes_of_le_two (by omega) U hu hd
    exact ⟨1, p, t, hp, ht, hb, by simpa using h⟩
  exact ⟨Q, p, t, hp, ht, hb, by rwa [exp_rotationPlanes p t hp ht]⟩

end Matrix
