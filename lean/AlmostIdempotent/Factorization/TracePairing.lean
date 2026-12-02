/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.StateRepair
import AlmostIdempotent.Factorization.TraceRepair.Symmetry
import AlmostIdempotent.Jordan.Models.ModelLaws
public import AlmostIdempotent.Factorization.JordanRequirements
public import AlmostIdempotent.Structure.JordanRequirements
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.TraceDual

/-!
# The weighted trace comparison for small blocks

## Implementation notes
Use the unnormalized ambient trace. The signed functional being repaired is a model trace state
composed with the signed decoder.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Trace comparison coefficient in (5). -/
def tracePairConst : ℝ := 300

/-- Trace commutator coefficient in (4). -/
def commutatorConst : ℝ := 24

/-- Real part of the unnormalized ambient trace in `t3-repair-sums` (4)–(6). -/
noncomputable def realTrace (a : Op E) := (LinearMap.trace ℂ E a.toLinearMap).re

/-- Hilbert–Schmidt norm used in `t3-repair-sums` (4). -/
noncomputable def hsNorm (a : Op E) := Real.sqrt (realTrace (star a * a))

/-- A trace state on a model, satisfied by the normalized real trace on a block. -/
structure TraceState (f : JBModel s →ₗ[ℝ] ℝ) : Prop where
  /-- The trace functional is nonnegative on squares. -/
  positive : ∀ a, 0 ≤ f (a * a)
  /-- Normalization at the global unit. -/
  unit : f 1 = 1
  /-- Associativity of the induced bilinear pairing. -/
  trace : ∀ a b c, f ((a * b) * c) = f (a * (b * c))

/-- The nonnegative spectral error and defect allow the budget to pay for the model error. -/
theorem Small.delta_le_budget (h : Small v η δ) : δ ≤ budget η δ := by
  have hp : 0 < 1 - 4 * η := by linarith [h.eta_lt]
  have hi := (one_le_inv₀ (Real.sqrt_pos.mpr hp)).mpr
    (Real.sqrt_le_one.mpr (by linarith [h.eta_nonneg]))
  unfold budget rho
  linarith [h.eta_nonneg]

/-- Every normalized functional positive on squares is contractive in the model norm. -/
theorem TraceState.abs_apply_le {f : JBModel s →ₗ[ℝ] ℝ} (hf : TraceState f) (x : JBModel s) :
    |f x| ≤ ‖x‖ := by
  let := UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)
  have pos (z : JBModel s) (hz : IsSquare z) : 0 ≤ f z := by
    obtain ⟨b, rfl⟩ := hz
    exact hf.positive b
  obtain ⟨hs, ha⟩ := (RealJordanAlgebra.norm_le_iff_square_bounds x (norm_nonneg x)).1 le_rfl
  have hu := pos _ hs
  have hl := pos _ ha
  simp only [map_sub, map_add, map_smul, smul_eq_mul, hf.unit, mul_one] at hu hl
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Selecting a density close to fT, `t3-repair-sums` ⟨1⟩4 ⟨2⟩1. -/
theorem densityRepair (h : Small v η δ) (p : Signed v) (f : JBModel s →ₗ[ℝ] ℝ)
    (hf : TraceState f) :
    ∃ d : Op E, 0 ≤ d ∧ realTrace d = 1 ∧
      Close (2 * budget η δ) (fun X : SA E ↦ realTrace (d * X.val)) (fun X ↦ f (p.T X)) := by
  have hb := signedBounds h p
  let g := f.comp p.T
  obtain ⟨σ, hu, hp, hc⟩ := stateRepair g (by simp [g, hb.2.1, hf.unit])
    (mul_nonneg (by norm_num) (h.delta_nonneg.trans h.delta_le_budget))
    (fun X ↦ (hf.abs_apply_le (p.T X)).trans (hb.2.2.2.2.2 X))
  obtain ⟨d, he⟩ := ContinuousLinearMap.selfAdjointTracePairing_surjective σ
  have hd (X : SA E) : realTrace (d.val * X.val) = σ X := DFunLike.congr_fun he X
  refine ⟨d.val, ContinuousLinearMap.nonneg_of_selfAdjointTracePairing_nonneg d
    (by simpa only [he] using hp), ?_, fun X ↦ ?_⟩
  · simpa only [selfAdjoint.val_one, mul_one, hu] using hd 1
  · change ‖realTrace (d.val * X.val) - g X‖ ≤ _
    rw [hd]
    exact hc X

/-- The trace of an adjoint product is the inner product of its two column families. -/
private theorem trace_star_mul_columns (A B : Op E)
    (b : OrthonormalBasis (Fin (Module.finrank ℂ E)) ℂ E) :
    LinearMap.trace ℂ E (star A * B).toLinearMap =
      inner ℂ (WithLp.toLp 2 (fun i ↦ A (b i))) (WithLp.toLp 2 (fun i ↦ B (b i))) := by
  rw [LinearMap.trace_eq_sum_inner _ b, PiLp.inner_apply]
  exact Finset.sum_congr rfl fun i _ ↦ A.adjoint_inner_right _ _

/-- At a model symmetry only the two endpoint states of positive weight are required. -/
private theorem symmetry_commutator (h : Small v η δ) (p : Signed v) (f : JBModel s →ₗ[ℝ] ℝ)
    (hf : TraceState f) (d : Op E) (hd : 0 ≤ d) (_hu : realTrace d = 1)
    (hc : Close (2 * budget η δ) (fun X : SA E ↦ realTrace (d * X.val)) (fun X ↦ f (p.T X)))
    (y : JBModel s) (hy : y * y = 1) (hy₁ : ‖y‖ ≤ 1) :
    hsNorm (CFC.sqrt d * (p.D y).val - (p.D y).val * CFC.sqrt d) ≤
      commutatorConst * Real.sqrt (budget η δ) := by
  let := UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)
  obtain ⟨_, hT1, hinv, _, hD, hT⟩ := signedBounds h p
  exact endpoint_commutator_le p.D p.T h.delta_nonneg h.delta_lt.le h.delta_le_budget hD hT hT1
    hinv f hf.positive hf.unit hf.trace d hd hc y hy hy₁

/-- Commutator estimate (4), `t3-repair-sums` ⟨1⟩5 ⟨2⟩1–2. -/
theorem traceCommutator (h : Small v η δ) (p : Signed v) (f : JBModel s →ₗ[ℝ] ℝ)
    (hf : TraceState f) (d : Op E) (hd : 0 ≤ d) (hu : realTrace d = 1)
    (hc : Close (2 * budget η δ) (fun X : SA E ↦ realTrace (d * X.val)) (fun X ↦ f (p.T X)))
    (y : JBModel s) :
    hsNorm (CFC.sqrt d * (p.D y).val - (p.D y).val * CFC.sqrt d) ≤
      commutatorConst * Real.sqrt (budget η δ) * ‖y‖ := by
  let := UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)
  let b := stdOrthonormalBasis ℂ E
  let S := CFC.sqrt d
  let F : JBModel s →ₗ[ℝ] PiLp 2 (fun _ : Fin (Module.finrank ℂ E) ↦ E) :=
    { toFun := fun x ↦ WithLp.toLp 2 (fun i ↦ (S * (p.D x).val - (p.D x).val * S) (b i))
      map_add' := fun x z ↦ by
        ext i
        simp [mul_add, add_mul]
        abel
      map_smul' := fun t x ↦ by
        ext i
        simp [Algebra.mul_smul_comm, Algebra.smul_mul_assoc, ← smul_sub] }
  have hn (x : JBModel s) : hsNorm (S * (p.D x).val - (p.D x).val * S) = ‖F x‖ := by
    rw [hsNorm, realTrace, trace_star_mul_columns _ _ b, norm_eq_sqrt_re_inner (𝕜 := ℂ)]
    rfl
  let k := commutatorConst * Real.sqrt (budget η δ)
  have hc' : convexHull ℝ {z : JBModel s | z * z = 1 ∧ ‖z‖ ≤ 1} ⊆ F ⁻¹' Metric.closedBall 0 k := by
    refine convexHull_min (fun z hz ↦ ?_) ((convex_closedBall _ _).linear_preimage F)
    change dist (F z) 0 ≤ k
    rw [dist_zero_right, ← hn]
    exact symmetry_commutator h p f hf d hd hu hc z hz.1 hz.2
  rw [hn]
  by_cases hy : y = 0
  · simp [hy]
  have h₀ : 0 < ‖y‖ := norm_pos_iff.mpr hy
  have hn' : ‖‖y‖⁻¹ • y‖ ≤ 1 := by simp [norm_smul, hy]
  have hb := hc' (N2.spectralSigns s _ hn')
  change dist (F (‖y‖⁻¹ • y)) 0 ≤ k at hb
  rw [dist_zero_right] at hb
  rw [map_smul, norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr h₀.le)] at hb
  exact (inv_mul_le_iff₀ h₀).mp hb |>.trans_eq (mul_comm _ _)

/-- Hilbert–Schmidt Cauchy–Schwarz with the unnormalized real trace. -/
private theorem trace_cauchy_schwarz (A B : Op E) :
    |realTrace (star A * B)| ≤ hsNorm A * hsNorm B := by
  let b := stdOrthonormalBasis ℂ E
  let col (T : Op E) := WithLp.toLp 2 (fun i ↦ T (b i))
  have hn (T : Op E) : hsNorm T = ‖col T‖ := by
    rw [hsNorm, realTrace, trace_star_mul_columns _ _ b, norm_eq_sqrt_re_inner (𝕜 := ℂ)]
    rfl
  rw [realTrace, trace_star_mul_columns _ _ b, hn, hn]
  exact (Complex.abs_re_le_norm _).trans (norm_inner_le_norm (𝕜 := ℂ) (col A) (col B))

omit [FiniteDimensional ℂ E] in
/-- Cyclically permuting two factors preserves the real trace. -/
private theorem trace_swap (A B : Op E) : realTrace (A * B) = realTrace (B * A) :=
  congrArg Complex.re (LinearMap.trace_mul_comm ℂ A.toLinearMap B.toLinearMap)

/-- Left multiplication bounds the Hilbert–Schmidt norm column by column. -/
private theorem hsNorm_mul_le (A B : Op E) : hsNorm (A * B) ≤ ‖A‖ * hsNorm B := by
  let b := stdOrthonormalBasis ℂ E
  have hn (T : Op E) : hsNorm T = Real.sqrt (∑ i, ‖T (b i)‖ ^ 2) := by
    rw [hsNorm, realTrace, trace_star_mul_columns _ _ b, ← RCLike.re_eq_complex_re,
      ← norm_eq_sqrt_re_inner (𝕜 := ℂ), PiLp.norm_eq_of_L2]
  rw [hn, hn, ← Real.sqrt_sq (norm_nonneg A), ← Real.sqrt_mul (sq_nonneg _), Finset.mul_sum]
  apply Real.sqrt_le_sqrt (Finset.sum_le_sum fun i _ ↦ ?_)
  rw [← mul_pow]
  exact pow_le_pow_left₀ (norm_nonneg _) (A.le_opNorm _) 2

/-- A trace-one positive density gives a contractive bilinear sandwich pairing. -/
theorem abs_trace_sandwich_le {d : Op E} (hd : 0 ≤ d) (hu : realTrace d = 1) (a b : SA E) :
    |realTrace (CFC.sqrt d * a.val * CFC.sqrt d * b.val)| ≤ ‖a‖ * ‖b‖ := by
  let S := CFC.sqrt d
  have hs : star S = S := (CFC.sqrt_nonneg d).isSelfAdjoint.star_eq
  have hn : hsNorm S = 1 := by rw [hsNorm, hs, CFC.sqrt_mul_sqrt_self d hd, hu, Real.sqrt_one]
  have hstar (A : Op E) : hsNorm (star A) = hsNorm A := by
    simp only [hsNorm, star_star, trace_swap A (star A)]
  have he : star (a.val * S) * star (b.val * S) = S * a.val * S * b.val := by
    simp only [star_mul, hs, a.property.star_eq, b.property.star_eq, mul_assoc]
  rw [← he]
  refine (trace_cauchy_schwarz _ _).trans ?_
  rw [hstar]
  change _ ≤ ‖a.val‖ * ‖b.val‖
  simpa only [hn, mul_one] using mul_le_mul (hsNorm_mul_le a.val S) (hsNorm_mul_le b.val S)
    (Real.sqrt_nonneg _) (mul_nonneg (norm_nonneg _) (Real.sqrt_nonneg _))

/-- The sandwich pairing is nonnegative when both inputs are positive. -/
theorem trace_sandwich_nonneg {d : Op E} (a b : SA E) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    0 ≤ realTrace (CFC.sqrt d * a.val * CFC.sqrt d * b.val) := by
  let V := CFC.sqrt d * a.val * CFC.sqrt d
  let U := CFC.sqrt b.val
  have hV : 0 ≤ V := conjugate_nonneg_of_nonneg ha (CFC.sqrt_nonneg d)
  have hU : 0 ≤ U * V * U := conjugate_nonneg_of_nonneg hV (CFC.sqrt_nonneg _)
  have hTr := (ContinuousLinearMap.nonneg_iff_isPositive.mp hU).toLinearMap.trace_nonneg
  have hc : realTrace (U * V * U) = realTrace (V * b.val) := by
    rw [mul_assoc, trace_swap, mul_assoc, CFC.sqrt_mul_sqrt_self b.val hb]
  rw [← hc]
  exact Complex.re_le_re hTr

/-- Cyclicity identifies the polarization error with one half of a commutator pairing. -/
private theorem sandwich_sub_trace (d : Op E) (hd : 0 ≤ d) (a y : SA E) :
    |realTrace (CFC.sqrt d * a.val * CFC.sqrt d * y.val) -
      realTrace (d * (jordanMul a y).val)| ≤
      hsNorm (CFC.sqrt d * a.val - a.val * CFC.sqrt d) *
      hsNorm (CFC.sqrt d * y.val - y.val * CFC.sqrt d) / 2 := by
  let S := CFC.sqrt d
  let A := a.val
  let Y := y.val
  let tr := ContinuousLinearMap.reTraceLinear (E := E)
  have htr (X : Op E) : realTrace X = tr X := rfl
  have ss : S * S = d := CFC.sqrt_mul_sqrt_self d hd
  have rot (u v w z : Op E) : tr (u * (v * (w * z))) = tr (v * (w * (z * u))) := by
    simpa only [mul_assoc, htr] using trace_swap u (v * (w * z))
  have eqn : tr (star (S * A - A * S) * (S * Y - Y * S)) =
      2 * (tr (d * (jordanMul a y).val) - tr (S * A * S * Y)) := by
    have hs : star S = S := (CFC.sqrt_nonneg d).isSelfAdjoint.star_eq
    simp only [star_sub, star_mul, a.property.star_eq, hs, A, coe_jordanMul, Algebra.mul_smul_comm,
      mul_add, sub_mul, mul_sub, map_sub, map_smul, map_add, smul_eq_mul, ← ss, mul_assoc]
    dsimp only [Y]
    linarith only [rot a.val S S y.val, rot S S a.val y.val, rot S a.val S y.val]
  have hb := trace_cauchy_schwarz (S * A - A * S) (S * Y - Y * S)
  rw [htr] at hb
  rw [eqn, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2), abs_sub_comm] at hb
  simp only [htr]
  dsimp only [S, A, Y] at hb
  linarith only [hb]

/-- The ambient Jordan product is submultiplicative in operator norm. -/
private theorem jordan_norm_le (a b : SA E) : ‖jordanMul a b‖ ≤ ‖a‖ * ‖b‖ := by
  change ‖(jordanMul a b).val‖ ≤ _
  rw [coe_jordanMul, norm_smul]
  norm_num only [Real.norm_eq_abs, abs_inv, abs_two]
  change _ ≤ ‖a.val‖ * ‖b.val‖
  linarith only [norm_add_le (a.val * b.val) (b.val * a.val), norm_mul_le a.val b.val,
    norm_mul_le b.val a.val, mul_comm ‖b.val‖ ‖a.val‖]

/-- Polarized trace estimate (5), `t3-repair-sums` ⟨1⟩5 ⟨2⟩3. -/
theorem tracePair (h : Small v η δ) (p : Signed v) (f : JBModel s →ₗ[ℝ] ℝ)
    (hf : TraceState f) (d : Op E) (hd : 0 ≤ d) (hu : realTrace d = 1)
    (hc : Close (2 * budget η δ) (fun X : SA E ↦ realTrace (d * X.val)) (fun X ↦ f (p.T X)))
    (a y : JBModel s) :
    |realTrace (CFC.sqrt d * (p.D a).val * CFC.sqrt d * (p.D y).val) - f (a * y)| ≤
      tracePairConst * budget η δ * ‖a‖ * ‖y‖ := by
  let := UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)
  let z := jordanMul (p.D a) (p.D y)
  let t := budget η δ
  have ht : 0 ≤ t := h.delta_nonneg.trans h.delta_le_budget
  have hδ : δ ≤ 1 / 2 := h.delta_le_budget.trans (h.small.trans (by
    norm_num [normalizeThreshold, sandwichConst]))
  have hdiv : δ / (1 - δ) ≤ 2 * t := by
    apply (div_le_iff₀ (by linarith [h.delta_lt])).mpr
    nlinarith [h.delta_le_budget, mul_nonneg ht (sub_nonneg.mpr hδ)]
  have hD (x : JBModel s) : ‖p.D x‖ ≤ 2 * ‖x‖ := (signedBounds h p).2.2.2.2.1 x |>.trans
    (mul_le_mul_of_nonneg_right (by linarith [h.delta_lt]) (norm_nonneg x))
  have hz : ‖z‖ ≤ (2 * ‖a‖) * (2 * ‖y‖) :=
    (jordan_norm_le _ _).trans (mul_le_mul (hD _) (hD _) (norm_nonneg _) (by positivity))
  have h₁ := sandwich_sub_trace d hd (p.D a) (p.D y)
  have h₂ := hc z
  have h₃ := hf.abs_apply_le (p.T z - a * y)
  rw [f.map_sub] at h₃
  have hc' (x : JBModel s) := traceCommutator h p f hf d hd hu hc x
  have hcomm := mul_le_mul (hc' a) (hc' y) (Real.sqrt_nonneg _)
    (show 0 ≤ commutatorConst * Real.sqrt t * ‖a‖ by unfold commutatorConst; positivity)
  have hsqrt := Real.sq_sqrt ht
  change |realTrace _ - realTrace (d * z.val)| ≤ _ at h₁
  change |realTrace (d * z.val) - f (p.T z)| ≤ 2 * t * ‖z‖ at h₂
  have hprod := (signedProduct h p a y).trans
    (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hdiv (norm_nonneg a)) (norm_nonneg y))
  have e₁ := abs_sub_le (realTrace (CFC.sqrt d * (p.D a).val * CFC.sqrt d * (p.D y).val))
    (realTrace (d * z.val)) (f (p.T z))
  have e₂ := abs_sub_le (realTrace (CFC.sqrt d * (p.D a).val * CFC.sqrt d * (p.D y).val))
    (f (p.T z)) (f (a * y))
  change _ ≤ tracePairConst * t * ‖a‖ * ‖y‖
  change _ ≤ (commutatorConst * Real.sqrt t * ‖a‖) * (commutatorConst * Real.sqrt t * ‖y‖) at hcomm
  unfold commutatorConst at hcomm
  unfold tracePairConst
  nlinarith only [h₁, h₂, h₃.trans hprod, hcomm, e₁, e₂,
    mul_le_mul_of_nonneg_left hz ht, congrArg (fun r ↦ r * ‖a‖ * ‖y‖) hsqrt,
    mul_nonneg (mul_nonneg ht (norm_nonneg a)) (norm_nonneg y)]

end AlmostIdempotent.Factorization
