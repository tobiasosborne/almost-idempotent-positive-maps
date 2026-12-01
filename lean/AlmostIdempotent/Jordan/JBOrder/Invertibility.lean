/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.FunctionalCalculus
public import AlmostIdempotent.Jordan.Quadratic

/-!
# Invertibility and the square cone

## Implementation notes

Invertibility is tested inside C(a). Quadratic operators transfer that test to the full algebra
(HOS 3.2.8–11).
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- Invertibility in the associative algebra C(a), HOS 3.2.9. -/
def JordanInvertible (a : A) : Prop := IsUnit (closedGenerator a)

/-- The inverse, viewed in the original Jordan algebra, HOS 3.2.9. -/
def jordanInverse (a : A) (ha : JordanInvertible a) : A :=
  ((↑(ha.unit⁻¹) : closedGenerated a) : A)

/-- A Jordan inverse implements the inverse quadratic operator, HOS 3.2.10. -/
theorem quadraticRep_inverse (a : A) (ha : JordanInvertible a) :
    quadraticRep (jordanInverse a ha) * quadraticRep a = 1 ∧
      quadraticRep a * quadraticRep (jordanInverse a ha) = 1 := by
  sorry

/-- Invertibility can be tested on the full quadratic operator, HOS 3.2.8. -/
theorem jordanInvertible_iff (a : A) : JordanInvertible a ↔ IsUnit (quadraticRep a) := by
  sorry

/-- Quadratic compression by an invertible element preserves invertibility, HOS 3.2.11. -/
theorem invertible_quadraticRep {a b : A} (ha : JordanInvertible a) (hb : JordanInvertible b) :
    JordanInvertible (quadraticRep a b) := by
  rw [jordanInvertible_iff, fundamental_formula]
  exact (((jordanInvertible_iff a).mp ha).mul ((jordanInvertible_iff b).mp hb)).mul
    ((jordanInvertible_iff a).mp ha)

/-- Spectral mapping in the ambient Jordan spectrum, HOS 3.2.4 and 3.3.3. -/
theorem spectrum_continuousCalculus (a : A) (f : C(jordanSpectrum a, ℝ)) :
    jordanSpectrum (continuousCalculus a f : A) = Set.range f := by
  sorry

/-- Being a square is equivalent to having nonnegative real spectrum, HOS 3.3.3. -/
theorem isSquare_iff_spectrum_nonneg (a : A) :
    IsSquare a ↔ ∀ t ∈ jordanSpectrum a, 0 ≤ t := by
  sorry

/-- An invertible square admits a neighborhood of invertibles whose radius depends only
on the inverse norm (HOS 3.3.4). -/
theorem invertible_of_near_square {a b : A} (ha : JordanInvertible a) (hs : IsSquare a)
    (h : 27 * ‖jordanInverse a ha‖ * ‖b - a‖ < 1) : JordanInvertible b := by
  sorry

/-- A positive scalar shift of a square is invertible, with a uniform resolvent bound
(HOS 3.3.5). -/
theorem square_shift {a : A} (ha : IsSquare a) {t : ℝ} (ht : 0 < t) :
    ∃ h : JordanInvertible (a + t • 1), ‖jordanInverse _ h‖ ≤ t⁻¹ := by
  sorry

end AlmostIdempotent.RealJordanAlgebra
