/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.SignedLegs

/-!
# The model coordinates and local repair goals

## Implementation notes
Only genuine coordinates of the supplied model occur in the local estimates.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped Quaternion

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

variable {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]

/-- A positive local encoder within c of the supported signed map, ⟨1⟩8. -/
def LocalEncoder (p : Signed v) (insert : B → JBModel s) (c : ℝ) :=
  ∃ D : B →ₗ[ℝ] SA E, EncPos D ∧ Close c D (fun b ↦ p.D (insert b))

/-- The decoder already factors through Φ, ⟨1⟩7. W is positive before precomposition. -/
def LocalDecoder (h : Data Φ η) (p : Signed v) (get : JBModel s → B) (c : ℝ) :=
  ∃ W : SA E →ₗ[ℝ] B, DecPos W ∧ Close c (fun X ↦ W (onSA h.positive X)) (fun X ↦ get (p.T X))

/-- Coordinate inclusion for spin blocks, `t3-repair-sums` ⟨1⟩3. -/
noncomputable def spinInsert (i : Fin s.spin.length) (x : SpinFactor (s.spin.get i)) : JBModel s :=
  (Function.update 0 i x, 0, 0, 0, 0)

/-- Coordinate projection for spin blocks, `t3-repair-sums` ⟨1⟩4. -/
def spinGet (i : Fin s.spin.length) (x : JBModel s) : SpinFactor (s.spin.get i) := x.1 i

/-- Coordinate inclusion for real blocks, `t3-repair-sums` ⟨1⟩3. -/
noncomputable def realInsert (i : Fin s.real.length) (x : HermMat ℝ (s.real.get i)) : JBModel s :=
  (0, Function.update 0 i x, 0, 0, 0)

/-- Coordinate projection for real blocks, `t3-repair-sums` ⟨1⟩4. -/
def realGet (i : Fin s.real.length) (x : JBModel s) : HermMat ℝ (s.real.get i) := x.2.1 i

/-- Coordinate inclusion for complex blocks, `t3-repair-sums` ⟨1⟩3. -/
noncomputable def complexInsert (i : Fin s.complex.length) (x : HermMat ℂ
    (s.complex.get i)) : JBModel s :=
  (0, 0, Function.update 0 i x, 0, 0)

/-- Coordinate projection for complex blocks, `t3-repair-sums` ⟨1⟩4. -/
def complexGet (i : Fin s.complex.length) (x : JBModel s) : HermMat ℂ (s.complex.get i) := x.2.2.1 i

/-- Coordinate inclusion for quaternion blocks, `t3-repair-sums` ⟨1⟩3. -/
noncomputable def quaternionInsert (i : Fin s.quaternion.length) (x : HermMat ℍ[ℝ]
    (s.quaternion.get i)) : JBModel s :=
  (0, 0, 0, Function.update 0 i x, 0)

/-- Coordinate projection for quaternion blocks, `t3-repair-sums` ⟨1⟩4. -/
def quaternionGet (i : Fin s.quaternion.length) (x : JBModel s) : HermMat ℍ[ℝ]
    (s.quaternion.get i) := x.2.2.2.1 i

end AlmostIdempotent.Factorization
