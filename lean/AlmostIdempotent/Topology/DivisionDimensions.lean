/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Topology.ComplexSymbol
public import AlmostIdempotent.Topology.DimensionArithmetic
public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.Divisibility

/-!
# Dimensions of real division multiplications

## Implementation notes

The determinant parity obstruction and the complex index descent meet at the
dimension bound. All geometry is in the sign-symbol library.
-/

@[expose] public section

namespace AlmostIdempotent.Topology

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]

/-- A nonzero finite-dimensional real vector space with a nonsingular bilinear
multiplication has dimension one, two, four or eight. -/
theorem finrank_mem_of_nonsingular_bilinear [Nontrivial V] (B : V →ₗ[ℝ] V →ₗ[ℝ] V)
    (hn : ∀ x y, x ≠ 0 → y ≠ 0 → B x y ≠ 0) :
    Module.finrank ℝ V ∈ [1, 2, 4, 8] := by
  have hpos : 0 < Module.finrank ℝ V := Module.finrank_pos
  by_cases h : 1 < Module.finrank ℝ V
  · obtain ⟨m, hm⟩ := even_finrank_of_nonsingular_bilinear B hn h
    cases m with
    | zero => omega
    | succ d =>
      have he : Module.finrank ℝ V = 2 * (d + 1) := by omega
      obtain ⟨S, hS⟩ := exists_symbol_of_nonsingular_bilinear he B hn
      have hd := S.pow_two_dvd_weight
      rw [hS, he] at hd
      rw [he]
      apply twice_succ_mem_of_pow_two_dvd
      exact_mod_cast hd
  · simp [show Module.finrank ℝ V = 1 by omega]

end AlmostIdempotent.Topology
