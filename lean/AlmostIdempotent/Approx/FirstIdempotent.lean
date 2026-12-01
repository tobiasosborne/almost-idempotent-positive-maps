/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.ClassUnit

/-!
# A nontrivial idempotent (t2-idempotent)

Nonscalarity is phrased using the line spanned by the unit.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The even tangent field supplies a nonscalar quadratic element (t2-idempotent 1). -/
theorem existsQuadratic {m : Product A} {e : A} [FiniteDimensional ℝ A]
    (he : e ≠ 0) (hd : 1 < Module.finrank ℝ A) :
    ∃ v : A, v ∉ Submodule.span ℝ {e} ∧ ∃ α β : ℝ, m v v = α • e + β • v := by
  sorry

/-- Completing the square and ruling out a negative scalar (t2-idempotent 2). -/
theorem existsSymmetry {m : Product A} {e : A} {ε : ℝ} (ha : IsNormApproxJB ε m e)
    (hu : UnitAction m e) (hε : ε ≤ splitRadius) (hd : 1 < Module.finrank ℝ A) :
    ∃ s : A, s ∉ Submodule.span ℝ {e} ∧ m s s = e := by
  sorry

/-- Orthogonal splitting of the unit with control of the two norms (t2-idempotent 3). -/
theorem splitUnit {m : Product A} {e : A} {ε : ℝ} (ha : IsNormApproxJB ε m e)
    (hu : UnitAction m e) (hε : ε ≤ splitRadius) (hd : 1 < Module.finrank ℝ A) :
    ∃ p q : A, p ≠ 0 ∧ q ≠ 0 ∧ p + q = e ∧ m p p = p ∧ m q q = q ∧ m p q = 0 ∧
      ∀ r ∈ [p, q], (1 + ε)⁻¹ ≤ ‖r‖ ∧ ‖r‖ ≤ 1 + 4 / 3 * ε := by
  sorry

end AlmostIdempotent.N2
