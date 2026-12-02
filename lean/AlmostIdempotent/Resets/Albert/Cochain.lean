/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.Orbit

/-!
# Continuous bilinear cochains on the Albert algebra

## Implementation notes

The iterated continuous-linear-map space supplies the operator norm and a
finite-dimensional topology for the orbit and its closed convex hull.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open ContinuousLinearMap

/-- Continuous bilinear Albert cochains with the iterated operator norm. -/
abbrev AlbertCochain := Albert →L[ℝ] Albert →L[ℝ] Albert

/-- Conjugate a cochain by an endomorphism and its inverse. -/
noncomputable def albertConjugate (g h : Albert →L[ℝ] Albert) (B : AlbertCochain) :
    AlbertCochain :=
  (compL ℝ Albert Albert Albert g).comp (B.bilinearComp h h)

end AlmostIdempotent.N2
