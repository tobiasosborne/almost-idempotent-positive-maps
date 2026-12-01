/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.SpectralIdempotent
public import AlmostIdempotent.Ambient.Kadison
public import AlmostIdempotent.OrderUnit.Defs

/-!
# Order and squares on the projected range

## Implementation notes

Words involving holes live in the ambient operator algebra. The operation `circ` below
is the underlying formula of `jordanMul` and of the fixed range product.
In the trivial operator algebra every real radius is feasible, and its infimum is zero.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- Ambient symmetrized product, including on range-product errors (n1-spectral ⟨1⟩6). -/
noncomputable def circ (x y : B) : B := (2⁻¹ : ℝ) • (x * y + y * x)

/-- On hermitian operators this formula underlies the ambient Jordan product (n1-spectral ⟨1⟩6). -/
theorem coe_jordanMul_eq_circ (x y : selfAdjoint B) : (jordanMul x y : B) = circ (x : B) y := rfl

/-- Square-norm lower-bound coefficient (n1-spectral ⟨1⟩7). -/
def squareConst : ℝ := 12

/-- Submultiplicativity of the ambient symmetrized product (n1-spectral ⟨1⟩6). -/
theorem circ_norm_le (x y : B) :
    ‖circ x y‖ ≤ ‖x‖ * ‖y‖ := by
  have hxy := (norm_add_le (x * y) (y * x)).trans
    (add_le_add (norm_mul_le x y) (norm_mul_le y x))
  rw [circ, norm_smul]
  norm_num [Real.norm_eq_abs]
  linarith

/-- The hermitian part is always self-adjoint (n1-spectral ⟨1⟩5). -/
theorem hermPart_sa (x : B) : IsSelfAdjoint (hermPart x) := by
  refine IsSelfAdjoint.smul (by simp [IsSelfAdjoint]) ?_
  simp [IsSelfAdjoint, add_comm]

/-- The symmetrized range consists of hermitian operators (n1-spectral ⟨1⟩5). -/
theorem range_sa (a : rangeAlgebra Φ) :
    IsSelfAdjoint (a : B) := by
  obtain ⟨y, hy⟩ := a.property
  rw [← hy]
  exact hermPart_sa _

/-- The projection fixes each range element (n1-spectral ⟨1⟩6). -/
theorem range_fixed (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    spectralIdempotent Φ a = a := by
  obtain ⟨y, hy⟩ := a.property
  rw [← hy]
  change spectralIdempotent Φ (hermPart (spectralIdempotent Φ (hermPart y))) =
    hermPart (spectralIdempotent Φ (hermPart y))
  rw [hermPart_eq_self (projection_sa h _ (hermPart_sa y))]
  exact projection_idem h _

/-- The range is exactly the image of the hermitian inputs under P (n1-spectral ⟨1⟩5). -/
theorem mem_rangeAlgebra_iff (h : Hypotheses Φ η) (x : B) :
    x ∈ rangeAlgebra Φ ↔ ∃ y : B, IsSelfAdjoint y ∧ spectralIdempotent Φ y = x := by
  constructor
  · intro hx
    exact ⟨x, range_sa (⟨x, hx⟩ : rangeAlgebra Φ), range_fixed h ⟨x, hx⟩⟩
  · rintro ⟨y, hy, rfl⟩
    exact ⟨y, projectionSA_eq h y hy⟩

/-- The range product evaluates to the projected ambient product (n1-spectral ⟨1⟩6). -/
theorem range_mul_coe (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    (rangeMul Φ a b : B) = spectralIdempotent Φ (circ (a : B) b) := by
  apply projectionSA_eq h
  exact (jordanMul (⟨a, range_sa a⟩ : selfAdjoint B) ⟨b, range_sa b⟩).property

/-- The range unit is the ambient identity (n1-spectral ⟨1⟩5). -/
theorem range_one_coe (h : Hypotheses Φ η) :
    (rangeOne Φ : B) = 1 := by
  exact (projectionSA_eq h 1 (IsSelfAdjoint.one B)).trans (projection_one h)

/-- Two-sided order bounds characterize the norm at nonnegative radii (n1-spectral ⟨1⟩5). -/
theorem range_order_interval (h : Hypotheses Φ η) (a : rangeAlgebra Φ) {t : ℝ} (ht : 0 ≤ t) :
    (-(t • rangeOne Φ) ≤ a ∧ a ≤ t • rangeOne Φ) ↔ ‖a‖ ≤ t := by
  change (-(t • (rangeOne Φ : B)) ≤ (a : B) ∧ (a : B) ≤ t • (rangeOne Φ : B)) ↔
    ‖(a : B)‖ ≤ t
  rw [range_one_coe h]
  constructor
  · rintro ⟨hlo, hhi⟩
    have hn := IsSelfAdjoint.norm_le_max_of_le_of_le hlo hhi (range_sa a)
    rw [norm_neg, max_self, norm_smul, Real.norm_of_nonneg ht] at hn
    exact hn.trans
      ((mul_le_mul_of_nonneg_left ContinuousLinearMap.norm_id_le ht).trans_eq (mul_one t))
  · intro hn
    have hsmul := smul_le_smul_of_nonneg_right hn (zero_le_one : (0 : B) ≤ 1)
    simp only [← Algebra.algebraMap_eq_smul_one] at hsmul ⊢
    exact ⟨(neg_le_neg hsmul).trans (range_sa a).neg_algebraMap_norm_le_self,
      (range_sa a).le_algebraMap_norm_self.trans hsmul⟩

/-- In a nontrivial operator algebra, an order interval containing a range element has
nonnegative radius. -/
private theorem range_radius_nonneg [Nontrivial B] (h : Hypotheses Φ η)
    {a : rangeAlgebra Φ} {t : ℝ} (hl : -(t • rangeOne Φ) ≤ a) (hu : a ≤ t • rangeOne Φ) :
    0 ≤ t := by
  have hle : -(t • (rangeOne Φ : B)) ≤ t • (rangeOne Φ : B) :=
    hl.trans hu
  rw [range_one_coe h, ← neg_smul] at hle
  have ht := le_of_smul_le_smul_of_pos_right hle (zero_lt_one : (0 : B) < 1)
  linarith only [ht]

/-- Archimedean order and identification of the order-unit norm (n1-spectral ⟨1⟩5). -/
theorem range_order_unit (h : Hypotheses Φ η) :
    IsOrderUnitNormed (rangeOne Φ) := by
  refine ⟨?_, ?_, isClosed_Ici (a := 0), ?_, ?_, ?_⟩
  · intro x y hxy z
    change (z : B) + (x : B) ≤ (z : B) + (y : B)
    exact add_le_add le_rfl (show (x : B) ≤ (y : B) from hxy)
  · intro t x ht hx
    change 0 ≤ t • (x : B)
    exact smul_nonneg ht (show (0 : B) ≤ (x : B) from hx)
  · intro x
    exact ⟨‖x‖, (range_order_interval h x (norm_nonneg x)).mpr le_rfl⟩
  · intro x hx
    have hc : Continuous (fun t : ℝ ↦ t • rangeOne Φ) := continuous_id.smul continuous_const
    have hlim := (hc.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Set.Ioi (0 : ℝ)))
    rw [zero_smul] at hlim
    exact ge_of_tendsto hlim
      (Filter.Eventually.mono eventually_mem_nhdsWithin fun t ht ↦ hx t ht)
  · intro x
    obtain hB | hB := subsingleton_or_nontrivial B
    · have hset :
          {t : ℝ | -(t • rangeOne Φ) ≤ x ∧ x ≤ t • rangeOne Φ} = Set.univ := by
        ext t
        simp [Subsingleton.elim x 0, Subsingleton.elim (rangeOne Φ) 0]
      rw [hset, Real.sInf_univ, Subsingleton.elim x 0, norm_zero]
    · symm
      refine IsLeast.csInf_eq ⟨(range_order_interval h x (norm_nonneg x)).mpr le_rfl, ?_⟩
      rintro t ⟨hl, hu⟩
      exact (range_order_interval h x (range_radius_nonneg h hl hu)).mp ⟨hl, hu⟩

/-- Commutativity of the range product (n1-spectral ⟨1⟩6). -/
theorem range_comm (a b : rangeAlgebra Φ) :
    rangeMul Φ a b = rangeMul Φ b a := by
  apply Subtype.ext
  change spectralIdempotentSA Φ (_ • (_ + _)) = spectralIdempotentSA Φ (_ • (_ + _))
  rw [add_comm]

/-- The range product has an exact left unit (n1-spectral ⟨1⟩6). -/
theorem range_unit_mul (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    rangeMul Φ (rangeOne Φ) a = a := by
  apply Subtype.ext
  rw [range_mul_coe h, range_one_coe h]
  simp only [circ, one_mul, mul_one, ← two_smul ℝ (a : B), smul_smul]
  simpa using range_fixed h a

/-- Bilinear norm estimate (n1-spectral ⟨1⟩6). -/
theorem range_norm_mul_le (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    ‖rangeMul Φ a b‖ ≤ (1 + spectralConst * η) * ‖a‖ * ‖b‖ := by
  let x := circ (a : B) b
  have hx : IsSelfAdjoint x :=
    (jordanMul (⟨a, range_sa a⟩ : selfAdjoint B) ⟨b, range_sa b⟩).property
  change ‖(rangeMul Φ a b : B)‖ ≤ _
  rw [range_mul_coe h]
  change ‖spectralIdempotent Φ x‖ ≤ _
  calc
    ‖spectralIdempotent Φ x‖ ≤ ‖spectralIdempotent Φ x - Φ x‖ + ‖Φ x‖ := by
      rw [add_comm]
      exact norm_le_norm_add_norm_sub' _ _
    _ ≤ spectralConst * η * ‖x‖ + ‖x‖ :=
      add_le_add (projection_sub_le h x hx) (h.positive.norm_map_le_of_isSelfAdjoint h.unital hx)
    _ = (1 + spectralConst * η) * ‖x‖ := by ring
    _ ≤ (1 + spectralConst * η) * (‖(a : B)‖ * ‖(b : B)‖) := by
      apply mul_le_mul_of_nonneg_left (circ_norm_le (a : B) b)
      exact add_nonneg zero_le_one (mul_nonneg (by norm_num [spectralConst]) h.nonneg)
    _ = _ := (mul_assoc _ _ _).symm

/-- The projected square is the image of the ambient square under the spectral projection. -/
private theorem range_mul_self_coe (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    (rangeMul Φ a a : B) = spectralIdempotent Φ ((a : B) ^ 2) := by
  rw [range_mul_coe h, circ, pow_two, ← two_smul ℝ ((a : B) * a), smul_smul]
  norm_num

/-- The norm of the ambient square is the squared norm of the range element. -/
private theorem range_norm_ambient_sq (a : rangeAlgebra Φ) :
    ‖(a : B) ^ 2‖ = ‖a‖ ^ 2 := by
  simpa only [pow_two, Submodule.norm_coe] using (range_sa a).norm_mul_self

/-- The ambient lower order bound on the difference between the projection and the input map. -/
private theorem projection_lower_bound (h : Hypotheses Φ η) (x : B) (hx : IsSelfAdjoint x) :
    Φ x - (spectralConst * η * ‖x‖) • (1 : B) ≤ spectralIdempotent Φ x := by
  have he := (projection_sa h x hx).sub (h.positive.isSelfAdjoint_map hx)
  have hlo :
      -((spectralConst * η * ‖x‖) • (1 : B)) ≤ spectralIdempotent Φ x - Φ x := calc
    _ ≤ -(‖spectralIdempotent Φ x - Φ x‖ • (1 : B)) :=
      neg_le_neg (smul_le_smul_of_nonneg_right (projection_sub_le h x hx) zero_le_one)
    _ ≤ _ := by
      simpa only [Algebra.algebraMap_eq_smul_one] using he.neg_algebraMap_norm_le_self
  simpa only [sub_eq_add_neg, add_comm] using add_le_of_le_sub_right hlo

/-- Square lower bound in the inherited order (n1-spectral ⟨1⟩7). -/
theorem range_square_order (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    -((spectralConst * η * ‖a‖ ^ 2) • rangeOne Φ) ≤ rangeMul Φ a a := by
  change -((spectralConst * η * ‖a‖ ^ 2) • (rangeOne Φ : B)) ≤ (rangeMul Φ a a : B)
  rw [range_one_coe h, range_mul_self_coe h]
  have ha := range_sa a
  calc
    _ = 0 - (spectralConst * η * ‖a‖ ^ 2) • (1 : B) := (zero_sub _).symm
    _ ≤ Φ ((a : B) ^ 2) - (spectralConst * η * ‖a‖ ^ 2) • (1 : B) :=
      sub_le_sub_right (h.positive _ ha.sq_nonneg) _
    _ ≤ _ := by
      simpa only [range_norm_ambient_sq a] using projection_lower_bound h ((a : B) ^ 2) (ha.pow 2)

/-- The square of the image of a range element differs from its ambient square by twice the
projection error coefficient. -/
private theorem range_image_sq_sub_norm_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    ‖Φ (a : B) ^ 2 - (a : B) ^ 2‖ ≤ 2 * (spectralConst * η) * ‖a‖ ^ 2 := by
  let x : B := a
  let y := Φ x
  have hdiff : ‖y - x‖ ≤ spectralConst * η * ‖x‖ := by
    rw [norm_sub_rev]
    simpa only [range_fixed h a] using projection_sub_le h (a : B) (range_sa a)
  have hy : ‖y‖ ≤ ‖x‖ := h.positive.norm_map_le_of_isSelfAdjoint h.unital (range_sa a)
  change ‖y ^ 2 - x ^ 2‖ ≤ 2 * (spectralConst * η) * ‖x‖ ^ 2
  have he : y ^ 2 - x ^ 2 = y * (y - x) + (y - x) * x := by
    simp only [pow_two, mul_sub, sub_mul]
    abel
  rw [he]
  calc
    _ ≤ ‖y * (y - x)‖ + ‖(y - x) * x‖ := norm_add_le _ _
    _ ≤ ‖y‖ * ‖y - x‖ + ‖y - x‖ * ‖x‖ :=
      add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
    _ ≤ ‖x‖ * (spectralConst * η * ‖x‖) + (spectralConst * η * ‖x‖) * ‖x‖ :=
      add_le_add (mul_le_mul hy hdiff (norm_nonneg _) (norm_nonneg _))
        (mul_le_mul_of_nonneg_right hdiff (norm_nonneg _))
    _ = _ := by ring

/-- Comparison with the unprojected square (n1-spectral ⟨1⟩7). -/
theorem range_square_ge_ambient (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    (a : B) ^ 2 - (squareConst * η * ‖a‖ ^ 2) • (1 : B) ≤ (rangeMul Φ a a : B) := by
  rw [range_mul_self_coe h]
  let x : B := a
  let y := Φ x
  let r := spectralConst * η
  have ha : IsSelfAdjoint x := range_sa a
  have hy : IsSelfAdjoint y := h.positive.isSelfAdjoint_map ha
  have hn : ‖x ^ 2‖ = ‖a‖ ^ 2 := range_norm_ambient_sq a
  have hdiff : -((2 * r * ‖a‖ ^ 2) • (1 : B)) ≤ y ^ 2 - x ^ 2 := calc
    _ ≤ -(‖y ^ 2 - x ^ 2‖ • (1 : B)) :=
      neg_le_neg (smul_le_smul_of_nonneg_right (range_image_sq_sub_norm_le h a) zero_le_one)
    _ ≤ _ := by
      simpa only [Algebra.algebraMap_eq_smul_one] using
        ((hy.pow 2).sub (ha.pow 2)).neg_algebraMap_norm_le_self
  have hs : x ^ 2 - (2 * r * ‖a‖ ^ 2) • (1 : B) ≤ y ^ 2 := by
    simpa only [sub_eq_add_neg, add_comm] using add_le_of_le_sub_right hdiff
  have hr : squareConst * η * ‖a‖ ^ 2 = 2 * r * ‖a‖ ^ 2 + r * ‖a‖ ^ 2 := by
    unfold r squareConst spectralConst
    ring
  calc
    _ = x ^ 2 - (2 * r * ‖a‖ ^ 2) • (1 : B) - (r * ‖a‖ ^ 2) • (1 : B) := by
      rw [sub_sub, ← add_smul, hr]
    _ ≤ y ^ 2 - (r * ‖a‖ ^ 2) • (1 : B) := sub_le_sub_right hs _
    _ ≤ Φ (x ^ 2) - (r * ‖a‖ ^ 2) • (1 : B) :=
      sub_le_sub_right (by simpa only [pow_two] using h.positive.kadison h.unital ha) _
    _ ≤ _ := by simpa only [hn] using projection_lower_bound h (x ^ 2) (ha.pow 2)

/-- Square-norm lower bound (n1-spectral QED). -/
theorem range_norm_square_ge (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    (1 - squareConst * η) * ‖a‖ ^ 2 ≤ ‖rangeMul Φ a a‖ := by
  change (1 - squareConst * η) * ‖a‖ ^ 2 ≤ ‖(rangeMul Φ a a : B)‖
  let c := squareConst * η * ‖a‖ ^ 2
  have hc : 0 ≤ c := mul_nonneg (mul_nonneg (by norm_num [squareConst]) h.nonneg) (sq_nonneg _)
  have hle : (a : B) ^ 2 ≤ (rangeMul Φ a a : B) + c • (1 : B) :=
    sub_le_iff_le_add.mp (range_square_ge_ambient h a)
  have hb : ‖c • (1 : B)‖ ≤ c := by
    rw [norm_smul, Real.norm_of_nonneg hc]
    exact (mul_le_mul_of_nonneg_left ContinuousLinearMap.norm_id_le hc).trans_eq (mul_one c)
  have hnorm : ‖a‖ ^ 2 ≤ ‖(rangeMul Φ a a : B)‖ + c := calc
    _ = ‖(a : B) ^ 2‖ := (range_norm_ambient_sq a).symm
    _ ≤ ‖(rangeMul Φ a a : B) + c • (1 : B)‖ :=
      CStarAlgebra.norm_le_norm_of_le_of_nonneg hle (range_sa a).sq_nonneg
    _ ≤ ‖(rangeMul Φ a a : B)‖ + c := (norm_add_le _ _).trans (add_le_add le_rfl hb)
  dsimp only [c] at hnorm
  linarith only [hnorm]

end AlmostIdempotent.N1
