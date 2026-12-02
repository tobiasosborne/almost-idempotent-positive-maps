/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Links
public import AlmostIdempotent.Structure.InitialBlocks.ReverseMultiplier

/-!
# Unital coordinates on a linked triangle

## Implementation notes

Transport the two input charts separately by the right and left multipliers of the corrected
composition tensor. The output chart is the original Euclidean chart.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open ApproxHurwitz

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- The three adapted charts present the corrected forward product as a unital composition
algebra. The error concerns the original dictionary projection in these same charts. -/
theorem existsUnitalTriangle {i j k : Fin r} (hm : d.Maximal)
    (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k) {n : ℕ} (hn : n ∈ [1, 2, 4, 8])
    (hd₁ : d.mixedDim {i} {j} = n) (hd₂ : d.mixedDim {j} {k} = n)
    (hd₃ : d.mixedDim {i} {k} = n) :
    ∃ (f : Chart d (i, j) n) (g : Chart d (j, k) n) (v : Chart d (i, k) n)
      (P : Product (V n)) (u : V n), Adapted d f ∧ Adapted d g ∧ Adapted d v ∧
      ‖u‖ = 1 ∧ UnitAction P u ∧ (∀ x, P x u = x) ∧ (∀ x y, ‖P x y‖ = ‖x‖ * ‖y‖) ∧
      ∀ x y, ‖tensor d f g v x y - P x y‖ ≤ triangle h * ‖x‖ * ‖y‖ := by
  have forms (a b : Fin r) (hab : a ≠ b) : HasEdgeForm d (a, b) := edgeForm d hm a b hab
  obtain ⟨f, af⟩ := existsChart d (i, j) hd₁ (forms i j hij)
  obtain ⟨g, ag⟩ := existsChart d (j, k) hd₂ (forms j k hjk)
  obtain ⟨v, av⟩ := existsChart d (i, k) hd₃ (forms i k hik)
  obtain ⟨hu, hs⟩ := tensorSmall d.nonneg d.small
  have hp : polarSmall * tensorError h + tensorError h < 1 / 2 := by
    norm_num [radius] at hs
    unfold polarSmall
    linarith
  obtain ⟨B, hB, hnear⟩ := correctTriangle (V := V n) (by simpa [V] using hn) _ hu hp
    (unitComposition d hij hjk hik forms af ag av)
  have hn' : 0 < n := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hn
    omega
  let z := axis n 0
  have hz : ‖z‖ = 1 := by simp [z, axis, hn']
  have left : Function.Injective (B z) := (injective_iff_map_eq_zero _).2 fun x hx ↦
    norm_eq_zero.mp (by simpa [hx, hz] using (hB z x).symm)
  have right : Function.Injective (B.flip z) := (injective_iff_map_eq_zero _).2 fun x hx ↦ by
    change B x z = 0 at hx
    exact norm_eq_zero.mp (by simpa [hx, hz] using (hB x z).symm)
  let L := LinearEquiv.ofInjectiveEndo (B z) left
  let R := LinearEquiv.ofInjectiveEndo (B.flip z) right
  have hL (x : V n) : ‖L.symm x‖ = ‖x‖ := by
    have H := hB z (L.symm x)
    change ‖L (L.symm x)‖ = _ at H
    simpa [hz] using H.symm
  have hR (x : V n) : ‖R.symm x‖ = ‖x‖ := by
    have H := hB (R.symm x) z
    change ‖R (R.symm x)‖ = _ at H
    simpa [hz] using H.symm
  let u := B z z
  let P := B.compl₁₂ R.symm.toLinearMap L.symm.toLinearMap
  refine ⟨R.symm.trans f, L.symm.trans g, v, P, u, fun x ↦ ?_, fun x ↦ ?_, av,
    by simp [u, hB, hz], fun x ↦ ?_, fun x ↦ ?_, fun x y ↦ ?_, fun x y ↦ ?_⟩
  · simpa only [LinearEquiv.trans_apply, hR] using af (R.symm x)
  · simpa only [LinearEquiv.trans_apply, hL] using ag (L.symm x)
  · change B (R.symm (R z)) (L.symm x) = x
    rw [R.symm_apply_apply]
    exact L.apply_symm_apply x
  · change B (R.symm x) (L.symm (L z)) = x
    rw [L.symm_apply_apply]
    exact R.apply_symm_apply x
  · exact (hB (R.symm x) (L.symm y)).trans (congrArg₂ (· * ·) (hR x) (hL y))
  · rw [norm_sub_rev]
    simpa [tensor, P, triangle, hL, hR] using hnear (R.symm x) (L.symm y)


/-- Both reverse triangle products on the unit sphere. The exact factors `l` and `r'`
are left and right division by the unit coefficient, respectively. -/
theorem triangleDivisionEstimates {i j k : Fin r} (hm : d.Maximal)
    (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k) {n : ℕ}
    {f : Chart d (i, j) n} {g : Chart d (j, k) n} {v : Chart d (i, k) n}
    (af : Adapted d f) (ag : Adapted d g) (av : Adapted d v) (P : Product (V n))
    (hP : ∀ x y, ‖P x y‖ = ‖x‖ * ‖y‖)
    (near : ∀ x y, ‖tensor d f g v x y - P x y‖ ≤ triangle h * ‖x‖ * ‖y‖)
    (x z l r' : V n) (hx : ‖x‖ = 1) (hl : P x l = z) (hr : P r' x = z) :
    ‖tensor d f v g x z - l‖ ≤ 3 * triangle h * ‖z‖ ∧
      ‖tensor d v g f z x - r'‖ ≤ 3 * triangle h * ‖z‖ := by
  obtain ⟨hu, hs⟩ := tensorSmall d.nonneg d.small
  norm_num [radius] at hs
  have ht : 0 ≤ triangle h := mul_nonneg (by norm_num [polarFactor]) hu
  have hs' : triangle h ≤ 1 / 2 := by unfold triangle polarFactor; linarith
  have he : inverseFactor * edgeError h ≤ triangle h / 2 := by
    unfold triangle polarFactor tensorError tensorFactor inverseFactor at *
    linarith
  have comm {a b c : Fin r × Fin r} (F : Chart d a n) (G : Chart d b n) (K : Chart d c n)
      (t y : V n) : tensor d F G K t y = tensor d G F K y t := by
    simp [tensor, d.algebra.comm (F t) (G y)]
  have iso (T : Module.End ℝ (V n)) (hT : ∀ y, ‖T y‖ = ‖y‖) :
      ∃ M : V n ≃ₗᵢ[ℝ] V n, ∀ y, M y = T y := by
    let j : V n →ₗᵢ[ℝ] V n := ⟨T, hT⟩
    exact ⟨⟨LinearEquiv.ofInjectiveEndo T j.injective, hT⟩, fun _ ↦ rfl⟩
  constructor
  · obtain ⟨M, hM⟩ := iso (P x) (by simp [hP, hx])
    have inv : M.symm z = l := by rw [← hl, ← hM, M.symm_apply_apply]
    rw [← inv]
    apply triangle_reverse_multiplier (tensor d f g v x) _ M ht hs' he
    · intro y
      simpa only [hM, hx, mul_one] using near x y
    · intro y
      have H := (coordinateEstimates d hij hjk hik (Or.inl rfl) (Or.inl rfl) (Or.inl rfl)
        (edgeForm d hm i j hij) af ag av x y).2
      simpa only [hx, one_pow, one_smul, mul_one] using H
  · obtain ⟨M, hM⟩ := iso (P.flip x) (by simp [hP, hx])
    have hM' (y) : M y = P y x := hM y
    have inv : M.symm z = r' := by rw [← hr, ← hM', M.symm_apply_apply]
    rw [← inv, comm v g f]
    apply triangle_reverse_multiplier (tensor d g f v x) _ M ht hs' he
    · intro y
      rw [comm g f v, hM']
      simpa [hx, mul_comm, mul_left_comm, mul_assoc] using near y x
    · intro y
      have H := (coordinateEstimates d hjk.symm hij.symm hik.symm (Or.inr rfl) (Or.inr rfl)
        (Or.inr rfl) (edgeForm d hm j k hjk) ag af av x y).2
      simpa only [hx, one_pow, one_smul, mul_one] using H


end AlmostIdempotent.N2
