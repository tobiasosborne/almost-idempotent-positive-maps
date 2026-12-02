/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Spectral
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Module

/-!
# The finite square order

## Implementation notes

Order comparisons use Mathlib’s square predicate on the difference (HOS 2.9.4 and 3.1.7).
To test a primitive compression, shift the square until the compression is zero. A strictly
positive shift has a square root with injective quadratic action, which rules out this case.
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

/-- Square order as an explicit relation (HOS 3.1.7). -/
def squareLE {A : Type*} [Sub A] [Mul A] (x y : A) : Prop := IsSquare (y - x)

variable {A : Type*} [RealJordanAlgebra A] [One A]
  [hu : Std.LawfulIdentity (α := A) (· * ·) 1] [hd : FiniteDimensional ℝ A] [hr : IsFormallyReal A]
include hu hd hr

omit hd hr in
/-- Compression of the unit is the square of the multiplier. -/
private theorem quadraticRep_apply_one (p : A) : quadraticRep p 1 = p * p := by
  change (2 : ℕ) • (p * (p * 1)) - (p * p) * 1 = _
  simp [Std.LawfulRightIdentity.right_id, two_smul]

omit hd hr in
/-- The quadratic representation at the unit fixes every element. -/
private theorem quadraticRep_one_apply (x : A) : quadraticRep 1 x = x := by
  change (2 : ℕ) • (1 * (1 * x)) - (1 * 1) * x = _
  simp [Std.LawfulLeftIdentity.left_id, two_smul]

/-- A positive scalar shift of a square has a square root with injective quadratic action. -/
private theorem shifted_square_root (x : A) (u : ℝ) (hu' : 0 < u) :
    ∃ b : A, b * b = x * x - (-u) • 1 ∧ Function.Injective (quadraticRep b) := by
  obtain ⟨n, P, c, rfl⟩ := exists_diagonal x
  let r (i : Fin n) := Real.sqrt (c i * c i + u)
  have hpos (i : Fin n) : 0 < c i * c i + u := add_pos_of_nonneg_of_pos (mul_self_nonneg _) hu'
  have hr' (i : Fin n) : r i * r i = c i * c i + u := Real.mul_self_sqrt (hpos i).le
  let b := diagonal P r
  let d := diagonal P (fun i ↦ (c i * c i + u)⁻¹)
  have inv : quadraticRep b d = 1 := by
    change (2 : ℕ) • (b * (b * d)) - (b * b) * d = 1
    simp only [b, d, diagonal_mul, ← mul_assoc, hr', mul_inv_cancel₀ (hpos _).ne',
      two_smul, add_sub_cancel_right, diagonal_const, one_smul]
  refine ⟨b, ?_, fun y z he ↦ ?_⟩
  · change diagonal P r * diagonal P r = _
    simp only [diagonal_mul, ← diagonal_const P (-u), ← diagonal_sub]
    congr 1; funext i; simp [hr']
  · have eq := fundamental_formula b d
    rw [inv] at eq
    have apply_eq (w : A) : w = quadraticRep b (quadraticRep d (quadraticRep b w)) := by
      simpa only [quadraticRep_one_apply, mul_apply_eq_comp] using LinearMap.congr_fun eq w
    exact (apply_eq y).trans ((congrArg (fun v ↦ quadraticRep b (quadraticRep d v)) he).trans
      (apply_eq z).symm)

/-- Compression of a square to a primitive corner, HOS 2.9.4(v). -/
theorem compress_sq {p : A} (hp : IsMinimalIdempotent p) (x : A) :
    ∃ t : ℝ, 0 ≤ t ∧ quadraticRep p (x * x) = t • p := by
  have hmem := (peirceProjections_mem hp.1 (x * x)).2.2
  rw [peirceOne_eq_quadraticRep hp.1] at hmem
  obtain ⟨t, ht⟩ := ((minimal_iff_scalar_corner hp.1).mp hp).2 _ hmem
  refine ⟨t, ?_, ht⟩
  by_contra! hneg
  obtain ⟨b, hb, hinj⟩ := shifted_square_root x (-t) (neg_pos.mpr hneg)
  have hc : quadraticRep p (b * b) = 0 := by
    rw [hb, map_sub, map_smul, quadraticRep_apply_one, hp.1.eq, ht]
    simp
  have hs : quadraticRep b p * quadraticRep b p = 0 := by
    rw [quadraticRep_mul_self, hc, map_zero]
  have hz : quadraticRep b p = 0 := by
    by_contra h
    exact IsFormallyReal.not_isSumNonzeroSq_zero (hs ▸ IsSumNonzeroSq.sq h)
  exact hp.2.1 (hinj (hz.trans (map_zero _).symm))

/-- The Jordan identity equates the two diagonal coefficients in the square of an edge. -/
private theorem edge_square_scalar {p q x : A} (hp : IsMinimalIdempotent p)
    (hq : IsMinimalIdempotent q)
    (hpq : p * q = 0) (hx : x ∈ peirceSpace p (1 / 2) ⊓ peirceSpace q (1 / 2)) :
    ∃ t : ℝ, x * x = t • (p + q) := by
  have hpq' : q * p = 0 := (mul_comm q p).trans hpq
  have hs : IsIdempotentElem (p + q) := by
    change (p + q) * (p + q) = _
    simp [add_mul, mul_add, hp.1.eq, hq.1.eq, hpq, hpq']
  have hpx := mem_peirceSpace_iff.mp hx.1
  have hqx := mem_peirceSpace_iff.mp hx.2
  have hx' : x ∈ peirceSpace (p + q) 1 := mem_peirceOneSpace.mpr (by rw [add_mul, hpx, hqx]; module)
  have hsx := mem_peirceOneSpace.mp (mul_mem_peirceSpace hs (Or.inr rfl) hx' hx')
  obtain ⟨v, hv, w, hw, hsum⟩ := Submodule.mem_sup.mp (mul_mem_sup_peirceSpace hp.1 hx.1 hx.1)
  obtain ⟨a, rfl⟩ := ((minimal_iff_scalar_corner hp.1).mp hp).2 _ hw
  have hpv := mem_peirceZeroSpace.mp hv
  rw [← hsum, add_mul, mul_add, mul_add, hpv, mul_smul_comm, mul_smul_comm,
    hp.1.eq, hpq', smul_zero, zero_add, add_zero] at hsx
  have hqv : q * v = v := by linear_combination (norm := abel) hsx
  obtain ⟨b, rfl⟩ := ((minimal_iff_scalar_corner hq.1).mp hq).2 _ (mem_peirceOneSpace.mpr hqv)
  by_cases hx₀ : x = 0
  · exact ⟨0, by simp [hx₀]⟩
  have he := LinearMap.congr_fun (commute_leftMul_sq x).eq p
  change x * ((x * x) * p) = (x * x) * (x * p) at he
  simp only [← hsum, add_mul, smul_mul_assoc, hpq', hp.1.eq, smul_zero, zero_add,
    mul_smul_comm, mul_comm x p, hpx, hqx, smul_add, smul_smul] at he
  have eq : a = b := by
    have h : (a * (1 / 2)) • x = ((1 / 2) * (b * (1 / 2)) + (1 / 2) * (a * (1 / 2))) • x := by
      linear_combination (norm := module) he
    linarith [smul_left_injective ℝ hx₀ h]
  subst b
  exact ⟨a, by rw [← hsum, smul_add, add_comm]⟩

/-- Square of a vector joining two distinct primitive idempotents, HOS 2.9.4(iv). -/
theorem edge_sq {p q x : A} (hp : IsMinimalIdempotent p) (hq : IsMinimalIdempotent q)
    (hpq : p * q = 0) (hx : x ∈ peirceSpace p (1 / 2) ⊓ peirceSpace q (1 / 2)) :
    ∃ t : ℝ, 0 ≤ t ∧ x * x = t • (p + q) ∧ (x ≠ 0 → 0 < t) := by
  obtain ⟨a, hsquare⟩ := edge_square_scalar hp hq hpq hx
  obtain ⟨t, ht, hcomp⟩ := compress_sq hp x
  have hpa : p * (x * x) = a • p := by simp [hsquare, mul_smul_comm, mul_add, hpq, hp.1.eq]
  change (2 : ℕ) • (p * (p * (x * x))) - (p * p) * (x * x) = t • p at hcomp
  rw [hp.1.eq, hpa, mul_smul_comm, hp.1.eq, two_smul, add_sub_cancel_right] at hcomp
  have hat := smul_left_injective ℝ hp.2.1 hcomp
  refine ⟨a, hat ▸ ht, hsquare, fun hx₀ ↦ lt_of_le_of_ne (hat ▸ ht) ?_⟩
  intro ha
  have hz : x * x = 0 := by simp [hsquare, ← ha]
  exact IsFormallyReal.not_isSumNonzeroSq_zero (hz ▸ IsSumNonzeroSq.sq hx₀)

/-- Positivity of diagonal coordinates, HOS 2.9.4(vi). -/
theorem isSquare_diagonal_iff {n : ℕ} (F : Frame A n) (c : Fin n → ℝ) :
    IsSquare (diagonal F.toOrthogonalSystem c) ↔ ∀ i, 0 ≤ c i := by
  constructor
  · rintro ⟨x, hx⟩ i
    obtain ⟨t, ht, he⟩ := compress_sq (F.minimal i) x
    rw [← hx, quadraticRep_point_diagonal] at he
    exact (smul_left_injective ℝ (F.minimal i).2.1 he) ▸ ht
  · intro h
    refine ⟨diagonal F.toOrthogonalSystem (fun i ↦ Real.sqrt (c i)), ?_⟩
    simp only [diagonal_mul, Real.mul_self_sqrt (h _)]

/-- Every sum of squares is a single square, HOS 2.9.4(vii). -/
theorem isSquare_of_isSumSq {x : A} (hx : IsSumSq x) : IsSquare x := by
  have compressed {p : A} (hp : IsMinimalIdempotent p) {y : A} (hy : IsSumSq y) :
      ∃ t : ℝ, 0 ≤ t ∧ quadraticRep p y = t • p := by
    induction hy with
    | zero => exact ⟨0, le_rfl, by simp⟩
    | sq_add a _ ih =>
      obtain ⟨s, hs, he⟩ := ih
      obtain ⟨t, ht, he'⟩ := compress_sq hp a
      exact ⟨_, add_nonneg ht hs, by rw [map_add, he, he', add_smul]⟩
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  apply (isSquare_diagonal_iff F c).2
  intro i
  obtain ⟨t, ht, he⟩ := compressed (F.minimal i) hx
  rw [quadraticRep_point_diagonal] at he
  exact (smul_left_injective ℝ (F.minimal i).2.1 he) ▸ ht

/-- The cone generates the whole vector space, HOS 3.1.7. -/
theorem exists_sub_squares (x : A) : ∃ a b : A, x = a * a - b * b := by
  obtain ⟨n, P, c, rfl⟩ := exists_diagonal x
  refine ⟨diagonal P (fun i ↦ (c i + 1) / 2), diagonal P (fun i ↦ (c i - 1) / 2), ?_⟩
  rw [diagonal_mul, diagonal_mul, ← diagonal_sub]
  congr 1; funext i; ring

omit [One A] hu hd in
/-- The finite square cone is pointed, HOS 2.9.4. -/
theorem eq_zero_of_square_neg {x : A} (hx : IsSquare x) (hn : IsSquare (-x)) : x = 0 := by
  obtain ⟨a, ha⟩ := hx
  obtain ⟨b, hb⟩ := hn
  exact IsFormallyReal.eq_zero_of_isSumSq_of_neg_isSumSq (ha ▸ .mul_self a) (hb ▸ .mul_self b)

/-- The unit bounds every element for the square order, HOS 3.1.7. -/
theorem finite_unit_bounds (x : A) :
    ∃ t : ℝ, 0 ≤ t ∧ squareLE (-(t • 1)) x ∧ squareLE x (t • 1) := by
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  let t := ∑ i, |c i|
  have bound (i : Fin n) : |c i| ≤ t := Finset.single_le_sum (fun j _ ↦ abs_nonneg (c j))
    (Finset.mem_univ i)
  refine ⟨t, Finset.sum_nonneg fun i _ ↦ abs_nonneg (c i), ?_, ?_⟩
  · unfold squareLE
    rw [← neg_smul, ← diagonal_const F.toOrthogonalSystem (-t), ← diagonal_sub,
      isSquare_diagonal_iff]
    intro i
    linarith [(abs_le.mp (bound i)).1]
  · unfold squareLE
    rw [← diagonal_const F.toOrthogonalSystem t, ← diagonal_sub, isSquare_diagonal_iff]
    exact fun i ↦ sub_nonneg.mpr (abs_le.mp (bound i)).2

/-- The finite order unit is Archimedean, HOS 3.1.7. -/
theorem finite_archimedean (x : A) (h : ∀ t : ℝ, 0 < t → squareLE x (t • 1)) :
    squareLE x 0 := by
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  have shift (t : ℝ) : squareLE (diagonal F.toOrthogonalSystem c) (t • 1) ↔ ∀ i, c i ≤ t := by
    simp only [squareLE, ← diagonal_const F.toOrthogonalSystem t, ← diagonal_sub,
      isSquare_diagonal_iff, sub_nonneg]
  simpa only [zero_smul] using (shift 0).2 (fun i ↦ by
    by_contra! hi
    have := (shift _).1 (h (c i / 2) (by linarith)) i
    linarith)

end AlmostIdempotent.RealJordanAlgebra
