/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Order
public import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Order

/-!
# A bound on the off-diagonal entry of a positive block

## Implementation notes

The block is tested on columns with entries in the algebra. Normalizing the first
diagonal entry reduces the bound to monotonicity of the square root.
-/

@[expose] public section

namespace CStarAlgebra

variable {A : Type*} [CStarAlgebra A] [PartialOrder A] [StarOrderedRing A]

/-- The positive off-diagonal entry is bounded by the geometric mean of commuting
diagonal entries, when the first square root is invertible. -/
theorem le_mul_of_block_of_unit (p : Aˣ) {q s : A} (hp : 0 ≤ (p : A)) (hq : 0 ≤ q)
    (hs : 0 ≤ s) (hc : Commute (p : A) q)
    (h : ∀ x y : A, star x * s * y + star y * s * x ≤
      star x * ((p : A) * p) * x + star y * (q * q) * y) : s ≤ p * q := by
  let u : A := ↑p⁻¹
  let z := u * s * u
  have hu : 0 ≤ u := CFC.inv_nonneg_of_nonneg p hp
  have hz : 0 ≤ z := conjugate_nonneg_of_nonneg hs hu
  have huc : Commute u q := hc.units_inv_left
  have huz : 0 ≤ u * q := huc.mul_nonneg hu hq
  have hpu (v : A) : (p : A) * (u * v) = v := p.mul_inv_cancel_left v
  have hup (v : A) : u * ((p : A) * v) = v := p.inv_mul_cancel_left v
  have hzz : z * z ≤ (u * q) * (u * q) := by
    have H := h (u * z) u
    rw [star_mul, hz.isSelfAdjoint.star_eq, hu.isSelfAdjoint.star_eq] at H
    have hl : z * u * s * u = z * z := by simp only [z, mul_assoc]
    have hr : u * s * (u * z) = z * z := by simp only [z, mul_assoc]
    have hd : z * u * ((p : A) * p) * (u * z) = z * z := by simp [mul_assoc, hpu, hup]
    have he : u * (q * q) * u = (u * q) * (u * q) := by
      simp only [mul_assoc]
      rw [huc.eq]
    rwa [hl, hr, hd, he, add_le_add_iff_left] at H
  have H := CFC.sqrt_le_sqrt _ _ hzz
  rw [CFC.sqrt_mul_self _ hz, CFC.sqrt_mul_self _ huz] at H
  have H' := conjugate_le_conjugate_of_nonneg H hp
  have hl : (p : A) * z * p = s := by simp [z, mul_assoc, hpu, u]
  have hr : (p : A) * (u * q) * p = p * q := by rw [hpu, hc.eq]
  rwa [hl, hr] at H'

/-- Commuting self-adjoint entries give a positive Gram block with diagonal
entries `p * p` and `q * q`. -/
theorem gram_block_le {p q : A} (hp : IsSelfAdjoint p) (hq : IsSelfAdjoint q)
    (hc : Commute p q) (x y : A) :
    star x * (p * q) * y + star y * (p * q) * x ≤
      star x * (p * p) * x + star y * (q * q) * y := by
  apply sub_nonneg.mp
  convert star_mul_self_nonneg (p * x - q * y) using 1
  rw [star_sub, star_mul, star_mul, hp.star_eq, hq.star_eq]
  have hswap : q * (p * x) = p * (q * x) := hc.symm.left_comm x
  noncomm_ring [hswap]

open Filter Topology

/-- A positive block with commuting diagonal entries has off-diagonal entry bounded by
the product of their positive square roots. The diagonal entries may be singular. -/
theorem le_mul_of_block {p q s : A} (hp : 0 ≤ p) (hq : 0 ≤ q) (hs : 0 ≤ s)
    (hc : Commute p q) (h : ∀ x y : A, star x * s * y + star y * s * x ≤
      star x * (p * p) * x + star y * (q * q) * y) : s ≤ p * q := by
  have hlim : Tendsto (fun t : ℝ ↦ (p + t • (1 : A)) * q) (𝓝[>] 0) (𝓝 (p * q)) := by
    have H : Continuous (fun t : ℝ ↦ (p + t • (1 : A)) * q) := by fun_prop
    simpa using H.continuousWithinAt (x := 0) (s := Set.Ioi 0) |>.tendsto
  apply ge_of_tendsto hlim
  filter_upwards [self_mem_nhdsWithin] with t (ht : 0 < t)
  let d := t • (1 : A)
  have hd : IsStrictlyPositive d := IsStrictlyPositive.smul ht isStrictlyPositive_one
  have hu := IsStrictlyPositive.nonneg_add hp hd
  have hpd : Commute p d := (Commute.one_right p).smul_right t
  have hsq : p * p ≤ (p + d) * (p + d) := by
    rw [add_mul, mul_add, mul_add]
    exact (le_add_of_nonneg_right (hpd.mul_nonneg hp hd.nonneg)).trans
      (le_add_of_nonneg_right (add_nonneg (hpd.symm.mul_nonneg hd.nonneg hp)
        ((Commute.refl d).mul_nonneg hd.nonneg hd.nonneg)))
  apply le_mul_of_block_of_unit hu.isUnit.unit hu.nonneg hq hs
    (hc.add_left ((Commute.one_left q).smul_left t))
  exact fun x y ↦ (h x y).trans
    (add_le_add_left (star_left_conjugate_le_conjugate hsq x) _)

end CStarAlgebra
