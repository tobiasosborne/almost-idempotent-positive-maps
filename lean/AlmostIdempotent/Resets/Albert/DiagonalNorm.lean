/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.Diagonal
public import AlmostIdempotent.Resets.AlbertRotations.Orbit
import Mathlib.Tactic.FinCases

/-!
# The isometric diagonal subalgebra of the Albert algebra

## Implementation notes

The lower norm bound uses the individual nonzero coordinate projections.
For the upper bound, add a complementary diagonal square to obtain a scalar square.
-/

@[expose] public section

namespace AlmostIdempotent.N2

private local instance : IsJBNorm Albert :=
  (HermMat.unitalJBLaws (𝕜 := Octonion) (n := 3)).toIsJBNorm

/-- Reading the diagonal entries is a left inverse of diagonal embedding. -/
@[simp] theorem albertEntries_diag (v : Diag 3) : albertEntries (albertDiag v) = v := by
  funext i
  change ((Matrix.diagonal _ i i : Octonion).fst.re) = _
  simp

/-- A self-conjugate octonion is its real part. -/
theorem oct_eq_real_of_selfAdjoint {x : Octonion} (hx : star x = x) :
    x = x.fst.re • 1 := by
  have hf := Quaternion.star_eq_self.mp (congrArg Octonion.fst hx)
  have hs : -x.snd = x.snd := congrArg Octonion.snd hx
  have hs' : (2 : ℝ) • x.snd = 0 := by
    rw [two_smul]
    exact (congrArg (· + x.snd) hs.symm).trans (neg_add_cancel _)
  apply Octonion.ext
  · simpa [← Quaternion.coe_mul_eq_smul] using hf
  · simpa using (smul_eq_zero.mp hs').resolve_left (by norm_num)

/-- A matrix with zero off-diagonal entries is recovered from its three real entries. -/
theorem albertDiag_entries {x : Albert} (hx : ∀ i j, i ≠ j → x.val i j = 0) :
    albertDiag (albertEntries x) = x := by
  apply HermMat.ext
  apply Matrix.ext
  intro i j
  change Matrix.diagonal (fun l ↦ (albertEntries x l) • (1 : Octonion)) i j = x.val i j
  by_cases h : i = j
  · subst j
    rw [Matrix.diagonal_apply_eq]
    exact (oct_eq_real_of_selfAdjoint (x.isHermitian.apply i i)).symm
  · rw [Matrix.diagonal_apply_ne _ h, hx i j h]

/-- Diagonal embedding preserves multiplication. -/
theorem albertDiag_mul (v w : Diag 3) : albertDiag (v * w) = albertDiag v * albertDiag w := by
  apply HermMat.ext
  apply Matrix.ext
  intro i j
  rw [albertDiag_mul_val]
  change Matrix.diagonal (fun l ↦ (v * w) l • (1 : Octonion)) i j =
    ((v i + v j) / 2) • Matrix.diagonal (fun l ↦ w l • (1 : Octonion)) i j
  by_cases h : i = j
  · subst j
    simp [Pi.mul_apply, smul_smul]
  · simp [Matrix.diagonal_apply_ne _ h]

/-- The diagonal unit is the Albert unit. -/
@[simp] theorem albertDiag_one : albertDiag 1 = 1 := by
  apply HermMat.ext
  change Matrix.diagonal _ = 1
  simp

/-- A nonzero idempotent has norm one by the JB square identity. -/
private theorem idempotent_norm {p : Albert} (hp : p * p = p) (h0 : p ≠ 0) : ‖p‖ = 1 := by
  have h := IsJBNorm.norm_sq p
  rw [hp] at h
  have hh : ‖p‖ * ‖p‖ = ‖p‖ := (pow_two ‖p‖).symm.trans h.symm
  have hn : ‖p‖ ≠ 0 := by exact (norm_ne_zero_iff.mpr h0)
  exact (mul_eq_left₀ hn).mp hh

/-- On the diagonal, the Albert JB norm is the coordinate supremum norm. -/
@[simp] theorem albertDiag_norm (v : Diag 3) : ‖albertDiag v‖ = ‖v‖ := by
  have hinj : Function.Injective albertDiag := (show Function.LeftInverse albertEntries albertDiag
    from albertEntries_diag).injective
  have h₁ : ‖(1 : Albert)‖ = 1 := by
    apply idempotent_norm (one_mul _)
    rw [← albertDiag_one, ← map_zero albertDiag]
    exact hinj.ne one_ne_zero
  apply le_antisymm
  · let w : Diag 3 := fun i ↦ Real.sqrt (‖v‖ ^ 2 - (v i) ^ 2)
    have hw : v * v + w * w = ‖v‖ ^ 2 • (1 : Diag 3) := by
      funext i
      have h := norm_le_pi_norm v i
      have h' : (v i) ^ 2 ≤ ‖v‖ ^ 2 := by
        simpa [Real.norm_eq_abs, sq_abs] using pow_le_pow_left₀ (norm_nonneg _) h 2
      change v i * v i + Real.sqrt _ * Real.sqrt _ = ‖v‖ ^ 2 * 1
      rw [← sq, ← sq, Real.sq_sqrt (sub_nonneg.mpr h')]
      ring
    have h := IsJBNorm.norm_sq_le (albertDiag v) (albertDiag w)
    rw [IsJBNorm.norm_sq, ← albertDiag_mul, ← albertDiag_mul, ← map_add, hw, map_smul,
      albertDiag_one, albertNorm_smul, h₁, mul_one, Real.norm_of_nonneg (sq_nonneg _)] at h
    exact le_of_sq_le_sq h (norm_nonneg _)
  · apply (pi_norm_le_iff_of_nonempty v).mpr
    intro i
    let p : Diag 3 := Pi.single i 1
    have hp : p * p = p := by ext j; by_cases h : j = i <;> simp [p, h]
    have hn : ‖albertDiag p‖ = 1 := by
      apply idempotent_norm ((albertDiag_mul p p).symm.trans (congrArg albertDiag hp))
      rw [← map_zero albertDiag]
      exact hinj.ne (fun h ↦ by simpa [p] using congrFun h i)
    have hv : v * p = (v i) • p := by ext j; by_cases h : j = i <;> simp [p, h]
    have h := IsJBNorm.norm_mul_le (albertDiag v) (albertDiag p)
    rw [← albertDiag_mul, hv, map_smul, albertNorm_smul, hn, mul_one, mul_one] at h
    exact h

/-- A frame member. -/
noncomputable def albertAtom (i : Fin 3) : Albert := albertDiag (Pi.single i 1)

/-- The unit and the first two frame members determine the action on the diagonal. -/
theorem albertAut_frame_ext (f g : Albert ≃ₗ[ℝ] Albert)
    (hu : f 1 = g 1) (h₀ : f (albertAtom 0) = g (albertAtom 0))
    (h₁ : f (albertAtom 1) = g (albertAtom 1)) (v : Diag 3) :
    f (albertDiag v) = g (albertDiag v) := by
  have eq : v = v 2 • 1 + (v 0 - v 2) • Pi.single 0 1 + (v 1 - v 2) • Pi.single 1 1 := by
    funext j
    fin_cases j <;> norm_num [Pi.single_apply] <;> ring
  rw [eq]
  unfold albertAtom at h₀ h₁
  simp only [map_add, map_smul, albertDiag_one, h₀, h₁, hu]

end AlmostIdempotent.N2
