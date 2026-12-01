/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.Atom
import Mathlib.Tactic.Module

/-!
# Endpoint projections of a pair corner

Comparison on a fixed vector suffices for the upper rank bound. To prove
nonvanishing, apply the complementary spectral projections to the atom itself.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- At the projected atom the corner multiplier is close to ambient multiplication
at the original atom, measured after inclusion of the corner in the ambient space. -/
theorem atomMultiplierComparison (S : Finset (Fin r)) {i : Fin r} (hi : i ∈ S) (y : d.B S) :
    let p := (d.Q S).rangeRestrict (d.p {i})
    ‖(d.diamond S p y : A) - m (d.p {i}) y‖ ≤ 4 * grid h * ‖y‖ := by
  let p := (d.Q S).rangeRestrict (d.p {i})
  obtain ⟨_, _, hmove, _, hp⟩ := projectedAtom d S hi
  obtain ⟨ht, hh, _, hv, hsmall⟩ := atomScales d
  have eqG : grid h = 10 ^ 50 * t h := rfl
  norm_num [peirceRadius] at hsmall
  have h₀ := (abs_nonneg _).trans (cornerAlgebra d S ⟨i, hi⟩).1.norm_unit
  have H := (cornerAlgebra d S ⟨i, hi⟩).2.2 p y
  have hA := d.algebra.norm_mul_le ((p : A) - d.p {i}) y
  rw [map_sub, LinearMap.sub_apply] at hA
  have h₁ : cornerD * h * ‖p‖ ≤ 2 * grid h := calc
    _ ≤ t h * 2 := by gcongr
    _ ≤ _ := by linarith
  have h₂ : (1 + h) * ‖(p : A) - d.p {i}‖ ≤ 2 * grid h := by
    gcongr; linarith
  change ‖(d.diamond S p y : A) - m (d.p {i}) y‖ ≤ _
  calc
    _ ≤ _ := norm_sub_le_norm_sub_add_norm_sub _ (m p y) _
    _ ≤ 2 * grid h * ‖y‖ + 2 * grid h * ‖y‖ := add_le_add
      (H.trans (mul_le_mul_of_nonneg_right h₁ (norm_nonneg y)))
      (hA.trans (mul_le_mul_of_nonneg_right h₂ (norm_nonneg y)))
    _ = _ := by ring

/-- The projected atom satisfies the rank-two recognition hypotheses on its residual. -/
theorem projectedAtomPeirce (S : Finset (Fin r)) {i : Fin r} (hi : i ∈ S) :
    let p := (d.Q S).rangeRestrict (d.p {i})
    PeirceInput (d.diamond S) (d.unit S) p (cornerD * h) (30 * grid h) := by
  let x := d.p {i}
  let p := (d.Q S).rangeRestrict x
  obtain ⟨_, hx, hmove, _, hp⟩ := projectedAtom d S hi
  obtain ⟨ht, hh, hr, hv, hsmall⟩ := atomScales d
  have eqG : grid h = 10 ^ 50 * t h := rfl
  have hs : cornerD * h + 30 * grid h ≤ peirceRadius := by linarith
  have ha := cornerAlgebra d S ⟨i, hi⟩
  refine ⟨ha.1, ha.2.1, hp, ?_, hs⟩
  have hh' : h ≤ 1 := by norm_num [peirceRadius] at hsmall; linarith
  have hG₀ : 0 ≤ grid h := by rw [eqG]; positivity
  have h₁ := (atomMultiplierComparison d S hi p).trans
    (mul_le_mul_of_nonneg_left hp (mul_nonneg (by norm_num) hG₀))
  have h₂ : ‖m x p - m x x‖ ≤ 4 * grid h := by
    rw [← map_sub]
    calc
      _ ≤ (1 + h) * ‖x‖ * ‖(p : A) - x‖ := d.algebra.norm_mul_le ..
      _ ≤ 2 * 2 * grid h := by gcongr; linarith
      _ = _ := by ring
  have h₃ := nestedAtom_product d {i} (Finset.mem_singleton_self i)
  change ‖(d.diamond S p p : A) - p‖ ≤ _
  rw [norm_sub_rev] at hmove
  linarith only [h₁, h₂, h₃, hmove, ht, eqG, hr,
    norm_sub_le_norm_sub_add_norm_sub (d.diamond S p p : A) (m x p) p,
    norm_sub_le_norm_sub_add_norm_sub (m x p) (m x x) p,
    norm_sub_le_norm_sub_add_norm_sub (m x x) x p]

-- Comparing the range subtypes unfolds the nested corner and one-cluster endomorphisms.
set_option maxRecDepth 4096 in
/-- On the one-cluster, the singleton projection is within a strict contraction of the
identity. Consequently that projection injects the cluster into the scalar singleton. -/
theorem atomOneCluster_rank_le (S : Finset (Fin r)) {i : Fin r} (hi : i ∈ S)
    (hd : Module.finrank ℝ (d.B {i}) = 1) :
    let p := (d.Q S).rangeRestrict (d.p {i})
    Module.finrank ℝ (oneCluster (d.diamond S p)).range ≤ 1 := by
  intro p
  let T : Module.End ℝ (d.B S) := d.diamond S p
  let P : Module.End ℝ (d.B S) := oneCluster T
  change Module.finrank ℝ P.range ≤ 1
  have H := peirceResolution (projectedAtomPeirce d S hi)
  have project : P * P = P := by
    have H' := ((H.2 2).2.1 2)
    change P * P = if (2 : Fin 3) = 2 then P else 0 at H'
    simpa using H'
  have loc (z : d.B S) : ‖T (P z) - P z‖ ≤ clusterResidual *
      (cornerD * h + 30 * grid h) * ‖z‖ := by
    have H' := ((H.2 2).2.2 z).2
    change ‖T (P z) - ((2 : ℝ) / 2) • P z‖ ≤ _ at H'
    rwa [div_self (by norm_num : (2 : ℝ) ≠ 0), one_smul] at H'
  let f := (d.Q {i}).rangeRestrict.comp ((d.B S).subtype.comp P.range.subtype)
  refine (LinearMap.finrank_le_finrank_of_injective (f := f) ?_).trans hd.le
  apply (injective_iff_map_eq_zero _).mpr
  intro z hz
  have fix : P (z : d.B S) = z := by
    obtain ⟨y, hy⟩ := z.property
    rw [← hy]
    exact LinearMap.congr_fun project y
  have hq : d.Q {i} (z : d.B S) = 0 := congrArg Subtype.val hz
  have hh := atomScales d
  have eqG : grid h = 10 ^ 50 * t h := rfl
  obtain ⟨hn, hh', _, hv, hs⟩ := hh
  norm_num [peirceRadius] at hs
  have hz' := loc z
  rw [fix] at hz'
  have ha := atomMultiplierComparison d S hi z
  change ‖(T z : A) - m (d.p {i}) (z : d.B S)‖ ≤ 4 * grid h * ‖z‖ at ha
  rw [norm_sub_rev] at ha
  have hnear := norm_sub_le_norm_sub_add_norm_sub (m (d.p {i}) (z : d.B S))
    (T z : A) ((z : d.B S) : A)
  have hp := cornerProjection_near_fixed d {i} (z : d.B S) (projectedAtom d S hi).2.1 (by linarith)
  rw [hq, zero_sub, norm_neg] at hp
  have hv' : cornerD * h + 30 * grid h ≤ 31 * grid h := by linarith
  have bd : projectionComparison * t h + 9 * (4 * grid h +
      clusterResidual * (cornerD * h + 30 * grid h)) < 1 := by
    unfold projectionComparison clusterResidual
    linarith
  apply norm_eq_zero.mp
  by_contra hnz
  have positive := lt_of_le_of_ne (norm_nonneg z) (Ne.symm hnz)
  have contra := mul_lt_mul_of_pos_right bd positive
  change ‖(T z : A) - ((z : d.B S) : A)‖ ≤ clusterResidual *
    (cornerD * h + 30 * grid h) * ‖z‖ at hz'
  change ‖z‖ ≤ projectionComparison * t h * ‖z‖ +
    9 * ‖m (d.p {i}) (z : d.B S) - ((z : d.B S) : A)‖ at hp
  nlinarith only [hz', hp, ha, hnear, contra]

-- The positive dimension is evaluated on the range of an operator on a corner subtype.
set_option maxRecDepth 4096 in
/-- The one-cluster is nonzero: the zero and middle projections carry only small parts
of the approximate idempotent. -/
theorem atomOneCluster_rank_pos (S : Finset (Fin r)) {i : Fin r} (hi : i ∈ S) :
    let p := (d.Q S).rangeRestrict (d.p {i})
    0 < Module.finrank ℝ (oneCluster (d.diamond S p)).range := by
  intro p
  let T : Module.End ℝ (d.B S) := d.diamond S p
  let P : Fin 3 → Module.End ℝ (d.B S) := ![zeroCluster T, halfCluster T, oneCluster T]
  have H := projectedAtomPeirce d S hi
  have res := peirceResolution H
  have comm (l : Fin 3) : P l (T p) = T (P l p) := LinearMap.congr_fun (res.2 l).1.eq p
  have sum : P 0 p + P 1 p + P 2 p = p := by
    have Hsum : ∑ l, P l = 1 := res.1
    rw [Fin.sum_univ_three] at Hsum
    exact LinearMap.congr_fun Hsum p
  have hp := (projectedAtom d S hi).2.2.2
  have nearest (l : Fin 3) :
      ‖P l p - (l.val / 2 : ℝ) • P l p‖ ≤ projectionBound * (30 * grid h) +
        clusterResidual * (cornerD * h + 30 * grid h) * 2 := by
    have e₁ := ((res.2 l).2.2 (p - T p)).1
    change ‖P l (p - T p)‖ ≤ _ at e₁
    rw [map_sub, comm, norm_sub_rev p] at e₁
    have e₂ := ((res.2 l).2.2 p).2
    exact (norm_sub_le_norm_sub_add_norm_sub _ (T (P l p)) _).trans (add_le_add
      (e₁.trans (mul_le_mul_of_nonneg_left H.residual (by norm_num [projectionBound])))
      (e₂.trans (mul_le_mul_of_nonneg_left hp.2 (by
        have := (abs_nonneg _).trans H.algebra.norm_unit
        have := (norm_nonneg _).trans H.residual
        unfold clusterResidual
        positivity))))
  change 0 < Module.finrank ℝ (P 2).range
  refine Module.finrank_pos_iff_exists_ne_zero.mpr ⟨(P 2).rangeRestrict p, ?_⟩
  intro hz
  have h₂ : P 2 p = 0 := congrArg Subtype.val hz
  rw [h₂, add_zero] at sum
  have h₀ := nearest 0
  have h₁ := nearest 1
  simp only [Fin.val_zero, Nat.cast_zero, zero_div, zero_smul, sub_zero] at h₀
  simp only [Fin.val_one, Nat.cast_one, one_div] at h₁
  have eq : P 1 p - (2 : ℝ)⁻¹ • P 1 p = (2 : ℝ)⁻¹ • P 1 p := by module
  rw [eq, norm_smul] at h₁
  norm_num at h₁
  have bound := norm_add_le (P 0 p) (P 1 p)
  rw [sum] at bound
  obtain ⟨ht, _, _, hv, hs⟩ := atomScales d
  have eqG : grid h = 10 ^ 50 * t h := rfl
  norm_num [peirceRadius] at hs
  unfold projectionBound clusterResidual at h₀ h₁
  have hpn : 1 / 2 ≤ ‖p‖ := hp.1
  change 1 / 2 * ‖P 1 p‖ ≤ _ at h₁
  linarith only [h₀, h₁, bound, hv, eqG, hs, ht, hpn]

end AlmostIdempotent.N2
