/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.DirectSum.Center
public import AlmostIdempotent.Resets.DirectSum.OffBlock
public import AlmostIdempotent.Resets.Infinitesimal
import Mathlib.Analysis.Normed.Module.HahnBanach

/-!
# Correction of one output coordinate

## Implementation notes

The correction is a row on the entire source. Its off-block component is fixed
by the central unit, and its restriction to the chosen coordinate is corrected
using the estimate for that single algebra.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {X : ι → Type*} [∀ i, UnitalJBAlgebra (X i)]

/-- Coordinatewise bilinear product of a family of JB algebras. -/
noncomputable def familyMul : Product (∀ i, X i) :=
  LinearMap.mk₂ ℝ (· * ·) add_mul
    (fun t x y ↦ funext fun i ↦ smul_mul_assoc t (x i) (y i)) mul_add
    (fun t x y ↦ funext fun i ↦ mul_smul_comm t (x i) (y i))

/-- Drop a single coordinate; this projection is contractive also on an empty complement. -/
private theorem complement_bound (i : ι) (x : ∀ j, X j) :
    ‖x - Pi.single i (x i)‖ ≤ ‖x‖ := by
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2
  intro j
  by_cases h : j = i
  · subst j; simp
  · simpa [Pi.single_eq_of_ne h] using norm_le_pi_norm x j

omit [Fintype ι] in
/-- Single-coordinate inclusions preserve the (nonunital) product. -/
private theorem single_product (i : ι) (a b : X i) :
    (Pi.single i (a * b) : ∀ j, X j) = Pi.single i a * Pi.single i b := by
  ext j
  by_cases h : j = i
  · subst j; simp
  · simp [Pi.single_eq_of_ne h]

/-- Splitting both inputs separates two off-block terms from the diagonal term. -/
private theorem splitInputs {J V : Type*} [AddCommGroup J] [Module ℝ J] [AddCommGroup V]
    [Module ℝ V] (E : J →ₗ[ℝ] J →ₗ[ℝ] V) (x y a b : J) :
    E x y = E x (y-b) + E (x-a) b + E a b := by
  simp only [map_sub, LinearMap.sub_apply]
  abel

omit [DecidableEq ι] in
/-- Row correction with a uniform constant for every coordinate. -/
theorem coordinateCorrection (i : ι) [FiniteDimensional ℝ (X i)]
    (hblock : LinearEstimate (X i) matrixK)
    (B : Product (∀ j, X j)) {b D : ℝ} (hb : 0 ≤ b) (hD : 0 ≤ D)
    (hs : ∀ x y, B x y = B y x) (hu : ∀ x, B 1 x = 0)
    (hB : ∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖)
    (hF : ∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    (h1 : ‖(1 : ∀ j, X j)‖ ≤ 1) :
    ∃ T : (∀ j, X j) →ₗ[ℝ] X i, T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ sumK * b * ‖x‖) ∧
      ∀ x y, ‖B x y i + T (x * y) - T x * y i - x i * T y‖ ≤ sumK * D * ‖x‖ * ‖y‖ := by
  classical
  rcases subsingleton_or_nontrivial (X i) with h | h
  · refine ⟨0, rfl, fun x ↦ ?_, fun x y ↦ ?_⟩
    · simp [sumK, mul_nonneg hb (norm_nonneg x), mul_assoc]
    · rw [Subsingleton.elim (_ - _ : X i) 0, norm_zero]
      unfold sumK; positivity
  let I := LinearMap.single ℝ X i
  let P : (∀ j, X j) →ₗ[ℝ] X i := LinearMap.proj i
  let Q := (LinearMap.id : Module.End ℝ (∀ j, X j)) - I ∘ₗ P
  let p := I 1
  let M := LinearMap.mul ℝ (X i)
  have hI (a) : ‖I a‖ = ‖a‖ := Pi.norm_single _
  have hP (x) : ‖P x‖ ≤ ‖x‖ := norm_le_pi_norm x i
  have hQ (x) : ‖Q x‖ ≤ ‖x‖ := complement_bound i x
  have hPI (a) : P (I a) = a := Pi.single_eq_same i a
  have hQI (a) : Q (I a) = 0 := by change I a - I (P (I a)) = 0; rw [hPI, sub_self]
  have hPQ (x) : P (Q x) = 0 := by change P (x - I (P x)) = 0; rw [map_sub, hPI, sub_self]
  have hone : ‖(1 : X i)‖ = 1 := by
    have H := IsJBNorm.norm_sq (1 : X i)
    rw [one_mul] at H
    have hp : 0 < ‖(1 : X i)‖ := norm_pos_iff.mpr (by
      intro he
      obtain ⟨a, ha⟩ := exists_ne (0 : X i)
      exact ha (by simpa [he] using (one_mul a).symm))
    nlinarith
  have hp : ‖p‖ = 1 := (hI _).trans hone
  obtain ⟨f, hf, hfu⟩ := exists_dual_vector ℝ (1 : X i) (by simp [hone])
  let U := (P ∘ₗ B p) ∘ₗ Q
  let S := f.toLinearMap.smulRight (-U 1)
  let T := U + S ∘ₗ P
  have hU (x) : ‖U x‖ ≤ b * ‖x‖ := by
    apply (hP _).trans ((hB p _).trans _)
    rw [hp, mul_one]
    exact mul_le_mul_of_nonneg_left (hQ x) hb
  have hS (a) : ‖S a‖ ≤ b * ‖a‖ := by
    change ‖f a • -U 1‖ ≤ _
    rw [norm_smul, norm_neg, mul_comm b]
    apply mul_le_mul (by simpa [hf] using f.le_opNorm a) ((hU _).trans _)
      (norm_nonneg _) (norm_nonneg _)
    simpa using mul_le_mul_of_nonneg_left h1 hb
  have hTu : T 1 = 0 := by
    change U 1 + f 1 • -U 1 = 0; simp [hfu, hone]
  have hT (x) : ‖T x‖ ≤ 2 * b * ‖x‖ := by
    apply (norm_add_le _ _).trans
    change ‖U x‖ + ‖S (P x)‖ ≤ _
    linarith only [hU x, (hS (P x)).trans (mul_le_mul_of_nonneg_left (hP x) hb)]
  let E := B.compr₂ P + familyMul.compr₂ T - M.compl₁₂ T P - M.compl₁₂ P T
  have hE (x y) : E x y = P (B x y) + T (x*y) - T x * P y - P x * T y := rfl
  have hEs (x y) : E x y = E y x := by
    rw [hE, hE, hs x y, mul_comm x y, mul_comm (T x), mul_comm (P x)]
    abel
  have hEu (x) : E 1 x = 0 := by simp [hE, hu, hTu, P]
  have hToff (x) (hx : P x = 0) : T x = B p x i := by
    change P (B p (x - I (P x))) + S (P x) = _; simp [hx, P]
  have hoff (x y) (hy : P y = 0) : ‖E x y‖ ≤ 9 * D * ‖x‖ * ‖y‖ := by
    have hxy : P (x*y) = 0 := by change P x * P y = 0; rw [hy, mul_zero]
    rw [hE, hToff _ hxy, hToff _ hy, hy, mul_zero, sub_zero]
    exact offBlockBound B i hD hF hone x y hy
  let C := E.compl₁₂ I I
  have hTI (a) : T (I a) = S a := by
    change P (B p (Q (I a))) + S (P (I a)) = _; simp [hQI, hPI]
  have hC (a c) : C a c = P (B (I a) (I c)) + S (a*c) - S a * c - a * S c := by
    change E (I a) (I c) = _
    rw [hE, ← show I (a*c) = I a * I c from single_product i _ _, hTI, hTI, hTI, hPI, hPI]
  have hCn (a c) : ‖C a c‖ ≤ (4*b) * ‖a‖ * ‖c‖ := by
    rw [hC]
    have h₀ := (hP _).trans (hB (I a) (I c)); rw [hI, hI] at h₀
    have h₁ := (hS (a*c)).trans (mul_le_mul_of_nonneg_left (IsJBNorm.norm_mul_le a c) hb)
    have h₂ := (IsJBNorm.norm_mul_le (S a) c).trans
      (mul_le_mul_of_nonneg_right (hS a) (norm_nonneg c))
    have h₃ := (IsJBNorm.norm_mul_le a (S c)).trans
      (mul_le_mul_of_nonneg_left (hS c) (norm_nonneg a))
    exact ((norm_sub_le _ _).trans (add_le_add ((norm_sub_le _ _).trans (add_le_add
      ((norm_add_le _ _).trans (add_le_add h₀ h₁)) h₂)) h₃)).trans_eq (by ring)
  have hCu (a) : ‖C 1 a‖ ≤ 9 * D * ‖a‖ := by
    have H := hoff (I a) (Q 1) (hPQ 1)
    rw [hEs] at H
    have hid : E (Q 1) (I a) = -C 1 a := by
      change E (1 - I 1) (I a) = - E (I 1) (I a)
      rw [map_sub, LinearMap.sub_apply, hEu, zero_sub]
    rw [hid, norm_neg, hI] at H
    apply H.trans
    simpa using mul_le_mul_of_nonneg_left ((hQ _).trans h1) (by positivity : 0 ≤ 9 * D * ‖a‖)
  obtain ⟨F, hFs, hFu, hFn, hCF⟩ := centerCochain C 1 hone (by positivity) (by positivity)
    (fun a c ↦ hEs _ _) hCn hCu
  let raw := (B.compl₁₂ I I).compr₂ P
  have hraw (a c) : ‖raw a c‖ ≤ b * ‖a‖ * ‖c‖ := by
    change ‖P (B (I a) (I c))‖ ≤ _
    simpa only [hI] using (hP _).trans (hB (I a) (I c))
  have hrawF (a c) : ‖jordanVariation M raw a c‖ ≤ D * ‖a‖ ^ 3 * ‖c‖ := by
    have hid : jordanVariation M raw a c = P (firstVariation B (I a) (I c)) := by
      dsimp [jordanVariation, firstVariation, raw, M, P, I, LinearMap.single_apply]
      simp only [single_product, Pi.single_eq_same]
    rw [hid]
    simpa only [hI] using (hP _).trans (hF (I a) (I c))
  have hA : IsNormApproxJB 0 M 1 := {
    finiteDimensional := inferInstance
    comm := mul_comm
    norm_mul_le := fun x y ↦ by simpa [M] using IsJBNorm.norm_mul_le x y
    norm_sq_ge := fun x ↦ by simpa [M] using (IsJBNorm.norm_sq x).ge
    norm_sq_le_norm_add := fun x y ↦ by simpa [M] using IsJBNorm.norm_sq_le x y
    jordan := fun x y ↦ by simp [M, mul_comm ((x*x)*y) x, mul_comm y x,
      IsJordan.lmul_lmul_comm_lmul]
    unit := fun x ↦ by simp [M]
    norm_unit := by simp [hone] }
  have hCg : C = raw + differential M S := by
    ext a c
    rw [hC]
    change _ = P (B (I a) (I c)) + (S (a*c) - S a * c - a * S c)
    abel
  have hFv (a c) : ‖firstVariation F a c‖ ≤ 163 * D * ‖a‖ ^ 3 * ‖c‖ := by
    have hd := (linearizedJordan hA (C-F) 0 hCF a c).2
    have heq : jordanVariation M (C - F) a c =
        jordanVariation M C a c - jordanVariation M F a c := by
      simp only [jordanVariation, LinearMap.sub_apply, map_sub]; abel
    rw [heq, norm_sub_rev] at hd
    have hg := (linearizedJordan hA raw S hraw a c).1
    rw [← hCg] at hg
    change ‖jordanVariation M F a c‖ ≤ _
    linarith only [hd, hg.symm ▸ hrawF a c,
      norm_le_norm_add_norm_sub' (jordanVariation M F a c) (jordanVariation M C a c)]
  obtain ⟨V, hVu, hV, hVr⟩ := hblock F _ _ (by positivity) (by positivity) hFs hFu hFn hFv
  refine ⟨T + V ∘ₗ P, by change T 1 + V 1 = 0; simp [hTu, hVu], ?_, ?_⟩
  · intro x
    apply (norm_add_le _ _).trans
    have H := (hV (P x)).trans (mul_le_mul_of_nonneg_left (hP x) (by unfold matrixK; positivity))
    have H' := hT x
    norm_num [matrixK, sumK] at H ⊢
    nlinarith only [H, H', mul_nonneg hb (norm_nonneg x)]
  · intro x y
    have H₁ := (hoff x (Q y) (hPQ y)).trans (mul_le_mul_of_nonneg_left (hQ y) (by positivity))
    have H₂ := hoff (I (P y)) (Q x) (hPQ x)
    rw [hEs, hI] at H₂
    have H₂' := H₂.trans (mul_le_mul (mul_le_mul_of_nonneg_left (hP y) (by positivity))
      (hQ x) (norm_nonneg _) (by positivity))
    have hid : E x y = E x (Q y) + E (Q x) (I (P y)) + C (P x) (P y) := by
      exact splitInputs E x y (I (P x)) (I (P y))
    have H₃ := (hCF (P x) (P y)).trans (mul_le_mul (mul_le_mul_of_nonneg_left (hP x)
      (by positivity)) (hP y) (norm_nonneg _) (by positivity))
    have H₄ := (hVr (P x) (P y)).trans (mul_le_mul (mul_le_mul_of_nonneg_left (hP x)
      (by unfold matrixK; positivity)) (hP y) (norm_nonneg _) (by unfold matrixK; positivity))
    let r := F (P x) (P y) + V (P x * P y) - V (P x) * P y - P x * V (P y)
    have H := (norm_add_le _ r).trans (add_le_add ((norm_add_le _ _).trans
      (add_le_add ((norm_add_le _ _).trans (add_le_add H₁ H₂')) H₃)) H₄)
    convert H.trans (show _ ≤ sumK * D * ‖x‖ * ‖y‖ by
      norm_num [matrixK, sumK]
      nlinarith only [mul_nonneg (mul_nonneg hD (norm_nonneg x)) (norm_nonneg y)]) using 1
    congr 1
    dsimp only [r, LinearMap.add_apply, LinearMap.comp_apply, LinearMap.sub_apply]
    change P (B x y) + (T (x*y) + V (P x * P y)) - (T x + V (P x)) * P y -
      P x * (T y + V (P y)) = _
    calc
      _ = (P (B x y) + T (x*y) - T x * P y - P x * T y) +
          (V (P x * P y) - V (P x) * P y - P x * V (P y)) := by
        rw [add_mul, mul_add]; abel
      _ = _ := by rw [← hE, hid]; abel

end AlmostIdempotent.N2
