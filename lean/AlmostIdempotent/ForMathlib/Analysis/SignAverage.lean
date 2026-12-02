/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Module.BigOperators
public import Mathlib.Analysis.Normed.Group.Constructions
public import Mathlib.Analysis.Normed.Module.Basic
public import Mathlib.Analysis.Normed.Module.Normalize
public import Mathlib.LinearAlgebra.Pi
public import Mathlib.Analysis.Normed.Ring.Basic
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.NormNum
public import Mathlib.Tactic.GCongr

/-!
# Extracting the diagonal of a bilinear map by averaging signs

## Implementation notes

The coordinates of a Boolean cube give independent signs even for the empty index type.
All sums are finite and their normalization is made explicit.
-/

@[expose] public section

namespace Fintype

variable {ι V : Type*} [Fintype ι] [DecidableEq ι] [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- The sign associated to one Boolean coordinate. -/
def boolSign (b : Bool) : ℝ := if b then -1 else 1

/-- Distinct coordinate signs have zero covariance. -/
theorem sum_boolSign_mul (i j : ι) :
    ∑ ε : ι → Bool, boolSign (ε i) * boolSign (ε j) =
      if i = j then (Fintype.card (ι → Bool) : ℝ) else 0 := by
  classical
  by_cases hij : i = j
  · subst j
    have hs (b : Bool) : boolSign b * boolSign b = 1 := by cases b <;> norm_num [boolSign]
    simp [hs]
  · simp only [hij, ↓reduceIte]
    let flip : (ι → Bool) ≃ (ι → Bool) :=
      Equiv.piCongrRight fun k ↦ if k = i then Equiv.swap true false else Equiv.refl Bool
    let f := fun ε : ι → Bool ↦ boolSign (ε i) * boolSign (ε j)
    have hflip (ε : ι → Bool) : f (flip ε) = -f ε := by
      change boolSign ((if i = i then Equiv.swap true false else Equiv.refl Bool) (ε i)) *
        boolSign ((if j = i then Equiv.swap true false else Equiv.refl Bool) (ε j)) = _
      simp only [eq_self, Ne.symm hij, ↓reduceIte, Equiv.refl_apply]
      cases hi : ε i <;> cases hj : ε j <;> simp [f, hi, hj, boolSign]
    have h := flip.sum_comp f
    simp_rw [hflip, Finset.sum_neg_distrib] at h
    linarith

/-- Coordinates expanded in the standard basis of the real function space. -/
private theorem sum_smul_single_one (x : ι → ℝ) :
    ∑ i, x i • (Pi.single i (1 : ℝ)) = x := by
  simpa only [← Pi.single_smul, smul_eq_mul, mul_one] using Finset.univ_sum_single x

/-- A dimension-independent bound on the diagonal of a bounded bilinear map on ℓ∞. -/
theorem norm_sum_smul_bilinear_diagonal_le (B : (ι → ℝ) →ₗ[ℝ] (ι → ℝ) →ₗ[ℝ] V)
    {c : ℝ} (hc : 0 ≤ c) (hB : ∀ x y, ‖B x y‖ ≤ c * ‖x‖ * ‖y‖) (x : ι → ℝ) :
    ‖∑ i, x i • B (Pi.single i 1) (Pi.single i 1)‖ ≤ c * ‖x‖ := by
  classical
  let e (i : ι) : ι → ℝ := Pi.single i 1
  let σ := fun (ε : ι → Bool) i ↦ boolSign (ε i)
  let N : ℝ := Fintype.card (ι → Bool)
  have hN : 0 < N := by dsimp [N]; exact_mod_cast Fintype.card_pos
  have hexp (a b : ι → ℝ) : B a b = ∑ i, ∑ j, (a i * b j) • B (e i) (e j) := by
    conv_lhs => rw [← sum_smul_single_one a, ← sum_smul_single_one b]
    simp only [map_sum, map_smul, LinearMap.sum_apply, LinearMap.smul_apply, Finset.smul_sum,
      smul_smul, e]
    rw [Finset.sum_comm]
    simp only [mul_comm]
  have hid : ∑ ε : ι → Bool, B (x * σ ε) (σ ε) =
      N • ∑ i, x i • B (e i) (e i) := by
    conv_lhs => arg 2; ext ε; rw [hexp]
    simp only [Pi.mul_apply, mul_assoc]
    rw [Finset.sum_comm, Finset.smul_sum]
    apply Finset.sum_congr rfl
    intro i _
    rw [Finset.sum_comm]
    simp only [← Finset.sum_smul, ← Finset.mul_sum, σ, sum_boolSign_mul]
    simp [N, smul_smul, mul_comm]
  have hσ (ε : ι → Bool) : ‖σ ε‖ ≤ 1 := by
    apply (pi_norm_le_iff_of_nonneg zero_le_one).2
    intro i
    cases hi : ε i <;> simp [σ, boolSign, hi]
  have hi (ε : ι → Bool) : ‖B (x * σ ε) (σ ε)‖ ≤ c * ‖x‖ := by
    have ha := (norm_mul_le x (σ ε)).trans (mul_le_of_le_one_right (norm_nonneg _) (hσ ε))
    calc
      _ ≤ c * ‖x * σ ε‖ * ‖σ ε‖ := hB _ _
      _ ≤ c * ‖x‖ * 1 := mul_le_mul (mul_le_mul_of_nonneg_left ha hc) (hσ ε)
        (norm_nonneg _) (mul_nonneg hc (norm_nonneg x))
      _ = _ := mul_one _
  apply le_of_mul_le_mul_left _ hN
  calc
    N * ‖∑ i, x i • B (e i) (e i)‖ = ‖∑ ε, B (x * σ ε) (σ ε)‖ := by
      rw [hid, norm_smul, Real.norm_of_nonneg hN.le]
    _ ≤ ∑ ε, ‖B (x * σ ε) (σ ε)‖ := norm_sum_le _ _
    _ ≤ ∑ _ε : ι → Bool, c * ‖x‖ := Finset.sum_le_sum fun ε _ ↦ hi ε
    _ = _ := by simp [N, nsmul_eq_mul]

/-- Two successive diagonal extractions bound the coincident terms of a trilinear map.
It suffices to test the map on three contractions. -/
theorem norm_sum_trilinear_diagonal_le
    (F : (ι → ℝ) →ₗ[ℝ] (ι → ℝ) →ₗ[ℝ] (ι → ℝ) →ₗ[ℝ] V) {c : ℝ} (hc : 0 ≤ c)
    (hF : ∀ a b d, ‖a‖ ≤ 1 → ‖b‖ ≤ 1 → ‖d‖ ≤ 1 → ‖F a b d‖ ≤ c) :
    ‖∑ i, F (Pi.single i 1) (Pi.single i 1) (Pi.single i 1)‖ ≤ c := by
  classical
  let e (i : ι) : ι → ℝ := Pi.single i 1
  have hnorm (a : ι → ℝ) : ‖NormedSpace.normalize a‖ ≤ 1 := by
    by_cases h : a = 0
    · simp [h]
    · exact (NormedSpace.norm_normalize h).le
  have hb (a b d : ι → ℝ) : ‖F a b d‖ ≤ c * ‖a‖ * ‖b‖ * ‖d‖ := by
    let a' := NormedSpace.normalize a
    let b' := NormedSpace.normalize b
    let d' := NormedSpace.normalize d
    have hh := hF a' b' d' (hnorm a) (hnorm b) (hnorm d)
    calc
      _ = ‖F (‖a‖ • a') (‖b‖ • b') (‖d‖ • d')‖ := by simp [a', b', d']
      _ = ‖a‖ * (‖b‖ * (‖d‖ * ‖F a' b' d'‖)) := by
        simp only [map_smul, LinearMap.smul_apply, norm_smul, norm_norm]
        ring
      _ ≤ ‖a‖ * (‖b‖ * (‖d‖ * c)) := by gcongr
      _ = _ := by ring
  let G : (ι → ℝ) →ₗ[ℝ] (ι → ℝ) →ₗ[ℝ] V :=
    { toFun := fun a ↦ ∑ i, (LinearMap.proj i).smulRight (F a (e i) (e i))
      map_add' := fun a b ↦ LinearMap.ext fun d ↦ by
        simp [LinearMap.sum_apply, smul_add, Finset.sum_add_distrib]
      map_smul' := fun t a ↦ LinearMap.ext fun d ↦ by
        simp [LinearMap.sum_apply, Finset.smul_sum, smul_comm t] }
  have hG (a b) : ‖G a b‖ ≤ c * ‖a‖ * ‖b‖ := by
    simpa [G, LinearMap.sum_apply, e] using
      norm_sum_smul_bilinear_diagonal_le (F a) (mul_nonneg hc (norm_nonneg a)) (hb a) b
  have he (i : ι) : G (e i) (e i) = F (e i) (e i) (e i) := by
    simp [G, e, LinearMap.sum_apply, Pi.single_apply, ite_smul]
  have h := norm_sum_smul_bilinear_diagonal_le G hc hG 1
  change ‖∑ i, (1 : ℝ) • G (e i) (e i)‖ ≤ c * ‖(1 : ι → ℝ)‖ at h
  simp only [one_smul, he] at h
  exact h.trans (mul_le_of_le_one_right hc <|
    (pi_norm_le_iff_of_nonneg zero_le_one).2 fun _ ↦ (norm_one : ‖(1 : ℝ)‖ = 1).le)

end Fintype
