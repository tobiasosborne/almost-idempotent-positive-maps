/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Composition.Anticommutation
public import Mathlib.Analysis.InnerProductSpace.Adjoint

/-!
# Orthogonality of the Clifford multipliers

The product of two different skew generators is again skew-adjoint,
so its real quadratic form vanishes.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped RealInnerProductSpace

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]

/-- A skew-orthogonal Clifford family augmented by the identity is orthogonal on each
common input, since mixed products are skew-adjoint. -/
theorem clifford_inner {n : ℕ} (J : Fin n → V →L[ℝ] V)
    (hg : ∀ i, Clifford.Generator (J i))
    (ha : ∀ i j, i < j → J i * J j = -(J j * J i)) (i j : Fin (n + 1)) (y : V) :
    ⟪Fin.cons (α := fun _ ↦ V →L[ℝ] V) 1 J i y,
      Fin.cons (α := fun _ ↦ V →L[ℝ] V) 1 J j y⟫ = if i = j then ‖y‖ ^ 2 else 0 := by
  have hskew (A : V →L[ℝ] V) (hs : star A = -A) : ⟪y, A y⟫ = 0 := by
    have hh := A.adjoint_inner_left y y
    change ⟪star A y, y⟫ = _ at hh
    rw [hs, neg_apply, inner_neg_left, real_inner_comm y] at hh
    linarith
  have hboth (s t : Fin n) (hst : s ≠ t) : star (J s * J t) = -(J s * J t) := by
    rw [star_mul, (hg t).skew, (hg s).skew, neg_mul_neg]
    rcases lt_or_gt_of_ne hst with h | h
    · rw [ha s t h, neg_neg]
    · exact ha t s h
  refine Fin.cases ?_ (fun s ↦ ?_) i <;> refine Fin.cases ?_ (fun t ↦ ?_) j
  · simp
  · simpa [(Fin.succ_ne_zero t).symm] using hskew (J t) (hg t).skew
  · simpa [real_inner_comm y] using hskew (J s) (hg s).skew
  · simp only [Fin.cons_succ, Fin.succ_inj]
    by_cases h : s = t
    · subst t
      have hh : star (J s) * J s = 1 := by rw [(hg s).skew, neg_mul, (hg s).square, neg_neg]
      have hnorm := (J s).norm_map_iff_adjoint_comp_self.mpr hh y
      simp [hnorm]
    · simp only [h, ite_false]
      rw [← ContinuousLinearMap.adjoint_inner_right]
      change ⟪y, star (J s) (J t y)⟫ = 0
      rw [(hg s).skew, neg_apply, inner_neg_right]
      simpa using congrArg Neg.neg (hskew (J s * J t) (hboth s t h))

end AlmostIdempotent.N2
