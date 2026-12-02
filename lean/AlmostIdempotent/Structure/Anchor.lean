/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks
public import AlmostIdempotent.Structure.Anchor.Estimates
public import AlmostIdempotent.Structure.Anchor.SpectralCut

/-!
# Rank-one anchor cut (t2-effective 5.3)

The small residual and image estimate allow a proof to use any orthonormal basis adapted to the cut.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

open scoped Quaternion

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Rank-one anchor assertion for a fixed concrete classical coefficient algebra
(t2-effective 5.3). The input is the particular reset map, before any basis change. -/
def AnchorTest (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    [∀ n, HermMat.StandardCase K n] : Prop :=
  ∀ (S : Finset (Fin r)) (i : Fin r), i ∈ S → 3 ≤ S.card →
    ∀ α : HermMat K S.card ≃ₗ[ℝ] d.B S, IsApproxIncl (t h) (· * ·) 1
      (fun x y ↦ d.diamond S x y) (d.unit S) α.toLinearMap →
    ∃ c : HermMat K S.card, RankOne c ∧
      ‖c - α.symm ((d.Q S).rangeRestrict (d.p {i}))‖ ≤ cutMove * grid h ∧
      ‖(α c : A) - d.p {i}‖ ≤ anchorMove * grid h

section Classical

-- Use the inherited norm, as in the signatures of the linear isometries and inclusion bounds.
attribute [local instance 2000] NormedAddCommGroup.toNorm

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable [∀ n, HermMat.StandardCase K n] [Nontrivial K]

omit [∀ n, HermMat.StandardCase K n] [Nontrivial K] in
/-- The cut acts linearly in its right argument. -/
private theorem mul_sub_smul (c x : HermMat K r) (u : ℝ) :
    c * (x - u • c) = c * x - u • (c * c) := by
  apply HermMat.ext
  simp only [HermMat.mul_val, HermMat.smul_val, HermMat.sub_val, mul_sub, sub_mul, mul_smul_comm,
    smul_mul_assoc]
  module

/-- Transport the approximate idempotent into the old source and round its spectrum. -/
private theorem anchorCut (spec : HermitianSpectralTheorem K)
    (S : Finset (Fin r)) (i : Fin r) (hi : i ∈ S)
    (α : HermMat K S.card ≃ₗ[ℝ] d.B S)
    (ha : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond S x y) (d.unit S) α.toLinearMap) :
    let a := α.symm ((d.Q S).rangeRestrict (d.p {i}))
    ∃ c, c * c = c ∧ ‖c - a‖ ≤ cutMove * grid h ∧
      ‖(α c : A) - d.p {i}‖ ≤ 41 * grid h ∧ ‖c‖ ≤ 4 := by
  let p := d.p {i}
  let b := (d.Q S).rangeRestrict p
  let a := α.symm b
  change ∃ c, c * c = c ∧ ‖c - a‖ ≤ _ ∧ ‖(α c : A) - p‖ ≤ _ ∧ ‖c‖ ≤ 4
  have H := anchorBounds d
  have hs₀ := H.nonneg
  have hα : α a = b := α.apply_symm_apply _
  have hp : ‖p‖ ≤ 2 := partialSum_norm d _
  have hbp : ‖(b : A) - p‖ ≤ grid h := by
    refine (projection_sub d S p).trans ?_
    grw [partialSum_mul_atom d S i hi, hp]
    linarith [H.nonneg]
  have hbA : ‖(b : A)‖ ≤ 21 / 10 := by linarith [norm_le_norm_sub_add (b : A) p, H.small]
  have ht : t h ≤ 1 / 100 := by linarith [H.small, H.inclusion]
  have hb : ‖b‖ ≤ 21 / 10 := hbA
  have haa : ‖a‖ ≤ 3 := by
    have hh := ha.norm_ge a
    change _ ≤ ‖α a‖ at hh
    rw [hα] at hh
    nlinarith [mul_nonneg (sub_nonneg.mpr ht) (norm_nonneg a)]
  have hsquare : ‖d.diamond S b b - b‖ ≤ 8 * grid h := by
    change ‖(d.diamond S b b : A) - (b : A)‖ ≤ _
    have hdiff : m b b - m p p = m ((b : A) - p) b + m p ((b : A) - p) := by
      simp [map_sub]
    have hbb : ‖m b b - m p p‖ ≤ 5 * grid h := by
      rw [hdiff]
      grw [norm_add_le, d.algebra.norm_mul_le, d.algebra.norm_mul_le, H.ambient, hbp, hbA, hp]
      linarith [H.nonneg]
    have hpp := partialSum_mul_atom d {i} i (Finset.mem_singleton_self i)
    change ‖m p p - p‖ ≤ _ at hpp
    have hcor := (cornerAlgebra d S ⟨i, hi⟩).2.2 b b
    grw [norm_sub_le_norm_sub_add_norm_sub _ (m b b), hcor, H.corner, hb, hb,
      norm_sub_le_norm_sub_add_norm_sub (m b b) (m p p), hbb,
      norm_sub_le_norm_sub_add_norm_sub (m p p) p, hpp, norm_sub_rev p, hbp]
    linarith [H.nonneg]
  have hsrc : ‖a * a - a‖ ≤ 10 * grid h := by
    have h1 := ha.norm_ge (a * a - a)
    change _ ≤ ‖α (a * a - a)‖ at h1
    rw [map_sub, hα] at h1
    have h2 := ha.map_mul a a
    change ‖d.diamond S (α a) (α a) - α (a * a)‖ ≤ _ at h2
    rw [hα, norm_sub_rev] at h2
    change ‖α (a * a) - d.diamond S b b‖ ≤ t h * ‖a‖ * ‖a‖ at h2
    grw [H.inclusion, haa, haa] at h2
    have h3 := norm_sub_le_norm_sub_add_norm_sub (α (a * a)) (d.diamond S b b) b
    nlinarith [mul_nonneg (sub_nonneg.mpr ht) (norm_nonneg (a * a - a)), H.nonneg]
  obtain ⟨c, hc, hca⟩ := exists_idempotent_near spec a
  change ‖c - a‖ ≤ 2 * ‖a * a - a‖ at hca
  have hca' : ‖c - a‖ ≤ 20 * grid h := by linarith
  refine ⟨c, hc, by unfold cutMove; linarith [H.nonneg], ?_, ?_⟩
  · have hh := ha.norm_le (c - a)
    change ‖α (c - a)‖ ≤ _ at hh
    rw [map_sub, hα] at hh
    change ‖α c - b‖ ≤ (1 + t h) * ‖c - a‖ at hh
    grw [ht, hca'] at hh
    exact (norm_sub_le_norm_sub_add_norm_sub (α c : A) (b : A) p).trans (by
      change ‖α c - b‖ + _ ≤ _
      linarith [H.nonneg])
  · linarith [norm_le_norm_sub_add c a, H.small]

omit [Nontrivial K] in
/-- A fixed point of the cut is detected by the ambient singleton projection. -/
private theorem detectCut (S : Finset (Fin r)) (i : Fin r) (hi : i ∈ S)
    (α : HermMat K S.card ≃ₗ[ℝ] d.B S)
    (ha : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond S x y) (d.unit S) α.toLinearMap)
    (c : HermMat K S.card) (hc : ‖(α c : A) - d.p {i}‖ ≤ 41 * grid h) (hn : ‖c‖ ≤ 4)
    (x : HermMat K S.card) (hx : c * x = x) (hz : d.Q {i} (α x) = 0) : x = 0 := by
  have H := anchorBounds d
  have hs₀ := H.nonneg
  have ht : t h ≤ 1 / 100 := by linarith [H.small, H.inclusion]
  have hα (y : HermMat K S.card) : ‖α y‖ ≤ 2 * ‖y‖ := by
    refine (ha.norm_le _).trans ?_
    apply mul_le_mul_of_nonneg_right _ (norm_nonneg y)
    linarith
  have hc' : ‖α c‖ ≤ 8 := by linarith [hα c]
  have hm := ha.map_mul c x
  change ‖d.diamond S (α c) (α x) - α (c * x)‖ ≤ _ at hm
  rw [hx] at hm
  have hfix : ‖m (d.p {i}) (α x) - (α x : A)‖ ≤ 100 * grid h * ‖x‖ := by
    have hdiff := (d.algebra.norm_mul_le (d.p {i} - (α c : A)) (α x))
    rw [map_sub, LinearMap.sub_apply, norm_sub_rev (d.p {i})] at hdiff
    have hcor := (cornerAlgebra d S ⟨i, hi⟩).2.2 (α c) (α x)
    rw [norm_sub_rev] at hcor
    have hαxA : ‖(α x : A)‖ ≤ 2 * ‖x‖ := hα x
    grw [H.ambient, hc, hαxA] at hdiff
    grw [H.corner, hc', hα] at hcor
    grw [H.inclusion, hn] at hm
    calc
      _ ≤ ‖m (d.p {i}) (α x) - m (α c) (α x)‖ +
          (‖m (α c) (α x) - (d.diamond S (α c) (α x) : A)‖ +
          ‖d.diamond S (α c) (α x) - α x‖) :=
        (norm_sub_le_norm_sub_add_norm_sub _ _ _).trans
          (add_le_add_right (norm_sub_le_norm_sub_add_norm_sub _ _ _) _)
      _ ≤ _ := by grw [hdiff, hcor, hm]; nlinarith [mul_nonneg H.nonneg (norm_nonneg x)]
  have hq := projection_sub d {i} (α x)
  rw [hz, zero_sub, norm_neg] at hq
  change ‖α x‖ ≤ grid h / 100 * ‖α x‖ + _ at hq
  grw [hα x, hfix, H.small] at hq
  have hlow := ha.norm_ge x
  change _ ≤ ‖α x‖ at hlow
  apply norm_eq_zero.mp
  nlinarith [mul_nonneg (sub_nonneg.mpr ht) (norm_nonneg x), norm_nonneg x]

/-- The singleton range is a line. Injectivity there on fixed points gives rank one by the
exact matrix compression criterion. -/
private theorem anchorTestOf (hm : d.Maximal) (spec : HermitianSpectralTheorem K)
    (comp : CompressionTest K) : AnchorTest d K := by
  intro S i hi _ α ha
  obtain ⟨c, hc, hca, himg, hn⟩ := anchorCut d spec S i hi α ha
  have H := anchorBounds d
  have hs₀ := H.nonneg
  refine ⟨c, ?_, hca, by unfold anchorMove; linarith [H.nonneg]⟩
  have hne : c ≠ 0 := by
    rintro rfl
    simp at himg
    linarith [atom_norm_ge d i, H.diagonal, H.small]
  have detect := detectCut d S i hi α ha c himg hn
  let F := (d.Q {i}).comp ((d.B S).subtype.comp α.toLinearMap)
  have scalar (x : HermMat K S.card) : ∃ k : ℝ, k • d.p {i} = F x := by
    apply Submodule.mem_span_singleton.mp
    rw [← scalarSingleton d hm i]
    exact ⟨_, rfl⟩
  obtain ⟨u, hu⟩ := scalar c
  have hu' : u ≠ 0 := by
    rintro rfl
    exact hne (detect c hc (by simpa [F] using hu.symm))
  apply (comp S.card c hc).2 hne
  intro x hx
  obtain ⟨v, hv⟩ := scalar x
  refine ⟨v / u, sub_eq_zero.mp (detect _ ?_ ?_)⟩
  · rw [mul_sub_smul, hx, hc]
  · change F (x - (v / u) • c) = 0
    rw [map_sub, map_smul, ← hu, ← hv, smul_smul, div_mul_cancel₀ _ hu', sub_self]

end Classical

/-- Spectral cut and rank comparison for all three classical sources (t2-effective 5.3). -/
theorem rankOneAnchor (hm : d.Maximal) : AnchorTest d ℝ ∧ AnchorTest d ℂ ∧ AnchorTest d ℍ[ℝ] := by
  exact ⟨anchorTestOf d hm classicalSpectral.1 classicalCompression.1,
    anchorTestOf d hm classicalSpectral.2.1 classicalCompression.2.1,
    anchorTestOf d hm classicalSpectral.2.2 classicalCompression.2.2⟩

end AlmostIdempotent.N2
