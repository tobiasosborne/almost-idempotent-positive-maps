/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.JordanRequirements

/-!
# Bounded generation of the Albert automorphism group (t2-albert-reset-structural 1–4)

The factors are ordered exponentials of individual inner derivations.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- An elementary rotation and its signed angle (t2-albert-reset-structural 2). -/
structure Rotation where
  /-- First multiplier input. -/
  a : Albert
  /-- Second multiplier input. -/
  b : Albert
  /-- Time of the exponential. -/
  angle : ℝ

/-- Endomorphism obtained by exponentiating a single commutator (t2-albert-reset-structural 2). -/
noncomputable def Rotation.op (m : Product Albert) (r : Rotation) : Albert →L[ℝ] Albert :=
  letI := albertFinite
  NormedSpace.exp (r.angle • LinearMap.toContinuousLinearMap (m r.a * m r.b - m r.b * m r.a))

/-- Frame reduction followed by the stabilizer rotations (t2-albert-reset-structural 2–3). -/
theorem albertRotations (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y) :
    ∃ L : List Rotation, (L.map (fun r ↦ |r.angle| * ‖r.a‖ * ‖r.b‖)).sum ≤ 9 * Real.pi ∧
      ∀ x, (L.map (Rotation.op m)).prod x = g x := by
  sorry

/-- Diagonalization by the Albert automorphism group (t2-albert-reset-structural 4). -/
theorem diagonalizeAlbert (x : Albert) : ∃ g : Albert ≃ₗ[ℝ] Albert,
    (∀ y z, g (y * z) = g y * g z) ∧ ∀ i j, i ≠ j → (g x).val i j = 0 := by
  sorry

end AlmostIdempotent.N2
