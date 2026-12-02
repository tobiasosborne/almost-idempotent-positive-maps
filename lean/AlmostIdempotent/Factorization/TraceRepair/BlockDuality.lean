/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.TracePairing
public import AlmostIdempotent.Factorization.Coordinates

/-!
# Trace duality on a rank-at-most-two model coordinate

## Implementation notes

The norm and cone tests use the same normalized pairing that identifies a coordinate with
its real dual. This formulation also covers scalar spin blocks.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {s : ModelSpec}
variable {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]

/-- Trace duality and the norm and order tests for a coordinate of rank at most two. -/
structure BlockTraceDual (ins : B → JBModel s) (get : JBModel s → B) where
  /-- Global trace state supported on the chosen coordinate. -/
  trace : JBModel s →ₗ[ℝ] ℝ
  /-- The supported trace is normalized, positive and associative. -/
  isState : TraceState trace
  /-- Riesz isomorphism for the normalized block trace pairing. -/
  pair : B ≃ₗ[ℝ] Module.Dual ℝ B
  /-- Pairing with a coordinate tests the trace against its supported insertion. -/
  eval : ∀ y b, pair (get y) b = trace (ins b * y)
  /-- Inserting a single coordinate has norm at most one. -/
  norm_insert : ∀ b, ‖ins b‖ ≤ ‖b‖
  /-- The cone of squares is self-dual. -/
  square_of_pair : ∀ z, (∀ b, 0 ≤ pair z (b * b)) → Square z
  /-- The norm of the represented functional controls the block norm in rank at most two. -/
  norm_of_pair : ∀ z c, 0 ≤ c → (∀ b, |pair z b| ≤ c * ‖b‖) → ‖z‖ ≤ 2 * c

end AlmostIdempotent.Factorization
