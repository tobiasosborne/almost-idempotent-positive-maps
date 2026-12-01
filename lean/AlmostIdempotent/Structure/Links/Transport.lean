/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Composition

/-!
# Transport along the last edge of a quartet

## Implementation notes

After normalizing a first triangle at its unit, use its output and second input as
coordinates on the opposite edges. The maps at a fixed unit fourth-edge vector
are invertible by the quantitative lower norm bound.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Links

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- Data after identifying the opposite edges by the multipliers of a fixed unit
fourth-edge vector. The last bound is the inverse norm of evaluation at the unit. -/
structure QuartetTransport (P : Product V) (u : V) (ε : ℝ) where
  /-- Transport on the triangle output. -/
  M : Product V
  /-- Transport on its second input. -/
  N : Product V
  /-- The transported multipliers intertwine the corrected left products. -/
  intertwine : ∀ a b c, ‖M c (P a b) - P a (N c b)‖ ≤ 18 * ε * ‖a‖ * ‖b‖ * ‖c‖
  /-- Each unit vector has a bounded lift to the last edge. -/
  lift : ∀ v, ‖v‖ = 1 → ∃ c, N c u = v ∧ ‖c‖ ≤ 4

/-- Evaluation at the unit turns approximate commutation into an associator bound. -/
theorem QuartetTransport.associator {P : Product V} {u : V} {ε : ℝ}
    (T : QuartetTransport P u ε) (hε : 0 ≤ ε) (hu : ‖u‖ = 1)
    (hl : UnitAction P u) (hr : ∀ x, P x u = x) (hn : ∀ x y, ‖P x y‖ = ‖x‖ * ‖y‖)
    (a b v : V) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hv : ‖v‖ = 1) :
    ‖P (P a b) v - P a (P b v)‖ ≤ assocTest * ε := by
  obtain ⟨c, hcv, hc⟩ := T.lift v hv
  have comm (x y : V) (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
      ‖T.N c (P x y) - P x (T.N c y)‖ ≤ 36 * ε * ‖c‖ := by
    have H := T.intertwine u (P x y) c
    rw [hl, hl, hu, hn, hx, hy] at H
    have H' := T.intertwine x y c
    rw [hx, hy] at H'
    exact (norm_sub_le_norm_sub_add_norm_sub _ (T.M c (P x y)) _).trans (by
      rw [norm_sub_rev (T.N c (P x y))]
      linarith)
  have right (x : V) (hx : ‖x‖ = 1) : ‖T.N c x - P x v‖ ≤ 36 * ε * ‖c‖ := by
    simpa only [hr, hcv] using comm x u hx hu
  have hab : ‖P a b‖ = 1 := by simp [hn, ha, hb]
  have H := norm_sub_le_norm_sub_add_norm_sub (P (P a b) v) (T.N c (P a b)) (P a (P b v))
  have H' := norm_sub_le_norm_sub_add_norm_sub (T.N c (P a b)) (P a (T.N c b)) (P a (P b v))
  rw [← map_sub, hn, ha, one_mul] at H'
  rw [norm_sub_rev (P (P a b) v) (T.N c (P a b))] at H
  unfold assocTest
  linarith [right _ hab, right _ hb, comm a b ha hb, mul_le_mul_of_nonneg_left hc hε]

/-- At a unit parameter, a two-sided norm estimate gives an invertible multiplier
with inverse norm at most two. -/
private noncomputable def multiplierEquiv [FiniteDimensional ℝ V] (L : V →ₗ[ℝ] V)
    (hL : ∀ x, ‖x‖ ≤ 2 * ‖L x‖) : V ≃ₗ[ℝ] V :=
  LinearEquiv.ofInjectiveEndo L ((injective_iff_map_eq_zero _).2 fun x hx ↦
    norm_le_zero_iff.mp (by simpa [hx] using hL x))

/-- Conjugate the four multipliers by the two maps at a fixed unit vector on the last edge.
Here `A` is the triangle tensor in its unital coordinates, and `M` and `N` act from
the right. Substituting at the fixed vector eliminates the remaining product `D`. -/
theorem transportOfPath [FiniteDimensional ℝ V] (P A D M N : Product V) (u : V) (hu : ‖u‖ = 1)
    {ε : ℝ} (hε : 0 ≤ ε)
    (close : ∀ a b, ‖A a b - P a b‖ ≤ ε * ‖a‖ * ‖b‖)
    (path : ∀ a b c, ‖M c (A a b) - D a (N c b)‖ ≤ ε * ‖a‖ * ‖b‖ * ‖c‖)
    (hm : ∀ c v, ‖M c v‖ ≤ 2 * ‖c‖ * ‖v‖ ∧ ‖c‖ * ‖v‖ ≤ 2 * ‖M c v‖)
    (hn : ∀ c v, ‖N c v‖ ≤ 2 * ‖c‖ * ‖v‖ ∧ ‖c‖ * ‖v‖ ≤ 2 * ‖N c v‖) :
    Nonempty (QuartetTransport P u ε) := by
  let f := multiplierEquiv (M u) (fun x ↦ by simpa [hu] using (hm u x).2)
  let g := multiplierEquiv (N u) (fun x ↦ by simpa [hu] using (hn u x).2)
  let M' := M.compr₂ f.symm.toLinearMap
  let N' := N.compr₂ g.symm.toLinearMap
  have hf (v : V) : ‖v‖ ≤ 2 * ‖f v‖ := by simpa [hu, f, multiplierEquiv] using (hm u v).2
  have hg (v : V) : ‖v‖ ≤ 2 * ‖g v‖ := by simpa [hu, g, multiplierEquiv] using (hn u v).2
  have hf' (c v : V) : f (M' c v) = M c v := f.apply_symm_apply _
  have hg' (c v : V) : g (N' c v) = N c v := g.apply_symm_apply _
  have hm' (c v : V) : ‖M' c v‖ ≤ 4 * (‖c‖ * ‖v‖) := by
    have H := hf (M' c v)
    rw [hf'] at H
    linarith [(hm c v).1]
  have hn' (c v : V) : ‖N' c v‖ ≤ 4 * (‖c‖ * ‖v‖) := by
    have H := hg (N' c v)
    rw [hg'] at H
    linarith [(hn c v).1]
  refine ⟨⟨M', N', ?_, ?_⟩⟩
  · intro a b c
    let y := N' c b
    have hy : ‖y‖ ≤ 4 * (‖c‖ * ‖b‖) := hn' c b
    have H := norm_sub_le_norm_sub_add_norm_sub (M c (A a b)) (D a (N c b)) (f (A a y))
    have Hj := path a y u
    change ‖f (A a y) - D a (g (N' c b))‖ ≤ _ at Hj
    rw [hg', hu, mul_one] at Hj
    have Hdiff := hf (M' c (A a b) - A a y)
    rw [map_sub, hf'] at Hdiff
    have hyε := mul_le_mul_of_nonneg_left hy (mul_nonneg hε (norm_nonneg a))
    have hab : ‖M' c (A a b) - A a y‖ ≤ 10 * ε * ‖a‖ * ‖b‖ * ‖c‖ := by
      rw [norm_sub_rev (D a (N c b))] at H
      linarith [path a b c]
    have h₁ := hm' c (P a b - A a b)
    rw [map_sub, norm_sub_rev (P a b)] at h₁
    have h₂ := mul_le_mul_of_nonneg_left (close a b) (norm_nonneg c)
    have h₃ := close a y
    change ‖M' c (P a b) - P a y‖ ≤ _
    linarith [norm_sub_le_norm_sub_add_norm_sub (M' c (P a b)) (M' c (A a b)) (P a y),
      norm_sub_le_norm_sub_add_norm_sub (M' c (A a b)) (A a y) (P a y)]
  · let L := N'.flip u
    have hL (c : V) : ‖c‖ ≤ 4 * ‖L c‖ := by
      have H := (hn c u).2
      rw [hu, mul_one, ← hg'] at H
      have H' := (hn u (N' c u)).1
      change ‖g (N' c u)‖ ≤ _ at H'
      rw [hu] at H'
      change ‖c‖ ≤ 4 * ‖N' c u‖
      linarith
    have hinj : Function.Injective L := (injective_iff_map_eq_zero _).2 fun x hx ↦
      norm_le_zero_iff.mp (by simpa [hx] using hL x)
    intro v hv
    obtain ⟨c, hc⟩ := LinearMap.injective_iff_surjective.mp hinj v
    exact ⟨c, hc, by simpa [hc, hv] using hL c⟩

end AlmostIdempotent.N2.Links
