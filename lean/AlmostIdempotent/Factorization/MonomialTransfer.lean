/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.MonomialTransfer.Estimates
public import AlmostIdempotent.Inputs.Cohn

/-!
# Transfer of bracketed Jordan monomials

## Implementation notes
The auxiliary seminorm keeps the three estimates on each hole together. To estimate right
multiplication by a range contraction, apply the N1 sandwich bound to the positive
contraction z² with defect parameter t/4. The spectral majorant guarantees η ≤ t/4.
In the tree induction the model value stays in the unit ball at every node. Only the
hole estimate grows with the degree.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Per-product growth in (1). -/
def monomialGrowth : ℝ := 100

/-- Product insertion in ⟨2⟩3. -/
def leafHoleConst : ℝ := 70

/-- Two-hole product in ⟨2⟩2. -/
def pairHoleConst : ℝ := 3

/-- Range multiplier in ⟨2⟩1. -/
def rangeHoleConst : ℝ := 11

/-- The weighted seminorm bₛ from `t3-linear-general` ⟨1⟩3. -/
noncomputable def holeNorm (Φ : Op E →ₗ[ℂ] Op E) (t : ℝ) (z : SA E) :=
  ‖z‖ + ‖Φ z‖ / t + weighted Φ z / Real.sqrt t

/-- Each component of a normalized hole satisfies its corresponding bound. -/
private theorem hole_components {t : ℝ} (ht : 0 < t) (z : SA E) (hz : holeNorm Φ t z ≤ 1) :
    ‖z‖ ≤ 1 ∧ ‖Φ z‖ ≤ t ∧ weighted Φ z ≤ Real.sqrt t := by
  have hs := Real.sqrt_pos.mpr ht
  have ha := norm_nonneg z
  have hb := div_nonneg (norm_nonneg (Φ z)) ht.le
  have hc : 0 ≤ weighted Φ z / Real.sqrt t := div_nonneg (Real.sqrt_nonneg _) hs.le
  unfold holeNorm at hz
  exact ⟨by linarith, (div_le_one ht).mp (by linarith), (div_le_one hs).mp (by linarith)⟩

/-- Propagate a hole past a range contraction, ⟨2⟩1. -/
theorem holeRange (h : Small v η δ) (ht : 0 < budget η δ) (c z : SA E)
    (hc : (c : Op E) ∈ rangeAlgebra Φ) (hc₁ : ‖c‖ ≤ 1) (hz : holeNorm Φ (budget η δ) z ≤ 1) :
    holeNorm Φ (budget η δ) (jordanMul c z) ≤ rangeHoleConst := by
  let t := budget η δ
  obtain ⟨hn, him, hw⟩ := hole_components ht z hz
  have htη : η ≤ t / 4 := by linarith [h.budget_bounds.1]
  have hr := Real.sqrt_pos.mpr ht
  have hs : Real.sqrt η ≤ Real.sqrt t / 2 := by
    nlinarith [Real.sq_sqrt h.eta_nonneg, Real.sq_sqrt ht.le, Real.sqrt_nonneg η]
  have proj := weightedKadison h.n1 c z hc hc₁
  have hp : ‖Φ (jordanMul c z)‖ ≤ (7 / 2) * t := by
    apply proj.trans
    calc
      _ ≤ t + 3 * (Real.sqrt t / 2) * Real.sqrt t + 4 * (t / 4) * 1 := by
        gcongr
        exact Real.sqrt_nonneg _
      _ = _ := by nlinarith [Real.sq_sqrt ht.le]
  have hbig := h.toN1 htη ((by dsimp [t]; linarith : t / 4 ≤ t).trans h.budget_le_n1)
  have hφ : ‖Φ ((z : Op E) ^ 2)‖ ≤ N1.varianceConst * (t / 4) := by
    change Real.sqrt ‖Φ (star (z : Op E) * z)‖ ≤ Real.sqrt t at hw
    rw [z.property.star_eq, ← sq] at hw
    have := Real.sq_sqrt (norm_nonneg (Φ ((z : Op E) ^ 2)))
    unfold N1.varianceConst
    nlinarith [Real.sq_sqrt ht.le, Real.sqrt_nonneg ‖Φ ((z : Op E) ^ 2)‖]
  have hw' : weighted Φ (jordanMul c z) ≤ (9 / 2) * Real.sqrt t := by
    apply weighted_le_of_states hbig _ (by positivity)
    intro ρ
    let ω := N1.weightedState hbig ρ
    have hl := (state_mul_le ω c z hc₁).trans ((state_le_weighted hbig ρ z).trans hw)
    have hright : N1.stateSeminorm ω ((z : Op E) * c) ≤ 8 * Real.sqrt t := by
      apply Real.sqrt_le_iff.mpr
      refine ⟨by positivity, ?_⟩
      simp only [star_mul, c.property.star_eq, z.property.star_eq, mul_assoc]
      have htest := N1.sandwich_le hbig ρ (⟨c, hc⟩ : rangeAlgebra Φ) hc₁
        z.property.sq_nonneg (sa_sq_le_one z hn) hφ
      simp only [sq, mul_assoc, N1.sandwichConst] at htest
      apply htest.trans
      nlinarith [Real.sq_sqrt ht.le]
    linarith [state_jordan_le ω c z]
  have hn' : ‖jordanMul c z‖ ≤ 1 :=
    (N1.circ_norm_le _ _).trans (by
      change ‖c‖ * ‖z‖ ≤ 1
      simpa using mul_le_mul hc₁ hn (norm_nonneg z) zero_le_one)
  change ‖jordanMul c z‖ + ‖Φ (jordanMul c z)‖ / t +
    weighted Φ (jordanMul c z) / Real.sqrt t ≤ 11
  linarith [(div_le_iff₀ ht).mpr hp, (div_le_iff₀ hr).mpr hw']

/-- Product of two holes, ⟨2⟩2. -/
theorem holePair (h : Small v η δ) (ht : 0 < budget η δ) (z w : SA E)
    (hz : holeNorm Φ (budget η δ) z ≤ 1) (hw : holeNorm Φ (budget η δ) w ≤ 1) :
    holeNorm Φ (budget η δ) (jordanMul z w) ≤ pairHoleConst := by
  obtain ⟨hzn, _, hzw⟩ := hole_components ht z hz
  obtain ⟨hwn, _, hww⟩ := hole_components ht w hw
  have hp : ‖Φ (jordanMul z w)‖ ≤ budget η δ := by
    apply N1.norm_le_of_states (h.data.positive.isSelfAdjoint_map (jordanMul z w).property) ht.le
    intro ρ
    apply (N1.expect_circ_le (N1.weightedState h.n1 ρ) z.property w.property).trans
    calc
      _ ≤ Real.sqrt (budget η δ) * Real.sqrt (budget η δ) :=
        mul_le_mul ((state_le_weighted h.n1 ρ z).trans hzw)
          ((state_le_weighted h.n1 ρ w).trans hww) (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
      _ = _ := Real.mul_self_sqrt ht.le
  have hs : weighted Φ (jordanMul z w) ≤ Real.sqrt (budget η δ) := by
    apply weighted_le_of_states h.n1 _ (Real.sqrt_nonneg _)
    intro ρ
    let ω := N1.weightedState h.n1 ρ
    linarith [state_jordan_le ω z w, (state_mul_le ω z w hzn).trans
      ((state_le_weighted h.n1 ρ w).trans hww), (state_mul_le ω w z hwn).trans
      ((state_le_weighted h.n1 ρ z).trans hzw)]
  have hn : ‖jordanMul z w‖ ≤ 1 := (N1.circ_norm_le _ _).trans (by
    change ‖z‖ * ‖w‖ ≤ 1
    simpa using mul_le_mul hzn hwn (norm_nonneg w) zero_le_one)
  unfold holeNorm pairHoleConst
  linarith [(div_le_one ht).mpr hp, (div_le_one (Real.sqrt_pos.mpr ht)).mpr hs]

/-- The three bounds are subadditive with a nonnegative budget. -/
private theorem hole_add (h : Small v η δ) {t : ℝ} (ht : 0 ≤ t) (x y : SA E) :
    holeNorm Φ t (x + y) ≤ holeNorm Φ t x + holeNorm Φ t y := by
  unfold holeNorm
  change ‖x + y‖ + ‖Φ ((x : Op E) + y)‖ / t + weighted Φ ((x : Op E) + y) / _ ≤ _
  rw [map_add]
  grw [norm_add_le, norm_add_le, weighted_add_le h.n1]
  exact le_of_eq (by ring)

/-- All three summands in the hole norm are absolutely homogeneous. -/
private theorem hole_smul (t k : ℝ) (x : SA E) :
    holeNorm Φ t (k • x) = |k| * holeNorm Φ t x := by
  simp only [holeNorm, selfAdjoint.val_smul, LinearMap.map_smul_of_tower, norm_smul,
    Real.norm_eq_abs, weighted_smul]
  ring

/-- The ambient part of the insertion error for two range contractions. -/
private theorem projected_hole (h : Small v η δ) (ht : 0 < budget η δ)
    (a b : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1)
    (z : SA E) (hz : (z : Op E) = N1.hole a b) :
    holeNorm Φ (budget η δ) z ≤ 16 := by
  have hn : ‖z‖ ≤ 9 / 4 := by
    change ‖(z : Op E)‖ ≤ _
    rw [hz]
    exact N1.hole_norm_le h.n1 a b ha hb
  have hP : spectralIdempotent Φ z = 0 := by
    rw [hz, N1.hole, map_sub, N1.projection_idem h.n1, sub_self]
  have hi := N1.projection_sub_le_sqrt h.n1 z z.property
  rw [hP, zero_sub, norm_neg] at hi
  change ‖Φ z‖ ≤ rho η * ‖z‖ at hi
  have hp : ‖Φ z‖ ≤ (9 / 4) * budget η δ := by
    apply hi.trans
    rw [mul_comm (9 / 4 : ℝ)]
    exact mul_le_mul h.budget_bounds.2.2 hn (norm_nonneg _) ht.le
  have hw : weighted Φ z ≤ 12 * Real.sqrt η := by
    apply weighted_le_of_states h.n1 _ (by positivity)
    intro ρ
    rw [hz]
    exact N1.hole_state_le h.n1 ρ a b ha hb
  have hs : Real.sqrt η ≤ Real.sqrt (budget η δ) / 2 := by
    nlinarith [Real.sq_sqrt h.eta_nonneg, Real.sq_sqrt ht.le, h.budget_bounds.1,
      Real.sqrt_nonneg (budget η δ), Real.sqrt_nonneg η]
  unfold holeNorm
  linarith [(div_le_iff₀ ht).mpr hp, (div_le_iff₀ (Real.sqrt_pos.mpr ht)).mpr
    (by linarith : weighted Φ z ≤ 6 * Real.sqrt (budget η δ))]

/-- Error at a single product of model contractions, ⟨2⟩3. -/
theorem holeLeaf (h : Small v η δ) (ht : 0 < budget η δ) (p : Signed v)
    (a b : JBModel s) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) :
    holeNorm Φ (budget η δ) (jordanMul (p.D a) (p.D b) - p.D (a * b)) ≤ leafHoleConst := by
  let x := p.D a
  let y := p.D b
  let xr : rangeAlgebra Φ := (2⁻¹ : ℝ) • v a
  let yr : rangeAlgebra Φ := (2⁻¹ : ℝ) • v b
  let proj : SA E := ⟨rangeMul Φ (v a) (v b), N1.range_sa _⟩
  let z := (2⁻¹ * 2⁻¹ : ℝ) • (jordanMul x y - proj)
  have half_bound (u : JBModel s) (hu : ‖u‖ ≤ 1) : ‖(2⁻¹ : ℝ) • v u‖ ≤ 1 := by
    rw [norm_smul]
    norm_num
    have hu' : ‖v u‖ ≤ (1 + δ) * ‖u‖ := h.iso.norm_le u
    change (1 / 2 : ℝ) * ‖v u‖ ≤ 1
    nlinarith [h.delta_lt, h.delta_nonneg, mul_le_mul_of_nonneg_left hu
      (by linarith [h.delta_nonneg] : 0 ≤ 1 + δ)]
  have he : (z : Op E) = N1.hole xr yr := by
    simp only [z, x, y, proj, xr, yr, selfAdjoint.val_smul, AddSubgroup.coe_sub,
      N1.coe_jordanMul_eq_circ, p.forward, N1.hole, N1.range_mul_coe h.n1, Submodule.coe_smul,
      N1.circ, smul_mul_assoc, mul_smul_comm, ← smul_add, LinearMap.map_smul_of_tower, smul_sub,
      smul_smul]
    module
  have hz := projected_hole h ht xr yr (half_bound _ ha) (half_bound _ hb) z he
  change holeNorm Φ _ ((2⁻¹ * 2⁻¹ : ℝ) • (jordanMul x y - proj)) ≤ 16 at hz
  rw [hole_smul] at hz
  let e := proj - p.D (a * b)
  have hn : ‖e‖ ≤ δ := by
    have hu := h.iso.map_mul a b
    change ‖rangeMul Φ (v a) (v b) - v (a * b)‖ ≤ _ at hu
    change ‖(proj : Op E) - (p.D (a * b) : Op E)‖ ≤ _
    rw [p.forward]
    apply hu.trans
    calc
      _ ≤ δ * 1 * 1 := by gcongr <;> simpa using h.delta_nonneg
      _ = _ := by ring
  have hδ := h.budget_bounds.2.1
  have ht₁ := h.budget_le_hundredth
  have hs : budget η δ ≤ Real.sqrt (budget η δ) := by
    nlinarith [Real.sq_sqrt ht.le, Real.sqrt_nonneg (budget η δ),
      mul_nonneg ht.le (by linarith : 0 ≤ 1 - budget η δ)]
  have him := N1.norm_map_le h.data.positive h.data.unital (e : Op E)
  have hw := weighted_le_norm h.n1 (e : Op E)
  have herr : holeNorm Φ (budget η δ) e ≤ 3 := by
    unfold holeNorm
    change ‖Φ (e : Op E)‖ ≤ ‖e‖ at him
    change weighted Φ (e : Op E) ≤ ‖e‖ at hw
    linarith [(div_le_one ht).mpr ((him.trans hn).trans hδ),
      (div_le_one (Real.sqrt_pos.mpr ht)).mpr (((hw.trans hn).trans hδ).trans hs)]
  have hsum : jordanMul x y - p.D (a * b) = (jordanMul x y - proj) + e := by
    dsimp only [e]
    abel
  change holeNorm Φ _ (jordanMul x y - _) ≤ _
  rw [hsum]
  apply (hole_add h ht.le _ _).trans
  norm_num at hz
  unfold leafHoleConst
  linarith

/-- Recover the unscaled product estimate after normalizing both inputs. -/
private theorem unscale_product {t R S C : ℝ} (hR : 0 < R) (hS : 0 < S) (x y : SA E)
    (hu : holeNorm Φ t (jordanMul (R⁻¹ • x) (S⁻¹ • y)) ≤ C) :
    holeNorm Φ t (jordanMul x y) ≤ C * R * S := by
  rw [jordan_smul, hole_smul, abs_of_pos (by positivity), ← mul_inv, ← div_eq_inv_mul] at hu
  simpa only [mul_assoc] using (div_le_iff₀ (mul_pos hR hS)).mp hu

/-- Multiply two already-transferred subtrees with respective error bounds R and S. -/
private theorem fork_error (h : Small v η δ) (ht : 0 < budget η δ) (p : Signed v)
    (a b : JBModel s) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) (X Y : SA E) {R S : ℝ}
    (hR : 1 ≤ R) (hS : 1 ≤ S) (hX : holeNorm Φ (budget η δ) (X - p.D a) ≤ R)
    (hY : holeNorm Φ (budget η δ) (Y - p.D b) ≤ S) :
    holeNorm Φ (budget η δ) (jordanMul X Y - p.D (a * b)) ≤ 100 * R * S := by
  let k := (101 / 100 : ℝ)
  let e := X - p.D a
  let f := Y - p.D b
  have normed {u : SA E} {r : ℝ} (hr : 0 < r) (hu : holeNorm Φ (budget η δ) u ≤ r) :
      holeNorm Φ (budget η δ) (r⁻¹ • u) ≤ 1 := by
    rw [hole_smul, abs_of_pos (inv_pos.mpr hr), ← div_eq_inv_mul, div_le_one hr]
    exact hu
  have mixed (u : JBModel s) (hu : ‖u‖ ≤ 1) (z : SA E) {r : ℝ} (hr : 0 < r)
      (hz : holeNorm Φ (budget η δ) z ≤ r) :
      holeNorm Φ (budget η δ) (jordanMul (p.D u) z) ≤ 11 * k * r := by
    apply unscale_product (by norm_num [k]) hr
    apply holeRange h ht
    · change k⁻¹ • (p.D u : Op E) ∈ rangeAlgebra Φ
      rw [p.forward]
      exact Submodule.smul_mem _ _ (v u).property
    · rw [norm_smul, Real.norm_eq_abs, abs_of_pos (by norm_num [k]), ← div_eq_inv_mul,
        div_le_one (by norm_num [k])]
      exact (h.forward_bound p u).trans (mul_le_of_le_one_right (by norm_num [k]) hu)
    · exact normed hr hz
  have hRp : 0 < R := by linarith
  have hSp : 0 < S := by linarith
  have hp := unscale_product hRp hSp e f (holePair h ht _ _ (normed hRp hX) (normed hSp hY))
  have hid : jordanMul X Y - p.D (a * b) = (jordanMul (p.D a) (p.D b) - p.D (a * b)) +
      jordanMul (p.D a) f + jordanMul (p.D b) e + jordanMul e f := by
    conv_lhs =>
      rw [show X = p.D a + e by dsimp [e]; abel, show Y = p.D b + f by dsimp [f]; abel,
        jordan_add_add]
    abel
  rw [hid]
  grw [hole_add h ht.le, hole_add h ht.le, hole_add h ht.le, holeLeaf h ht p a b ha hb,
    mixed a ha f hSp hY, mixed b hb e hRp hX, hp]
  unfold leafHoleConst pairHoleConst k
  have hr := le_mul_of_one_le_right hRp.le hS
  have hs := le_mul_of_one_le_left hSp.le hR
  nlinarith

/-- Transfer estimate (1) by tree induction, ⟨2⟩4. -/
theorem monomialTransfer (h : Small v η δ) (ht : 0 < budget η δ) (p : Signed v)
    (a : Fin 3 → JBModel s) (ha : ∀ i, ‖a i‖ ≤ 1) (w : Inputs.Monomial (Fin 3)) :
    ‖Φ ((w.eval jordanMul (fun i ↦ p.D (a i)) : SA E) : Op E) - (p.D (w.eval (· * ·) a) : Op E)‖ ≤
      3 * monomialGrowth ^ (w.degree - 1) * budget η δ := by
  have hi (w : Inputs.Monomial (Fin 3)) :
      0 < w.degree ∧ ‖w.eval (· * ·) a‖ ≤ 1 ∧
      holeNorm Φ (budget η δ) (w.eval jordanMul (fun i ↦ p.D (a i)) - p.D (w.eval (· * ·) a)) ≤
        monomialGrowth ^ (w.degree - 1) := by
    induction w with
    | var i =>
      refine ⟨Nat.zero_lt_one, ha i, ?_⟩
      simp [Inputs.Monomial.eval, Inputs.Monomial.degree, holeNorm, weighted]
    | fork l r hl hr =>
      obtain ⟨hld, hla, hlX⟩ := hl
      obtain ⟨hrd, hra, hrX⟩ := hr
      simp only [Inputs.Monomial.degree, Inputs.Monomial.eval]
      refine ⟨by omega, (model_mul_bound _ _).trans (by
        simpa using mul_le_mul hla hra (norm_nonneg _) zero_le_one), ?_⟩
      have hg : 1 ≤ monomialGrowth := by norm_num [monomialGrowth]
      apply (fork_error h ht p _ _ hla hra _ _ (one_le_pow₀ hg) (one_le_pow₀ hg) hlX hrX).trans_eq
      rw [show l.degree + r.degree - 1 = 1 + (l.degree - 1) + (r.degree - 1) by omega,
        pow_add, pow_add, pow_one]
      rfl
  let b := w.eval (· * ·) a
  let X := w.eval jordanMul (fun i ↦ p.D (a i))
  have hx := (hi w).2.2
  let z := X - p.D b
  change holeNorm Φ (budget η δ) z ≤ _ at hx
  have hz : ‖Φ z‖ ≤ monomialGrowth ^ (w.degree - 1) * budget η δ := by
    apply (div_le_iff₀ ht).mp
    unfold holeNorm at hx
    have hw : 0 ≤ weighted Φ z / Real.sqrt (budget η δ) :=
      div_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    linarith [norm_nonneg z]
  obtain ⟨_, _, hinv, hclose, _⟩ := signedBounds h p
  have hD := hclose (p.D b)
  dsimp only at hD
  rw [hinv] at hD
  have hrho : 0 ≤ rho η := by linarith [h.rho_ge, h.eta_nonneg]
  change ‖(p.D b : Op E) - Φ (p.D b)‖ ≤ _ at hD
  rw [norm_sub_rev] at hD
  change ‖Φ X - (p.D b : Op E)‖ ≤ _
  calc
    _ ≤ ‖Φ X - Φ (p.D b)‖ + ‖Φ (p.D b) - (p.D b : Op E)‖ := norm_sub_le_norm_sub_add_norm_sub ..
    _ ≤ monomialGrowth ^ (w.degree - 1) * budget η δ + rho η * ‖p.D b‖ :=
      add_le_add (by simpa only [z, AddSubgroup.coe_sub, map_sub] using hz) hD
    _ ≤ _ := by
      have hb : ‖p.D b‖ ≤ 2 := (h.forward_bound p b).trans (by linarith [(hi w).2.1])
      have hR : 1 ≤ monomialGrowth ^ (w.degree - 1) := one_le_pow₀ (by norm_num [monomialGrowth])
      nlinarith [mul_le_mul h.budget_bounds.2.2 hb (norm_nonneg _) ht.le,
        le_mul_of_one_le_left ht.le hR]

end AlmostIdempotent.Factorization
