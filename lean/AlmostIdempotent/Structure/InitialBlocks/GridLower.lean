/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.GridComponents

/-!
# Lower bound for the projected triangle coordinates

## Implementation notes

Apply the norm bound of a single spectral projection to the total corner vector.
The three-letter grid word recovers any chosen term with total error at most forty-eight
grid tolerances on the source unit sphere.
-/

@[expose] public section

namespace AlmostIdempotent.N2.TriangleGrid

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- On a source contraction, a component of target norm at least one twelfth forces the
projected sum to have norm at least one five-thousandth. -/
theorem sum_lower (b : Fin 3 → Finset (Fin r)) (hb : Pairwise fun i j ↦ Disjoint (b i) (b j))
    (y : Fin 6 → A) (fix : ∀ u, (letter u).eval d b (y u) = y u) (bound : ∀ u, ‖y u‖ ≤ 8)
    (u : Fin 6) (hu : 1 / 12 ≤ ‖y u‖) : 1 / 5000 ≤ ‖d.Q (Finset.univ.biUnion b) (∑ v, y v)‖ := by
  let Q := d.Q (Finset.univ.biUnion b)
  let T := (letter u).eval d b
  have H (v) : ‖T (Q (y v)) - (if u = v then y v else 0)‖ ≤ grid h * 8 :=
    (recover d b hb u v (y v) (fix v)).trans (mul_le_mul_of_nonneg_left (bound v)
      (d.nonneg.trans (Links.gridBounds d).1))
  have hm := norm_sum_le_of_le Finset.univ (fun v _ ↦ H v)
  simp only [Finset.sum_sub_distrib, ← map_sum, Finset.sum_ite_eq, Finset.mem_univ, ite_true,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_ofNat] at hm
  have normT (x : A) : ‖T x‖ ≤ 320 * ‖x‖ := by
    dsimp only [T]
    cases letter u with
    | corner S => exact (cornerProjection d _).2.2.1 _
    | mixed S U h =>
      exact ((mixedProjection d _ _ (disjoint_supports b hb h)).2.1 x).trans
        (mul_le_mul_of_nonneg_right (by norm_num [mixNorm]) (norm_nonneg _))
    | multiplier S =>
      exact ((GridInterpolation.multiplier d (S.biUnion b)).le_opNorm x).trans
        (mul_le_mul_of_nonneg_right ((GridInterpolation.norm_multiplier d _).trans (by norm_num))
          (norm_nonneg _))
  have ht := norm_sub_norm_le (y u) (T (Q (∑ v, y v)))
  rw [norm_sub_rev] at ht
  change 1 / 5000 ≤ ‖Q (∑ v, y v)‖
  linarith [normT (Q (∑ v, y v)), (Links.gridBounds d).2.2]

end AlmostIdempotent.N2.TriangleGrid
