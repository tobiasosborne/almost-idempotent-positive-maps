/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Topology.MatrixPencil
public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.Divisibility
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional
import Mathlib.Tactic.IntervalCases

/-!
# Dimension obstruction for real division multiplications

## Implementation notes

Complexification acts on matrix entries. For even real dimension the parameter space
itself is identified real-linearly with a complex coordinate space. These operations
use different vector spaces and impose no complex linearity on the multiplication.
-/

@[expose] public section

namespace AlmostIdempotent.Topology

open EquivariantKTheory

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]

/-- View the matrices of a nonsingular multiplication as a symbol from the sign
representation to the trivial representation. -/
theorem exists_symbol_of_nonsingular_bilinear {d : ℕ} (h : Module.finrank ℝ V = 2 * d)
    (B : V →ₗ[ℝ] V →ₗ[ℝ] V) (hn : ∀ x y, x ≠ 0 → y ≠ 0 → B x y ≠ 0) :
    ∃ S : SignSymbol d (Module.finrank ℝ V), S.weight = Module.finrank ℝ V := by
  let e := LinearEquiv.ofFinrankEq (R := ℝ) (Fin d → ℂ) V (by
    rw [finrank_real_of_complex, h]
    simp)
  let A := (leftPencil (Module.finBasis ℝ V) B).comp e.toLinearMap
  let S : SignSymbol d (Module.finrank ℝ V) :=
    { source := fun _ => true
      target := fun _ => false
      matrix := fun x => Complex.ofRealHom.mapMatrix (A x)
      continuousOn := (A.continuous_of_finiteDimensional.matrix_map Complex.continuous_ofReal).continuousOn
      equivariant := by
        intro x _ i j
        simp [map_neg]
      det_ne_zero := by
        intro x hx
        have hx' : x ≠ 0 := by rintro rfl; simp at hx
        rw [← Complex.ofRealHom.map_det]
        exact Complex.ofReal_ne_zero.mpr
          (det_leftPencil_ne_zero _ _ hn (e.map_ne_zero_iff.mpr hx')) }
  exact ⟨S, by simp [S, SignSymbol.weight, signWeight]⟩

/-- Arithmetic endpoint of complex equivariant index descent. -/
theorem twice_succ_mem_of_pow_two_dvd {d : ℕ} (hd : 2 ^ d ∣ 2 * (d + 1)) :
    2 * (d + 1) ∈ [1, 2, 4, 8] := by
  have large (a : ℕ) : 2 * (a + 4 + 1) < 2 ^ (a + 4) := by
    induction a with
    | zero => decide
    | succ a ih =>
      rw [show a + 1 + 4 = a + 4 + 1 by omega, pow_succ]
      omega
  have small : d < 4 := by
    by_contra! h
    obtain ⟨a, rfl⟩ := Nat.exists_eq_add_of_le h
    have := Nat.le_of_dvd (by omega : 0 < 2 * (4 + a + 1)) hd
    have := large a
    rw [Nat.add_comm a 4] at this
    omega
  interval_cases d <;> decide +revert

/-- A nonzero finite-dimensional real vector space with a nonsingular bilinear
multiplication has dimension one, two, four or eight. -/
theorem finrank_mem_of_nonsingular_bilinear [Nontrivial V] (B : V →ₗ[ℝ] V →ₗ[ℝ] V)
    (hn : ∀ x y, x ≠ 0 → y ≠ 0 → B x y ≠ 0) : Module.finrank ℝ V ∈ [1, 2, 4, 8] := by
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
