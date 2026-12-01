/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SpinConstruction
public import AlmostIdempotent.Inputs.HancheOlsenStormer

/-!
# Dimension obstruction for the compressed spin channel

## Implementation notes
The projection competitor is arbitrary and only its hermitian distance enters.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- The two-sided injection argument and the lower bound on U, `s-spin` ⟨1⟩4. -/
theorem spinRank {k : ℕ} (hk : 4 ≤ k) (p : SpinLegs k) {P Φ : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k)}
    (h : Inputs.Projection P) (hf : ∀ X : Herm _, Φ X = p.D (p.U X))
    {t : ℝ} (ht : t < spinGap) (hn : Near t Φ P) :
    Module.finrank ℝ (fixed P) = 2 * k + 1 ∧ ∀ x : fixed P, (1 - t) * ‖x‖ ≤ ‖p.U x.val‖ := by
  sorry

/-- Each nonzero corner projection uses at least (1−t)/2 of the normalized trace
in the original space, so three orthogonal ones cannot fit. `s-spin` ⟨1⟩5. -/
theorem spinNoThree {k d : ℕ} (p : SpinLegs k) {P : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k)}
    (h : Inputs.Projection P) (C : Corner P d) {t : ℝ} (ht : t < spinGap)
    (hl : ∀ x : fixed P, (1 - t) * ‖x‖ ≤ ‖p.U x.val‖) : ¬ Inputs.HasThree C.image := by
  sorry

/-- Paired symmetries permute the 2ᵏ joint eigenspaces, `s-spin` ⟨1⟩6. -/
theorem cliffordDimension {k d : ℕ} (hd : 0 < d) (j : SpinFactor (2 * k) →ₗ[ℝ] Herm d)
    (hu : j 1 = 1) (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y)) : 2 ^ k ≤ d := by
  sorry

/-- Combine corner rank, HOS and the Clifford dimension contradiction, `s-spin` QED. -/
theorem spinSeparated {k : ℕ} (hk : 4 ≤ k) (p : SpinLegs k)
    {P Φ : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k)} (h : Inputs.Projection P)
    (hf : ∀ X : Herm _, Φ X = p.D (p.U X)) : Separated spinGap Φ P := by
  by_contra hn
  have he : 0 < 2 ^ k := by positivity
  have hn₀ : 0 < spinDim k := by
    unfold spinDim
    have hh : 2 ^ 4 ≤ 2 ^ k := Nat.pow_le_pow_right (by decide) hk
    omega
  obtain ⟨t, _, ht, hnear⟩ := near_of_not_separated hn₀ Φ P hn
  obtain ⟨d, hd, hdim, ⟨C⟩⟩ := cornerExists hn₀ h
  obtain ⟨hr, hl⟩ := spinRank hk p h hf ht hnear
  have hdC := C.equiv.finrank_eq.symm.trans hr
  obtain ⟨j, h₁, hm⟩ := Inputs.concreteRankTwo C.image C.one_mem C.mul_mem
    (spinNoThree p h C ht hl) (by omega) hdC
  have hbig := cliffordDimension hd (C.image.subtype.comp j.toLinearMap) h₁ hm
  unfold spinDim at hdim
  omega

end AlmostIdempotent.SideResult
