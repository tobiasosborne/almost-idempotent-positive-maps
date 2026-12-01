/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Model

/-!
# Glennie’s degree-eight polynomial

## Implementation notes
The explicit binary operation allows evaluation both on the Albert algebra and in an envelope.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

/-- McCrimmon Def. B.5.2 in ordinary Jordan product notation, `refs/mccrimmon-taste/book.pdf`. -/
def glennie {A : Type*} [AddCommGroup A] (m : A → A → A) (x y z : A) :=
  let U a b := 2 • m a (m a b) - m (m a a) b
  let triple a b c := 2 • (m a (m b c) + m c (m a b) - m b (m a c))
  let H a b := triple (U a (U b z)) z (2 • m a b) - U a (U b (U z (2 • m a b)))
  H x y - H y x

/-- McCrimmon Thm B.5.3 (p. 470), associative evaluation of G₈,
`refs/mccrimmon-taste/book.pdf`, `t3-albert-effective` ⟨2⟩3. -/
theorem glennie_special {A : Type*} [Ring A] [Algebra ℝ A] (x y z : A) :
    glennie (fun a b : A ↦ (2⁻¹ : ℝ) • (a * b + b * a)) x y z = 0 := by
  sorry

end AlmostIdempotent.Inputs
