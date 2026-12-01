/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Topology.Matrix.OddFamily
public import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# The matrix pencil of a real bilinear multiplication

## Implementation notes

A basis fixes both matrix indices. The parameter stays in its original space, so
the same pencil can later be restricted along any injective real linear map.
-/

@[expose] public section

namespace AlmostIdempotent.Topology

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]
  {n : ℕ}

/-- The matrices of left multiplication in a chosen basis. -/
noncomputable def leftPencil (b : Module.Basis (Fin n) ℝ V) (B : V →ₗ[ℝ] V →ₗ[ℝ] V) :
    V →ₗ[ℝ] Matrix (Fin n) (Fin n) ℝ :=
  (LinearMap.toMatrix b b).toLinearMap.comp B

/-- Every nonzero parameter gives an invertible matrix. -/
theorem det_leftPencil_ne_zero (b : Module.Basis (Fin n) ℝ V) (B : V →ₗ[ℝ] V →ₗ[ℝ] V)
    (hn : ∀ x y, x ≠ 0 → y ≠ 0 → B x y ≠ 0) {x : V} (hx : x ≠ 0) :
    (leftPencil b B x).det ≠ 0 := by
  change (LinearMap.toMatrix b b (B x)).det ≠ 0
  rw [LinearMap.det_toMatrix, ne_eq, LinearMap.det_eq_zero_iff_ker_ne_bot, not_not,
    LinearMap.ker_eq_bot']
  exact fun y hy => of_not_not fun h => hn x y hx h hy

/-- Odd-dimensional real division multiplications have dimension at most one. -/
theorem even_finrank_of_nonsingular_bilinear (B : V →ₗ[ℝ] V →ₗ[ℝ] V)
    (hn : ∀ x y, x ≠ 0 → y ≠ 0 → B x y ≠ 0) (hV : 1 < Module.finrank ℝ V) :
    Even (Module.finrank ℝ V) := by
  let b := Module.finBasis ℝ V
  exact Matrix.even_of_odd_nonsingular_family (Module.one_lt_rank_of_one_lt_finrank hV)
    (leftPencil b B) (leftPencil b B).continuous_of_finiteDimensional.continuousOn
    (fun x _ => map_neg _ x) (fun _ hx => det_leftPencil_ne_zero b B hn hx)

end AlmostIdempotent.Topology
