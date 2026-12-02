/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.SingletonInterpolation
public import AlmostIdempotent.Factorization.QuadraticTransfer
public import AlmostIdempotent.Factorization.RealRepair.Anchor
public import AlmostIdempotent.Factorization.RealRepair.Interpolation

/-!
# Real singleton interpolation and the anchored real decoder

## Implementation notes
Estimates are for one coordinate and hold on all inputs to the signed maps.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Real anchor decoder coefficient, ⟨1⟩9. -/
def realDecodeConst : ℝ := 6300

/-- Singleton encoder coefficient, ⟨1⟩9. -/
def realEncodeConst : ℝ := 206000

/-- The spectral error is nonnegative throughout the small regime. -/
theorem Small.rho_nonneg (h : Small v η δ) : 0 ≤ rho η := by
  have hpos : 0 < Real.sqrt (1 - 4 * η) := Real.sqrt_pos.2 (by linarith [h.eta_lt])
  have hle : Real.sqrt (1 - 4 * η) ≤ 1 := Real.sqrt_le_one.2 (by linarith [h.eta_nonneg])
  unfold rho
  exact mul_nonneg (by norm_num) (sub_nonneg.mpr ((one_le_inv₀ hpos).2 hle))

/-- The nonnegative spectral error is part of the small repair budget. -/
theorem Small.repairBudget_bounds (h : Small v η δ) :
    0 ≤ budget η δ ∧ rho η ≤ budget η δ ∧ budget η δ ≤ 1 / 2 := by
  have hη := h.eta_nonneg
  have hδ := h.delta_nonneg
  have hr := h.rho_nonneg
  exact ⟨by unfold budget; positivity, by unfold budget; linarith,
    h.small.trans (by norm_num [normalizeThreshold, sandwichConst])⟩

/-- At rank zero all hermitian matrices are equal. -/
private theorem realBlock_trivial (i : Fin s.real.length) (hi : s.real.get i = 0) :
    Subsingleton (HermMat ℝ (s.real.get i)) := by
  rw [hi]
  exact ⟨fun x y ↦ HermMat.ext (Subsingleton.elim _ _)⟩

/-- Bernoulli interpolation data for the sum of the singleton maps. The coefficient at
one is the singleton error. Subtracting the spectral parts of the input doubles 1368. -/
private theorem singletonPolynomial (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    (hi : 0 < s.real.get i) :
    ∃ D : HermMat ℝ (s.real.get i) →ₗ[ℝ] SA E, EncPos D ∧
      ∀ x, ∃ a : Fin 6 → SA E, a 0 = 0 ∧ a 1 = D x - p.D (realInsert i x) ∧
        ∀ j : Fin 6, ‖∑ k : Fin 6, (((j : ℝ) / 5) ^ (k : ℕ)) • a k‖ ≤
          2736 * budget η δ * ‖x‖ := by
  exact RealRepair.singleton_polynomial h p i hi

/-- The real symmetric lift of a column, tested at one anchor before the final
precomposition with Φ, gives a positive readout on the whole model. -/
private theorem realAnchorReadout (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    (hi : 0 < s.real.get i) :
    ∃ W : SA E →ₗ[ℝ] HermMat ℝ (s.real.get i), DecPos W ∧
      (∀ X, ‖W X‖ ≤ 36 * ‖X‖) ∧
      Close (3096 * budget η δ) (fun y ↦ W (p.D y)) (realGet i) := by
  exact RealRepair.anchored h p i ⟨0, hi⟩

/-- Real singleton interpolation and the anchored real decoder, t3-repair-sums ⟨1⟩9, real block. -/
theorem realEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.real.length) :
    LocalEncoder p (realInsert i) (realEncodeConst * budget η δ) := by
  by_cases hi : s.real.get i = 0
  · have := realBlock_trivial i hi
    refine ⟨0, fun _ ↦ le_rfl, ?_⟩
    intro x
    have hz : realInsert i x = 0 := by
      rw [Subsingleton.elim x 0]
      simp [realInsert]
    change ‖0 - p.D (realInsert i x)‖ ≤ _
    rw [hz, Subsingleton.elim x 0]
    simp
  obtain ⟨D, hp, ha⟩ := singletonPolynomial h p i (Nat.pos_of_ne_zero hi)
  refine ⟨D, hp, fun x ↦ ?_⟩
  obtain ⟨a, h₀, h₁, hb⟩ := ha x
  rw [← h₁]
  have hbound := firstCoeffBound a h₀ hb
  unfold derivativeConst at hbound
  unfold realEncodeConst
  refine hbound.trans ?_
  calc
    _ = 205200 * budget η δ * ‖x‖ := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (by norm_num) h.repairBudget_bounds.1) (norm_nonneg x)

/-- Real singleton interpolation and the anchored real decoder, t3-repair-sums ⟨1⟩9, real block. -/
theorem realDecoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.real.length) :
    LocalDecoder h.data p (realGet i) (realDecodeConst * budget η δ) := by
  obtain ⟨hs, hr, ht⟩ := h.repairBudget_bounds
  by_cases hi : s.real.get i = 0
  · have := realBlock_trivial i hi
    refine ⟨0, fun _ _ ↦ ⟨0, Subsingleton.elim _ _⟩, ?_⟩
    intro X
    change ‖0 - realGet i (p.T X)‖ ≤ _
    rw [Subsingleton.elim (realGet i (p.T X)) 0]
    rw [sub_self]
    exact (norm_zero (E := HermMat ℝ (s.real.get i))).le.trans
      (mul_nonneg (mul_nonneg (by norm_num [realDecodeConst]) hs) (norm_nonneg X))
  obtain ⟨W, hp, hn, hw⟩ := realAnchorReadout h p i (Nat.pos_of_ne_zero hi)
  obtain ⟨_, _, _, hproj, _, hT⟩ := signedBounds h p
  refine ⟨W, hp, fun X ↦ ?_⟩
  have hd := hproj X
  rw [norm_sub_rev] at hd
  calc
    _ ≤ ‖W (onSA h.data.positive X) - W (p.D (p.T X))‖ +
        ‖W (p.D (p.T X)) - realGet i (p.T X)‖ := norm_sub_le_norm_sub_add_norm_sub ..
    _ ≤ 36 * (rho η * ‖X‖) + (3096 * budget η δ) * ((1 + 2 * budget η δ) * ‖X‖) := by
      rw [← map_sub]
      exact add_le_add ((hn _).trans (mul_le_mul_of_nonneg_left hd (by norm_num)))
        ((hw _).trans (mul_le_mul_of_nonneg_left (hT X) (by positivity)))
    _ ≤ realDecodeConst * budget η δ * ‖X‖ := by
      have hcoef : 36 * rho η + 3096 * budget η δ * (1 + 2 * budget η δ) ≤
          realDecodeConst * budget η δ := by
        unfold realDecodeConst
        nlinarith [mul_nonneg hs (sub_nonneg.mpr ht)]
      nlinarith only [mul_le_mul_of_nonneg_right hcoef (norm_nonneg X)]

end AlmostIdempotent.Factorization
