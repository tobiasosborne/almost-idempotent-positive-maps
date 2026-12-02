/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Inputs.QuaternionSpectrum
public import AlmostIdempotent.Resets.Matrix.PairBlocks

/-!
# Paired Hermitian commutators for quaternionic phase angles

## Implementation notes

An involution pairs the coordinates. Each two-cycle carries a Hermitian off-diagonal
entry and its conjugate. Fixed points carry zero. Two involutions with disjoint fixed
sets suffice in every rank at least two.
-/

@[expose] public section

noncomputable section

open scoped Quaternion Matrix
open Matrix

namespace AlmostIdempotent.N2

variable {n : ℕ}

/-- Norm control for a simultaneous family of disjoint off-diagonal blocks. -/
private lemma paired_norm_le {p : Fin n → Fin n} (hp : Function.Involutive p)
    (u : Fin n → ℍ[ℝ]) {r : ℝ} (hr : 0 ≤ r) (hu : ∀ i, Quaternion.normSq (u i) ≤ r ^ 2) :
    ‖pairedMatrix p hp u‖ ≤ r :=
  pairedMatrix_norm_le Quaternion.normSq Quaternion.self_mul_star (by simp) (by simp)
    (fun _ ↦ Quaternion.normSq_nonneg) hp u hr hu

/-- A purely imaginary diagonal entry in the distinguished complex slice. -/
private def phase (t : ℝ) : ℍ[ℝ] := ⟨0, t, 0, 0⟩

/-- Two commutators produce any prescribed increment on all matched coordinates. -/
private theorem matching_commutators (p : Fin n → Fin n) (hp : Function.Involutive p)
    (θ : Fin n → ℝ) {r : ℝ} (hr : 0 ≤ r) (hθ : ∀ i, |θ i| ≤ r) :
    ∃ a b c d : HermMat ℍ[ℝ] n,
      ‖a‖ ≤ 1 ∧ ‖b‖ ≤ r / 2 ∧ ‖c‖ ≤ 1 ∧ ‖d‖ ≤ r / 2 ∧
      a.val * b.val - b.val * a.val + (c.val * d.val - d.val * c.val) =
        diagonal (fun i ↦ if p i = i then 0 else phase (θ i)) := by
  let u := fun (_ : Fin n) ↦ (1 : ℍ[ℝ])
  let v := fun i ↦ phase ((θ (p i) - θ i) / 4)
  let w := fun (_ : Fin n) ↦ (⟨0, 0, 1, 0⟩ : ℍ[ℝ])
  let z := fun i ↦ (⟨0, 0, 0, -(θ (p i) + θ i) / 4⟩ : ℍ[ℝ])
  refine ⟨pairedMatrix p hp u, pairedMatrix p hp v, pairedMatrix p hp w, pairedMatrix p hp z,
    paired_norm_le hp _ zero_le_one (by simp [u]), ?_,
    paired_norm_le hp _ zero_le_one (by simp [w, Quaternion.normSq_def']), ?_, ?_⟩
  · apply paired_norm_le hp _ (by positivity)
    intro i
    suffices ((θ (p i) - θ i) / 4) ^ 2 ≤ (r / 2) ^ 2 by
      simpa [v, phase, Quaternion.normSq_def'] using this
    apply sq_le_sq' <;> linarith [(abs_le.mp (hθ i)).1, (abs_le.mp (hθ i)).2,
      (abs_le.mp (hθ (p i))).1, (abs_le.mp (hθ (p i))).2]
  · apply paired_norm_le hp _ (by positivity)
    intro i
    suffices (-(θ (p i) + θ i) / 4) ^ 2 ≤ (r / 2) ^ 2 by
      simpa [z, Quaternion.normSq_def'] using this
    apply sq_le_sq' <;> linarith [(abs_le.mp (hθ i)).1, (abs_le.mp (hθ i)).2,
      (abs_le.mp (hθ (p i))).1, (abs_le.mp (hθ (p i))).2]
  · simp only [pairedMatrix_mul, diagonal_sub, diagonal_add]
    congr 1
    funext i
    rcases lt_trichotomy i (p i) with h | h | h
    · apply Quaternion.ext <;> simp [matchingWeight, h, h.ne', u, v, w, z, phase]; ring
    · simp [matchingWeight, ← h]
    · apply Quaternion.ext <;>
        simp [matchingWeight, h, h.asymm, h.ne, u, v, w, z, phase, hp i]; ring

/-- A diagonal quaternionic phase logarithm is a sum of four commutators of Hermitians,
of total cost at most twice the largest absolute angle (t2-reset-bijective 3.3). -/
theorem quaternion_phase_commutators (hn : 2 ≤ n) (θ : Fin n → ℝ) {r : ℝ} (hr : 0 ≤ r)
    (hθ : ∀ i, |θ i| ≤ r) :
    ∃ S : List (HermMat ℍ[ℝ] n × HermMat ℍ[ℝ] n),
      (S.map (fun ab ↦ ‖ab.1‖ * ‖ab.2‖)).sum ≤ 2 * r ∧
      (S.map (fun ab ↦ ab.1.val * ab.2.val - ab.2.val * ab.1.val)).sum =
        diagonal (fun i ↦ (⟨0, θ i, 0, 0⟩ : ℍ[ℝ])) := by
  have : NeZero n := ⟨by omega⟩
  let p := fun i : Fin n ↦ -i
  let q := fun i : Fin n ↦ 1 - i
  have hp : Function.Involutive p := fun i ↦ neg_neg i
  have hq : Function.Involutive q := fun i ↦ sub_sub_cancel 1 i
  have hd (i : Fin n) (hi : p i = i) : q i ≠ i := by
    change 1 - i ≠ i
    change -i = i at hi
    rw [sub_eq_add_neg, hi, ne_eq, add_eq_right]
    exact Fin.ne_of_val_ne (by simp [Nat.mod_eq_of_lt (by omega : 1 < n)])
  obtain ⟨a, b, c, d, ha, hb, hc, hδ, he⟩ := matching_commutators p hp θ hr hθ
  let φ := fun i ↦ if p i = i then θ i else 0
  obtain ⟨e, f, g, k, he', hf, hg, hk, hφ⟩ := matching_commutators q hq φ hr (by
    intro i
    dsimp [φ]
    split <;> simp [hθ, hr])
  refine ⟨[(a,b), (c,d), (e,f), (g,k)], ?_, ?_⟩
  · simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
    have hbnd (x y : HermMat ℍ[ℝ] n) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ r / 2) :
        ‖x‖ * ‖y‖ ≤ r / 2 := (mul_le_mul hx hy (norm_nonneg y) zero_le_one).trans_eq (one_mul _)
    linarith [hbnd a b ha hb, hbnd c d hc hδ, hbnd e f he' hf, hbnd g k hg hk]
  · simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
    rw [← add_assoc _ _ (_ + _), he, hφ, diagonal_add]
    congr 1
    funext i
    by_cases h : p i = i
    · simp [h, hd i h, φ, phase]
    · by_cases h' : q i = i <;> simp [h, h', φ, phase]

end AlmostIdempotent.N2
