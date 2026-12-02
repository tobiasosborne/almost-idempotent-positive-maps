/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.Plane
import Mathlib.Tactic.Module

/-!
# The full turn in the first principal pair

## Implementation notes

On each of the two remaining edges the generator has half of the speed of the
principal rotation. A full turn in the principal plane negates those two edges.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open NormedSpace

/-- The full turn fixes the frame and the first edge, and negates the other two edges. -/
theorem albertFullTurn :
    let p := albertAtom 0
    let q := albertAtom 1
    let h := p - q
    let w := albertEdge 0 1 1
    let E := albertProduct h * albertProduct w - albertProduct w * albertProduct h
    let f := exp ((2 * Real.pi) • E)
    (∀ i, f (albertAtom i) = albertAtom i) ∧ (∀ c, f (albertEdge 0 1 c) = albertEdge 0 1 c) ∧
      (∀ c, f (albertEdge 1 2 c) = -albertEdge 1 2 c) ∧
      ∀ c, f (albertEdge 0 2 c) = -albertEdge 0 2 c := by
  intro p q h w E f
  let s := p + q
  have gen (x : Albert) : E x = h * (w * x) - w * (h * x) := rfl
  have pm (k i j : Fin 3) (c : Octonion) : albertAtom k * albertEdge i j c =
      (((Pi.single k 1 : Diag 3) i + (Pi.single k 1 : Diag 3) j) / 2) • albertEdge i j c :=
    albertDiag_mul_edge _ _ _ _
  have hs : h * s = h := by simp [h, s, p, q, sub_mul, mul_add, albertAtom_mul]
  have hh : h * h = s := by simp [h, s, p, q, sub_mul, mul_sub, albertAtom_mul]
  have sw : s * w = w := by
    simp [s, p, q, w, add_mul, pm]
    <;> module
  have h₀₁ (c : Octonion) : h * albertEdge 0 1 c = 0 := by
    norm_num [h, p, q, sub_mul, pm]
  have h₀₂ (c : Octonion) : h * albertEdge 0 2 c = (2⁻¹ : ℝ) • albertEdge 0 2 c := by
    norm_num [h, p, q, sub_mul, pm]
  have h₁₂ (c : Octonion) : h * albertEdge 1 2 c = -(2⁻¹ : ℝ) • albertEdge 1 2 c := by
    norm_num [h, p, q, sub_mul, pm]
  have w₀₁ (c : Octonion) : w * albertEdge 0 1 c = octPair 1 c • s :=
    albertEdge_mul_same 0 1 (by decide) 1 c
  have w₁₂ (c : Octonion) : w * albertEdge 1 2 c = (2⁻¹ : ℝ) • albertEdge 0 2 c := by
    simpa [w] using albertEdge_pair 0 1 2 (by decide) (by decide) (by decide) 1 c
  have w₀₂ (c : Octonion) : w * albertEdge 0 2 c = (2⁻¹ : ℝ) • albertEdge 1 2 c := by
    have swap : w = albertEdge 1 0 1 := by apply HermMat.ext; simp [w, albertEdge, add_comm]
    rw [swap, albertEdge_pair 1 0 2 (by decide) (by decide) (by decide), one_mul]
  have E₀₁ (c : Octonion) : E (albertEdge 0 1 c) = octPair 1 c • h := by
    rw [gen, w₀₁, h₀₁, mul_zero, sub_zero, mul_smul_comm, hs]
  have Ew : E w = h := by simpa [w, octPair] using E₀₁ 1
  have Eh : E h = -w := by rw [gen, mul_comm w h, h₀₁, mul_zero, hh, mul_comm w s, sw, zero_sub]
  have Es : E s = 0 := by rw [gen, mul_comm w s, sw, hs, mul_comm w h, sub_self]
  have E₁₂ (c : Octonion) : E (albertEdge 1 2 c) = (2⁻¹ : ℝ) • albertEdge 0 2 c := by
    rw [gen, w₁₂, mul_smul_comm, h₀₂, h₁₂, mul_smul_comm, w₁₂]
    module
  have E₀₂ (c : Octonion) : E (albertEdge 0 2 c) = -(2⁻¹ : ℝ) • albertEdge 1 2 c := by
    rw [gen, w₀₂, mul_smul_comm, h₁₂, h₀₂, mul_smul_comm, w₀₂]
    module
  have fw : f w = w := by
    simpa [f] using albertFlow_plane E w h Ew Eh (2 * Real.pi)
  have fp : f p = p := by
    have hc : (1 : Octonion).normSq = 1 := by simp [Octonion.normSq]
    have z := albertPairFlow 0 1 (by decide) 1 hc (2 * Real.pi)
    change f p = (2⁻¹ : ℝ) • (p + q + (Real.cos (2 * Real.pi) • h -
      Real.sin (2 * Real.pi) • w)) at z
    rw [z]
    simp only [Real.cos_two_pi, Real.sin_two_pi, one_smul, zero_smul, sub_zero, h]
    module
  have fq : f q = q := by
    have z : f (p + q) = p + q := albertFlow_fixed E Es (2 * Real.pi)
    rw [map_add, fp] at z
    exact add_left_cancel z
  have half (c : Octonion) : f (albertEdge 1 2 c) = -albertEdge 1 2 c ∧
      f (albertEdge 0 2 c) = -albertEdge 0 2 c := by
    let u := albertEdge 1 2 c
    let v := albertEdge 0 2 c
    have hu : ((2 : ℝ) • E) u = v := by
      change (2 : ℝ) • E (albertEdge 1 2 c) = _
      rw [E₁₂]; module
    have hv : ((2 : ℝ) • E) v = -u := by
      change (2 : ℝ) • E (albertEdge 0 2 c) = _
      rw [E₀₂]; module
    have hnu : ((2 : ℝ) • E) (-u) = -v := by rw [map_neg, hu]
    constructor
    · simpa [f, smul_smul, mul_comm Real.pi 2] using albertFlow_plane _ u v hu hv Real.pi
    · simpa [f, smul_smul, mul_comm Real.pi 2] using albertFlow_plane _ v (-u) hv hnu Real.pi
  refine ⟨?_, ?_, fun c ↦ (half c).1, fun c ↦ (half c).2⟩
  · intro i
    fin_cases i
    · exact fp
    · exact fq
    · exact albertPair_fixed 0 1 2 (by decide) (by decide) 1 (2 * Real.pi)
  · intro c
    let z := albertEdge 0 1 c
    have hz : E (z - octPair 1 c • w) = 0 := by
      rw [map_sub, map_smul, Ew, show E z = octPair 1 c • h from E₀₁ c, sub_self]
    have zz : f (z - octPair 1 c • w) = z - octPair 1 c • w := albertFlow_fixed E hz _
    rw [map_sub, map_smul, fw] at zz
    exact sub_left_inj.mp zz

end AlmostIdempotent.N2
