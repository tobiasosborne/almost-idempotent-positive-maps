/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.EdgeCoordinates
public import AlmostIdempotent.Jordan.Models.Albert
import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Hermitian coefficients of a unital triangle

## Implementation notes

The coefficient length is measured on the original Euclidean space, including for the
octonions. This permits the use of the same inverse estimates in all four cases.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open ApproxHurwitz
open scoped Quaternion

/-- A presentation of the triangle composition product with the two conjugate division
identities needed for the Hermitian multiplication table. -/
structure TriangleCoefficients {n : ℕ} (P : Product (V n)) (K : Type)
    [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K] [HermMat.StandardCase K 3] where
  /-- Euclidean coefficient identification. -/
  coord : V n ≃ₗ[ℝ] K
  /-- The corrected forward product becomes ordinary coefficient multiplication. -/
  mul : ∀ x y, coord (P x y) = coord x * coord y
  /-- Real diagonal coordinate. -/
  re : K →ₗ[ℝ] ℝ
  /-- The real part of the unit. -/
  re_one : re 1 = 1
  /-- A self-conjugate coefficient is real. -/
  fixed : ∀ a, star a = a → re a • (1 : K) = a
  /-- Left conjugate division identity. -/
  left : ∀ x z, coord x * (star (coord x) * z) = ‖x‖ ^ 2 • z
  /-- Right conjugate division identity. -/
  right : ∀ x z, (z * star (coord x)) * coord x = ‖x‖ ^ 2 • z
  /-- The Hermitian matrix algebra agrees with the model selected by the link dimension. -/
  model : SameModel (HermMat K 3) (JBModel (matrixSpec n 3))

/-- Hurwitz classification identifies both conjugate divisions and selects the corresponding
rank-three Hermitian model. -/
theorem classifiedTriangle {n : ℕ} (P : Product (V n)) (u : V n) (hu : ‖u‖ = 1)
    (hl : UnitAction P u) (hr : ∀ x, P x u = x) (hP : ∀ x y, ‖P x y‖ = ‖x‖ * ‖y‖) :
    Nonempty (TriangleCoefficients P ℝ) ∨ Nonempty (TriangleCoefficients P ℂ) ∨
      Nonempty (TriangleCoefficients P ℍ[ℝ]) ∨ Nonempty (TriangleCoefficients P Octonion) := by
  obtain ⟨mr, mc, mq, mo⟩ := matrixModelCoords 3
  have qfix (a : ℍ[ℝ]) (ha : star a = a) : a.re • (1 : ℍ[ℝ]) = a := by
    exact (show a.re • (1 : ℍ[ℝ]) = (a.re : ℍ[ℝ]) by ext <;> simp).trans
      (Quaternion.star_eq_self.mp ha).symm
  rcases hurwitz P u hu hl hr hP with ⟨f, hn, hm⟩ | ⟨f, hn, hm⟩ | ⟨f, hn, hm⟩ | ⟨f, hn, hm⟩
  · have hd : n = 1 := by simpa [V] using f.finrank_eq
    left
    refine ⟨⟨f, hm, LinearMap.id, rfl, fun a _ ↦ mul_one a, ?_, ?_, hd ▸ mr⟩⟩
    all_goals intro x z; simp [← hn x, sq, mul_comm, mul_left_comm]
  · have hd : n = 2 := by simpa [V] using f.finrank_eq
    right; left
    refine ⟨⟨f, hm, Complex.reCLM.toLinearMap, by simp, ?_, ?_, ?_, hd ▸ mc⟩⟩
    · intro a ha
      apply Complex.ext
      · simp
      · have H := congrArg Complex.im ha
        change -a.im = a.im at H
        simp
        linarith
    · intro x z
      rw [← mul_assoc, Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq, hn,
        Complex.real_smul]
    · intro x z
      rw [mul_comm _ (f x), mul_comm z _, ← mul_assoc, Complex.star_def, Complex.mul_conj,
        Complex.normSq_eq_norm_sq, hn, Complex.real_smul]
  · have hd : n = 4 := by simpa [V, Quaternion.finrank_eq_four] using f.finrank_eq
    right; right; left
    refine ⟨⟨f, hm, QuaternionAlgebra.reₗ (R := ℝ) (-1) 0 (-1), rfl, qfix, ?_, ?_, hd ▸ mq⟩⟩
    · intro x z
      rw [← mul_assoc, Quaternion.self_mul_star, Quaternion.coe_mul_eq_smul, hn]
    · intro x z
      rw [mul_assoc, Quaternion.star_mul_self, Quaternion.mul_coe_eq_smul, hn]
  · let t := f.trans Albert.quaternionPair
    have hd : n = 8 := by simpa [V, Quaternion.finrank_eq_four] using t.finrank_eq
    right; right; right
    refine ⟨⟨f, hm, Albert.realPart, rfl, ?_, ?_, ?_, hd ▸ mo⟩⟩
    · intro a ha
      apply Octonion.ext
      · exact qfix _ (congrArg Octonion.fst ha)
      · have H := congrArg Octonion.snd ha
        change -a.snd = a.snd at H
        have hzero : a.snd = 0 := by
          have H' : (2 : ℝ) • a.snd = 0 := by rw [two_smul, ← neg_eq_iff_add_eq_zero.mp H]
          exact (smul_eq_zero.mp H').resolve_left (by norm_num)
        simp [hzero]
    · intro x z
      rw [Albert.cancel_left, Octonion.normSq, hn]
    · intro x z
      rw [Albert.cancel_right, Octonion.normSq, hn]

end AlmostIdempotent.N2
