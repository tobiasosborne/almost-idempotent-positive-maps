/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Peirce.Rounding

/-!
# Quantitative localization of the real Peirce projections

## Implementation notes

We compare the rounded projections to the quadratic Lagrange polynomials. Multiplying
a Lagrange polynomial by its local linear factor gives a multiple of the Peirce cubic.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
local notation "D" => A →L[ℝ] A

/-- The defect of the endpoint Lagrange polynomial factors through the Peirce cubic. -/
theorem lagrange_defect (T : D) (s : ℝ) (hT : ‖T‖ ≤ 21 / 10)
    (hc : ‖2 • T ^ 3 - 3 • T ^ 2 + T‖ ≤ 56 * s) :
    let F := 2 • T ^ 2 - T
    ‖F - F ^ 2‖ ≤ 336 * s := by
  have hs : 0 ≤ s := by linarith [(norm_nonneg _).trans hc]
  have hid : (2 • T ^ 2 - T) - (2 • T ^ 2 - T) ^ 2 =
      -((2 • T + 1) * (2 • T ^ 3 - 3 • T ^ 2 + T)) := by
    simp only [nsmul_eq_mul, Nat.cast_ofNat]
    noncomm_ring
  dsimp only
  rw [hid, norm_neg]
  apply (norm_mul_le _ _).trans
  calc
    _ ≤ 6 * (56 * s) := by
      gcongr
      calc
        ‖2 • T + 1‖ ≤ ‖T‖ + ‖T‖ + 1 := by
          rw [two_smul]
          exact (norm_add_le _ _).trans
            (add_le_add (norm_add_le _ _) ContinuousLinearMap.norm_id_le)
        _ ≤ _ := by linarith
    _ = _ := by ring

/-- The endpoint Lagrange polynomial is bounded on the full multiplier norm range. -/
private theorem lagrange_norm (T : D) (hT : ‖T‖ ≤ 21 / 10) : ‖2 • T ^ 2 - T‖ ≤ 11 := by
  calc
    _ ≤ ‖T ^ 2‖ + ‖T ^ 2‖ + ‖T‖ := by
      rw [two_smul]
      exact (norm_sub_le _ _).trans (add_le_add (norm_add_le _ _) le_rfl)
    _ ≤ _ := by
      have hsq := (norm_pow_le' T (by decide : 0 < 2)).trans
        (pow_le_pow_left₀ (norm_nonneg T) hT 2)
      linarith

variable [CompleteSpace A]

/-- At either endpoint the projection differs little from its Lagrange polynomial. -/
theorem endpointApprox (T : D) (s : ℝ) (hs : s ≤ 1 / 10 ^ 14) (hT : ‖T‖ ≤ 21 / 10)
    (hc : ‖2 • T ^ 3 - 3 • T ^ 2 + T‖ ≤ 56 * s) :
    let F := 2 • T ^ 2 - T
    ‖rounded F - F‖ ≤ 20160 * s := by
  let F := 2 • T ^ 2 - T
  have hd : ‖F - F ^ 2‖ ≤ 336 * s := lagrange_defect T s hT hc
  have ht := realBinomialTail (d := F - F ^ 2) (by linarith)
  have hF : ‖F‖ ≤ 11 := lagrange_norm T hT
  have h2F : ‖2 • F - 1‖ ≤ 23 := by
    rw [two_smul]
    exact ((norm_sub_le _ _).trans
      (add_le_add (norm_add_le _ _) ContinuousLinearMap.norm_id_le)).trans (by linarith)
  have he : rounded F - F =
      (2⁻¹ : ℝ) • ((2 • F - 1) * (realBinomialSum (F - F ^ 2) - 1)) := by
    simp only [rounded, mul_sub, mul_one, two_smul, smul_add, smul_sub]
    module
  change ‖rounded F - F‖ ≤ _
  rw [he, norm_smul, Real.norm_of_nonneg (by norm_num : 0 ≤ (2⁻¹ : ℝ))]
  calc
    _ ≤ 2⁻¹ * (23 * (5 * (336 * s))) := by grw [norm_mul_le, h2F, ht, hd]
    _ ≤ _ := by linarith [(norm_nonneg _).trans hd]

/-- Local estimates and algebraic identities for one endpoint. -/
theorem endpointLaws (T : D) (s : ℝ) (hs : s ≤ 1 / 10 ^ 14) (hT : ‖T‖ ≤ 21 / 10)
    (hc : ‖2 • T ^ 3 - 3 • T ^ 2 + T‖ ≤ 56 * s) :
    let F := 2 • T ^ 2 - T
    let Q := rounded F
    Q * Q = Q ∧ ‖Q‖ ≤ 12 ∧ ‖(T - 1) * Q‖ ≤ 70000 * s ∧
      ∀ U, Commute U T → Commute U Q := by
  let F := 2 • T ^ 2 - T
  let Q := rounded F
  have hd : 4 * ‖F - F ^ 2‖ < 1 := by linarith [lagrange_defect T s hT hc]
  have hdiff : ‖Q - F‖ ≤ 20160 * s := endpointApprox T s hs hT hc
  have hF : ‖F‖ ≤ 11 := lagrange_norm T hT
  refine ⟨by simpa only [← sq] using rounded_sq hd, ?_, ?_, ?_⟩
  · have h := norm_add_le (Q - F) F
    rw [sub_add_cancel] at h
    linarith
  · have hid : (T - 1) * Q = (T - 1) * (Q - F) + (2 • T ^ 3 - 3 • T ^ 2 + T) := by
      dsimp only [F]
      simp only [nsmul_eq_mul, Nat.cast_ofNat]
      noncomm_ring
    have hsub : ‖T - 1‖ ≤ 31 / 10 :=
      ((norm_sub_le _ _).trans (add_le_add hT ContinuousLinearMap.norm_id_le)).trans (by norm_num)
    change ‖(T - 1) * Q‖ ≤ _
    rw [hid]
    calc
      _ ≤ 31 / 10 * (20160 * s) + 56 * s := by grw [norm_add_le, norm_mul_le, hsub, hdiff, hc]
      _ ≤ _ := by linarith [(norm_nonneg _).trans hc]
  · intro U hU
    apply rounded_commute _ hd
    dsimp only [F]
    rw [two_smul]
    exact ((hU.pow_right 2).add_right (hU.pow_right 2)).sub_right hU

omit [CompleteSpace A] in
/-- Two commuting projections with disjoint localization estimates annihilate each other. -/
private theorem orthogonal_endpoints (T R Q : D) (hR : R * R = R) (hQ : Q * Q = Q)
    (hRQ : Commute R Q) (h0 : ‖T * R‖ ≤ 1 / 4) (h1 : ‖(T - 1) * Q‖ ≤ 1 / 4) :
    R * Q = 0 := by
  ext x
  let z := (R * Q) x
  have hrz : R z = z := by
    change (R * (R * Q)) x = _
    rw [← mul_assoc, hR]
  have hqz : Q z = z := by
    change (Q * (R * Q)) x = _
    rw [← mul_assoc, ← hRQ.eq, mul_assoc, hQ]
  have ha := ((T * R).le_opNorm z).trans (mul_le_mul_of_nonneg_right h0 (norm_nonneg z))
  have hb := (((T - 1) * Q).le_opNorm z).trans (mul_le_mul_of_nonneg_right h1 (norm_nonneg z))
  change ‖T (R z)‖ ≤ _ at ha
  change ‖T (Q z) - Q z‖ ≤ _ at hb
  rw [hrz] at ha
  rw [hqz, norm_sub_rev] at hb
  have hh := norm_add_le (z - T z) (T z)
  rw [sub_add_cancel] at hh
  exact norm_le_zero_iff.mp (by linarith : ‖z‖ ≤ 0)

/-- Three rounded Lagrange polynomials resolve the identity with controlled local residuals. -/
theorem continuousResolution (T : D) (s : ℝ) (hs : s ≤ 1 / 10 ^ 14) (hT : ‖T‖ ≤ 11 / 10)
    (hc : ‖2 • T ^ 3 - 3 • T ^ 2 + T‖ ≤ 56 * s) :
    let S := 1 - T
    let R := rounded (2 • S ^ 2 - S)
    let Q := rounded (2 • T ^ 2 - T)
    let P : Fin 3 → D := ![R, 1 - R - Q, Q]
    (∑ i, P i) = 1 ∧ ∀ i, Commute (P i) T ∧ (∀ j, P i * P j = if i = j then P i else 0) ∧
      ‖P i‖ ≤ 320 ∧ ‖T * P i - ((i.val : ℝ) / 2) • P i‖ ≤ 10 ^ 5 * s := by
  let S := 1 - T
  let F := 2 • T ^ 2 - T
  let G := 2 • S ^ 2 - S
  let Q := rounded F
  let R := rounded G
  let M := 1 - R - Q
  have hS : ‖S‖ ≤ 21 / 10 :=
    ((norm_sub_le _ _).trans (add_le_add ContinuousLinearMap.norm_id_le hT)).trans (by norm_num)
  have hcS : ‖2 • S ^ 3 - 3 • S ^ 2 + S‖ ≤ 56 * s := by
    have he : 2 • S ^ 3 - 3 • S ^ 2 + S = -(2 • T ^ 3 - 3 • T ^ 2 + T) := by
      dsimp only [S]
      simp only [nsmul_eq_mul, Nat.cast_ofNat]
      noncomm_ring
    rwa [he, norm_neg]
  have hn := (norm_nonneg _).trans hc
  obtain ⟨hQ, hnQ, h1, hQc⟩ := endpointLaws T s hs (hT.trans (by norm_num)) hc
  obtain ⟨hR, hnR, h0, hRc⟩ := endpointLaws S s hs hS hcS
  change Q * Q = Q at hQ
  change R * R = R at hR
  change ‖Q‖ ≤ 12 at hnQ
  change ‖R‖ ≤ 12 at hnR
  change ‖(T - 1) * Q‖ ≤ _ at h1
  change ‖(1 - T - 1) * R‖ ≤ _ at h0
  rw [sub_right_comm, sub_self, zero_sub, neg_mul, norm_neg] at h0
  have cQ : Commute T Q := hQc T (Commute.refl T)
  have cR : Commute T R := hRc T ((Commute.one_right T).sub_right (Commute.refl T))
  have cRQ : Commute R Q := hQc R cR.symm
  have hRQ := orthogonal_endpoints T R Q hR hQ cRQ (by linarith) (by linarith)
  have hQR := cRQ.eq.symm.trans hRQ
  have cM : Commute M T := ((Commute.one_left T).sub_left cR.symm).sub_left cQ.symm
  have hnM : ‖M‖ ≤ 320 := by
    calc
      _ ≤ (1 + ‖R‖) + ‖Q‖ := by
        exact (norm_sub_le _ _).trans (add_le_add
          ((norm_sub_le _ _).trans (add_le_add ContinuousLinearMap.norm_id_le le_rfl)) le_rfl)
      _ ≤ _ := by linarith
  have heQ : ‖Q - F‖ ≤ 20160 * s := endpointApprox T s hs (hT.trans (by norm_num)) hc
  have heR : ‖R - G‖ ≤ 20160 * s := endpointApprox S s hs hS hcS
  have h2T : ‖2 • T - 1‖ ≤ 16 / 5 := by
    rw [two_smul]
    exact ((norm_sub_le _ _).trans
      (add_le_add (norm_add_le _ _) ContinuousLinearMap.norm_id_le)).trans (by linarith)
  have hM : ‖T * M - (1 / 2 : ℝ) • M‖ ≤ 10 ^ 5 * s := by
    have he : (2 • T - 1) * M =
        -(4 • (2 • T ^ 3 - 3 • T ^ 2 + T)) - (2 • T - 1) * ((R - G) + (Q - F)) := by
      dsimp only [M, G, S, F]
      simp only [nsmul_eq_mul, Nat.cast_ofNat]
      noncomm_ring
    have hscale : T * M - (1 / 2 : ℝ) • M = (1 / 2 : ℝ) • ((2 • T - 1) * M) := by
      rw [two_smul, sub_mul, add_mul, one_mul]
      module
    rw [hscale, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2), he]
    calc
      _ ≤ 1 / 2 * (4 * (56 * s) + (16 / 5) * (20160 * s + 20160 * s)) := by
        grw [norm_sub_le, norm_neg, norm_nsmul_le, hc, norm_mul_le, h2T, norm_add_le, heR, heQ]
        norm_num
      _ ≤ _ := by linarith
  let P : Fin 3 → D := ![R, M, Q]
  change (∑ i, P i) = 1 ∧ _
  refine ⟨by simp [P, M, Fin.sum_univ_three]; abel, ?_⟩
  intro i
  change Commute (P i) T ∧ (∀ j, P i * P j = if i = j then P i else 0) ∧ _
  refine ⟨?_, ?_, ?_⟩
  · fin_cases i
    exacts [cR.symm, cM, cQ.symm]
  · intro j
    fin_cases i <;> fin_cases j <;>
      simp [P, M, sub_mul, mul_sub, hQ, hR, hQR, hRQ]
  · change ‖P i‖ ≤ 320 ∧ ‖T * P i - ((i.val : ℝ) / 2) • P i‖ ≤ 10 ^ 5 * s
    fin_cases i
    · norm_num [P]
      constructor <;> linarith
    · simpa [P] using And.intro hnM hM
    · change ‖Q‖ ≤ 320 ∧ ‖T * Q - ((2 : ℝ) / 2) • Q‖ ≤ 10 ^ 5 * s
      rw [div_self (by norm_num : (2 : ℝ) ≠ 0), one_smul]
      rw [sub_mul, one_mul] at h1
      constructor <;> linarith

end AlmostIdempotent.N2
