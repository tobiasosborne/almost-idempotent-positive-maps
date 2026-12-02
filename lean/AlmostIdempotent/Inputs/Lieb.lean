/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import AlmostIdempotent.ForMathlib.Analysis.CStarAlgebra.PositiveBlock
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.HilbertSchmidt
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.TraceDual
public import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Basic

/-!
# Convexity of Wigner–Yanase skew information

## Implementation notes

Use the homogeneous two-summand form of convexity, without normalizing the densities.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

/-- The Hilbert–Schmidt operator sending `x` to `√a * x * √a` is superadditive in `a`. -/
private theorem sqrt_actions_add_le {ι : Type*} [Fintype ι] (e : OrthonormalBasis ι ℂ E)
    (a b : B) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    let L := fun r : B ↦ e.leftMul (CFC.sqrt r)
    let R := fun r : B ↦ e.rightMul (CFC.sqrt r)
    L a * R a + L b * R b ≤ L (a + b) * R (a + b) := by
  let L := fun r : B ↦ e.leftMul (CFC.sqrt r)
  let R := fun r : B ↦ e.rightMul (CFC.sqrt r)
  have hl (r : B) : 0 ≤ L r := e.leftMul_nonneg (CFC.sqrt_nonneg r)
  have hr (r : B) : 0 ≤ R r := e.rightMul_nonneg (CFC.sqrt_nonneg r)
  have hc (r : B) : Commute (L r) (R r) := e.commute_leftMul_rightMul _ _
  apply CStarAlgebra.le_mul_of_block (hl _) (hr _)
    (add_nonneg ((hc a).mul_nonneg (hl a) (hr a)) ((hc b).mul_nonneg (hl b) (hr b))) (hc _)
  intro x y
  have gram (r : B) := CStarAlgebra.gram_block_le (hl r).isSelfAdjoint (hr r).isSelfAdjoint
    (hc r) x y
  have hll (r : B) (h : 0 ≤ r) : L r * L r = e.leftMul r := by
    rw [← e.leftMul_mul, CFC.sqrt_mul_sqrt_self _ h]
  have hrr (r : B) (h : 0 ≤ r) : R r * R r = e.rightMul r := by
    rw [← e.rightMul_mul, CFC.sqrt_mul_sqrt_self _ h]
  change _ ≤ star x * (L (a + b) * L (a + b)) * x + star y * (R (a + b) * R (a + b)) * y
  have H := add_le_add (gram a) (gram b)
  rw [hll a ha, hll b hb, hrr a ha, hrr b hb] at H
  rw [hll _ (add_nonneg ha hb), hrr _ (add_nonneg ha hb), e.leftMul_add, e.rightMul_add]
  convert H using 1 <;> simp only [mul_add, add_mul] <;> abel

local notation "tr" => ContinuousLinearMap.reTraceLinear (E := E)

/-- The squared commutator is twice the difference between the linear moment and the
quadratic form of the Hilbert–Schmidt square-root action. -/
private theorem skew_trace_eq (r k : B) (hr : 0 ≤ r) (hk : IsSelfAdjoint k) :
    let s := CFC.sqrt r
    tr (star (s * k - k * s) * (s * k - k * s)) =
      2 * tr (k * r * k) - 2 * tr (k * (s * (k * s))) := by
  let s := CFC.sqrt r
  have rotate (x y : B) : tr (x * y) = tr (y * x) :=
    congrArg Complex.re (LinearMap.trace_mul_comm ℂ x.toLinearMap y.toLinearMap)
  have hs : star s = s := (CFC.sqrt_nonneg r).isSelfAdjoint.star_eq
  have hss : s * s = r := CFC.sqrt_mul_sqrt_self _ hr
  have h₁ : k * s * (s * k) = k * r * k := by rw [← hss]; simp only [mul_assoc]
  have h₂ : tr (s * k * (k * s)) = tr (k * r * k) := by rw [rotate (s * k), h₁]
  have h₃ : tr (s * k * (s * k)) = tr (k * (s * (k * s))) := by
    rw [mul_assoc s k, rotate s, mul_assoc, mul_assoc]
  change tr (star (s * k - k * s) * (s * k - k * s)) = _
  simp only [star_sub, star_mul, hs, hk.star_eq, sub_mul, mul_sub, map_sub, h₁, h₂, h₃]
  simp only [mul_assoc]
  ring

/-- Lieb, *Convex trace functions and the Wigner–Yanase–Dyson conjecture* (1973),
Theorem 1 with exponents one half, in its skew-information formulation. -/
theorem lieb_skewInformation_add (a b k : E →L[ℂ] E) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hk : IsSelfAdjoint k) :
    let comm := fun r : E →L[ℂ] E ↦ CFC.sqrt r * k - k * CFC.sqrt r
    let q := fun x : E →L[ℂ] E ↦ ContinuousLinearMap.reTraceLinear (star x * x)
    q (comm (a + b)) ≤ q (comm a) + q (comm b) := by
  let e := stdOrthonormalBasis ℂ E
  let T (r : B) := e.leftMul (CFC.sqrt r) * e.rightMul (CFC.sqrt r)
  have hT : T a + T b ≤ T (a + b) := sqrt_actions_add_le e a b ha hb
  have heval (r : B) : T r (e.columns k) = e.columns (CFC.sqrt r * (k * CFC.sqrt r)) := by
    change e.leftMul (CFC.sqrt r) (e.rightMul (CFC.sqrt r) (e.columns k)) = _
    simp
  have H := (ContinuousLinearMap.le_def.mp hT).re_inner_nonneg_right (e.columns k)
  simp only [sub_apply, add_apply, heval,
    inner_sub_right, inner_add_right, e.inner_columns, hk.star_eq,
    map_sub, map_add] at H
  change 0 ≤ tr (k * (CFC.sqrt (a + b) * (k * CFC.sqrt (a + b)))) -
    (tr (k * (CFC.sqrt a * (k * CFC.sqrt a))) + tr (k * (CFC.sqrt b * (k * CFC.sqrt b)))) at H
  dsimp only
  rw [skew_trace_eq _ _ (add_nonneg ha hb) hk, skew_trace_eq _ _ ha hk, skew_trace_eq _ _ hb hk,
    mul_add, add_mul, map_add]
  linarith

end AlmostIdempotent.Inputs
