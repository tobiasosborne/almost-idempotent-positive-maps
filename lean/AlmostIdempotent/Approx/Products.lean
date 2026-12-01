/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Defs
public import Mathlib.LinearAlgebra.BilinearMap

/-!
# Explicit products for the effective structure theorem

The inverse in the normalization formula is the total ring inverse on endomorphisms.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Real bilinear product data (dictionary §3). -/
abbrev Product (V : Type*) [AddCommGroup V] [Module ℝ V] := V →ₗ[ℝ] V →ₗ[ℝ] V

/-- Apply the inverse left multiplier to the output (t2-class-unit 2, t2-peirce 4). -/
noncomputable def unitalize (m : Product A) (e : A) : Product A :=
  m.compr₂ (Ring.inverse (m e))

/-- The rescaled working product in original norm coordinates (t2-class-unit 2).
The isometry from the primed norm to the given norm divides vectors by the old unit norm. -/
noncomputable def workingMul (m : Product A) (e : A) : Product A := ‖e‖ • unitalize m e

/-- Image of the old unit in original norm coordinates (t2-class-unit 2). -/
noncomputable def workingUnit (e : A) : A := ‖e‖⁻¹ • e

/-- Exact unit action in dictionary §3. -/
def UnitAction (m : Product A) (e : A) := ∀ x, m e x = x

/-- Finite coordinate algebra with its supremum norm (dictionary §4). -/
abbrev Diag (r : ℕ) := Fin r → ℝ

/-- A model recognition assertion for a specified source (t2-assembly 2). -/
def Models (J : Type*) [NormedAddCommGroup J] [NormedSpace ℝ J] [Mul J] [One J]
    (δ : ℝ) (m : Product A) (e : A) : Prop :=
  ∃ v : J ≃ₗ[ℝ] A, IsApproxIncl δ (· * ·) (1 : J) (fun x y ↦ m x y) e v.toLinearMap

end AlmostIdempotent.N2
