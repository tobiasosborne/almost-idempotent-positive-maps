/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.FunctionalCalculus.Closure
public import Mathlib.Algebra.QuadraticAlgebra.Basic
public import Mathlib.Analysis.CStarAlgebra.GelfandDuality
public import Mathlib.Analysis.Normed.Group.Seminorm

/-!
# Complexification of the associative JB subalgebra

## Implementation notes

Mathlib’s quadratic extension with root of −1 supplies multiplication and conjugation. HOS
3.2.2 supplies the analytic norm.
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- The extension C(a)[i] with i² = −1 (HOS 3.2.2). -/
abbrev Complexified (a : A) := QuadraticAlgebra (closedGenerated a) (-1) 0

/-- Scalar embedding of the complex numbers, HOS 3.2.2. -/
def complexScalars (a : A) : ℂ →+* Complexified a where
  toFun z := ⟨algebraMap ℝ _ z.re, algebraMap ℝ _ z.im⟩
  map_zero' := by ext <;> simp
  map_one' := by
    apply QuadraticAlgebra.ext <;> simp [QuadraticAlgebra.re_one, QuadraticAlgebra.im_one]
  map_add' x y := by ext <;> simp
  map_mul' x y := by
    apply QuadraticAlgebra.ext <;> simp [Complex.mul_re, Complex.mul_im, sub_eq_add_neg]

/-- The HOS norm on the complexification, equation (3.2). -/
def complexNorm {a : A} (z : Complexified a) : ℝ :=
  Real.sqrt ‖z.re * z.re + z.im * z.im‖

/-- The JB norm laws restrict to the closed real subalgebra. -/
private theorem closed_norm_sq {a : A} (x : closedGenerated a) :
    ‖x * x‖ = ‖x‖ ^ 2 := IsJBNorm.norm_sq (x : A)

/-- Squaring the HOS norm removes its defining square root. -/
private theorem complexNorm_sq {a : A} (z : Complexified a) :
    complexNorm z ^ 2 = ‖z.re * z.re + z.im * z.im‖ :=
  Real.sq_sqrt (norm_nonneg _)

/-- The HOS norm is nonnegative. -/
private theorem complexNorm_nonneg {a : A} (z : Complexified a) : 0 ≤ complexNorm z :=
  Real.sqrt_nonneg _

/-- Coordinate estimates giving the product topology, HOS (3.2). -/
theorem complexNorm_bounds {a : A} (z : Complexified a) :
    max ‖z.re‖ ‖z.im‖ ≤ complexNorm z ∧ complexNorm z ≤ ‖z.re‖ + ‖z.im‖ := by
  have hre := IsJBNorm.norm_sq_le (z.re : A) (z.im : A)
  change ‖z.re * z.re‖ ≤ ‖z.re * z.re + z.im * z.im‖ at hre
  have him := IsJBNorm.norm_sq_le (z.im : A) (z.re : A)
  change ‖z.im * z.im‖ ≤ ‖z.im * z.im + z.re * z.re‖ at him
  rw [add_comm] at him
  rw [closed_norm_sq] at hre him
  have hsum := norm_add_le (z.re * z.re) (z.im * z.im)
  rw [closed_norm_sq, closed_norm_sq] at hsum
  have hs := complexNorm_sq z
  have hn := complexNorm_nonneg z
  constructor
  · exact max_le (le_of_sq_le_sq (hre.trans_eq hs.symm) hn)
      (le_of_sq_le_sq (him.trans_eq hs.symm) hn)
  · apply le_of_sq_le_sq _ (add_nonneg (norm_nonneg _) (norm_nonneg _))
    nlinarith [mul_nonneg (norm_nonneg z.re) (norm_nonneg z.im)]

/-- Submultiplicativity by the two-square identity, HOS 3.2.2. -/
theorem complexNorm_mul {a : A} (z w : Complexified a) :
    complexNorm (z * w) ≤ complexNorm z * complexNorm w := by
  have h : (z * w).re * (z * w).re + (z * w).im * (z * w).im =
      (z.re * z.re + z.im * z.im) * (w.re * w.re + w.im * w.im) := by
    simp
    ring
  apply le_of_sq_le_sq _ (mul_nonneg (complexNorm_nonneg z) (complexNorm_nonneg w))
  rw [mul_pow, complexNorm_sq, complexNorm_sq, complexNorm_sq, h]
  exact IsJBNorm.norm_mul_le (A := A) _ _

/-- Triangle inequality by bounding the real part of z* w, HOS 3.2.2. -/
theorem complexNorm_add {a : A} (z w : Complexified a) :
    complexNorm (z + w) ≤ complexNorm z + complexNorm w := by
  have hstar : complexNorm (star z) = complexNorm z := by simp [complexNorm]
  have hcross := (le_max_left _ _).trans ((complexNorm_bounds (star z * w)).1.trans
    (complexNorm_mul (star z) w))
  rw [hstar] at hcross
  let u := z.re * z.re + z.im * z.im
  let v := w.re * w.re + w.im * w.im
  let c := (star z * w).re
  have heq : (z + w).re * (z + w).re + (z + w).im * (z + w).im =
      (u + v) + (c + c) := by
    simp [u, v, c]
    ring
  apply le_of_sq_le_sq _ (add_nonneg (complexNorm_nonneg z) (complexNorm_nonneg w))
  rw [complexNorm_sq, heq, add_sq, complexNorm_sq, complexNorm_sq]
  change ‖(u + v) + (c + c)‖ ≤ ‖u‖ + 2 * complexNorm z * complexNorm w + ‖v‖
  linarith [norm_add_le (u + v) (c + c), norm_add_le u v, norm_add_le c c,
    show ‖c‖ ≤ complexNorm z * complexNorm w from hcross]

/-- The norm of the complex scalar action, HOS 3.2.2. -/
theorem complexNorm_scalar {a : A} (t : ℂ) (z : Complexified a) :
    complexNorm (complexScalars a t * z) = ‖t‖ * complexNorm z := by
  let u := z.re * z.re + z.im * z.im
  have h : (complexScalars a t * z).re * (complexScalars a t * z).re +
      (complexScalars a t * z).im * (complexScalars a t * z).im = ‖t‖ ^ 2 • u := by
    rw [Algebra.smul_def, Complex.sq_norm, Complex.normSq_apply]
    simp [complexScalars, u]
    ring
  apply (sq_eq_sq₀ (complexNorm_nonneg _) (mul_nonneg (norm_nonneg _) (complexNorm_nonneg _))).mp
  rw [mul_pow, complexNorm_sq, complexNorm_sq, h]
  change ‖(‖t‖ ^ 2) • (u : A)‖ = ‖t‖ ^ 2 * ‖(u : A)‖
  rw [norm_smul, Real.norm_of_nonneg (sq_nonneg _)]

/-- The C*-identity for conjugation on the quadratic extension, HOS 3.2.2. -/
theorem complexNorm_star_mul {a : A} (z : Complexified a) :
    complexNorm (star z * z) = complexNorm z * complexNorm z := by
  have hr : (star z * z).re = z.re * z.re + z.im * z.im := by simp
  have hi : (star z * z).im = 0 := by simp [mul_comm]
  rw [← sq, complexNorm_sq]
  simp only [complexNorm, hr, hi, mul_zero, add_zero, closed_norm_sq, Real.sqrt_sq (norm_nonneg _)]

/-- The additive group norm of HOS 3.2.2. -/
def complexGroupNorm (a : A) : AddGroupNorm (Complexified a) where
  toFun := complexNorm
  map_zero' := by simp [complexNorm]
  add_le' := complexNorm_add
  neg' z := by simp [complexNorm]
  eq_zero_of_map_eq_zero' z hz := by
    have h := (complexNorm_bounds z).1
    rw [hz, max_le_iff] at h
    exact QuadraticAlgebra.ext (norm_le_zero_iff.mp h.1) (norm_le_zero_iff.mp h.2)

/-- The normed ring of complexified functions, HOS 3.2.2. -/
instance (a : A) : NormedCommRing (Complexified a) where
  __ := (inferInstance : CommRing (Complexified a))
  __ := (complexGroupNorm a).toNormedAddCommGroup
  norm_mul_le := complexNorm_mul

/-- Completeness via the coordinate estimates in HOS (3.2). -/
theorem complexified_complete (a : A) : CompleteSpace (Complexified a) := by
  let e := QuadraticAlgebra.equivProd (R := closedGenerated a) (-1) 0
  have hl : LipschitzWith 1 e := by
    apply LipschitzWith.of_dist_le_mul
    intro x y
    simp only [NNReal.coe_one, one_mul, dist_eq_norm]
    exact (complexNorm_bounds (x - y)).1
  have ha : AntilipschitzWith 2 e := by
    apply AntilipschitzWith.of_le_mul_dist
    intro x y
    have h : ‖x - y‖ ≤ ‖x.re - y.re‖ + ‖x.im - y.im‖ := (complexNorm_bounds (x - y)).2
    change dist x y ≤ (2 : ℝ) * max (dist x.re y.re) (dist x.im y.im)
    simp only [dist_eq_norm]
    linarith [le_max_left ‖x.re - y.re‖ ‖x.im - y.im‖,
      le_max_right ‖x.re - y.re‖ ‖x.im - y.im‖]
  have : CompleteSpace (closedGenerated a) :=
    (generated a).toSubmodule.isClosed_topologicalClosure.isComplete.completeSpace_coe
  exact (completeSpace_congr (e := e) (ha.isUniformEmbedding hl.uniformContinuous)).2 inferInstance

/-- The complex C*-algebra to which the Gelfand representation applies, HOS 3.2.2. -/
instance (a : A) : CommCStarAlgebra (Complexified a) where
  __ := (inferInstance : NormedCommRing (Complexified a))
  __ := (inferInstance : StarRing (Complexified a))
  toAlgebra := (complexScalars a).toAlgebra
  toCompleteSpace := complexified_complete a
  norm_smul_le t z := (complexNorm_scalar t z).le
  norm_mul_self_le z := (complexNorm_star_mul z).ge
  star_smul t z := by
    change star (complexScalars a t * z) = complexScalars a (star t) * star z
    rw [star_mul, mul_comm]
    congr 1
    ext <;> simp [complexScalars]

end AlmostIdempotent.RealJordanAlgebra
