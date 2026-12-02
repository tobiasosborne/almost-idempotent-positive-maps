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

end AlmostIdempotent.N2
