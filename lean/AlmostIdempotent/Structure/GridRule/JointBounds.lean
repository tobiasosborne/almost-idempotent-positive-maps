/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.GridRule.Interpolation
public import AlmostIdempotent.Structure.GridRule.Commutator
public import AlmostIdempotent.Structure.MixedProjection

/-!
# Joint estimates for the three-block grid

The ordered interpolation product requires no simultaneous diagonalization.
The Peirce cubic at the full union bounds products on discarded triples.
-/

@[expose] public section

namespace AlmostIdempotent.N2.GridInterpolation

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- Continuous ambient multiplier of a diagonal partial sum. -/
noncomputable def multiplier (S : Finset (Fin r)) : A →L[ℝ] A :=
  Module.End.toContinuousLinearMap (𝕜 := ℝ) A (m (d.p S))

/-- The multiplier at each union has norm at most four. -/
theorem norm_multiplier (S : Finset (Fin r)) : ‖multiplier d S‖ ≤ 4 := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
  intro x
  apply (d.mul_bound ..).trans
  gcongr
  linarith [(d.partial_bounds S).1]

/-- Every partial diagonal sum satisfies the hypotheses of the Peirce cubic estimate. -/
theorem norm_cubic (S : Finset (Fin r)) : ‖cubic (multiplier d S)‖ ≤ 56 * t h := by
  have hd := d.defect_bounds
  have ht := hd.2.2.1
  have hh : PeirceInput m e (d.p S) h (resetBound * h) :=
    ⟨d.algebra, d.exactUnit, (d.partial_bounds S).1, (d.partial_bounds S).2, hd.2.2.2⟩
  apply ContinuousLinearMap.opNorm_le_bound _ (by linarith [hd.1, d.nonneg])
  intro x
  have hx := peircePolynomial hh x
  unfold peirceCubic at hx
  exact hx.trans (by gcongr)

/-- Scalar value at a union of positions. -/
noncomputable def value (a : Fin 3 → Fin 3) (S : Finset (Fin 3)) : ℝ :=
  ∑ i ∈ S, (a i).val / (2 : ℝ)

/-- The retained values lie between zero and one. -/
theorem value_bounds (a : Fin 3 → Fin 3) (S : Finset (Fin 3)) :
    0 ≤ value a S ∧ value a S ≤ (∑ i, (a i).val : ℕ) / (2 : ℝ) := by
  constructor
  · unfold value; positivity
  · unfold value
    rw [← Finset.sum_div, div_le_div_iff_of_pos_right (by norm_num : (0 : ℝ) < 2)]
    exact_mod_cast Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ S)
      (fun i _ _ ↦ Nat.zero_le (a i).val)

/-- The multiplier of a disjoint union is additive in the selected positions. -/
theorem multiplier_union (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) (S : Finset (Fin 3)) :
    multiplier d (S.biUnion b) = ∑ i ∈ S, multiplier d (b i) := by
  simp [multiplier, d.p_biUnion b hb, map_sum]

variable [Nontrivial A]

/-- Scalar residual of a union multiplier on any ordered joint factor. -/
theorem union_residual (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) (a : Fin 3 → Fin 3) (S : Finset (Fin 3)) :
    let V := joint (fun j ↦ multiplier d (b j)) a
    ‖multiplier d (S.biUnion b) * V - value a S • V‖ ≤ 3 * 10 ^ 10 * t h := by
  let T (i : Fin 3) := multiplier d (b i)
  have ht : 0 ≤ t h := (add_nonneg d.nonneg d.defect_bounds.1).trans d.defect_bounds.2.2.1
  have hc (i j) : ‖T i * T j - T j * T i‖ ≤ 1000 * t h := by
    by_cases he : i = j
    · simp [he, ht]
    · apply ContinuousLinearMap.opNorm_le_bound _ (by positivity)
      exact d.disjoint_commutator _ _ (hb he)
  dsimp only
  rw [multiplier_union d b hb, value, Finset.sum_mul, Finset.sum_smul, ← Finset.sum_sub_distrib]
  apply (norm_sum_le ..).trans
  calc
    _ ≤ ∑ _i ∈ S, 10 ^ 10 * t h := Finset.sum_le_sum fun i _ ↦
      joint_residual T ht (fun j ↦ norm_multiplier d (b j)) (fun j ↦ norm_cubic d (b j)) hc a i
    _ ≤ 3 * 10 ^ 10 * t h := by
      have hh : S.card ≤ 3 := (Finset.card_le_univ S).trans_eq (Fintype.card_fin 3)
      simp only [Finset.sum_const, nsmul_eq_mul, mul_assoc]
      gcongr
      exact_mod_cast hh

/-- On a discarded triple the product of interpolation factors itself is small. -/
theorem discarded (b : Fin 3 → Finset (Fin r)) (hb : Pairwise fun i j ↦ Disjoint (b i) (b j))
    (a : Fin 3 → Fin 3) (ha : 2 < ∑ i, (a i).val) :
    ‖joint (fun j ↦ multiplier d (b j)) a‖ ≤ 10 ^ 13 * t h := by
  let V := joint (fun j ↦ multiplier d (b j)) a
  let U := multiplier d (Finset.univ.biUnion b)
  let v := value a Finset.univ
  have ht : 0 ≤ t h := (add_nonneg d.nonneg d.defect_bounds.1).trans d.defect_bounds.2.2.1
  have hsum : (∑ i, (a i).val) ≤ 6 := by
    simp only [Fin.sum_univ_three]
    omega
  have hv : v = (∑ i, (a i).val : ℕ) / (2 : ℝ) := by
    simp [v, value, Nat.cast_sum, Finset.sum_div]
  have hv₀ : 3 / 2 ≤ v := by
    rw [hv]
    have hh : (3 : ℝ) ≤ ↑(∑ i, (a i).val) := by exact_mod_cast ha
    linarith
  have hv₁ : v ≤ 3 := by rw [hv]; exact (div_le_iff₀ (by norm_num)).mpr (by exact_mod_cast hsum)
  have hv₂ : 1 ≤ 2 * v ^ 3 - 3 * v ^ 2 + v := by
    have hh : (3 : ℝ) ≤ (2 * v) * (2 * v - 1) * (v - 1) := by
      calc
        (3 : ℝ) = 3 * 2 * (1 / 2) := by norm_num
        _ ≤ _ := by
          have hp : 0 ≤ (2 * v) * (2 * v - 1) := mul_nonneg (by linarith) (by linarith)
          gcongr <;> linarith
    nlinarith
  have hn : ‖V‖ ≤ 10 ^ 6 := norm_joint _ (fun j ↦ norm_multiplier d (b j)) _
  have hf : ‖cubic U * V‖ ≤ 56 * t h * 10 ^ 6 :=
    (norm_mul_le ..).trans (mul_le_mul (norm_cubic d _) hn (norm_nonneg _) (by positivity))
  have hc := (residual_cubic U V v (abs_le.mpr ⟨by linarith, hv₁⟩) (norm_multiplier d _)).trans
    (mul_le_mul_of_nonneg_left (union_residual d b hb a Finset.univ) (by norm_num))
  have hh := norm_le_norm_add_norm_sub (cubic U * V) ((2 * v ^ 3 - 3 * v ^ 2 + v) • V)
  rw [norm_smul, Real.norm_of_nonneg (by linarith)] at hh
  change ‖V‖ ≤ _
  nlinarith [mul_le_mul_of_nonneg_right hv₂ (norm_nonneg V)]

end AlmostIdempotent.N2.GridInterpolation
