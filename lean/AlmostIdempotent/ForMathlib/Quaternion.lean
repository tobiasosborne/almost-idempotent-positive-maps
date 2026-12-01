/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Quaternion

/-!
# Quaternions: `StarModule` over the base ring

Mathlib proves `Quaternion.star_smul` but does not register the `StarModule` instance; it is
needed so that hermitian quaternionic matrices form a real vector space. Written for upstreaming.
-/

@[expose] public section

open scoped Quaternion

namespace Quaternion

variable {R : Type*} [CommRing R] [StarRing R] [TrivialStar R]

instance instStarModule : StarModule R ℍ[R] where
  star_smul r a := by rw [Quaternion.star_smul, star_trivial r]

end Quaternion
