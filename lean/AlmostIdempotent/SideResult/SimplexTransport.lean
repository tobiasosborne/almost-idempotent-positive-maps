/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexConstruction

/-!
# Near-inverse diagonal legs and their product error

## Implementation notes
The corner product is inherited from operators. The target of the decoder is the real diagonal
algebra.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- A positive unital approximately inverse pair on a concrete Jordan subspace,
`s-simplex` ⟨1⟩4 ⟨2⟩1. -/
structure DiagonalPair {d : ℕ} (C : Submodule ℝ (Herm d)) (n : ℕ) (r : ℝ) where
  /-- Forward map from the diagonal algebra. -/
  v : (Fin n → ℝ) →ₗ[ℝ] C
  /-- Readout on the represented corner. -/
  f : C →ₗ[ℝ] (Fin n → ℝ)
  /-- The concrete Jordan algebra contains its identity. -/
  unit : 1 ∈ C
  /-- The forward map preserves the unit. -/
  v_unit : (v 1 : Herm d) = 1
  /-- The readout preserves the unit. -/
  f_unit : f ⟨1, unit⟩ = 1
  /-- Order preservation on nonnegative diagonal inputs. -/
  v_pos : ∀ a, 0 ≤ a → 0 ≤ (v a : Herm d)
  /-- Each coordinate functional is positive. -/
  f_pos : ∀ x : C, 0 ≤ (x : Herm d) → 0 ≤ f x
  /-- Corner inverse error. -/
  vf : ∀ x, ‖v (f x) - x‖ ≤ r * ‖x‖
  /-- Diagonal inverse error. -/
  fv : ∀ a, ‖f (v a) - a‖ ≤ r * ‖a‖

/-- EA and B after transport through a faithful corner, ⟨1⟩4 ⟨2⟩1. -/
theorem simplexPair {n d : ℕ} (p : SimplexLegs n) (hn : 256 ≤ n)
    {P : Mat (n - 1) →ₗ[ℂ] Mat (n - 1)} (h : Inputs.Projection P) (C : Corner P d)
    {t : ℝ} (hc : Near t (fun X ↦ p.A (p.B X)) P) :
    Nonempty (DiagonalPair C.image n (t + 4 / n)) := by
  sorry

/-- Two applications of Kadison and the round-trip bounds, ⟨1⟩4 ⟨2⟩2. -/
theorem diagonalSquare {n d : ℕ} {C : Submodule ℝ (Herm d)} {r : ℝ}
    (p : DiagonalPair C n r) (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C)
    (x : C) (hx : ‖x‖ ≤ 1) :
    let q := p.f ⟨jordanMul x.val x.val, hm _ x.property _ x.property⟩ - p.f x * p.f x
    0 ≤ q ∧ ∀ i, q i ≤ 3 * r := by
  sorry

/-- Polarize the square error at x±y, ⟨1⟩4 ⟨2⟩3. -/
theorem diagonalProduct {n d : ℕ} {C : Submodule ℝ (Herm d)} {r : ℝ}
    (p : DiagonalPair C n r) (hr : 0 ≤ r) (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C)
    (x y : C) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) :
    ‖p.f ⟨jordanMul x.val y.val, hm _ x.property _ y.property⟩ - p.f x * p.f y‖ ≤ 6 * r := by
  sorry

end AlmostIdempotent.SideResult
