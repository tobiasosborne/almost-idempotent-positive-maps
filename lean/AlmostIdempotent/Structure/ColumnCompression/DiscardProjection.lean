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

end AlmostIdempotent.N2.ColumnCompression
