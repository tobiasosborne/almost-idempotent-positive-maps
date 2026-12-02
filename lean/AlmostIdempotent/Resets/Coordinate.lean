/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Coordinate.Augment
public import AlmostIdempotent.Resets.Coordinate.NormBounds
public import Mathlib.Topology.Algebra.Module.FiniteDimensionBilinear
public import Mathlib.Analysis.Normed.Operator.BoundedLinearMaps

/-!
# Coordinate reset (t2-reset-linf)

The non-unital version records unit preservation as a conditional, including in the exact limit.

## Implementation notes

The one-step proof uses the normalized multiplication and transports back by the unit norm.
For the final reset, minimize the admissible error over a compact set of maps with a displacement
budget. Any error above the target can be halved within that budget, including at zero defect.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Dictionary non-unital inclusion (t2-reset-linf, statement). -/
def CoordIncl {r : ℕ} (δ : ℝ) (m : Product A) (v : Diag r →ₗ[ℝ] A) : Prop :=
  (∀ x, (1 - δ) * ‖x‖ ≤ ‖v x‖ ∧ ‖v x‖ ≤ (1 + δ) * ‖x‖) ∧
  ∀ x y, ‖m (v x) (v y) - v (x * y)‖ ≤ δ * ‖x‖ * ‖y‖

variable {m : Product A} {e : A} {r : ℕ} {ε δ : ℝ} {v : Diag r →ₗ[ℝ] A}

/-- Increasing the tolerance preserves all three pointwise estimates. -/
private theorem CoordIncl.mono {a b : ℝ} (hv : CoordIncl a m v) (hab : a ≤ b) :
    CoordIncl b m v := by
  constructor
  · intro x
    exact ⟨le_trans (by gcongr) (hv.1 x).1, le_trans (hv.1 x).2 (by gcongr)⟩
  · intro x y
    exact (hv.2 x y).trans (by gcongr)

set_option exponentiation.threshold 321 in
/-- The sign-average correction, after adjoining a coordinate if necessary (t2-reset-linf 3). -/
theorem coordinateImprove (H : IsNormApproxJB ε m e) (h : CoordIncl δ m v)
    (hδ : 0 ≤ δ) (hd : δ ≤ coordinateRadius) :
    ∃ w : Diag r →ₗ[ℝ] A, CoordIncl (coordinateStep * (δ ^ 2 + ε)) m w ∧
      (v 1 = e → w 1 = e) ∧ ∀ x, ‖w x - v x‖ ≤ coordinateMove * δ * ‖x‖ := by
  have hε := (abs_nonneg _).trans H.norm_unit
  by_cases hlarge : δ ≤ 100 * ε
  · have hc : δ ≤ coordinateStep * (δ ^ 2 + ε) := by
      unfold coordinateStep
      nlinarith [sq_nonneg δ]
    refine ⟨v, h.mono hc, id, fun x ↦ ?_⟩
    simp only [sub_self, norm_zero]
    unfold coordinateMove
    positivity
  have hsmall : δ ≤ 1 / 100 := hd.trans (by norm_num [coordinateRadius])
  have heps : ε ≤ 1 / 100 := by linarith
  have hr : ε ≤ unitRadius := by unfold unitRadius; linarith
  let L : Module.End ℝ A := ‖e‖⁻¹ • LinearMap.id
  let U : Module.End ℝ A := ‖e‖ • LinearMap.id
  let M := workingMul m e
  let E := workingUnit e
  have hb := abs_le.mp H.norm_unit
  have he : ‖e‖ ≠ 0 := by linarith [hb.1]
  have hU (x : A) : ‖U x‖ ≤ 2 * ‖x‖ := by
    change ‖‖e‖ • x‖ ≤ _
    rw [norm_smul, Real.norm_of_nonneg (norm_nonneg _)]
    gcongr; linarith [hb.2]
  have hLU (x : A) : L (U x) = x := by simp [L, U, smul_smul, he]
  have hUL (x : A) : U (L x) = x := by simp [L, U, smul_smul, he]
  have hL := normalizeIncl H hr
  have hm := normalizeDefect H hr
  obtain ⟨_, hunit, hnorm⟩ := normalizeUnit H hr
  have hP : PowerInput M E (20 * ε) := {
    nonneg := by positivity
    unit := hunit
    normUnit := hnorm.le.trans (by norm_num)
    comm := hm.comm
    bounded x y := (hm.norm_mul_le x y).trans (by unfold workingDefect workFactor; gcongr; linarith)
    jordan x y := by
      rw [hm.comm x (M (M x x) y), hm.comm x y]
      exact hm.jordan x y }
  let f := L.comp v
  have hf (x : Diag r) : ‖f x‖ ≤ 3 / 2 * ‖x‖ := calc
    _ ≤ (1 + 2 * ε) * ‖v x‖ := hL.norm_le _
    _ ≤ (1 + 2 * ε) * ((1 + δ) * ‖x‖) := by gcongr; exact (h.1 x).2
    _ ≤ _ := by
      rw [← mul_assoc]
      gcongr
      nlinarith [mul_le_mul heps hsmall hδ (by norm_num : (0 : ℝ) ≤ 1 / 100)]
  have hfm (x y : Diag r) :
      ‖M (f x) (f y) - f (x * y)‖ ≤ (2 * δ) * ‖x‖ * ‖y‖ := by
    have hc : ‖M (f x) (f y) - L (m (v x) (v y))‖ ≤
        (2 * ε * (1 + δ) ^ 2) * ‖x‖ * ‖y‖ := calc
      _ ≤ 2 * ε * ‖v x‖ * ‖v y‖ := hL.map_mul _ _
      _ ≤ 2 * ε * ((1 + δ) * ‖x‖) * ((1 + δ) * ‖y‖) := by gcongr <;> exact (h.1 _).2
      _ = _ := by ring
    have ht : ‖L (m (v x) (v y)) - f (x * y)‖ ≤
        ((1 + 2 * ε) * δ) * ‖x‖ * ‖y‖ := calc
      _ = ‖L (m (v x) (v y) - v (x * y))‖ := by rw [map_sub]; rfl
      _ ≤ (1 + 2 * ε) * ‖m (v x) (v y) - v (x * y)‖ := hL.norm_le _
      _ ≤ (1 + 2 * ε) * (δ * ‖x‖ * ‖y‖) := by gcongr; exact h.2 _ _
      _ = _ := by ring
    apply (norm_sub_le_norm_sub_add_norm_sub _ (L (m (v x) (v y))) _).trans
    apply (add_le_add hc ht).trans
    rw [← add_mul, ← add_mul]
    gcongr
    have hs : (1 + δ) ^ 2 ≤ 2 := by nlinarith [mul_le_mul hsmall hsmall hδ (by norm_num)]
    nlinarith [mul_le_mul_of_nonneg_left hs hε, mul_le_mul_of_nonneg_left hsmall hε]
  obtain ⟨z, hzu, hzm, hzp⟩ := averageNonunital hP f (d := 2 * δ) (by positivity)
    (by norm_num [coordinateRadius, cellRadius] at hd ⊢; linarith) (by
      norm_num [coordinateRadius, cellRadius] at hd ⊢; linarith) hf hfm
  let w := U.comp z
  have hw (x : Diag r) : ‖w x - v x‖ ≤ coordinateMove * δ * ‖x‖ := calc
    _ = ‖U (z x - f x)‖ := by rw [map_sub]; change _ = ‖_ - U (L _)‖; rw [hUL]; rfl
    _ ≤ 2 * ‖z x - f x‖ := hU _
    _ ≤ 2 * (averageMove * (4 * (2 * δ)) * ‖x‖) := by gcongr; exact hzm x
    _ ≤ _ := by unfold averageMove coordinateMove; nlinarith [mul_nonneg hδ (norm_nonneg x)]
  have htiny : δ ≤ 1 / 1000 := hd.trans (by norm_num [coordinateRadius])
  have hscale : coordinateMove * δ ≤ 1 / 5 := by unfold coordinateMove; linarith
  have hwb (x : Diag r) : ‖w x‖ ≤ 2 * ‖x‖ := by
    linarith [norm_le_norm_add_norm_sub' (w x) (v x), hw x, (h.1 x).2,
      mul_le_mul_of_nonneg_right hscale (norm_nonneg x),
      mul_le_mul_of_nonneg_right htiny (norm_nonneg x), norm_nonneg x]
  let g := 2 * (8 * ε + averageDefect * ((4 * (2 * δ)) ^ 2 + 20 * ε))
  have hg : 0 ≤ g := by dsimp [g, averageDefect]; positivity
  have hwprod (x y : Diag r) : ‖m (w x) (w y) - w (x * y)‖ ≤ g * ‖x‖ * ‖y‖ := by
    have hc := hL.map_mul (w x) (w y)
    change ‖M (L (U _)) (L (U _)) - L (m (w x) (w y))‖ ≤ _ at hc
    rw [hLU, hLU, norm_sub_rev] at hc
    have h₁ : ‖L (m (w x) (w y)) - M (z x) (z y)‖ ≤ 8 * ε * ‖x‖ * ‖y‖ := calc
      _ ≤ _ := hc
      _ ≤ 2 * ε * (2 * ‖x‖) * (2 * ‖y‖) := by gcongr <;> apply hwb
      _ = _ := by ring
    have h₂ := norm_sub_le_norm_sub_add_norm_sub (L (m (w x) (w y))) (M (z x) (z y)) (z (x * y))
    have hu := hU (L (m (w x) (w y)) - z (x * y))
    rw [map_sub, hUL] at hu
    change ‖m (w x) (w y) - U (z (x * y))‖ ≤ _
    dsimp only [g]
    linarith [hzp x y]
  have hco : 2 * g + 2 * ε ≤ coordinateStep * (δ ^ 2 + ε) := by
    dsimp [g, averageDefect, coordinateStep]
    nlinarith [sq_nonneg δ]
  refine ⟨w, ⟨fun x ↦ ?_, fun x y ↦ (hwprod x y).trans (by gcongr; linarith)⟩, ?_, hw⟩
  · have htest := coordinateNormTest H w hg (fun y hy ↦ ?_) hwprod x
    · exact ⟨le_trans (by gcongr) htest.1, htest.2.trans (by gcongr)⟩
    · constructor
      · have hb := norm_le_norm_add_norm_sub (w y) (v y)
        have h₁ := (h.1 y).1
        have h₂ := hw y
        rw [hy, mul_one] at h₁ h₂
        linarith
      · simpa [hy] using hwb y
  · intro hu
    change U (z 1) = e
    rw [hzu (by change L (v 1) = E; rw [hu]; rfl)]
    exact hUL e

/-- Feasible pairs of an error and a map, with a displacement budget that decreases
linearly with the error. A halving step spends at most the released budget. -/
private def candidates (δ : ℝ) (m : Product A) (v : Diag r →ₗ[ℝ] A) (e : A) :
    Set (ℝ × (Diag r →L[ℝ] A)) :=
  {p | p.1 ∈ Set.Icc 0 δ ∧ CoordIncl p.1 m p.2.toLinearMap ∧
    (v 1 = e → p.2 1 = e) ∧ ‖p.2 - v.toContinuousLinearMap‖ ≤ 2 * coordinateMove * (δ - p.1)}

/-- In finite dimensions the feasible pairs form a compact set, including at zero error. -/
private theorem candidates_compact [FiniteDimensional ℝ A] :
    IsCompact (candidates δ m v e) := by
  have hc : IsClosed (candidates δ m v e) := by
    unfold candidates CoordIncl
    simp only [Set.ofPred_and, Set.ofPred_forall, ContinuousLinearMap.coe_coe]
    refine (isClosed_Icc.preimage continuous_fst).inter
      (IsClosed.inter (IsClosed.inter ?_ ?_) (IsClosed.inter ?_ ?_))
    · exact isClosed_iInter fun x ↦ (isClosed_le (by fun_prop) (by fun_prop)).inter
        (isClosed_le (by fun_prop) (by fun_prop))
    · refine isClosed_iInter fun x ↦ isClosed_iInter fun y ↦ isClosed_le ?_ (by fun_prop)
      change Continuous (fun p : ℝ × (Diag r →L[ℝ] A) ↦
        ‖m.toContinuousBilinearMap (p.2 x) (p.2 y) - p.2 (x * y)‖)
      have ev (z : Diag r) : Continuous (fun p : ℝ × (Diag r →L[ℝ] A) ↦ p.2 z) :=
        continuous_snd.clm_apply continuous_const
      exact (((m.toContinuousBilinearMap.continuous.comp (ev x)).clm_apply (ev y)).sub (ev _)).norm
    · exact isClosed_iInter fun _ ↦ isClosed_eq (by fun_prop) continuous_const
    · exact isClosed_le (by fun_prop) (by fun_prop)
  have hbox : IsCompact (Set.Icc (0 : ℝ) δ ×ˢ
      Metric.closedBall v.toContinuousLinearMap (2 * coordinateMove * δ)) :=
    isCompact_Icc.prod (isCompact_closedBall _ _)
  refine hbox.of_isClosed_subset hc ?_
  intro p hp
  refine ⟨hp.1, ?_⟩
  rw [Metric.mem_closedBall, dist_eq_norm]
  exact hp.2.2.2.trans (by
    have := hp.1.1
    unfold coordinateMove
    linarith)

set_option exponentiation.threshold 321 in
/-- Iterate while the dictionary error exceeds the target floor (t2-reset-linf QED). -/
theorem coordinateReset (H : IsNormApproxJB ε m e) (h : CoordIncl δ m v)
    (hδ : 0 ≤ δ) (hd : δ ≤ coordinateRadius) :
    ∃ w : Diag r →ₗ[ℝ] A, CoordIncl (coordinateBound * ε) m w ∧
      (v 1 = e → w 1 = e) ∧ ∀ x, ‖w x - v x‖ ≤ 2 * coordinateMove * δ * ‖x‖ := by
  let : FiniteDimensional ℝ A := H.finiteDimensional
  have hε := (abs_nonneg _).trans H.norm_unit
  have hne : (candidates δ m v e).Nonempty :=
    ⟨(δ, v.toContinuousLinearMap), ⟨⟨hδ, le_rfl⟩, h, id, by simp⟩⟩
  obtain ⟨⟨a, w⟩, hw, hmin⟩ := candidates_compact.exists_isMinOn hne continuous_fst.continuousOn
  obtain ⟨⟨ha, haδ⟩, hincl, hunit, hmove⟩ := hw
  change 0 ≤ a at ha
  change a ≤ δ at haδ
  change ‖w - v.toContinuousLinearMap‖ ≤ 2 * coordinateMove * (δ - a) at hmove
  have hfloor : a ≤ coordinateBound * ε := by
    by_contra! hlarge
    let b := coordinateStep * (a ^ 2 + ε)
    have hb : 0 ≤ b := by dsimp [b, coordinateStep]; positivity
    have haR := haδ.trans hd
    have hs : coordinateStep * a ≤ 1 / 4 := calc
      _ ≤ coordinateStep * coordinateRadius := mul_le_mul_of_nonneg_left haR (by
        unfold coordinateStep; positivity)
      _ ≤ _ := by norm_num [coordinateStep, coordinateRadius]
    have hhalf : b ≤ a / 2 := by
      have hlinear : coordinateStep * ε ≤ a / 4 := by
        norm_num [coordinateBound, coordinateStep] at hlarge ⊢
        linarith
      dsimp [b]
      nlinarith [mul_le_mul_of_nonneg_right hs ha]
    have hap : 0 < a := lt_of_le_of_lt (by unfold coordinateBound; positivity) hlarge
    obtain ⟨z, hz, hzu, hzw⟩ := coordinateImprove H hincl ha haR
    have hnear : ‖z.toContinuousLinearMap - w‖ ≤ coordinateMove * a :=
      ContinuousLinearMap.opNorm_le_bound _ (by unfold coordinateMove; positivity) hzw
    have hzmem : (b, z.toContinuousLinearMap) ∈ candidates δ m v e := by
      refine ⟨⟨hb, by dsimp; linarith⟩, hz, hzu ∘ hunit, ?_⟩
      change ‖z.toContinuousLinearMap - v.toContinuousLinearMap‖ ≤ _
      calc
        _ ≤ ‖z.toContinuousLinearMap - w‖ + ‖w - v.toContinuousLinearMap‖ :=
          norm_sub_le_norm_sub_add_norm_sub _ _ _
        _ ≤ coordinateMove * a + 2 * coordinateMove * (δ - a) := add_le_add hnear hmove
        _ ≤ _ := by change _ ≤ 2 * coordinateMove * (δ - b); unfold coordinateMove; linarith
    have hab : a ≤ b := hmin hzmem
    linarith
  refine ⟨w.toLinearMap, hincl.mono hfloor, hunit, fun x ↦ ?_⟩
  calc
    _ ≤ ‖w - v.toContinuousLinearMap‖ * ‖x‖ := (w - v.toContinuousLinearMap).le_opNorm x
    _ ≤ (2 * coordinateMove * (δ - a)) * ‖x‖ := by gcongr
    _ ≤ _ := by unfold coordinateMove; gcongr; exact sub_le_self _ ha

end AlmostIdempotent.N2
