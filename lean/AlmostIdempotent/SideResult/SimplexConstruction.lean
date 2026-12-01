/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexConstruction.Frame
public import AlmostIdempotent.SideResult.SimplexConstruction.Amplification
public import AlmostIdempotent.SideResult.SimplexConstruction.Real

/-!
# The simplex measure-and-prepare channel

## Implementation notes
The legs are completely positive maps into and out of the complex diagonal algebra.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped CStarAlgebra ComplexOrder

/-- Obtain A and B from the regular simplex frame, `s-simplex` ⟨1⟩1 ⟨2⟩1. -/
theorem simplexLegs (n : ℕ) (hn : 256 ≤ n) : Nonempty (SimplexLegs n) :=
  simplexLegsOfFrame n hn

/-- Amplified defect estimate for AB by the absolute row sums of I−BA, ⟨2⟩2. -/
theorem simplexChannel {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n) :
    ∃ Ψ : Mat (n - 1) →CP Mat (n - 1), (∀ X, Ψ X = p.A (p.B X)) ∧ Ψ 1 = 1 ∧
      ∀ (k : ℕ) (M : CStarMatrix (Fin k) (Fin k) (Mat (n - 1))),
        ‖M.map (fun X ↦ Ψ (Ψ X) - Ψ X)‖ ≤ 2 / (n : ℝ) * ‖M‖ := by
  let Ψ : Mat (n - 1) →CP Mat (n - 1) :=
    { p.A.toLinearMap.comp p.B.toLinearMap with
      map_cstarMatrix_nonneg' := fun _ M hM ↦
        p.A.map_cstarMatrix_nonneg _ (p.B.map_cstarMatrix_nonneg M hM) }
  refine ⟨Ψ, fun _ ↦ rfl, ?_, ?_⟩
  · change p.A (p.B 1) = 1
    rw [p.B_unit, p.A_unit]
  · intro k M
    let N := M.map p.B
    let R := N.map (fun a ↦ p.B (p.A a) - a)
    have hmap : M.map (fun X ↦ Ψ (Ψ X) - Ψ X) = R.map p.A := by
      apply CStarMatrix.ext
      intro i j
      exact (map_sub p.A _ _).symm
    rw [hmap]
    exact (CStarMatrix.norm_map_le_of_unital p.A p.A_unit R).trans
      ((p.amplified_gram_error hn N).trans (mul_le_mul_of_nonneg_left
        (CStarMatrix.norm_map_le_of_unital p.B p.B_unit M) (by positivity)))

/-- AD⁻¹B on hermitians is a rank-n idempotent near AB, `s-simplex` ⟨1⟩2. -/
theorem simplexProjection {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n) :
    ∃ Q : Herm (n - 1) →ₗ[ℝ] Herm (n - 1), (∀ x, Q (Q x) = Q x) ∧
      Module.finrank ℝ (LinearMap.range Q) = n ∧
      ∀ x, ‖(Q x : Mat (n - 1)) - p.A (p.B x)‖ ≤ 2 / ((n : ℝ) - 2) * ‖x‖ := by
  let D := p.readout.comp p.prepare
  have hn' : 256 ≤ (n : ℝ) := by exact_mod_cast hn
  have hn₀ : 0 < (n : ℝ) := by linarith
  have hsmall : 2 / (n : ℝ) < 1 := (div_lt_iff₀ hn₀).mpr (by linarith)
  have inj : Function.Injective D := by
    apply (injective_iff_map_eq_zero _).2
    intro a ha
    by_contra hne
    have H := p.gram_error hn a
    change ‖D a - a‖ ≤ _ at H
    rw [ha, zero_sub, norm_neg] at H
    exact (not_lt_of_ge H) (by simpa using mul_lt_mul_of_pos_right hsmall (norm_pos_iff.mpr hne))
  let e := LinearEquiv.ofInjectiveEndo D inj
  let Q := p.prepare.comp (e.symm.toLinearMap.comp p.readout)
  have fix (a : Fin n → ℝ) : Q (p.prepare a) = p.prepare a :=
    congrArg p.prepare (e.symm_apply_apply a)
  refine ⟨Q, fun x ↦ fix _, ?_, ?_⟩
  · have eqr : LinearMap.range Q = LinearMap.range p.prepare := by
      ext x
      constructor
      · rintro ⟨y, rfl⟩
        exact ⟨_, rfl⟩
      · rintro ⟨a, rfl⟩
        exact ⟨_, fix a⟩
    rw [eqr, LinearMap.finrank_range_of_inj (show Function.Injective p.prepare from
      fun x y h ↦ inj (congrArg p.readout h))]
    simp
  · intro x
    let a := e.symm (p.readout x)
    have ha : D a = p.readout x := e.apply_symm_apply _
    have H := p.gram_error hn a
    change ‖D a - a‖ ≤ _ at H
    rw [ha, norm_sub_rev] at H
    have bound := norm_sub_le_norm_sub_add_norm_sub a (p.readout x) 0
    simp only [sub_zero] at bound
    rw [← p.prepare_readout]
    change ‖p.prepare a - p.prepare (p.readout x)‖ ≤ _
    rw [← map_sub]
    apply (p.norm_prepare _).trans
    rw [div_mul_eq_mul_div, le_div_iff₀ (by linarith : 0 < (n : ℝ) - 2)]
    rw [div_mul_eq_mul_div, le_div_iff₀ hn₀] at H
    nlinarith [mul_le_mul_of_nonneg_right bound hn₀.le,
      mul_le_mul_of_nonneg_right (p.norm_readout x) (show (0 : ℝ) ≤ 2 by norm_num)]

end AlmostIdempotent.SideResult
