/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.DiscardEstimates
public import AlmostIdempotent.Structure.ColumnCompression.Support

/-!
# Projection and corner costs in a discarded product

## Implementation notes

On old inputs the projection acts directly on the old inclusion. The product in the
enlarged corner is compared to the ambient product at the unprojected inputs.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

variable [∀ n, HermMat.StandardCase K n]
variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}

attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- On old inputs the projection changes the inclusion by at most twice the grid scale. -/
theorem project_padded (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) (x : HermMat K D.n) :
    let U := D.map re (sandwich (oldFrame K D.n).matrix x)
    ‖(U : A) - D.old x‖ ≤ 2 * grid h * ‖x‖ ∧ ‖U‖ ≤ 4 * ‖x‖ := by
  let U := D.map re (sandwich (oldFrame K D.n).matrix x)
  have he : (U : A) = d.Q (insert D.j D.S) (D.old x) :=
    congrArg (d.Q _) (raw_padded D re x)
  have H := anchorBounds d
  have hs := H.nonneg
  have ha := D.old_le x
  have hU : ‖(U : A) - D.old x‖ ≤ 2 * grid h * ‖x‖ := by
    rw [he]
    have hx := projectOld d D.S D.newVertex (D.α x)
    change ‖d.Q _ (D.old x) - D.old x‖ ≤ grid h * ‖D.old x‖ at hx
    refine hx.trans ?_
    grw [ha]
    exact le_of_eq (by ring)
  refine ⟨hU, ?_⟩
  change ‖(U : A)‖ ≤ _
  grw [norm_le_norm_sub_add _ (D.old x), hU, ha, H.small]
  linarith [norm_nonneg x]

/-- Comparison of the enlarged corner product to an ambient product with perturbed inputs. -/
theorem corner_change (D : AdaptedColumn d K) (U W : d.B (insert D.j D.S)) (y z : A) :
    ‖(d.diamond _ U W : A) - m y z‖ ≤
      cornerD * h * ‖U‖ * ‖W‖ + 2 * ‖(U : A) - y‖ * ‖W‖ + 2 * ‖y‖ * ‖(W : A) - z‖ := by
  have he : m (U : A) W - m y z = m ((U : A) - y) W + m y ((W : A) - z) := by simp [map_sub]
  have hc := (cornerAlgebra d _ (Finset.insert_nonempty D.j D.S)).2.2 U W
  grw [norm_sub_le_norm_sub_add_norm_sub _ (m (U : A) W), hc, he, norm_add_le,
    d.mul_bound ((U : A) - y), d.mul_bound y]
  change _ ≤ cornerD * h * ‖U‖ * ‖W‖ + 2 * ‖(U : A) - y‖ * ‖(W : A)‖ + _
  linarith

/-- Old-old products use the ambient defect of the original inclusion and the projection
error on the two old inputs and their old source product. -/
theorem padded_product_bound (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ)
    (x y : HermMat K D.n) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) :
    let pad := sandwich (oldFrame K D.n).matrix
    ‖d.diamond _ (D.map re (pad x)) (D.map re (pad y)) - D.map re (pad x * pad y)‖ ≤
      100 * grid h := by
  let pad := sandwich (oldFrame K D.n).matrix
  let w := (D.map re).comp pad
  have he : pad x * pad y = pad (x * y) := ((oldFrame K D.n).sandwich_mul x y).symm
  obtain ⟨px, nx⟩ := project_padded D re x
  obtain ⟨py, ny⟩ := project_padded D re y
  obtain ⟨pp, _⟩ := project_padded D re (x * y)
  change ‖(w x : A) - D.old x‖ ≤ _ at px
  change ‖(w y : A) - D.old y‖ ≤ _ at py
  change ‖(w (x * y) : A) - D.old (x * y)‖ ≤ _ at pp
  change ‖w x‖ ≤ _ at nx
  change ‖w y‖ ≤ _ at ny
  have hp := (HermMat.unitalJBLaws (𝕜 := K) (n := D.n)).norm_mul_le x y
  have H := anchorBounds d
  have hs := H.nonneg
  have hC := corner_change D (w x) (w y) (D.old x) (D.old y)
  change ‖(d.diamond _ (w x) (w y) : A) - (D.map re (pad x * pad y) : A)‖ ≤ _
  rw [he, norm_sub_rev]
  change ‖(w (x * y) : A) - (d.diamond _ (w x) (w y) : A)‖ ≤ _
  grw [norm_sub_le_norm_sub_add_norm_sub _ (D.old (x * y)), pp,
    norm_sub_le_norm_sub_add_norm_sub (D.old (x * y)) (m (D.old x) (D.old y)),
    norm_sub_rev (D.old (x * y)), D.old_product, norm_sub_rev (m (D.old x) (D.old y)), hC,
    H.corner, px, py, nx, ny, D.old_le, hp, hx, hy]
  linarith

end AlmostIdempotent.N2.ColumnCompression
