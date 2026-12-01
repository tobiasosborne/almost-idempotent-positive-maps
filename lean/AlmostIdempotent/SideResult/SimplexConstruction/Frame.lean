/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexConstruction.Defs
public import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Basic

/-!
# Completely positive preparation and measurement for a finite frame

## Implementation notes

At every matrix level we factor a positive input as a hermitian square. For preparation
the resulting squares are indexed by the prepared projections. For measurement they are
indexed by an orthonormal basis of the measured Hilbert space.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped CStarAlgebra ComplexOrder

variable {n d : ℕ}

/-- Factor positivity using the real scalar action supplied by the abstract C⋆-algebra. -/
private theorem factor_nonneg {A : Type*} [NonUnitalCStarAlgebra A] [PartialOrder A]
    [StarOrderedRing A] {a : A} (ha : 0 ≤ a) : ∃ t, a = star t * t :=
  CStarAlgebra.nonneg_iff_eq_star_mul_self.mp ha

/-- Evaluation of a finite sum of block matrices at a single entry. -/
private theorem entry_sum {ι : Type*} [Fintype ι] {A : Type*} [AddCommMonoid A]
    {k : ℕ} (T : ι → CStarMatrix (Fin k) (Fin k) A) (i j : Fin k) :
    (∑ l, T l) i j = ∑ l, T l i j := Matrix.sum_apply _ _ _ _

/-- A nonnegative weighted sum of prepared projections is completely positive. -/
noncomputable def prepareProjections (q : Fin n → Mat d) (hq : ∀ i, IsSelfAdjoint (q i))
    (hid : ∀ i, q i * q i = q i) (w : ℝ) (hw : 0 ≤ w) :
    (Fin n → ℂ) →CP Mat d where
  toFun x := w • ∑ i, x i • q i
  map_add' x y := by simp [add_smul, Finset.sum_add_distrib, smul_add]
  map_smul' c x := by simp [Finset.smul_sum, smul_smul, smul_comm c w]
  map_cstarMatrix_nonneg' k M hM := by
    obtain ⟨N, rfl⟩ := factor_nonneg hM
    let V (t : Fin n) : CStarMatrix (Fin k) (Fin k) (Mat d) :=
      CStarMatrix.ofMatrix fun i j ↦ N i j t • q t
    have hv (t i j) : V t i j = N i j t • q t := rfl
    have H := smul_nonneg hw (Finset.sum_nonneg (s := Finset.univ)
      (fun t _ ↦ star_mul_self_nonneg (V t)))
    convert H using 1
    apply CStarMatrix.ext
    intro i j
    change w • ∑ t, (star N * N) i j t • q t = (w • ∑ t, star (V t) * V t) i j
    simp only [CStarMatrix.smul_apply, entry_sum, CStarMatrix.mul_apply, CStarMatrix.star_apply,
      Finset.sum_apply, Pi.mul_apply, Pi.star_apply, Finset.sum_smul, hv,
      star_smul, (hq _).star_eq, Algebra.smul_mul_assoc, Algebra.mul_smul_comm, hid, smul_smul,
      mul_comm (star _ : ℂ)]

/-- Measurement against any family of vectors is completely positive. -/
noncomputable def measureVectors (u : Fin n → Hilb d) : Mat d →CP (Fin n → ℂ) where
  toFun X t := inner ℂ (u t) (X (u t))
  map_add' X Y := by ext t; simp
  map_smul' c X := by ext t; simp
  map_cstarMatrix_nonneg' k M hM := by
    obtain ⟨N, rfl⟩ := factor_nonneg hM
    let b := EuclideanSpace.basisFun (Fin d) ℂ
    let V (l : Fin d) : CStarMatrix (Fin k) (Fin k) (Fin n → ℂ) :=
      CStarMatrix.ofMatrix fun i j t ↦ inner ℂ (b l) (N i j (u t))
    have hv (l i j t) : V l i j t = inner ℂ (b l) (N i j (u t)) := rfl
    have H := Finset.sum_nonneg (s := Finset.univ) (fun l _ ↦ star_mul_self_nonneg (V l))
    convert H using 1
    apply CStarMatrix.ext
    intro i j
    ext1 t
    change inner ℂ (u t) ((star N * N) i j (u t)) = (∑ l, star (V l) * V l) i j t
    simp only [entry_sum, CStarMatrix.mul_apply, CStarMatrix.star_apply, Finset.sum_apply,
      Pi.mul_apply, Pi.star_apply, hv, _root_.sum_apply,
      mul_apply_eq_comp, inner_sum, ContinuousLinearMap.star_eq_adjoint,
      ContinuousLinearMap.adjoint_inner_right]
    rw [Finset.sum_comm]
    simp [b.sum_inner_mul_inner]

/-- The normalized rank-one projections of the simplex frame give unital preparation
and measurement with the stated Gram coefficients. -/
theorem simplexLegsOfFrame (n : ℕ) (hn : 256 ≤ n) : Nonempty (SimplexLegs n) := by
  obtain ⟨u, hgram, hframe⟩ := simplexFrame n hn
  let q (i : Fin n) := InnerProductSpace.rankOne ℂ (u i) (u i)
  have hq (i) : IsSelfAdjoint (q i) := by
    simp [q, IsSelfAdjoint, ContinuousLinearMap.star_eq_adjoint]
  have hunit (i) : inner ℂ (u i) (u i) = 1 := by rw [hgram]; simp
  have hid (i) : q i * q i = q i := by
    change q i ∘L q i = q i
    simp only [q, InnerProductSpace.rankOne_comp_rankOne, hunit, one_smul]
  let w := ((n : ℝ) - 1) / n
  have hn' : 256 ≤ (n : ℝ) := by exact_mod_cast hn
  have hn₀ : (n : ℂ) ≠ 0 := by exact_mod_cast (show n ≠ 0 by omega)
  have hm₀ : (n : ℂ) - 1 ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast (show n ≠ 1 by omega))
  have hw : 0 ≤ w := div_nonneg (by linarith) (Nat.cast_nonneg _)
  let A := prepareProjections q hq hid w hw
  let B := measureVectors u
  refine ⟨⟨A, B, ?_, ?_, ?_⟩⟩
  · apply ContinuousLinearMap.ext
    intro x
    change (w • ∑ i, (1 : ℂ) • q i) x = x
    simp only [one_smul, smul_apply, _root_.sum_apply, q, InnerProductSpace.rankOne_apply]
    have h := congrArg ((n : ℂ)⁻¹ • ·) (hframe x)
    simpa [w, ← Complex.coe_smul, smul_smul, Nat.cast_sub (show 1 ≤ n by omega),
      div_eq_inv_mul, hn₀] using h
  · funext i
    exact hunit i
  · intro x i
    change inner ℂ (u i) ((w • ∑ j, x j • q j) (u i)) = _
    let m := (n : ℂ) - 1
    have coeff (j) : inner ℂ (u i) ((x j • q j) (u i)) =
        if j = i then x j else x j * (m⁻¹ * m⁻¹) := by
      by_cases hj : j = i
      · subst j
        simp only [smul_apply, q, InnerProductSpace.rankOne_apply, hunit, one_smul,
          inner_smul_right, mul_one, ↓reduceIte]
      · simp only [smul_apply, q, InnerProductSpace.rankOne_apply, inner_smul_right,
          hgram, hj, Ne.symm hj, ↓reduceIte, m]
        ring
    change inner ℂ (u i) (w • (∑ j, x j • q j) (u i)) = _
    rw [← Complex.coe_smul w, inner_smul_right, _root_.sum_apply, inner_sum]
    simp_rw [coeff]
    have hi := Finset.mem_univ i
    rw [← Finset.sum_erase_add _ _ hi, ← Finset.sum_erase_add _ x hi]
    have off : ∑ j ∈ Finset.univ.erase i, (if j = i then x j else x j * (m⁻¹ * m⁻¹)) =
        (∑ j ∈ Finset.univ.erase i, x j) * (m⁻¹ * m⁻¹) := by
      rw [Finset.sum_mul]
      exact Finset.sum_congr rfl fun j hj ↦ by simp [Finset.ne_of_mem_erase hj]
    simp only [off, ↓reduceIte]
    simp only [m, w, Complex.ofReal_div, Complex.ofReal_sub, Complex.ofReal_natCast,
      Complex.ofReal_one]
    field_simp
    ring

end AlmostIdempotent.SideResult
