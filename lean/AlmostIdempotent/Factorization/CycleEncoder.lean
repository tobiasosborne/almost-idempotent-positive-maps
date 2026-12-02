/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.CycleEncoder.Construction
public import AlmostIdempotent.Factorization.CycleMoments
public import AlmostIdempotent.Factorization.CycleReadout.Coordinates
public import AlmostIdempotent.Structure.JordanRequirements

/-!
# The rectangular covariance encoder for large matrix blocks

## Implementation notes
Estimates are for one coordinate and hold on all inputs to the signed maps.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The rank fraction for the three equal-or-larger pieces is at least one fifth. -/
private theorem rankFraction {r : ℕ} (hr : 3 ≤ r) : 1 / 5 ≤ ((r / 3 : ℕ) : ℝ) / r := by
  have hp : (0 : ℝ) < r := by exact_mod_cast (show 0 < r by omega)
  rw [le_div_iff₀ hp]
  have h : r ≤ 5 * (r / 3) := by omega
  have h' : (r : ℝ) ≤ 5 * ((r / 3 : ℕ) : ℝ) := by exact_mod_cast h
  linarith

open scoped Quaternion

/-- The rectangular covariance encoder for large matrix blocks, t3-linear-general ⟨1⟩8, complex
block. -/
theorem complexCycleEncoder (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.complex.length) (hr : 3 ≤ s.complex.get i) :
    LocalEncoder p (complexInsert i) (blockEncodeConst * budget η δ) := by
  let r := s.complex.get i
  have hm : 1 ≤ r / 3 := by change 3 ≤ r at hr; omega
  obtain ⟨a⟩ := complexRectLift hm (show 3 * (r / 3) ≤ r by omega)
  obtain ⟨o⟩ := complexColumnDistribution hm (show r / 3 ≤ r by omega)
  refine a.localEncoder o (rankFraction hr) ?_ complexStarSquare h hs p
    (complexInsertLinear i) (complexInsertLinear_norm i) (complexInsertLinear_mul i)
  · intro b
    obtain ⟨U, l, hu, hv, hb, hn⟩ := N2.classicalSpectral.2.1 r b
    rw [hb, hn]
    exact columnBound_diagonalized U l hv hu complexStarSquare

/-- The rectangular covariance encoder for large matrix blocks, t3-linear-general ⟨1⟩8,
quaternion block. -/
theorem quaternionCycleEncoder (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.quaternion.length) (hr : 3 ≤ s.quaternion.get i) :
    LocalEncoder p (quaternionInsert i) (blockEncodeConst * budget η δ) := by
  let r := s.quaternion.get i
  have hm : 1 ≤ r / 3 := by change 3 ≤ r at hr; omega
  obtain ⟨a⟩ := quaternionRectLift hm (show 3 * (r / 3) ≤ r by omega)
  obtain ⟨o⟩ := quaternionColumnDistribution hm (show r / 3 ≤ r by omega)
  refine a.localEncoder o (rankFraction hr) ?_ quaternionStarSquare h hs p
    (quaternionInsertLinear i) (quaternionInsertLinear_norm i) (quaternionInsertLinear_mul i)
  · intro b
    obtain ⟨U, l, hu, hv, hb, hn⟩ := N2.classicalSpectral.2.2 r b
    rw [hb, hn]
    exact columnBound_diagonalized U l hv hu quaternionStarSquare

end AlmostIdempotent.Factorization
