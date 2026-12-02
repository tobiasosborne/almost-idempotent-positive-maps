/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Matrix.InvariantPlane
public import AlmostIdempotent.ForMathlib.Analysis.Matrix.RotationPlanes

/-!
# An orthonormal rotation basis for an orientation-preserving isometry

## Implementation notes

Split off a two-dimensional invariant plane of determinant one. Both restrictions
preserve orientation, so their bases can be constructed separately and concatenated.
-/

@[expose] public section

noncomputable section

open Module Matrix

namespace Matrix

/-- Each column is supported on its own index and its partner. -/
theorem rotationPlanes_column {n : ℕ} (p : Fin n → Fin n) (t : Fin n → ℝ)
    (hp : Function.Involutive p) (ht : ∀ i, t (p i) = -t i) (i j : Fin n) :
    rotationPlanes p t i j =
      (if j = i then Real.cos (t j) else 0) - (if p j = i then Real.sin (t j) else 0) := by
  have he : p i = j ↔ p j = i := ⟨fun h ↦ h ▸ (hp i), fun h ↦ h ▸ (hp j)⟩
  change Real.cos (t i) * (1 : Matrix _ _ ℝ) i j +
    Real.sin (t i) * (1 : Matrix _ _ ℝ) (p i) j = _
  rw [sub_eq_add_neg]
  congr 1
  · by_cases h : j = i
    · subst j
      simp
    · simp [h, Ne.symm h]
  · by_cases h : p j = i
    · have hsin := ht j
      rw [h] at hsin
      simp [Matrix.one_apply, he.mpr h, h, hsin]
    · simp [he, h]

end Matrix

namespace LinearIsometryEquiv

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- An orthonormal basis decomposing a real isometry into simultaneous plane rotations. -/
structure RotationBasis (f : E ≃ₗᵢ[ℝ] E) (ι : Type*) [Fintype ι] where
  /-- The real orthonormal coordinates. -/
  basis : OrthonormalBasis ι ℝ E
  /-- The partner index of each coordinate. -/
  partner : ι → ι
  /-- The signed angle in each row. -/
  angle : ι → ℝ
  /-- Coordinates are paired in both directions. -/
  involutive : Function.Involutive partner
  /-- The second row of a plane uses the opposite angle. -/
  opposite : ∀ i, angle (partner i) = -angle i
  /-- All angles are principal. -/
  bounded : ∀ i, |angle i| ≤ Real.pi
  /-- The image of each column in the chosen coordinates. -/
  action : ∀ i, f (basis i) = Real.cos (angle i) • basis i - Real.sin (angle i) • basis (partner i)

namespace RotationBasis

variable {f : E ≃ₗᵢ[ℝ] E} {ι κ : Type*} [Fintype ι] [Fintype κ]

/-- Transport the rotation blocks across a bijection of their indices. -/
def reindex (d : RotationBasis f ι) (e : ι ≃ κ) : RotationBasis f κ where
  basis := d.basis.reindex e
  partner i := e (d.partner (e.symm i))
  angle i := d.angle (e.symm i)
  involutive i := by simp [d.involutive _]
  opposite i := by simp [d.opposite]
  bounded i := d.bounded _
  action i := by simp [OrthonormalBasis.reindex_apply, d.action]

/-- Join rotation bases on complementary invariant subspaces. -/
def join [FiniteDimensional ℝ E] (W : Submodule ℝ E) (h : ∀ x ∈ W, f x ∈ W)
    (d : RotationBasis (f.restrictInvariant W h) ι)
    (c : RotationBasis (f.restrictInvariant Wᗮ (f.invariant_orthogonal W h)) κ) :
    RotationBasis f (ι ⊕ κ) where
  basis := (d.basis.prod c.basis).map W.orthogonalDecomposition.symm
  partner := Sum.map d.partner c.partner
  angle := Sum.elim d.angle c.angle
  involutive i := by cases i <;> simp [d.involutive _, c.involutive _]
  opposite i := by cases i <;> simp [d.opposite, c.opposite]
  bounded i := by cases i with | inl i => exact d.bounded i | inr i => exact c.bounded i
  action i := by
    cases i with
    | inl i => simpa using congrArg Subtype.val (d.action i)
    | inr i => simpa using congrArg Subtype.val (c.action i)

end RotationBasis

/-- Construct the rotation basis of a special orthogonal operator in dimensions zero to two. -/
private theorem rotationBasis_small [FiniteDimensional ℝ E] {n : ℕ} (hn : finrank ℝ E = n)
    (hsmall : n ≤ 2) (f : E ≃ₗᵢ[ℝ] E) (hd : f.toLinearMap.det = 1) :
    Nonempty (RotationBasis f (Fin n)) := by
  classical
  let b := (stdOrthonormalBasis ℝ E).reindex (finCongr hn)
  let A := f.toLinearMap.toMatrix b.toBasis b.toBasis
  have hu := Matrix.mem_unitaryGroup_iff.mp (f.toMatrix_mem_unitaryGroup b b)
  obtain ⟨p, t, hp, ht, hb, hA⟩ := exists_rotation_planes_of_le_two hsmall A
    (by simpa only [star_eq_conjTranspose, conjTranspose_eq_transpose_of_trivial] using hu)
    (by simpa only [A, LinearMap.det_toMatrix] using hd)
  refine ⟨⟨b, p, t, hp, ht, hb, fun j ↦ ?_⟩⟩
  apply b.toBasis.repr.injective
  ext i
  have hh := congrArg (fun M : Matrix (Fin n) (Fin n) ℝ ↦ M i j) hA
  change b.toBasis.repr (f (b.toBasis j)) i = b.toBasis.repr
    (Real.cos (t j) • b.toBasis j - Real.sin (t j) • b.toBasis (p j)) i
  rw [_root_.map_sub, _root_.map_smul, _root_.map_smul]
  simp only [Finsupp.sub_apply, Finsupp.smul_apply, Basis.repr_self,
    Finsupp.single_apply, smul_eq_mul, mul_ite, mul_one, mul_zero]
  simp only [A, LinearMap.toMatrix_apply, rotationPlanes_column p t hp ht] at hh
  exact hh

/-- Every orientation-preserving isometry of a finite-dimensional real inner product
space has an orthonormal basis of rotation planes and fixed axes. -/
theorem nonempty_rotationBasis [FiniteDimensional ℝ E] {n : ℕ} (hn : finrank ℝ E = n)
    (f : E ≃ₗᵢ[ℝ] E) (hd : f.toLinearMap.det = 1) : Nonempty (RotationBasis f (Fin n)) := by
  induction n using Nat.strong_induction_on generalizing E with
  | ind n ih =>
    by_cases hsmall : n ≤ 2
    · exact rotationBasis_small hn hsmall f hd
    obtain ⟨W, h, hdim, hdet⟩ := f.exists_invariant_rotation_plane (by omega)
    have hsum := W.finrank_add_finrank_orthogonal
    obtain ⟨d⟩ := rotationBasis_small hdim (by decide) _ hdet
    obtain ⟨c⟩ := ih (finrank ℝ Wᗮ) (by omega) rfl
      (f.restrictInvariant Wᗮ (f.invariant_orthogonal W h))
      (by simpa only [hdet, one_mul, hd] using f.det_restrictInvariant_mul W h)
    exact ⟨(d.join W h c).reindex (finSumFinEquiv.trans (finCongr (by omega)))⟩

end LinearIsometryEquiv
