/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Topology.MatrixPencil
public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.SignSymbol
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Complex sign symbol of a real division multiplication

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
      continuousOn :=
        (A.continuous_of_finiteDimensional.matrix_map Complex.continuous_ofReal).continuousOn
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

end AlmostIdempotent.Topology
