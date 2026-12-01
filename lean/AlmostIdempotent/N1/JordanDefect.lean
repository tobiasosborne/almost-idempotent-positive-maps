/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.Holes
import Mathlib.Tactic.Module

/-!
# The projected Jordan identity

## Implementation notes

The sharper mixed-hole estimate pairs a diagonal hole with a polarized one. In the word
expansions the leading terms are ambient Jordan words, so they cancel exactly.
-/

@[expose] public section

namespace AlmostIdempotent.N1

open scoped ComplexOrder

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- Square moment coefficient in units of η (5δ for δ=4η) (n1-jordan ⟨1⟩1). -/
def diagonalMomentConst : ℝ := 20

/-- Mixed-hole coefficient used in the Jordan identity (n1-jordan ⟨1⟩2). -/
def jordanPairConst : ℝ := 52

omit [FiniteDimensional ℂ E] in
/-- The diagonal ambient product is the associative square. -/
private theorem circ_self (x : B) : circ x x = x ^ 2 := by
  simp [circ, sq, ← two_smul ℝ, smul_smul]

/-- Holes on the diagonal are negative square errors. -/
private theorem hole_self (a : rangeAlgebra Φ) : hole a a = -squareError a := by
  simp [hole, circ_self, squareError]

/-- The projected product of two contractions has norm at most one plus the spectral error. -/
private theorem mul_contractions (h : Hypotheses Φ η) (a b : rangeAlgebra Φ)
    (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) : ‖rangeMul Φ a b‖ ≤ 1 + spectralConst * η := by
  have hd : 0 ≤ spectralConst * η := mul_nonneg (by norm_num [spectralConst]) h.nonneg
  exact (range_norm_mul_le h a b).trans <| by
    calc
      _ ≤ (1 + spectralConst * η) * 1 * 1 := by gcongr
      _ = _ := by ring

/-- The square error is hermitian. -/
private theorem squareError_sa (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    IsSelfAdjoint (squareError a) :=
  (projection_sa h _ ((range_sa a).pow 2)).sub ((range_sa a).pow 2)

/-- Interval and first moment for the negative diagonal hole (n1-jordan ⟨1⟩1, ⟨2⟩1). -/
theorem diagonalHole_bounds (h : Hypotheses Φ η) (ρ : State E) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    let δ := spectralConst * η
    let q := squareError a
    (-((3 * δ) • (1 : B))) ≤ q ∧ q ≤ (1 + δ) • (1 : B) ∧
      |expect (weightedState h ρ) q| ≤ δ * (1 + δ) := by
  let δ := spectralConst * η
  have hd : 0 ≤ δ := mul_nonneg (by norm_num [spectralConst]) h.nonneg
  have hsmall : δ ≤ 1 / 4 := by
    dsimp [δ, spectralConst]
    linarith [show η ≤ 1 / 16 from h.small]
  let p := rangeMul Φ a a
  have hp : (p : B) = spectralIdempotent Φ ((a : B) ^ 2) := by
    rw [range_mul_coe h, circ_self]
  have hlo : -((3 * δ) • (1 : B)) ≤ squareError a := by
    rw [squareError, ← hp, le_sub_iff_add_le']
    have hcoeff : squareConst * η * ‖a‖ ^ 2 ≤ 3 * δ := by
      calc
        _ ≤ squareConst * η * 1 ^ 2 := by
          have := h.nonneg
          unfold squareConst
          gcongr
        _ = _ := by dsimp [δ, squareConst, spectralConst]; ring
    have hs := smul_le_smul_of_nonneg_right hcoeff (zero_le_one' B)
    simpa only [sub_eq_add_neg] using (sub_le_sub_left hs _).trans (range_square_ge_ambient h a)
  have hhi : squareError a ≤ (1 + δ) • (1 : B) := by
    rw [squareError, ← hp]
    refine (sub_le_self _ (range_sa a).sq_nonneg).trans ?_
    have ht := (range_sa p).le_algebraMap_norm_self
    rw [Algebra.algebraMap_eq_smul_one] at ht
    exact ht.trans (smul_le_smul_of_nonneg_right (mul_contractions h a a ha ha) (zero_le_one' B))
  refine ⟨hlo, hhi, ?_⟩
  have hnorm := IsSelfAdjoint.norm_le_max_of_le_of_le hlo hhi (squareError_sa h a)
  have hn : ‖squareError a‖ ≤ 1 + δ := by
    refine hnorm.trans (max_le ?_ ?_)
    all_goals
      have hunit : ‖(1 : B)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
      simp only [norm_neg, norm_smul, Real.norm_eq_abs, abs_of_nonneg (by positivity : 0 ≤ 3 * δ),
        abs_of_nonneg (by positivity : 0 ≤ 1 + δ)]
      nlinarith [mul_nonneg hd (sub_nonneg.mpr hunit)]
  have he := projection_sub_le h _ (squareError_sa h a)
  have hz : spectralIdempotent Φ (squareError a) = 0 := by
    simp [squareError, projection_idem h]
  rw [hz, zero_sub, norm_neg] at he
  exact (expect_abs_le ρ (h.positive.isSelfAdjoint_map (squareError_sa h a))).trans
    (he.trans (mul_le_mul_of_nonneg_left hn hd))

/-- Square moment of a diagonal hole (n1-jordan ⟨1⟩1, ⟨2⟩2). -/
theorem diagonalHole_moment (h : Hypotheses Φ η) (ρ : State E) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    expect (weightedState h ρ) (hole a a ^ 2) ≤ diagonalMomentConst * η := by
  let δ := spectralConst * η
  let q := squareError a
  let ω := weightedState h ρ
  obtain ⟨hlo, hhi, hm⟩ := diagonalHole_bounds h ρ a ha
  have hc : Commute (q + (3 * δ) • (1 : B)) ((1 + δ) • (1 : B) - q) := by
    change _ * _ = _ * _
    simp only [add_mul, mul_add, sub_mul, mul_sub, smul_mul_assoc, mul_smul_comm,
      one_mul, mul_one]
    module
  have hpos := hc.mul_nonneg (by simpa only [neg_le_iff_add_nonneg] using hlo)
    (sub_nonneg.mpr hhi)
  have hpoly : q ^ 2 ≤ (1 - 2 * δ) • q + (3 * δ * (1 + δ)) • (1 : B) := by
    apply sub_nonneg.mp
    convert hpos using 1
    simp only [sq, add_mul, mul_sub, smul_mul_assoc, mul_smul_comm, one_mul, mul_one]
    module
  let f : B →ₗ[ℝ] ℝ := Complex.reLm.comp (ω.val.toLinearMap.restrictScalars ℝ)
  have hmono : f (q ^ 2) ≤ f ((1 - 2 * δ) • q + (3 * δ * (1 + δ)) • (1 : B)) :=
    (ω.val.monotone hpoly).1
  have hunit : f 1 = 1 := by change (ω.val 1).re = 1; simp [ω.property]
  rw [map_add, map_smul, map_smul, hunit] at hmono
  simp only [smul_eq_mul, mul_one] at hmono
  have hmean : f q ≤ δ * (1 + δ) := (le_abs_self _).trans hm
  have hd : 0 ≤ δ := mul_nonneg (by norm_num [spectralConst]) h.nonneg
  have hs : δ ≤ 1 / 4 := by
    dsimp [δ, spectralConst]
    linarith [show η ≤ 1 / 16 from h.small]
  rw [hole_self, neg_sq]
  change f (q ^ 2) ≤ diagonalMomentConst * η
  calc
    _ ≤ (1 - 2 * δ) * (δ * (1 + δ)) + 3 * δ * (1 + δ) := by
      linarith only [hmono, mul_le_mul_of_nonneg_left hmean (by linarith : 0 ≤ 1 - 2 * δ)]
    _ ≤ 4 * δ * (1 + δ) := by nlinarith [mul_nonneg (sq_nonneg δ) (show 0 ≤ 1 + δ by linarith)]
    _ ≤ 4 * δ * (1 + 1 / 4) := by gcongr
    _ = _ := by dsimp [δ, spectralConst, diagonalMomentConst]; ring

/-- The quadratic estimate bounds the state seminorm of the square error. -/
private theorem diagonal_seminorm (h : Hypotheses Φ η) (ρ : State E) (a : rangeAlgebra Φ)
    (ha : ‖a‖ ≤ 1) :
    stateSeminorm (weightedState h ρ) (squareError a) ≤ Real.sqrt (diagonalMomentConst * η) := by
  rw [stateSeminorm, (squareError_sa h a).star_eq, ← sq]
  apply Real.sqrt_le_sqrt
  simpa only [hole_self, neg_sq] using diagonalHole_moment h ρ a ha

/-- The ambient hole is hermitian on two range inputs. -/
private theorem hole_sa (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    IsSelfAdjoint (hole a b) := by
  rw [hole_polarization]
  exact (squareError_sa h _).sub (squareError_sa h _)

/-- Sharp pair estimate for the Jordan word (n1-jordan ⟨1⟩2). -/
theorem jordan_hole_pair_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1)
    (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) :
    ‖spectralIdempotent Φ (circ (hole a a) (hole a b))‖ ≤ jordanPairConst * η := by
  let x := hole a a
  let y := hole a b
  let z := circ x y
  have hz : IsSelfAdjoint z :=
    (jordanMul (⟨x, hole_sa h a a⟩ : selfAdjoint B) ⟨y, hole_sa h a b⟩).property
  have hη := h.nonneg
  have him : ‖Φ z‖ ≤ 2 * (diagonalMomentConst * η) := by
    have hc : 0 ≤ 2 * (diagonalMomentConst * η) := by unfold diagonalMomentConst; positivity
    refine norm_le_of_states (h.positive.isSelfAdjoint_map hz) hc fun ρ ↦ ?_
    let ω := weightedState h ρ
    let s := Real.sqrt (diagonalMomentConst * η)
    have hx : stateSeminorm ω x ≤ s := by
      change ‖ω.val.toPreGNS (hole a a)‖ ≤ s
      rw [hole_self, map_neg, norm_neg]
      exact diagonal_seminorm h ρ a ha
    have hy : stateSeminorm ω y ≤ s + s := by
      change ‖ω.val.toPreGNS (hole a b)‖ ≤ s + s
      rw [hole_polarization, map_sub]
      refine (norm_sub_le _ _).trans (add_le_add (diagonal_seminorm h ρ _ ?_)
        (diagonal_seminorm h ρ _ ?_))
      · rw [norm_smul]
        norm_num
        change (1 / 2 : ℝ) * ‖a - b‖ ≤ 1
        linarith [norm_sub_le a b]
      · rw [norm_smul]
        norm_num
        change (1 / 2 : ℝ) * ‖a + b‖ ≤ 1
        linarith [norm_add_le a b]
    calc
      |expect ω z| ≤ stateSeminorm ω x * stateSeminorm ω y :=
        expect_circ_le ω (hole_sa h a a) (hole_sa h a b)
      _ ≤ s * (s + s) := by
        exact mul_le_mul hx hy (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
      _ = _ := by
        dsimp [s]
        nlinarith [Real.sq_sqrt (show 0 ≤ diagonalMomentConst * η by
          unfold diagonalMomentConst; positivity)]
  have hx : ‖x‖ ≤ squareBound := by simpa [x, hole_self] using squareError_norm_le h a ha
  have hy := hole_norm_le h a b ha hb
  have hn : ‖z‖ ≤ squareBound * holeBound :=
    (circ_norm_le x y).trans (mul_le_mul hx hy (norm_nonneg _) (by norm_num [squareBound]))
  have hp := projection_sub_le h z hz
  calc
    ‖spectralIdempotent Φ z‖ ≤ ‖spectralIdempotent Φ z - Φ z‖ + ‖Φ z‖ := by
      simpa using norm_add_le (spectralIdempotent Φ z - Φ z) (Φ z)
    _ ≤ spectralConst * η * (squareBound * holeBound) + 2 * (diagonalMomentConst * η) :=
      add_le_add (hp.trans (mul_le_mul_of_nonneg_left hn (by unfold spectralConst; positivity))) him
    _ ≤ _ := by
      dsimp [spectralConst, squareBound, holeBound, diagonalMomentConst, jordanPairConst]
      linarith

omit [FiniteDimensional ℂ E] in
/-- Symmetry of the ambient product. -/
private theorem circ_swap (x y : B) : circ x y = circ y x := by rw [circ, add_comm, circ]

omit [FiniteDimensional ℂ E] in
/-- Left distributivity of the ambient product. -/
private theorem circ_sub_left (x y z : B) : circ (x - y) z = circ x z - circ y z := by
  simp only [circ, sub_mul, mul_sub, smul_add, smul_sub]
  abel

omit [FiniteDimensional ℂ E] in
/-- Left additivity of the ambient product. -/
private theorem circ_add_left (x y z : B) : circ (x + y) z = circ x z + circ y z := by
  simp only [circ, add_mul, mul_add, smul_add]
  abel

omit [FiniteDimensional ℂ E] in
/-- Right additivity of the ambient product. -/
private theorem circ_add_right (x y z : B) : circ x (y + z) = circ x y + circ x z := by
  rw [circ_swap, circ_add_left, circ_swap y, circ_swap z]

/-- Splitting an ambient product into its range projection and its hole. -/
private theorem mul_add_hole (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    (rangeMul Φ a b : B) + hole a b = circ (a : B) b := by
  rw [range_mul_coe h, hole]
  abel

/-- Expansion of the left projected word (n1-jordan ⟨1⟩3). -/
theorem jordan_left_expansion (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    let p := rangeMul Φ a a
    (rangeMul Φ (rangeMul Φ p b) a : B) =
      spectralIdempotent Φ (circ (circ ((a : B) ^ 2) b) a) -
      spectralIdempotent Φ (circ (circ (hole a a) b) a) -
      spectralIdempotent Φ (circ (hole p b) a) := by
  dsimp only
  rw [range_mul_coe h, eq_sub_of_add_eq (mul_add_hole h (rangeMul Φ a a) b),
    eq_sub_of_add_eq (mul_add_hole h a a), circ_self, circ_sub_left, circ_sub_left,
    circ_sub_left, map_sub, map_sub]

/-- Expansion of the right projected word (n1-jordan ⟨1⟩3). -/
theorem jordan_right_expansion (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    let p := rangeMul Φ a a
    let v := rangeMul Φ a b
    (rangeMul Φ p (rangeMul Φ b a) : B) =
      spectralIdempotent Φ (circ ((a : B) ^ 2) (circ (b : B) a)) -
      spectralIdempotent Φ (circ (p : B) (hole a b)) -
      spectralIdempotent Φ (circ (hole a a) (v : B)) -
      spectralIdempotent Φ (circ (hole a a) (hole a b)) := by
  dsimp only
  rw [range_comm b a, range_mul_coe h, circ_swap (b : B) a, ← circ_self,
    ← mul_add_hole h a a, ← mul_add_hole h a b, circ_add_left, circ_add_right,
    circ_add_right, map_add, map_add, map_add]
  abel

/-- The error coefficients fit under the headline constant (n1-jordan ⟨1⟩4). -/
theorem jordan_coefficients_le :
    3 * squareBound * holeMulConst + holeNestedConst + jordanPairConst ≤ n1Const := by
  norm_num [squareBound, holeMulConst, holeNestedConst, jordanPairConst, n1Const]

omit [FiniteDimensional ℂ E] in
/-- Exact cancellation of the leading terms (n1-jordan ⟨1⟩4). -/
theorem ambient_jordan_identity [FiniteDimensional ℂ E] (a b : B) :
    circ (circ (a ^ 2) b) a = circ (a ^ 2) (circ b a) := by
  simp only [circ, sq, add_mul, mul_add, smul_mul_assoc, mul_smul_comm, mul_assoc, smul_add]
  abel

/-- Each of the single-multiplier terms has at most one factor of norm up to `squareBound`. -/
private theorem single_cost (h : Hypotheses Φ η) (u r s : rangeAlgebra Φ)
    (hn : ‖u‖ * ‖r‖ * ‖s‖ ≤ squareBound) :
    ‖spectralIdempotent Φ (circ (u : B) (hole r s))‖ ≤ squareBound * holeMulConst * η := by
  apply (hole_mul_le h u r s).trans
  have hc : 0 ≤ holeMulConst * η := mul_nonneg (by norm_num [holeMulConst]) h.nonneg
  linarith only [mul_le_mul_of_nonneg_left hn hc]

omit [FiniteDimensional ℂ E] in
/-- Summing the norms of the five errors after cancellation of the common word. -/
private theorem word_error_le (w x y z u v : B) :
    ‖(w - x - y) - (w - z - u - v)‖ ≤ ‖x‖ + ‖y‖ + ‖z‖ + ‖u‖ + ‖v‖ := by
  rw [show (w - x - y) - (w - z - u - v) = -x - y + z + u + v by abel]
  calc
    _ ≤ ‖-x - y + z + u‖ + ‖v‖ := norm_add_le _ _
    _ ≤ (‖-x - y + z‖ + ‖u‖) + ‖v‖ := by gcongr; exact norm_add_le _ _
    _ ≤ ((‖-x - y‖ + ‖z‖) + ‖u‖) + ‖v‖ := by gcongr; exact norm_add_le _ _
    _ ≤ _ := by gcongr; simpa using norm_sub_le (-x) y

/-- Defect on the two unit balls (n1-jordan ⟨1⟩4). -/
theorem jordan_contractions (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1)
    (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) :
    ‖rangeMul Φ (rangeMul Φ (rangeMul Φ a a) b) a - rangeMul Φ (rangeMul Φ a a) (rangeMul Φ b a)‖ ≤
      n1Const * η := by
  let p := rangeMul Φ a a
  let v := rangeMul Φ a b
  have hs : 1 + spectralConst * η ≤ squareBound := by
    unfold spectralConst squareBound
    linarith [show η ≤ 1 / 16 from h.small]
  have hsq : 0 ≤ squareBound := by norm_num [squareBound]
  have hp := (mul_contractions h a a ha ha).trans hs
  have hv := (mul_contractions h a b ha hb).trans hs
  have h₁ : ‖spectralIdempotent Φ (circ (circ (hole a a) b) a)‖ ≤ holeNestedConst * η := by
    rw [circ_swap, circ_swap (hole a a)]
    apply (hole_nested_le h a b a a).trans
    have hc : 0 ≤ holeNestedConst * η := mul_nonneg (by norm_num [holeNestedConst]) h.nonneg
    calc
      _ ≤ holeNestedConst * η * 1 * 1 * 1 * 1 := by gcongr
      _ = _ := by ring
  have h₂ : ‖spectralIdempotent Φ (circ (hole p b) a)‖ ≤ squareBound * holeMulConst * η := by
    rw [circ_swap]
    apply single_cost h
    calc
      _ ≤ 1 * squareBound * 1 := by gcongr
      _ = _ := by ring
  have h₃ : ‖spectralIdempotent Φ (circ (p : B) (hole a b))‖ ≤ squareBound * holeMulConst * η := by
    apply single_cost h
    calc
      _ ≤ squareBound * 1 * 1 := by gcongr
      _ = _ := by ring
  have h₄ : ‖spectralIdempotent Φ (circ (hole a a) v)‖ ≤ squareBound * holeMulConst * η := by
    rw [circ_swap]
    apply single_cost h
    calc
      _ ≤ squareBound * 1 * 1 := by gcongr
      _ = _ := by ring
  change ‖(rangeMul Φ (rangeMul Φ p b) a : B) - (rangeMul Φ p (rangeMul Φ b a) : B)‖ ≤ _
  rw [show (rangeMul Φ (rangeMul Φ p b) a : B) = _ from jordan_left_expansion h a b,
    show (rangeMul Φ p (rangeMul Φ b a) : B) = _ from jordan_right_expansion h a b,
    ambient_jordan_identity]
  apply (word_error_le ..).trans
  linarith only [h₁, h₂, h₃, h₄, jordan_hole_pair_le h a ha b hb,
    mul_le_mul_of_nonneg_right jordan_coefficients_le h.nonneg]

/-- Homogeneous defect bound on the whole range (n1-jordan ⟨1⟩4). -/
theorem jordan_defect (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    ‖rangeMul Φ (rangeMul Φ (rangeMul Φ a a) b) a - rangeMul Φ (rangeMul Φ a a) (rangeMul Φ b a)‖ ≤
      n1Const * η * ‖a‖ ^ 3 * ‖b‖ := by
  by_cases ha : a = 0
  · simp [ha]
  by_cases hb : b = 0
  · simp [hb]
  have han := norm_ne_zero_iff.mpr ha
  have hbn := norm_ne_zero_iff.mpr hb
  have hc := jordan_contractions h (‖a‖⁻¹ • a) (norm_smul_inv_norm (𝕜 := ℝ) ha).le
    (‖b‖⁻¹ • b) (norm_smul_inv_norm (𝕜 := ℝ) hb).le
  simp only [map_smul, LinearMap.smul_apply, smul_smul] at hc
  rw [← mul_assoc ‖a‖⁻¹ ‖b‖⁻¹,
    ← smul_sub, norm_smul, Real.norm_eq_abs, abs_of_nonneg (by positivity)] at hc
  have hh := mul_le_mul_of_nonneg_right hc (by positivity : 0 ≤ ‖a‖ ^ 3 * ‖b‖)
  field_simp [han, hbn] at hh
  linarith only [hh]

end AlmostIdempotent.N1
