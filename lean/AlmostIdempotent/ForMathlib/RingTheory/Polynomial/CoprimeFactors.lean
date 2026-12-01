/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.RingTheory.Polynomial.Resultant.Basic

/-!
# The differential of coprime polynomial factorization

## Implementation notes

The second factor can have degree strictly below its bound. This is the Sylvester
map needed for local factorization when the leading coefficient of a family vanishes.
-/

@[expose] public section

namespace Polynomial

/-- At coprime factors, with the first leading coefficient fixed, the linearization of
multiplication is injective even when the second factor has smaller degree than its bound. -/
theorem sylvesterMap_injective_of_isCoprime {K : Type*} [Field K] {f g : K[X]} {n : ℕ}
    (hf : f ≠ 0) (hc : IsCoprime f g) (hg : g.natDegree ≤ n) :
    Function.Injective (sylvesterMap f g le_rfl hg) := by
  apply LinearMap.ker_eq_bot.mp
  apply LinearMap.ker_eq_bot'.mpr
  rintro ⟨p, q⟩ h
  have he : f * (q : K[X]) + g * (p : K[X]) = 0 := congrArg Subtype.val h
  have hd : f ∣ (p : K[X]) := hc.dvd_of_dvd_mul_left ⟨-(q : K[X]), by
    rw [mul_neg]
    exact eq_neg_of_add_eq_zero_right he⟩
  have hp : (p : K[X]) = 0 := by
    by_contra hp
    have hlt := mem_degreeLT.mp p.property
    exact (not_lt_of_ge (degree_le_of_dvd hd hp)) (by rwa [degree_eq_natDegree hf])
  have hq : (q : K[X]) = 0 := (mul_eq_zero.mp (by simpa [hp] using he)).resolve_left hf
  exact Prod.ext (Subtype.ext hp) (Subtype.ext hq)

end Polynomial
