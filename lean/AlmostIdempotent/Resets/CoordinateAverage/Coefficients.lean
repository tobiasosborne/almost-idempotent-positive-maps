/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.PowerCalculus

/-!
# Bounds for the coefficients of the interpolation polynomials

## Implementation notes

Expanding the product in monomials gives submultiplicativity of the coefficient
one-norm without a degree-dependent factor.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open Polynomial

/-- Extending the support adds zero to the coefficient sum. -/
theorem coefficientSum_eq_of_subset {p : Polynomial ℝ} {s : Finset ℕ} (hs : p.support ⊆ s) :
    coefficientSum p = ∑ n ∈ s, |p.coeff n| :=
  Polynomial.sum_eq_of_subset (fun _ x ↦ |x|) (by simp) hs

/-- The coefficient norm is subadditive. -/
theorem coefficientSum_add_le (p q : Polynomial ℝ) :
    coefficientSum (p + q) ≤ coefficientSum p + coefficientSum q := by
  rw [coefficientSum_eq_of_subset Polynomial.support_add,
    coefficientSum_eq_of_subset (Finset.subset_union_left (s₂ := q.support)),
    coefficientSum_eq_of_subset (p := q) Finset.subset_union_right, ← Finset.sum_add_distrib]
  exact Finset.sum_le_sum fun i _ ↦ by rw [coeff_add]; exact abs_add_le ..

/-- Subadditivity on a finite sum. -/
theorem coefficientSum_sum_le {ι : Type*} (s : Finset ι) (f : ι → Polynomial ℝ) :
    coefficientSum (∑ i ∈ s, f i) ≤ ∑ i ∈ s, coefficientSum (f i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [coefficientSum]
  | insert i s hi ih =>
    rw [Finset.sum_insert hi, Finset.sum_insert hi]
    exact (coefficientSum_add_le ..).trans (add_le_add_right ih _)

/-- Submultiplicativity of the coefficient one-norm. -/
theorem coefficientSum_mul_le (p q : Polynomial ℝ) :
    coefficientSum (p * q) ≤ coefficientSum p * coefficientSum q := by
  have hm (k : ℕ) (b : ℝ) : coefficientSum (monomial k b) = |b| :=
    Polynomial.sum_monomial_index b (fun _ c ↦ |c|) (abs_zero)
  rw [Polynomial.mul_eq_sum_sum]
  apply (coefficientSum_sum_le ..).trans
  change _ ≤ (∑ i ∈ p.support, |p.coeff i|) * (∑ j ∈ q.support, |q.coeff j|)
  rw [Finset.sum_mul]
  refine Finset.sum_le_sum fun i _ ↦ ?_
  rw [Finset.mul_sum, Polynomial.sum_def]
  simpa only [hm, abs_mul] using coefficientSum_sum_le q.support
    (fun j ↦ monomial (i + j) (p.coeff i * q.coeff j))

/-- The coefficient norm of a constant polynomial. -/
theorem coefficientSum_C (a : ℝ) : coefficientSum (C a) = |a| :=
  Polynomial.sum_C_index (f := fun _ x ↦ |x|) abs_zero

/-- The coefficient norm of the indeterminate. -/
theorem coefficientSum_X : coefficientSum (X : Polynomial ℝ) = 1 :=
  (Polynomial.sum_X_index (f := fun (_ : ℕ) (x : ℝ) ↦ |x|) abs_zero).trans abs_one

/-- The coefficient norm is invariant under negation. -/
theorem coefficientSum_neg (p : Polynomial ℝ) : coefficientSum (-p) = coefficientSum p := by
  simp [coefficientSum, support_neg]

/-- Difference estimate for coefficient sums. -/
theorem coefficientSum_sub_le (p q : Polynomial ℝ) :
    coefficientSum (p - q) ≤ coefficientSum p + coefficientSum q := by
  simpa only [sub_eq_add_neg, coefficientSum_neg] using coefficientSum_add_le p (-q)

/-- The coefficient sum is nonnegative. -/
theorem coefficientSum_nonneg (p : Polynomial ℝ) : 0 ≤ coefficientSum p :=
  Finset.sum_nonneg fun _ _ ↦ abs_nonneg _

/-- Product estimate over an arbitrary set of factors. -/
theorem coefficientSum_prod_le {ι : Type*} (s : Finset ι) (f : ι → Polynomial ℝ) :
    coefficientSum (∏ i ∈ s, f i) ≤ ∏ i ∈ s, coefficientSum (f i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa only [Finset.prod_empty, map_one] using (coefficientSum_C 1).le.trans abs_one.le
  | insert i s hi ih =>
    rw [Finset.prod_insert hi, Finset.prod_insert hi]
    exact (coefficientSum_mul_le ..).trans (mul_le_mul_of_nonneg_left ih (coefficientSum_nonneg _))

end AlmostIdempotent.N2
