/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Matrix.OrthogonalRotationBasis
public import Mathlib.Analysis.CStarAlgebra.Matrix

/-!
# Rotation-plane logarithms for the real special orthogonal group

## Implementation notes

The indexing involution describes the real invariant planes and the fixed axes.
-/

@[expose] public section

noncomputable section

open scoped Matrix

namespace Matrix

/-- An orthogonal change of basis expresses every real determinant-one matrix as
simultaneous planar rotations with principal angles. -/
theorem exists_rotation_planes {n : ℕ}
    (U : Matrix (Fin n) (Fin n) ℝ) (hu : U * U.transpose = 1) (hd : U.det = 1) :
    ∃ (Q : unitary (Matrix (Fin n) (Fin n) ℝ)) (p : Fin n → Fin n) (t : Fin n → ℝ),
      Function.Involutive p ∧ (∀ i, t (p i) = -t i) ∧ (∀ i, |t i| ≤ Real.pi) ∧
        U = Q.val * rotationPlanes p t * Q.val.conjTranspose := by
  classical
  have hunit : U ∈ unitary _ := Matrix.mem_unitaryGroup_iff.mpr (by
    simpa only [star_eq_conjTranspose, conjTranspose_eq_transpose_of_trivial] using hu)
  let L := toEuclideanCLM (𝕜 := ℝ) (n := Fin n)
  let f := Unitary.linearIsometryEquiv
    (⟨L U, Unitary.map_mem L hunit⟩ : unitary _)
  have hf : f.toLinearMap = U.toEuclideanLin := coe_toEuclideanCLM_eq_toEuclideanLin U
  obtain ⟨d⟩ := f.nonempty_rotationBasis (n := n) (by simp)
    (by rw [hf]; exact (LinearMap.det_toLpLin 2 U).trans hd)
  let b := EuclideanSpace.basisFun (Fin n) ℝ
  let Q : unitary (Matrix (Fin n) (Fin n) ℝ) :=
    ⟨b.toBasis.toMatrix d.basis.toBasis, b.toMatrix_orthonormalBasis_mem_unitary d.basis⟩
  have hQ (i j) : Q.val i j = d.basis j i := rfl
  have inter : U * Q.val = Q.val * rotationPlanes d.partner d.angle := by
    ext i j
    have hh := congrArg (fun x : EuclideanSpace ℝ (Fin n) ↦ x i) (d.action j)
    change (U *ᵥ ⇑(d.basis j)) i = _ at hh
    change (U *ᵥ ⇑(d.basis j)) i = _
    rw [hh]
    simp [Matrix.mul_apply, rotationPlanes_column _ _ d.involutive d.opposite, mul_sub,
      mul_ite, Finset.sum_sub_distrib, hQ]
    ring
  refine ⟨Q, d.partner, d.angle, d.involutive, d.opposite, d.bounded, ?_⟩
  rw [← inter, Matrix.mul_assoc, show Q.val * Q.val.conjTranspose = 1 from
    Unitary.coe_mul_star_self Q, mul_one]

/-- Rotation-plane form for a real special orthogonal matrix. The skew block on each
plane uses the principal angle. -/
theorem exists_rotation_plane_logarithm {n : ℕ} (U : Matrix (Fin n) (Fin n) ℝ)
    (hu : U * U.transpose = 1) (hd : U.det = 1) :
    ∃ (Q : unitary (Matrix (Fin n) (Fin n) ℝ)) (p : Fin n → Fin n) (t : Fin n → ℝ),
      Function.Involutive p ∧ (∀ i, t (p i) = -t i) ∧ (∀ i, |t i| ≤ Real.pi) ∧
        U = Q.val * NormedSpace.exp (of fun i j ↦ if p i = j then t i else 0) *
          Q.val.conjTranspose := by
  obtain ⟨Q, p, t, hp, ht, hb, h⟩ := exists_rotation_planes U hu hd
  exact ⟨Q, p, t, hp, ht, hb, by rwa [exp_rotationPlanes p t hp ht]⟩

end Matrix
