/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Inputs.EffrosStormer

/-!
# Faithful compression of a positive projection

## Implementation notes
The ambient dimension of the concrete representation is bounded explicitly. The codomain unit is
the corner identity.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- Hilbert space in `s-corner`, definitionally Main.Cn. -/
abbrev Hilb (n : ℕ) := EuclideanSpace ℂ (Fin n)

/-- Full operator algebra in the side nodes. -/
abbrev Mat (n : ℕ) := Hilb n →L[ℂ] Hilb n

/-- Real space of hermitian operators. -/
abbrev Herm (n : ℕ) := ↥(selfAdjoint (Mat n))

/-- The hermitian range of a projection, expressed as fixed elements. -/
noncomputable def fixed {n : ℕ} (P : Mat n →ₗ[ℂ] Mat n) : Submodule ℝ (Herm n) where
  carrier := {x | P x = (x : Mat n)}
  zero_mem' := map_zero P
  add_mem' {_ _} hx hy := (map_add P _ _).trans (congrArg₂ (· + ·) hx hy)
  smul_mem' t x hx := ((P.restrictScalars ℝ).map_smul t (x : Mat n)).trans (congrArg (t • ·) hx)

/-- Matrix support from the normalized trace composed with P, `s-corner` ⟨1⟩1. -/
theorem supportExists {n : ℕ} (hn : 0 < n) {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P) :
    ∃ e : Mat n, Inputs.Support P e ∧ e ≠ 0 ∧ ∀ x, P (e * x * e) = P x := by
  sorry

/-- The state tr∘P has the largest support among invariant states, `s-corner` ⟨1⟩1.
A state is supported on e exactly when it factors through x ↦ exe. -/
theorem largestInvariant {n : ℕ} (hn : 0 < n) {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P) :
    ∃ (e : Mat n) (τ : Mat n →ₗ[ℂ] ℂ), Inputs.Support P e ∧
      (∀ X, τ X = LinearMap.trace ℂ (Hilb n) (P X).toLinearMap / n) ∧
      τ 1 = 1 ∧ (∀ X, 0 ≤ X → 0 ≤ (τ X).re ∧ (τ X).im = 0) ∧ (∀ X, τ (P X) = τ X) ∧
      (∀ q : Mat n, IsSelfAdjoint q → q * q = q → (τ q = 0 ↔ q ≤ 1 - e)) ∧
      ∀ ρ : Mat n →ₗ[ℂ] ℂ, ρ 1 = 1 → (∀ X, 0 ≤ X → 0 ≤ (ρ X).re ∧ (ρ X).im = 0) →
        (∀ X, ρ (P X) = ρ X) → ∀ X, ρ (e * X * e) = ρ X := by
  sorry

/-- Isometric unital concrete representation of the projected range product.
Effros–Størmer Thm 1.4(1), with the dimension bound from `s-corner` ⟨1⟩2–3. -/
structure Corner {n : ℕ} (P : Mat n →ₗ[ℂ] Mat n) (d : ℕ) where
  /-- The represented real subspace. -/
  image : Submodule ℝ (Herm d)
  /-- Real linear coordinates on the projected range. -/
  equiv : fixed P ≃ₗ[ℝ] image
  /-- The ambient identity belongs to the range. -/
  unit_mem : (1 : Herm n) ∈ fixed P
  /-- The range unit becomes the corner identity. -/
  unit : (equiv ⟨1, unit_mem⟩ : Herm d) = 1
  /-- Faithful compression preserves the operator norm. -/
  isometry : ∀ x, ‖equiv x‖ = ‖x‖
  /-- The unique projected product is carried to the concrete Jordan product. -/
  product : ∀ x y : fixed P, ∃ z : fixed P,
    (z.val : Mat n) = P (jordanMul x.val y.val) ∧
    (equiv z : Herm d) = jordanMul (equiv x) (equiv y)

/-- The concrete image contains its identity, `s-corner` ⟨1⟩2. -/
theorem Corner.one_mem {n d : ℕ} {P : Mat n →ₗ[ℂ] Mat n} (C : Corner P d) : 1 ∈ C.image :=
  C.unit ▸ (C.equiv ⟨1, C.unit_mem⟩).property

/-- The concrete image is closed under the operator Jordan product, `s-corner` QED. -/
theorem Corner.mul_mem {n d : ℕ} {P : Mat n →ₗ[ℂ] Mat n} (C : Corner P d)
    (x : Herm d) (hx : x ∈ C.image) (y : Herm d) (hy : y ∈ C.image) :
    jordanMul x y ∈ C.image := by
  obtain ⟨a, ha⟩ := C.equiv.surjective ⟨x, hx⟩
  obtain ⟨b, hb⟩ := C.equiv.surjective ⟨y, hy⟩
  obtain ⟨z, _, hz⟩ := C.product a b
  rw [ha, hb] at hz
  exact hz ▸ (C.equiv z).property

/-- Choose coordinates on the support space, `s-corner` QED. -/
theorem cornerExists {n : ℕ} (hn : 0 < n) {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P) :
    ∃ d, 0 < d ∧ d ≤ n ∧ Nonempty (Corner P d) := by
  sorry

/-- Spin separation on the hermitian unit sphere, `s-spin` ⟨1⟩4–6. -/
noncomputable def spinGap : ℝ := 1 / 3

/-- Simplex separation on the hermitian unit sphere, `s-simplex` ⟨1⟩3–5. -/
noncomputable def simplexGap : ℝ := 1 / 64

/-- A unit hermitian input witnessing separation, dictionary map norms. -/
def Separated {n : ℕ} (c : ℝ) (f g : Mat n → Mat n) :=
  ∃ X, IsSelfAdjoint X ∧ ‖X‖ = 1 ∧ c ≤ ‖f X - g X‖

/-- Pointwise upper bound on the hermitian distance, `s-spin` ⟨1⟩4 and `s-simplex` ⟨1⟩3. -/
def Near {n : ℕ} (t : ℝ) (f g : Mat n → Mat n) :=
  ∀ X : Herm n, ‖f X - g X‖ ≤ t * ‖X‖

/-- Compactness of the finite-dimensional hermitian unit sphere supplies the witness. -/
theorem near_of_not_separated {n : ℕ} (hn : 0 < n) {c : ℝ} (f g : Mat n →ₗ[ℂ] Mat n)
    (h : ¬ Separated c f g) : ∃ t, 0 ≤ t ∧ t < c ∧ Near t f g := by
  sorry

end AlmostIdempotent.SideResult
