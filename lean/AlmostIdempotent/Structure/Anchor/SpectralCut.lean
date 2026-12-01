/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.JordanRequirements

/-!
# Rounding in a classical Hermitian spectral frame

The norm identity in the spectral input is existential in the eigenbasis. Comparing two
diagonalizations entrywise gives the identity in any specified eigenbasis, without using a
determinant over the quaternions.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open Matrix

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n : ℕ}

/-- Square matrices indexing a single spectral frame. -/
private abbrev Mat (K : Type) (n : ℕ) := Matrix (Fin n) (Fin n) K

/-- Hermitian matrix with prescribed real diagonal in the columns of a frame. -/
private noncomputable def framed (U : Mat K n) (f : Fin n → ℝ) : HermMat K n :=
  let D := diagonal (fun i ↦ f i • (1 : K))
  ⟨U * D * U.conjTranspose, by
    have hD : D.IsHermitian := isHermitian_diagonal_of_self_adjoint _ (by ext; simp)
    simp [IsHermitian, conjTranspose_mul, hD.eq, mul_assoc]⟩

/-- Subtract two diagonals before conjugating into their common frame. -/
private theorem framed_sub (U : Mat K n) (f g : Fin n → ℝ) :
    framed U (f - g) = framed U f - framed U g := by
  apply HermMat.ext
  change _ * diagonal _ * _ = _ * diagonal _ * _ - _ * diagonal _ * _
  simp only [Pi.sub_apply, sub_smul]
  rw [← Matrix.sub_mul, ← Matrix.mul_sub, ← diagonal_sub]

/-- Jordan multiplication is coordinatewise in an orthonormal spectral frame. -/
private theorem framed_mul (U : Mat K n) (hu : U.conjTranspose * U = 1) (f g : Fin n → ℝ) :
    framed U f * framed U g = framed U (f * g) := by
  let D := fun f : Fin n → ℝ ↦ diagonal (fun i ↦ f i • (1 : K))
  have h (f g : Fin n → ℝ) : (framed U f).val * (framed U g).val = (framed U (f * g)).val := by
    change U * D f * U.conjTranspose * (U * D g * U.conjTranspose) = U * D (f * g) * U.conjTranspose
    calc
      _ = U * D f * (U.conjTranspose * U) * D g * U.conjTranspose := by simp [mul_assoc]
      _ = _ := by
        rw [hu, mul_one, mul_assoc U, diagonal_mul_diagonal]
        simp [D, ← Algebra.algebraMap_eq_smul_one, Pi.mul_def]
  apply HermMat.ext
  rw [HermMat.mul_val, h, h, mul_comm g f, ← two_smul ℝ, smul_smul]
  norm_num

omit [StarModule ℝ K] in
/-- In an intertwiner of real diagonal matrices, an entry can only connect equal values. -/
private theorem values_le [Nontrivial K] (W : Mat K n) (f g : Fin n → ℝ)
    (hu : W * W.conjTranspose = 1)
    (he : diagonal (fun i ↦ f i • (1 : K)) * W = W * diagonal (fun j ↦ g j • 1)) :
    ‖f‖ ≤ ‖g‖ := by
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg g)).2
  intro i
  have hex : ∃ j, W i j ≠ 0 := by
    by_contra! h
    have hh := congrArg (fun M : Mat K n ↦ M i i) hu
    simp [Matrix.mul_apply, h] at hh
  obtain ⟨j, hj⟩ := hex
  have hh := congrArg (fun M : Mat K n ↦ M i j) he
  simp only [diagonal_mul, mul_diagonal, smul_mul_assoc, one_mul, mul_smul_comm, mul_one] at hh
  have hz : (f i - g j) • W i j = 0 := by rw [sub_smul, hh, sub_self]
  rw [sub_eq_zero.mp ((smul_eq_zero.mp hz).resolve_right hj)]
  exact norm_le_pi_norm g j

variable [∀ n, HermMat.StandardCase K n]

/-- In every unitary frame, the JB norm of a real diagonal is its supremum norm. -/
private theorem norm_framed [Nontrivial K] (spec : HermitianSpectralTheorem K)
    (U : Matrix (Fin n) (Fin n) K) (hu : U * U.conjTranspose = 1) (hu' : U.conjTranspose * U = 1)
    (f : Fin n → ℝ) : ‖framed U f‖ = ‖f‖ := by
  obtain ⟨V, g, hv, hv', he, hn⟩ := spec n (framed U f)
  let D := fun f : Fin n → ℝ ↦ diagonal (fun i ↦ f i • (1 : K))
  change U * D f * U.conjTranspose = V * D g * V.conjTranspose at he
  have compare (U V : Mat K n) (f g : Fin n → ℝ) (hu' : U.conjTranspose * U = 1)
      (hv : V * V.conjTranspose = 1) (hv' : V.conjTranspose * V = 1)
      (he : U * D f * U.conjTranspose = V * D g * V.conjTranspose) : ‖f‖ ≤ ‖g‖ := by
    apply values_le (U.conjTranspose * V)
    · simp [conjTranspose_mul, mul_assoc, ← mul_assoc V, hv, hu']
    · calc
        D f * (U.conjTranspose * V) = (U.conjTranspose * U) * D f * U.conjTranspose * V := by
          simp [hu', mul_assoc]
        _ = U.conjTranspose * (U * D f * U.conjTranspose) * V := by simp [mul_assoc]
        _ = (U.conjTranspose * V) * D g * (V.conjTranspose * V) := by rw [he]; simp [mul_assoc]
        _ = _ := by simp [hv', D]
  rw [hn]
  exact le_antisymm (compare V U g f hv' hu hu' he.symm) (compare U V f g hu' hv hv' he)

/-- Cutting the spectrum of an almost idempotent at a half moves it by at most twice its
square defect. This estimate holds in the original Jordan norm. -/
theorem exists_idempotent_near [Nontrivial K] (spec : HermitianSpectralTheorem K)
    (x : HermMat K n) : ∃ c : HermMat K n, c * c = c ∧ ‖c - x‖ ≤ 2 * ‖x * x - x‖ := by
  obtain ⟨U, f, hu, hu', hx, _⟩ := spec n x
  have he : x = framed U f := HermMat.ext hx
  let g := fun i ↦ if (2 : ℝ)⁻¹ ≤ f i then (1 : ℝ) else 0
  refine ⟨framed U g, ?_, ?_⟩
  · rw [framed_mul U hu']
    congr 1
    ext i
    by_cases hi : (2 : ℝ)⁻¹ ≤ f i <;> simp [g, hi]
  rw [he, framed_mul U hu', ← framed_sub, ← framed_sub, norm_framed spec U hu hu',
    norm_framed spec U hu hu']
  apply (pi_norm_le_iff_of_nonneg (by positivity)).2
  intro i
  have h := norm_le_pi_norm (f * f - f) i
  simp only [Pi.sub_apply, Pi.mul_apply, Real.norm_eq_abs] at h ⊢
  rw [show f i * f i - f i = f i * (f i - 1) by ring, abs_mul] at h
  by_cases hi : (2 : ℝ)⁻¹ ≤ f i
  · simp only [g, hi, ↓reduceIte]
    rw [abs_sub_comm (1 : ℝ)]
    nlinarith [mul_nonneg (show 0 ≤ |f i| - 1 / 2 by linarith [le_abs_self (f i)])
      (abs_nonneg (f i - 1))]
  · simp [g, hi]
    nlinarith [mul_nonneg (abs_nonneg (f i))
      (show 0 ≤ |f i - 1| - 1 / 2 by linarith [neg_le_abs (f i - 1)])]

/-- A norm-one classical matrix has a maximizing eigenprojection of rank one. -/
theorem maximizingRankOne [Nontrivial K] (spec : HermitianSpectralTheorem K)
    (x : HermMat K n) (hx : ‖x‖ = 1) :
    ∃ p : HermMat K n, RankOne p ∧ ‖p‖ = 1 ∧ (x * p = p ∨ x * p = -p) := by
  obtain ⟨U, f, hu, hu', he, hn⟩ := spec n x
  have hf : ‖f‖ = 1 := hn.symm.trans hx
  obtain ⟨j, hj⟩ : ∃ j, ‖f j‖ = 1 := by
    by_contra! h
    have hh := (pi_norm_lt_iff zero_lt_one).2 (fun j ↦
      lt_of_le_of_ne ((norm_le_pi_norm f j).trans hf.le) (h j))
    linarith
  let v : Fin n → ℝ := fun i ↦ if i = j then 1 else 0
  have hv : ‖v‖ = 1 := le_antisymm ((pi_norm_le_iff_of_nonneg zero_le_one).2 (fun i ↦ by
    by_cases h : i = j <;> simp [v, h])) (by simpa [v] using norm_le_pi_norm v j)
  refine ⟨framed U v, ⟨fun i ↦ U i j, ?_, ?_⟩, (norm_framed spec U hu hu' v).trans hv, ?_⟩
  · have hh := congrArg (fun M : Mat K n ↦ M j j) hu'
    change (U.conjTranspose * U) j j = (1 : Matrix _ _ K) j j at hh
    simpa only [Matrix.mul_apply, Matrix.conjTranspose_apply, Matrix.one_apply_eq] using hh
  · intro a b
    change (U * diagonal (fun i ↦ v i • (1 : K)) * U.conjTranspose) a b = _
    rw [Matrix.mul_apply]
    simp [mul_diagonal, v, ite_smul, mul_ite, ite_mul, conjTranspose_apply]
  · have H : x = framed U f := HermMat.ext he
    rw [H, framed_mul U hu']
    rw [Real.norm_eq_abs, abs_eq (by norm_num : (0 : ℝ) ≤ 1)] at hj
    rcases hj with hj | hj
    · left
      congr 1
      ext i
      by_cases h : i = j <;> simp [v, h, hj]
    · right
      have hh : f * v = 0 - v := by
        ext i
        by_cases h : i = j <;> simp [v, h, hj]
      rw [hh, framed_sub]
      have hzero : framed U 0 = 0 := HermMat.ext (by simp [framed])
      simp [hzero]

/-- Unitary conjugation on the Hermitian carrier. -/
private def conjugate (U : Mat K n) (x : HermMat K n) : HermMat K n :=
  ⟨U * x.val * U.conjTranspose, by
    simp [IsHermitian, conjTranspose_mul, x.isHermitian.eq, mul_assoc]⟩

/-- A unitary change of source basis preserves the Jordan norm and product. -/
theorem unitaryChange [Nontrivial K] (spec : HermitianSpectralTheorem K)
    (U : Matrix (Fin n) (Fin n) K) (hu : U * U.conjTranspose = 1) (hu' : U.conjTranspose * U = 1) :
    ∃ f : HermMat K n ≃ₗᵢ[ℝ] HermMat K n, f 1 = 1 ∧ (∀ x y, f (x * y) = f x * f y) ∧
      ∀ x, (f x).val = U * x.val * U.conjTranspose := by
  let f : HermMat K n ≃ₗᵢ[ℝ] HermMat K n := {
    toFun := conjugate U
    invFun := conjugate U.conjTranspose
    left_inv := fun x ↦ HermMat.ext (by
      simp [conjugate, mul_assoc, ← mul_assoc U.conjTranspose, hu'])
    right_inv := fun x ↦ HermMat.ext (by
      simp [conjugate, mul_assoc, ← mul_assoc U, hu])
    map_add' := fun x y ↦ HermMat.ext (by simp [conjugate, mul_add, add_mul])
    map_smul' := fun t x ↦ HermMat.ext (by simp [conjugate])
    norm_map' := fun x ↦ by
      obtain ⟨V, g, hv, hv', he, hn⟩ := spec n x
      have hh : conjugate U x = framed (U * V) g := HermMat.ext (by
        simp [conjugate, framed, he, conjTranspose_mul, mul_assoc])
      change ‖conjugate U x‖ = ‖x‖
      rw [hh, hn]
      apply norm_framed spec
      · simp [conjTranspose_mul, mul_assoc, ← mul_assoc V, hv, hu]
      · simp [conjTranspose_mul, mul_assoc, ← mul_assoc U.conjTranspose, hu', hv'] }
  refine ⟨f, HermMat.ext (by simp [f, conjugate, hu]), ?_, fun _ ↦ rfl⟩
  intro x y
  apply HermMat.ext
  change (conjugate U (x * y)).val = (conjugate U x * conjugate U y).val
  simp [conjugate, add_mul, mul_add, mul_assoc,
    ← mul_assoc U.conjTranspose U, hu']

/-- Conjugation by a Hermitian symmetry realizes the quadratic expression in the reflection
test, with multiplication inside the Hermitian carrier interpreted as the Jordan product. -/
theorem reflectionChange [Nontrivial K] (spec : HermitianSpectralTheorem K)
    (z : HermMat K n) (hz : z * z = 1) :
    ∃ f : HermMat K n ≃ₗᵢ[ℝ] HermMat K n, f 1 = 1 ∧ (∀ x y, f (x * y) = f x * f y) ∧
      ∀ p, f p = (2 : ℝ) • (z * (z * p)) - p := by
  have zz : z.val * z.val = 1 := by
    have hh := congrArg HermMat.val hz
    simpa [← two_smul ℝ, smul_smul] using hh
  obtain ⟨f, hf, hm, he⟩ := unitaryChange spec z.val
    (by simpa [z.isHermitian.eq] using zz) (by simpa [z.isHermitian.eq] using zz)
  refine ⟨f, hf, hm, ?_⟩
  intro p
  apply HermMat.ext
  rw [he, z.isHermitian.eq]
  simp only [HermMat.sub_val, HermMat.smul_val, HermMat.mul_val, smul_smul,
    mul_inv_cancel₀ (by norm_num : (2 : ℝ) ≠ 0), one_smul, mul_smul_comm, smul_mul_assoc,
    mul_add, add_mul, ← mul_assoc z.val z.val, mul_assoc p.val z.val z.val, zz, one_mul, mul_one]
  rw [mul_assoc z.val p.val z.val]
  module

end AlmostIdempotent.N2
