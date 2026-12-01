/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBOrder.Invertibility

/-!
# Closedness and quadratic positivity

## Implementation notes

HOS 3.3.5–7 first handles a path of invertible elements, then removes invertibility by a
square-root identity and a positive scalar shift.
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- The cone of squares is closed, HOS 3.3.5. -/
theorem isClosed_squares : IsClosed {a : A | IsSquare a} := by
  sorry

/-- Among invertibles the positive ones are relatively open, HOS 3.3.6. -/
theorem square_open_at_invertible {a : A} (ha : IsSquare a) (hi : JordanInvertible a) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ b : A, ‖b - a‖ < ε → IsSquare b := by
  sorry

/-- First case of quadratic positivity by the path from b to one (HOS 3.3.6). -/
theorem quadraticRep_square_of_invertible {a b : A} (ha : JordanInvertible a)
    (hb : JordanInvertible b) (hs : IsSquare b) : IsSquare (quadraticRep a b) := by
  sorry

/-- Remove invertibility of the multiplier using the inverse positive square root, HOS 3.3.6. -/
theorem quadraticRep_invertible_square (a : A) {b : A} (hb : JordanInvertible b)
    (hs : IsSquare b) : IsSquare (quadraticRep a b) := by
  sorry

/-- Quadratic operators are square-positive, HOS 3.3.6. -/
theorem isSquare_quadraticRep (a : A) {b : A} (hb : IsSquare b) : IsSquare (quadraticRep a b) := by
  sorry

/-- The cone of squares is additively closed, HOS 3.3.7. -/
theorem isSquare_add {x y : A} (hx : IsSquare x) (hy : IsSquare y) : IsSquare (x + y) := by
  sorry

/-- The square cone is salient, HOS 3.3.7. -/
theorem squares_salient {x : A} (hx : IsSquare x) (hn : IsSquare (-x)) : x = 0 := by
  sorry

/-- The square cone is closed under nonnegative scaling, HOS 3.3.7. -/
theorem isSquare_smul_nonneg {x : A} (hx : IsSquare x) {t : ℝ} (ht : 0 ≤ t) :
    IsSquare (t • x) := by
  obtain ⟨b, rfl⟩ := hx
  refine ⟨Real.sqrt t • b, ?_⟩
  rw [smul_mul_assoc, mul_smul_comm, smul_smul, Real.mul_self_sqrt ht]

end AlmostIdempotent.RealJordanAlgebra
