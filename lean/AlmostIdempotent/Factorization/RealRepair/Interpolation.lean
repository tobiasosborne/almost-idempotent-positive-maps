/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RealRepair.Singleton
public import AlmostIdempotent.Jordan.Models.Instances

/-!
# Bernoulli expansion of the real singleton error

## Implementation notes

We first construct the polynomial on squares. Polarizing the square at the
identity extends the construction to an arbitrary input with twice the bound.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RealRepair

open HermMat Matrix RepairSums

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ} {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}
variable {n : ℕ}

/-- The first-order discrepancy at a fixed subset and permuted square root. -/
private noncomputable def discrepancy (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    (B : Matrix (Fin (s.real.get i)) (Fin (s.real.get i)) ℝ) (q : Finset (Fin (s.real.get i))) :=
  let D := signedBlock p i
  let a := mask B q
  compress h.data (D a) (D (proj q) + (δ / 2) • 1) - D (quadratic a (proj q))

/-- The noncommutative products use two copies of the mask and one of the projection. -/
private theorem polynomial_discrepancy (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    (B : Matrix (Fin (s.real.get i)) (Fin (s.real.get i)) ℝ) :
    CubePolynomial 5 (discrepancy h p i B) := by
  let D := signedBlock p i
  let T := (selfAdjoint.submodule ℝ (Op E)).subtype.comp D
  let R := (onSA h.data.positive).comp (realPart : Op E →ₗ[ℝ] SA E)
  have ha := polynomial_mask B
  have hq := polynomial_proj (n := s.real.get i)
  have hA := ha.map T
  have hQ := (hq.map T).add (CubePolynomial.const ((δ / 2) • (1 : Op E)) 1)
  have hcomp := (((hA.bilin hQ (LinearMap.mul ℝ _)).bilin hA (LinearMap.mul ℝ _)).map R)
  have hM := ha.bilin (ha.bilin hq (LinearMap.mul ℝ _)) (LinearMap.mul ℝ _)
  have hN := (ha.bilin ha (LinearMap.mul ℝ _)).bilin hq (LinearMap.mul ℝ _)
  have hpoly := hcomp.add (((hM.add hM).add (hN.map (-LinearMap.id))).map (-D))
  convert hpoly using 1
  funext q
  let a := D (mask B q)
  let m := D (proj q) + (δ / 2) • 1
  let Z : SA E := ⟨(a : Op E) * (m : Op E) * (a : Op E), m.property.conjugate_self a.property⟩
  change compress h.data a m - D (quadratic _ _) = R (Z : Op E) + _
  change onSA h.data.positive Z - _ = onSA h.data.positive (realPart (Z : Op E)) + _
  rw [selfAdjoint.realPart_coe]
  simp [quadratic, two_smul, sub_eq_add_neg, D]

/-- Every subset has the same degree-three transfer bound up to the norm-two mask. -/
private theorem discrepancy_bound (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    (y : HermMat ℝ (s.real.get i)) (π : Equiv.Perm (Fin (s.real.get i)))
    (q : Finset (Fin (s.real.get i))) :
    ‖discrepancy h p i (y.val.submatrix id π) q‖ ≤ 1368 * budget η δ * ‖y‖ ^ 2 := by
  let a := mask (y.val.submatrix id π) q
  let A := insert i a
  let Q := insert i (proj q)
  have hA : ‖A‖ ≤ 2 * ‖y‖ := (norm_insert ..).le.trans (norm_mask_le ..)
  have hQ : ‖Q‖ ≤ 1 := (norm_insert ..).le.trans (norm_proj_le q)
  have ht := h.delta_nonneg.trans h.budget_bounds.2.1
  let C := compress h.data (p.D A)
  have he : ‖C (p.D Q) - p.D (quadratic A Q)‖ ≤ 1360 * budget η δ * ‖y‖ ^ 2 := by
    apply (quadraticTransfer h p A Q).trans
    calc
      _ ≤ 340 * budget η δ * (2 * ‖y‖) ^ 2 * 1 := by unfold quadraticConst; gcongr
      _ = _ := by ring
  have hDa : ‖p.D A‖ ≤ 4 * ‖y‖ := by
    calc
      _ ≤ (1 + δ) * ‖A‖ := (signedBounds h p).2.2.2.2.1 _
      _ ≤ 2 * (2 * ‖y‖) := by gcongr; linarith [h.delta_lt]
      _ = _ := by ring
  have hC : ‖C 1‖ ≤ (4 * ‖y‖) ^ 2 := by
    have := norm_compress_le h.data (p.D A) 1
    calc
      _ ≤ ‖p.D A‖ ^ 2 * ‖(1 : SA E)‖ := this
      _ ≤ ‖p.D A‖ ^ 2 := mul_le_of_le_one_right (sq_nonneg _) ContinuousLinearMap.norm_id_le
      _ ≤ _ := by gcongr
  have hδ : δ / 2 ≤ budget η δ / 2 := by linarith [h.budget_bounds.2.1]
  have hδ₀ : 0 ≤ δ / 2 := div_nonneg h.delta_nonneg (by norm_num)
  change ‖C (p.D Q + (δ / 2) • 1) - p.D (insert i (quadratic a (proj q)))‖ ≤ _
  rw [insert_quadratic, map_add, map_smul, add_sub_right_comm]
  apply (norm_add_le ..).trans
  have hs : ‖(δ / 2) • C 1‖ ≤ budget η δ / 2 * (4 * ‖y‖) ^ 2 := by
    rw [norm_smul_SA, abs_of_nonneg hδ₀]
    exact mul_le_mul hδ hC (norm_nonneg _) (by linarith)
  calc
    _ ≤ 1360 * budget η δ * ‖y‖ ^ 2 + (budget η δ / 2) * (4 * ‖y‖) ^ 2 := add_le_add he hs
    _ = _ := by ring

/-- At each singleton the surviving model sandwich is the outer square of one column. -/
private theorem singleton_quadratic (B : Matrix (Fin n) (Fin n) ℝ) (j : Fin n) :
    (quadratic (mask B {j}) (proj {j})).val =
      vecMulVec (fun k ↦ B k j) (fun k ↦ B k j) := by
  let e : Fin n → ℝ := Pi.single j 1
  have he : (proj {j}).val = vecMulVec e e := by
    ext k l
    by_cases hk : k = j <;> by_cases hl : l = j <;> by_cases hkl : k = l <;>
      simp_all [proj, diagMap, vecMulVec, Pi.single_apply, e]
  rw [mask_singleton, quadratic_val, he, mul_vecMulVec, vecMulVec_mul]
  let a := lift j (fun k ↦ B k j)
  have hv : e ᵥ* a.val = a.val *ᵥ e := by
    simpa only [a.isHermitian.isSymm.eq] using vecMul_transpose a.val e
  change vecMulVec (a.val *ᵥ e) (e ᵥ* a.val) = _
  rw [hv]
  simp only [a, e, lift_mulVec]

/-- Summing model singleton sandwiches recovers the covariance exactly. -/
private theorem sum_quadratic (y : HermMat ℝ n) (π : Equiv.Perm (Fin n)) :
    ∑ j, quadratic (mask (y.val.submatrix id π) {j}) (proj {j}) = y * y := by
  apply HermMat.ext
  change valMap (∑ _, _) = _
  rw [map_sum, square_val]
  ext k l
  simp only [Matrix.sum_apply, valMap, LinearMap.coe_mk, AddHom.coe_mk, singleton_quadratic,
    Matrix.vecMulVec_apply, Matrix.submatrix_apply, id_eq, Matrix.mul_apply]
  simpa only [y.isHermitian.isSymm.apply l] using
    Equiv.sum_comp π (fun j ↦ y.val k j * y.val l j)

/-- Coefficients and node bounds for a square input. -/
private theorem square_coefficients (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    [NeZero (s.real.get i)] (y : HermMat ℝ (s.real.get i)) :
    ∃ a : Fin 6 → SA E, a 0 = 0 ∧
      a 1 = singletonSum h p i (y * y) - signedBlock p i (y * y) ∧
      ∀ j : Fin 6, ‖∑ k : Fin 6, ((j : ℝ) / 5) ^ (k : ℕ) • a k‖ ≤
        1368 * budget η δ * ‖y‖ ^ 2 := by
  let f (z : Fin (s.real.get i)) := discrepancy h p i (y.val.submatrix id (Equiv.addRight z))
  let F (q : Finset (Fin (s.real.get i))) := Fintype.realMean (fun z ↦ f z q)
  have hpoly : CubePolynomial 5 F :=
    (CubePolynomial.sum Finset.univ (fun z _ ↦ polynomial_discrepancy h p i _)).map
      ((Fintype.card (Fin (s.real.get i)) : ℝ)⁻¹ • LinearMap.id)
  have hf₀ (z) : f z ∅ = 0 := by
    apply Subtype.ext
    simp only [List.get_eq_getElem, Equiv.coe_addRight, discrepancy, compress, signedBlock,
      mask_empty, LinearMap.coe_comp, Function.comp_apply, map_zero, ZeroMemClass.coe_zero,
      zero_mul, mul_zero, LinearMap.coe_mk, AddHom.coe_mk, quadratic, nsmul_zero, sub_self,
      sub_zero, ZeroMemClass.coe_eq_zero, f]
    exact map_zero _
  have hF₀ : F ∅ = 0 := by simp [F, hf₀, Fintype.realMean_const]
  obtain ⟨a, ha₀, ha₁, ha⟩ := hpoly.coefficients
  refine ⟨a, ha₀.trans hF₀, ?_, fun j ↦ ?_⟩
  · let G (z j : Fin (s.real.get i)) := signedBlock p i
      (quadratic (mask (y.val.submatrix id (Equiv.addRight z)) {j}) (proj {j}))
    have h1 (j : Fin (s.real.get i)) :
        F {j} = singleton h p i j (y * y) - Fintype.realMean (fun z ↦ G z j) := by
      rw [← singleton_mean, ← Fintype.realMean_sub]
      rfl
    have hG (z : Fin (s.real.get i)) : ∑ j, G z j = signedBlock p i (y * y) := by
      simp only [G, ← map_sum, sum_quadratic]
    have h2 : ∑ j, Fintype.realMean (fun z ↦ G z j) = signedBlock p i (y * y) := by
      calc
        _ = Fintype.realMean (fun z ↦ ∑ j, G z j) := by
          simp only [Fintype.realMean]
          rw [← smul_sum_SA, Finset.sum_comm]
        _ = _ := by simp only [hG]; exact Fintype.realMean_const _
    rw [ha₁, hF₀]
    simp only [sub_zero, h1, Finset.sum_sub_distrib, h2]
    simp only [singletonSum, LinearMap.sum_apply]
  · rw [ha]
    have hj : (0 : ℝ) ≤ (j : ℝ) / 5 := by positivity
    have hj' : (j : ℝ) / 5 ≤ 1 := by
      apply (div_le_one (by norm_num : (0 : ℝ) < 5)).2
      exact_mod_cast (show j.val ≤ 5 by omega)
    have hcoe : ((subsetMean ((j : ℝ) / 5) F : SA E) : Op E) =
        subsetMean ((j : ℝ) / 5) (fun q ↦ (F q : Op E)) := by
      change ((∑ q, subsetWeight ((j : ℝ) / 5) q • F q : SA E) : Op E) = _
      rw [coe_sum_SA]
      rfl
    have hF (q : Finset (Fin (s.real.get i))) : ‖(F q : Op E)‖ ≤ 1368 * budget η δ * ‖y‖ ^ 2 := by
      have hm : (F q : Op E) = Fintype.realMean (fun z ↦ (f z q : Op E)) := by
        change (((Fintype.card (Fin (s.real.get i)) : ℝ)⁻¹ • ∑ z, f z q : SA E) : Op E) = _
        rw [coe_smul_SA, coe_sum_SA]
        rfl
      rw [hm]
      exact Fintype.norm_realMean_le _ fun z ↦ discrepancy_bound h p i y _ q
    change ‖((subsetMean ((j : ℝ) / 5) F : SA E) : Op E)‖ ≤ _
    rw [hcoe]
    exact norm_subsetMean_le (fun r X hr ↦ by rw [norm_smul, Real.norm_of_nonneg hr]) hj hj' _
      hF

/-- Splitting a general input as the difference of two scaled squares costs a factor two. -/
theorem singleton_polynomial (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    (hi : 0 < s.real.get i) :
    ∃ D : HermMat ℝ (s.real.get i) →ₗ[ℝ] SA E, EncPos D ∧
      ∀ x, ∃ a : Fin 6 → SA E, a 0 = 0 ∧ a 1 = D x - p.D (realInsert i x) ∧
        ∀ j : Fin 6, ‖∑ k : Fin 6, (((j : ℝ) / 5) ^ (k : ℕ)) • a k‖ ≤
          2736 * budget η δ * ‖x‖ := by
  have : NeZero (s.real.get i) := ⟨hi.ne'⟩
  refine ⟨singletonSum h p i, singletonSum_pos h p i, fun x ↦ ?_⟩
  let z := NormedSpace.normalize x
  let b := (2⁻¹ : ℝ) • (1 + z)
  let c := (2⁻¹ : ℝ) • (1 - z)
  have hz : ‖z‖ ≤ 1 := by
    by_cases hx : x = 0
    · rw [show z = 0 by simp [z, hx]]
      exact norm_zero.le.trans zero_le_one
    · exact (NormedSpace.norm_normalize hx).le
  have hunit : ‖(1 : HermMat ℝ (s.real.get i))‖ ≤ 1 :=
    (norm_le_iff_realEval 1 zero_le_one).2 fun u ↦ by
      rw [realEval_one, abs_of_nonneg (sq_nonneg _), one_mul]
  have hb : ‖b‖ ≤ 1 := by
    have h1 : ‖b‖ ≤ 2⁻¹ * ‖1 + z‖ := by
      have := norm_smul_le (2⁻¹ : ℝ) (1 + z)
      rw [Real.norm_of_nonneg (by norm_num)] at this
      exact this
    have h2 : ‖1 + z‖ ≤ ‖(1 : HermMat ℝ (s.real.get i))‖ + ‖z‖ := norm_add_le _ _
    linarith
  have hc : ‖c‖ ≤ 1 := by
    have h1 : ‖c‖ ≤ 2⁻¹ * ‖1 - z‖ := by
      have := norm_smul_le (2⁻¹ : ℝ) (1 - z)
      rw [Real.norm_of_nonneg (by norm_num)] at this
      exact this
    have h2 : ‖1 - z‖ ≤ ‖(1 : HermMat ℝ (s.real.get i))‖ + ‖z‖ := norm_sub_le _ _
    linarith
  have hx : x = ‖x‖ • (b * b - c * c) := by
    simp only [b, c, smul_mul_smul_comm, add_mul, mul_add, sub_mul, mul_sub, one_mul, mul_one]
    have he : (2⁻¹ * 2⁻¹ : ℝ) • (1 + z + (z + z * z)) -
        (2⁻¹ * 2⁻¹ : ℝ) • (1 - z - (z - z * z)) = z := by module
    rw [he]
    exact (NormedSpace.norm_smul_normalize x).symm
  obtain ⟨a, a₀, a₁, ha⟩ := square_coefficients h p i b
  obtain ⟨d, d₀, d₁, hd⟩ := square_coefficients h p i c
  refine ⟨fun k ↦ ‖x‖ • (a k - d k), ?_, ?_, fun j ↦ ?_⟩
  · apply Subtype.ext
    change ‖x‖ • ((a 0 : Op E) - (d 0 : Op E)) = 0
    rw [a₀, d₀, sub_self]
    exact smul_zero _
  · let L := singletonSum h p i - signedBlock p i
    change ‖x‖ • (a 1 - d 1) = L x
    rw [a₁, d₁]
    conv_rhs => rw [hx, map_smul, map_sub]
    rfl
  · let t : ℝ := (j : ℝ) / 5
    have hsum : ∑ k : Fin 6, t ^ (k : ℕ) • (‖x‖ • (a k - d k)) =
        ‖x‖ • (∑ k : Fin 6, t ^ (k : ℕ) • a k - ∑ k : Fin 6, t ^ (k : ℕ) • d k) := by
      apply Subtype.ext
      simp only [coe_sum_SA, coe_smul_SA, coe_sub_SA]
      simp only [Finset.smul_sum, smul_sub, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun k _ ↦ by
        rw [smul_comm (t ^ (k : ℕ)) ‖x‖ (a k : Op E), smul_comm (t ^ (k : ℕ)) ‖x‖ (d k : Op E)]
    have ht := h.delta_nonneg.trans h.budget_bounds.2.1
    have hab : ‖∑ k : Fin 6, t ^ (k : ℕ) • a k - ∑ k : Fin 6, t ^ (k : ℕ) • d k‖ ≤
        1368 * budget η δ * ‖b‖ ^ 2 + 1368 * budget η δ * ‖c‖ ^ 2 :=
      (norm_sub_le _ _).trans (add_le_add (ha j) (hd j))
    have hb2 : ‖b‖ ^ 2 ≤ 1 := pow_le_one₀ (norm_nonneg _) hb
    have hc2 : ‖c‖ ^ 2 ≤ 1 := pow_le_one₀ (norm_nonneg _) hc
    change ‖∑ k : Fin 6, t ^ (k : ℕ) • (‖x‖ • (a k - d k))‖ ≤ _
    rw [hsum]
    calc
      _ ≤ ‖x‖ * (1368 * budget η δ * ‖b‖ ^ 2 + 1368 * budget η δ * ‖c‖ ^ 2) :=
        (norm_smul_le_SA _ _ (norm_nonneg _)).trans
          (mul_le_mul_of_nonneg_left hab (norm_nonneg _))
      _ ≤ ‖x‖ * (1368 * budget η δ * 1 + 1368 * budget η δ * 1) := by
        apply mul_le_mul_of_nonneg_left _ (norm_nonneg _)
        nlinarith
      _ = _ := by ring

end AlmostIdempotent.Factorization.RealRepair
