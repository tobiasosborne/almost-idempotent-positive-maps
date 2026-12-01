/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Geometry
public import AlmostIdempotent.Jordan.Models.SpinFactor

/-!
# Pauli compression and the spin channel

## Implementation notes
The scalar component of the decoder is fixed to the normalized trace.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- Normalized real trace on hermitians, `s-spin` ⟨1⟩1. -/
noncomputable def tr {n : ℕ} (x : Herm n) := (LinearMap.trace ℂ (Hilb n)
    (x.val.toLinearMap)).re / n

/-- Dimension of the hyperplane in the k-qubit space. -/
abbrev spinDim (k : ℕ) := 2 ^ k - 1

/-- Compressed Pauli columns with the exact real Gram matrix, `s-spin` ⟨1⟩1. -/
theorem compressedPauli (k : ℕ) (hk : 4 ≤ k) :
    ∃ B : EuclideanSpace ℝ (Fin (2 * k)) →ₗ[ℝ] Herm (spinDim k),
      (∀ v, ‖B v‖ ≤ ‖v‖) ∧ (∀ v, tr (B v) = 0) ∧
      ∀ v w, tr (jordanMul (B v) (B w)) =
        (1 - 1 / (spinDim k : ℝ)) * inner ℝ v w := by
  sorry

/-- Positive unital spin legs, exact composition and trace coordinate, `s-spin` ⟨1⟩2. -/
structure SpinLegs (k : ℕ) where
  /-- Compressed spin pencil. -/
  D : SpinFactor (2 * k) →ₗ[ℝ] Herm (spinDim k)
  /-- Normalized trace-coordinate map. -/
  U : Herm (spinDim k) →ₗ[ℝ] SpinFactor (2 * k)
  /-- The pencil sends scalar one to the identity. -/
  D_unit : D 1 = 1
  /-- All vector coordinates vanish at the identity. -/
  U_unit : U 1 = 1
  /-- Spin-cone positivity of the pencil. -/
  D_pos : ∀ x, ‖x.vec‖ ≤ x.scalar → 0 ≤ D x
  /-- Positive operators have coordinates in the spin cone. -/
  U_pos : ∀ x, 0 ≤ x → ‖(U x).vec‖ ≤ (U x).scalar
  /-- The scalar component equals normalized ambient trace. -/
  trace_eq : ∀ x, (U x).scalar = tr x
  /-- The round trip fixes scalars and scales vectors by the Gram coefficient. -/
  gram : ∀ x, U (D x) = ⟨x.scalar, (1 - 1 / (spinDim k : ℝ)) • x.vec⟩

/-- Trace-pair the Pauli columns to obtain the decoder, ⟨1⟩2. -/
theorem spinLegs (k : ℕ) (hk : 4 ≤ k) : Nonempty (SpinLegs k) := by
  sorry

/-- Complexify DU and estimate its defect using UD, `s-spin` ⟨1⟩3. -/
theorem spinChannel {k : ℕ} (hk : 4 ≤ k) (p : SpinLegs k) :
    ∃ Φ : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k), IsPositiveMap Φ ∧ Φ 1 = 1 ∧
      (∀ X : Herm (spinDim k), Φ X = p.D (p.U X)) ∧
      ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ 2 / (spinDim k : ℝ) * ‖X‖ := by
  sorry

end AlmostIdempotent.SideResult
