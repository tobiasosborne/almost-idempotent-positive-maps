/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Averaging
public import AlmostIdempotent.Jordan.Models.Instances

/-!
# Combining the orbit and diagonal corrections for classical blocks

## Implementation notes

On rank zero and scalar blocks every normalized cochain vanishes. In higher rank the
correction of the averaged cochain is subtracted from the orbit correction.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- In ranks zero and one a Hermitian matrix is a scalar multiple of the identity
whenever the self-adjoint coefficients are real. -/
theorem hermMat_small_span_one {K : Type} [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    (hK : ∀ a : K, star a = a → ∃ t : ℝ, a = t • 1) {n : ℕ} (hn : n ≤ 1)
    (x : HermMat K n) : ∃ t : ℝ, x = t • 1 := by
  cases n with
  | zero =>
    exact ⟨0, HermMat.ext (funext fun i ↦ i.elim0)⟩
  | succ n =>
    obtain rfl : n = 0 := by omega
    obtain ⟨t, ht⟩ := hK (x.val 0 0) (x.isHermitian.apply 0 0)
    refine ⟨t, HermMat.ext ?_⟩
    ext i j : 2
    have hi : i = 0 := by omega
    have hj : j = 0 := by omega
    simpa [hi, hj] using ht

/-- Self-adjoint entries in each of the three classical fields are real. -/
theorem classical_small_span_one {n : ℕ} (hn : n ≤ 1) :
    (∀ x : HermMat ℝ n, ∃ t : ℝ, x = t • 1) ∧
    (∀ x : HermMat ℂ n, ∃ t : ℝ, x = t • 1) ∧
    (∀ x : HermMat (Quaternion ℝ) n, ∃ t : ℝ, x = t • 1) := by
  refine ⟨hermMat_small_span_one (fun a _ ↦ ⟨a, by simp⟩) hn,
    hermMat_small_span_one (fun a h ↦ ⟨a.re, ?_⟩) hn,
    hermMat_small_span_one (fun a h ↦ ⟨a.re, ?_⟩) hn⟩
  · simpa [Complex.real_smul] using (Complex.conj_eq_iff_re.mp h).symm
  · simpa [← Quaternion.coe_mul_eq_smul] using (Quaternion.star_eq_self.mp h)

section Scalar

variable {J : Type*} [UnitalJBAlgebra J]

/-- Every normalized cochain on a space spanned by its unit vanishes. -/
private theorem cochain_zero_of_span_one (h : ∀ x : J, ∃ t : ℝ, x = t • 1)
    (B : Product J) (he : ∀ x, B 1 x = 0) (x y : J) : B x y = 0 := by
  obtain ⟨t, rfl⟩ := h x
  simp [he]

/-- A scalar block already has invariant normalized cochains for every action. -/
theorem scalarAverageEstimate (h : ∀ x : J, ∃ t : ℝ, x = t • 1)
    (G : Set (J ≃ₗ[ℝ] J)) : AverageEstimate G classicalRotationCost := by
  intro B b D hb hD hs he hB hF
  have hz := cochain_zero_of_span_one h B he
  refine ⟨B, 0, rfl, ?_, ?_, hs, he, hB, hF, ?_⟩
  · intro x
    simp only [LinearMap.zero_apply, norm_zero]
    unfold classicalRotationCost
    positivity
  · intro x y
    simp only [coboundary, LinearMap.zero_apply, zero_mul, mul_zero, add_zero,
      sub_self, norm_zero]
    unfold derivationFactor classicalRotationCost
    positivity
  · intro g _ x y
    simp [hz]

/-- A scalar block satisfies the classical estimate with zero correction. -/
theorem scalarLinearEstimate (h : ∀ x : J, ∃ t : ℝ, x = t • 1) : LinearEstimate J matrixK := by
  intro B b D hb hD _ he _ _
  refine ⟨0, rfl, ?_, ?_⟩
  · intro x
    simp only [LinearMap.zero_apply, norm_zero]
    unfold matrixK
    positivity
  · intro x y
    simp only [cochain_zero_of_span_one h B he, LinearMap.zero_apply, zero_mul, mul_zero,
      sub_zero, add_zero, norm_zero]
    unfold matrixK
    positivity

end Scalar

variable {J : Type*} [UnitalJBAlgebra J]

/-- Step 5's diagonal correction after extension to the whole block. The input cochain
is already equivariant, so this assertion involves no orbit integration. -/
def InvariantCorrection (G : Set (J ≃ₗ[ℝ] J)) : Prop :=
  ∀ (C : Product J) (b D : ℝ), 0 ≤ b → 0 ≤ D →
    (∀ x y, C x y = C y x) → (∀ x, C 1 x = 0) →
    (∀ x y, ‖C x y‖ ≤ b * ‖x‖ * ‖y‖) →
    (∀ x y, ‖firstVariation C x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) →
    (∀ g ∈ G, ∀ x y, C (g x) (g y) = g (C x y)) →
    ∃ U : J →ₗ[ℝ] J, U 1 = 0 ∧ (∀ x, ‖U x‖ ≤ 2 * b * ‖x‖) ∧
      ∀ x y, ‖C x y - coboundary U x y‖ ≤ 8 * D * ‖x‖ * ‖y‖

/-- Subtracting the equivariant correction from the orbit correction costs at most
802 in norm and 5408 in defect (t2-reset-bijective 5.2). -/
theorem classicalEstimate_of_average {G : Set (J ≃ₗ[ℝ] J)}
    (ha : AverageEstimate G classicalRotationCost) (hd : InvariantCorrection G) :
    LinearEstimate J matrixK := by
  intro B b D hb hD hs he hB hF
  obtain ⟨C, T, hT, hTb, hTD, hCs, hCe, hCb, hCF, hCg⟩ := ha B b D hb hD hs he hB hF
  obtain ⟨U, hU, hUb, hUD⟩ := hd C b D hb hD hCs hCe hCb hCF hCg
  refine ⟨T - U, by simp [hT, hU], ?_, ?_⟩
  · intro x
    calc
      _ ≤ ‖T x‖ + ‖U x‖ := norm_sub_le _ _
      _ ≤ 4 * classicalRotationCost * b * ‖x‖ + 2 * b * ‖x‖ := add_le_add (hTb x) (hUb x)
      _ ≤ _ := by unfold classicalRotationCost matrixK; ring_nf; gcongr; norm_num
  · intro x y
    have h := (norm_add_le (B x y + coboundary T x y - C x y)
      (C x y - coboundary U x y)).trans (add_le_add (hTD x y) (hUD x y))
    convert h.trans (show derivationFactor * classicalRotationCost * D * ‖x‖ * ‖y‖ +
      8 * D * ‖x‖ * ‖y‖ ≤ matrixK * D * ‖x‖ * ‖y‖ by
        unfold classicalRotationCost derivationFactor matrixK
        ring_nf
        gcongr; norm_num) using 1
    congr 1
    simp only [coboundary, LinearMap.sub_apply, sub_mul, mul_sub]
    abel

end AlmostIdempotent.N2
