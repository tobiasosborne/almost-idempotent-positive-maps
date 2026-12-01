/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Kadison
public import AlmostIdempotent.N1.Defs
public import AlmostIdempotent.Approx.Defs
public import AlmostIdempotent.Constants
public import AlmostIdempotent.Jordan.Models.Model

/-!
# Maps and error bounds in the factorization chain

## Implementation notes
All bounds are pointwise. Signed legs record the actual range isomorphism as an equation.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- Ambient operators in the dictionary. -/
abbrev Op (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] := H →L[ℂ] H

/-- Hermitian input space in the dictionary. -/
abbrev SA (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] :=
  ↥(selfAdjoint (Op H))

/-- Full-norm defect and order hypotheses of `t3-linear-general`. -/
structure Data (Φ : Op E →ₗ[ℂ] Op E) (η : ℝ) : Prop where
  /-- Positivity on ambient operators. -/
  positive : IsPositiveMap Φ
  /-- The input map fixes the identity. -/
  unital : Φ 1 = 1
  /-- Full induced defect bound. -/
  defect : ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ η * ‖X‖

/-- Restriction to hermitians, used for the last precomposition in ⟨1⟩9. -/
noncomputable def onSA {Φ : Op E →ₗ[ℂ] Op E} (hp : IsPositiveMap Φ) : SA E →ₗ[ℝ] SA E where
  toFun x := ⟨Φ x, hp.isSelfAdjoint_map x.property⟩
  map_add' _ _ := Subtype.ext (map_add Φ _ _)
  map_smul' t x := Subtype.ext (((Φ.restrictScalars ℝ).map_smul t (x : Op E)))

/-- A supplied unital model of the actual range, `t3-theorem` ⟨1⟩3. -/
abbrev RangeIso {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} (δ : ℝ)
    (v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ) :=
  IsApproxIncl δ (fun x y : JBModel s ↦ x * y) 1
    (fun x y ↦ rangeMul Φ x y) (rangeOne Φ) v.toLinearMap

/-- The two signed maps in `t3-signed-legs` ⟨1⟩1. -/
structure Signed {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E}
    (v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ) where
  /-- Forward signed leg into the ambient hermitian space. -/
  D : JBModel s →ₗ[ℝ] SA E
  /-- Signed inverse after projection. -/
  T : SA E →ₗ[ℝ] JBModel s
  /-- Forgetting self-adjointness gives the range isomorphism. -/
  forward : ∀ x, (D x : Op E) = (v x : Op E)
  /-- Applying v to the decoded input gives its spectral projection. -/
  backward : ∀ X, (v (T X) : Op E) = spectralIdempotentSA Φ X

/-- Model order, expressed by the cone of squares. -/
def Square {B : Type*} [Mul B] (x : B) : Prop := ∃ y, x = y * y

/-- Positivity of the encoder in the dictionary. -/
def EncPos {B : Type*} [Mul B] (D : B → SA E) := ∀ x, 0 ≤ D (x * x)

/-- Positivity of the decoder in the dictionary. -/
def DecPos {B : Type*} [Mul B] (T : SA E → B) := ∀ X, 0 ≤ X → Square (T X)

/-- Map distance in any of the real normed spaces, `t3-signed-legs`. -/
def Close {A B : Type*} [Norm A] [Norm B] [Sub B] (c : ℝ) (f g : A → B) :=
  ∀ x, ‖f x - g x‖ ≤ c * ‖x‖

/-- The signed projection estimate from `n1-spectral`. -/
noncomputable def rho (η : ℝ) := (3 / 2 : ℝ) * ((Real.sqrt (1 - 4 * η))⁻¹ - 1)

/-- The repair parameter in `t3-linear-general` (a). -/
noncomputable def budget (η δ : ℝ) := η + rho η + δ

/-- Positive unital factorization at tolerance c, with the final precomposition by Φ. -/
def Repairs {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} (hp : IsPositiveMap Φ) (c : ℝ) :=
  ∃ (D : JBModel s →ₗ[ℝ] SA E) (L : SA E →ₗ[ℝ] JBModel s),
    EncPos D ∧ D 1 = 1 ∧ DecPos L ∧ L 1 = 1 ∧
    Close c (fun X ↦ D (L (onSA hp X))) (onSA hp) ∧
    Close c (fun x ↦ L (onSA hp (D x))) id ∧
    ∀ x y, ‖L (onSA hp (jordanMul (D x) (D y))) - x * y‖ ≤ c * ‖x‖ * ‖y‖

end AlmostIdempotent.Factorization
