/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.BigOperators.Ring.Finset
public import Mathlib.Algebra.Module.BigOperators
public import Mathlib.Analysis.Normed.Module.Basic
public import Mathlib.Tactic.Abel
public import Mathlib.Tactic.Positivity

/-!
# Bernoulli interpolation on coordinate subsets

## Implementation notes

A monomial is the indicator that a fixed finite set is contained in the
sampled set. Multiplication takes the union of supports, so repeated
indicators count only once toward the degree.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RealRepair

open Finset

variable {ι V W U : Type*} [DecidableEq ι]
variable [AddCommGroup V] [Module ℝ V] [AddCommGroup W] [Module ℝ W]
variable [AddCommGroup U] [Module ℝ U]

/-- A finite sum of square-free, vector-valued monomials of degree at most `d`. -/
inductive CubePolynomial (d : ℕ) : (Finset ι → V) → Prop
  | term (s : Finset ι) (v : V) (hs : s.card ≤ d) :
    CubePolynomial d (fun q ↦ if s ⊆ q then v else 0)
  | add {f g : Finset ι → V} (hf : CubePolynomial d f) (hg : CubePolynomial d g) :
    CubePolynomial d (fun q ↦ f q + g q)

namespace CubePolynomial

omit [Module ℝ V] in
/-- Constants have degree zero and hence satisfy every nonnegative degree bound. -/
theorem const (v : V) (d : ℕ) : CubePolynomial d (fun _ : Finset ι ↦ v) := by
  simpa using CubePolynomial.term (∅ : Finset ι) v (d := d) (by simp)

omit [Module ℝ V] in
/-- Increasing the degree bound preserves a cube polynomial. -/
theorem mono {d e : ℕ} {f : Finset ι → V} (hf : CubePolynomial d f) (h : d ≤ e) :
    CubePolynomial e f := by
  induction hf with
  | term s v hs => exact .term _ _ (hs.trans h)
  | add _ _ h₁ h₂ => exact h₁.add h₂

/-- Linear operations on coefficients preserve degree. -/
theorem map {d : ℕ} {f : Finset ι → V} (hf : CubePolynomial d f) (L : V →ₗ[ℝ] W) :
    CubePolynomial d (fun q ↦ L (f q)) := by
  induction hf with
  | term s v hs => simpa [apply_ite L] using CubePolynomial.term s (L v) hs
  | add _ _ h₁ h₂ => simpa using h₁.add h₂

/-- Applying a bilinear map adds the two degree bounds. -/
theorem bilin {d e : ℕ} {f : Finset ι → V} {g : Finset ι → W}
    (hf : CubePolynomial d f) (hg : CubePolynomial e g) (B : V →ₗ[ℝ] W →ₗ[ℝ] U) :
    CubePolynomial (d + e) (fun q ↦ B (f q) (g q)) := by
  induction hf with
  | add _ _ h₁ h₂ => simpa using h₁.add h₂
  | term s v hs =>
    induction hg with
    | add _ _ h₁ h₂ => simpa using h₁.add h₂
    | term t w ht =>
      convert CubePolynomial.term (s ∪ t) (B v w) ((card_union_le s t).trans (Nat.add_le_add hs ht))
        using 1
      funext q
      by_cases h₁ : s ⊆ q <;> by_cases h₂ : t ⊆ q <;> simp [h₁, h₂, union_subset_iff]

omit [Module ℝ V] in
/-- A finite sum of cube polynomials of the same degree. -/
theorem sum {κ : Type*} (a : Finset κ) {f : κ → Finset ι → V} {d : ℕ}
    (h : ∀ i ∈ a, CubePolynomial d (f i)) : CubePolynomial d (fun q ↦ ∑ i ∈ a, f i q) := by
  classical
  induction a using Finset.induction_on with
  | empty => simpa using CubePolynomial.term (∅ : Finset ι) (0 : V) (d := d) (by simp)
  | insert i a hi ih =>
    simpa [hi] using (h i (by simp)).add (ih fun j hj ↦ h j (mem_insert_of_mem hj))

end CubePolynomial

variable [Fintype ι]

/-- Probability of the selected coordinate subset under independent Bernoulli sampling. -/
noncomputable def subsetWeight (t : ℝ) (q : Finset ι) : ℝ :=
  (∏ _i ∈ q, t) * ∏ _i ∈ univ \ q, (1 - t)

/-- The probability of containing a fixed support is `t` to its cardinality. -/
theorem subsetWeight_moment (t : ℝ) (s : Finset ι) :
    ∑ q : Finset ι, (if s ⊆ q then subsetWeight t q else 0) = t ^ s.card := by
  classical
  let g (i : ι) := if i ∈ s then (0 : ℝ) else 1 - t
  have hw (q : Finset ι) : (∏ _i ∈ q, t) * (∏ i ∈ univ \ q, g i) =
      if s ⊆ q then subsetWeight t q else 0 := by
    by_cases h : s ⊆ q
    · simp only [h, ↓reduceIte, subsetWeight]
      congr 1
      exact prod_congr rfl fun i hi ↦ ite_eq_right (fun his ↦ (mem_sdiff.mp hi).2 (h his))
    · obtain ⟨i, his, hiq⟩ := not_subset.mp h
      rw [ite_eq_right h, prod_eq_zero (mem_sdiff.mpr ⟨mem_univ i, hiq⟩) (by simp [g, his]),
        mul_zero]
  have H := Finset.prod_add (fun _ : ι ↦ t) g univ
  simp only [hw, powerset_univ] at H
  rw [← H]
  have he (i : ι) : t + g i = if i ∈ s then t else 1 := by by_cases h : i ∈ s <;> simp [g, h]
  simp [he]

/-- The expected value of a cube function. -/
noncomputable def subsetMean (t : ℝ) (f : Finset ι → V) : V :=
  ∑ q, subsetWeight t q • f q

/-- The square-free monomial is sent to the corresponding power monomial. -/
theorem subsetMean_term (t : ℝ) (s : Finset ι) (v : V) :
    subsetMean t (fun q ↦ if s ⊆ q then v else 0) = t ^ s.card • v := by
  classical
  rw [← subsetWeight_moment t s, Finset.sum_smul]
  unfold subsetMean
  exact sum_congr rfl fun q _ ↦ by by_cases h : s ⊆ q <;> simp [h]

/-- A Bernoulli mean preserves a uniform norm bound for every probability in the interval. -/
theorem norm_subsetMean_le {B : Type*} [SeminormedAddCommGroup B] [Module ℝ B]
    (hB : ∀ (r : ℝ) (x : B), 0 ≤ r → ‖r • x‖ ≤ r * ‖x‖)
    {t c : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) (f : Finset ι → B) (hf : ∀ q, ‖f q‖ ≤ c) :
    ‖subsetMean t f‖ ≤ c := by
  have hw (q : Finset ι) : 0 ≤ subsetWeight t q := by
    unfold subsetWeight
    exact mul_nonneg (prod_nonneg fun _ _ ↦ ht) (prod_nonneg fun _ _ ↦ sub_nonneg.mpr ht')
  calc
    _ ≤ ∑ q, ‖subsetWeight t q • f q‖ := norm_sum_le _ _
    _ ≤ ∑ q : Finset ι, subsetWeight t q * c := sum_le_sum fun q _ ↦
      (hB _ _ (hw q)).trans (mul_le_mul_of_nonneg_left (hf q) (hw q))
    _ = c := by rw [← sum_mul]; simpa using congrArg (· * c) (subsetWeight_moment t (∅ : Finset ι))

/-- The degree-five expectation and its two lowest power coefficients. -/
theorem CubePolynomial.coefficients {f : Finset ι → V} (hf : CubePolynomial 5 f) :
    ∃ a : Fin 6 → V, a 0 = f ∅ ∧ a 1 = ∑ i, (f {i} - f ∅) ∧
      ∀ t : ℝ, ∑ k : Fin 6, t ^ (k : ℕ) • a k = subsetMean t f := by
  classical
  induction hf with
  | add hf hg ihf ihg =>
    obtain ⟨a, a₀, a₁, ha⟩ := ihf
    obtain ⟨b, b₀, b₁, hb⟩ := ihg
    refine ⟨a + b, by simp [a₀, b₀], ?_, ?_⟩
    · simp only [Pi.add_apply, a₁, b₁, ← sum_add_distrib]
      exact sum_congr rfl fun _ _ ↦ by abel
    · intro t
      simp only [Pi.add_apply, smul_add, sum_add_distrib, ha, hb, subsetMean]
  | term s v hs =>
    let k : Fin 6 := ⟨s.card, by omega⟩
    refine ⟨Pi.single k v, ?_, ?_, fun t ↦ ?_⟩
    · by_cases he : s = ∅
      · subst s; simp [k]
      · have hk : (0 : Fin 6) ≠ k := fun h ↦ he (card_eq_zero.mp (congrArg Fin.val h).symm)
        simp [hk, he, Pi.single_eq_of_ne]
    · by_cases he : s = ∅
      · subst s; simp [k]
      · by_cases hc : s.card = 1
        · obtain ⟨i, rfl⟩ := card_eq_one.mp hc
          simp [k]
        · have hk : (1 : Fin 6) ≠ k := fun h ↦ hc (congrArg Fin.val h).symm
          have hsub (i : ι) : ¬s ⊆ {i} := fun h ↦ hc (by
            have := card_le_card h
            have := card_pos.mpr (nonempty_iff_ne_empty.mpr he)
            simp_all)
          simp [hk, he, hsub, Pi.single_eq_of_ne]
    · simp [Pi.single_apply, smul_ite, subsetMean_term, k]

end AlmostIdempotent.Factorization.RealRepair
