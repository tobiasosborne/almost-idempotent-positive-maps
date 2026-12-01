/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexConstruction.Defs
public import AlmostIdempotent.ForMathlib.Analysis.CStarAlgebra.CompletelyContractive
public import Mathlib.Analysis.CStarAlgebra.Hom

/-!
# Matrix-level bounds for the simplex round trip

## Implementation notes
Permuting the coordinate and block indices gives an isometric star homomorphism.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped CStarAlgebra ComplexOrder

/-- Reading a matrix over the diagonal algebra as a family of scalar matrices is isometric. -/
private theorem norm_diagonal_blocks {k n : ℕ} (M : CStarMatrix (Fin k) (Fin k) (Fin n → ℂ)) :
    ‖(fun t : Fin n ↦ M.map (fun x ↦ x t))‖ = ‖M‖ := by
  let E (t : Fin n) := CStarMatrix.mapₙₐ (n := Fin k)
    (Pi.evalNonUnitalStarAlgHom ℂ (fun _ : Fin n ↦ ℂ) t)
  let F : CStarMatrix (Fin k) (Fin k) (Fin n → ℂ) →⋆ₙₐ[ℂ]
      (Fin n → CStarMatrix (Fin k) (Fin k) ℂ) :=
    { toFun := fun x t ↦ E t x
      map_zero' := funext fun t ↦ map_zero (E t)
      map_add' := fun x y ↦ funext fun t ↦ map_add (E t) x y
      map_mul' := fun x y ↦ funext fun t ↦ map_mul (E t) x y
      map_smul' := fun c x ↦ funext fun t ↦ map_smul (E t) c x
      map_star' := fun x ↦ funext fun t ↦ map_star (E t) x }
  apply NonUnitalStarAlgHom.norm_map F _ M
  intro x y he
  apply CStarMatrix.ext
  intro i j
  funext t
  exact congrArg (fun Z : CStarMatrix (Fin k) (Fin k) ℂ ↦ Z i j) (congrFun he t)

/-- The absolute row sum of the amplified diagonal error is two divided by the frame size. -/
theorem SimplexLegs.amplified_gram_error {k n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n)
    (M : CStarMatrix (Fin k) (Fin k) (Fin n → ℂ)) :
    ‖M.map (fun a ↦ p.B (p.A a) - a)‖ ≤ 2 / (n : ℝ) * ‖M‖ := by
  have hn' : 256 ≤ (n : ℝ) := by exact_mod_cast hn
  have hn₀ : (n : ℂ) ≠ 0 := by exact_mod_cast (show n ≠ 0 by omega)
  have hm₀ : (n : ℂ) - 1 ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast (show n ≠ 1 by omega))
  let X (i : Fin n) := M.map (fun a ↦ a i)
  have hb (i) : ‖X i‖ ≤ ‖M‖ := (norm_le_pi_norm X i).trans_eq (norm_diagonal_blocks M)
  rw [← norm_diagonal_blocks]
  apply (pi_norm_le_iff_of_nonneg (by positivity)).mpr
  intro i
  let s := Finset.univ.erase i
  let w := ((n : ℝ) * (n - 1))⁻¹
  have hw : 0 < (n : ℝ) * (n - 1) := mul_pos (by linarith) (by linarith)
  have hi := Finset.mem_univ i
  have hcard : (s.card : ℝ) = n - 1 := by
    simp [s, Finset.card_erase_of_mem hi, Nat.cast_sub (show 1 ≤ n by omega)]
  have heq : ((M.map (fun a ↦ p.B (p.A a) - a)).map (fun a ↦ a i)) =
      (w : ℂ) • ∑ j ∈ s, (X j - X i) := by
    apply CStarMatrix.ext
    intro l m
    change p.B (p.A (M l m)) i - M l m i = _
    rw [p.gram, ← Finset.sum_erase_add _ _ hi, CStarMatrix.smul_apply]
    rw [show (∑ j ∈ s, (X j - X i)) l m = ∑ j ∈ s, (M l m j - M l m i) from
      Matrix.sum_apply _ _ _ _]
    change _ = (w : ℂ) * (∑ j ∈ s, (M l m j - M l m i))
    rw [Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul]
    have hc : (s.card : ℂ) = n - 1 := by exact_mod_cast hcard
    rw [hc]
    simp only [w, Complex.ofReal_inv, Complex.ofReal_mul, Complex.ofReal_sub,
      Complex.ofReal_natCast, Complex.ofReal_one]
    field_simp
    ring
  change ‖((M.map (fun a ↦ p.B (p.A a) - a)).map (fun a ↦ a i))‖ ≤ _
  rw [heq, norm_smul, Complex.norm_real, Real.norm_of_nonneg (inv_nonneg.mpr hw.le)]
  calc
    _ ≤ w * ∑ j ∈ s, ‖X j - X i‖ :=
      mul_le_mul_of_nonneg_left (norm_sum_le _ _) (inv_nonneg.mpr hw.le)
    _ ≤ w * ∑ _j ∈ s, (‖M‖ + ‖M‖) := by
      apply mul_le_mul_of_nonneg_left _ (inv_nonneg.mpr hw.le)
      apply Finset.sum_le_sum
      intro j _
      exact (norm_sub_le _ _).trans (add_le_add (hb _) (hb _))
    _ = _ := by
      rw [Finset.sum_const, nsmul_eq_mul, hcard]
      dsimp [w]
      field_simp [show (n : ℝ) - 1 ≠ 0 by linarith, show (n : ℝ) ≠ 0 by linarith]
      ring

end AlmostIdempotent.SideResult
