/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.EdgeActions
public import Mathlib.Analysis.InnerProductSpace.PiL2
public import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Tactic.FinCases

/-!
# Euclidean coordinates on the octonion edge

## Implementation notes

Using an explicit isomorphism with Euclidean eight-space keeps the Euclidean data
local to the edge calculation and supplies the rank in the reflection bound.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped InnerProductSpace

/-- Cayley–Dickson coordinates in the two ordered quaternion bases. -/
noncomputable def octEuclidean : Octonion ≃ₗ[ℝ] EuclideanSpace ℝ (Fin 8) where
  toFun x := WithLp.toLp 2 ![x.fst.re, x.fst.imI, x.fst.imJ, x.fst.imK,
    x.snd.re, x.snd.imI, x.snd.imJ, x.snd.imK]
  invFun v := ⟨⟨v 0, v 1, v 2, v 3⟩, ⟨v 4, v 5, v 6, v 7⟩⟩
  left_inv _ := rfl
  right_inv v := by ext i; fin_cases i <;> rfl
  map_add' x y := by ext i; fin_cases i <;> rfl
  map_smul' t x := by ext i; fin_cases i <;> rfl

/-- Octonion squared length is the Euclidean squared norm of its coordinates. -/
theorem octEuclidean_norm (c : Octonion) : ‖octEuclidean c‖ ^ 2 = c.normSq := by
  have coords : (octEuclidean c).ofLp =
      ![c.fst.re, c.fst.imI, c.fst.imJ, c.fst.imK, c.snd.re, c.snd.imI, c.snd.imJ, c.snd.imK] :=
    rfl
  rw [EuclideanSpace.real_norm_sq_eq]
  simp [coords, Fin.sum_univ_succ, Octonion.normSq, Quaternion.normSq_def']
  <;> ring

/-- The Euclidean inner product gives the pairing in the edge multiplication formula. -/
theorem octEuclidean_inner (c d : Octonion) :
    ⟪octEuclidean c, octEuclidean d⟫_ℝ = octPair c d := by
  have h := real_inner_self_eq_norm_sq (octEuclidean (c + d))
  rw [map_add, inner_add_left, inner_add_right, inner_add_right, real_inner_self_eq_norm_sq,
    real_inner_self_eq_norm_sq, ← octEuclidean.map_add, octEuclidean_norm, octEuclidean_norm,
    octEuclidean_norm, real_inner_comm (octEuclidean d)] at h
  simp only [Octonion.normSq, Octonion.add_fst, Octonion.add_snd, Quaternion.normSq_add] at h
  unfold octPair
  linarith [real_inner_comm (octEuclidean c) (octEuclidean d)]

/-- A frame stabilizer acts as an orthogonal transformation on its first edge. -/
noncomputable def edgeIsometry (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) :
    EuclideanSpace ℝ (Fin 8) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 8) := by
  let A := octEuclidean.toLinearMap.comp ((edgeAction g 0 1).comp octEuclidean.symm.toLinearMap)
  have he (c : Octonion) : A (octEuclidean c) = octEuclidean (edgeAction g 0 1 c) := by simp [A]
  have hn (z : EuclideanSpace ℝ (Fin 8)) : ‖A z‖ = ‖z‖ := by
    obtain ⟨c, rfl⟩ := octEuclidean.surjective z
    apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
    rw [he, octEuclidean_norm, octEuclidean_norm, edgeAction_normSq g hg hfix 0 1 (by decide)]
  let f : EuclideanSpace ℝ (Fin 8) →ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 8) := ⟨A, hn⟩
  exact LinearIsometryEquiv.ofSurjective f (A.surjective_of_injective f.injective)

/-- The orthogonal representative agrees with the frame action in coordinates. -/
theorem edgeIsometry_apply (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) (c : Octonion) :
    edgeIsometry g hg hfix (octEuclidean c) = octEuclidean (edgeAction g 0 1 c) := by
  change octEuclidean (edgeAction g 0 1 (octEuclidean.symm (octEuclidean c))) = _
  rw [octEuclidean.symm_apply_apply]

/-- Reflection in the real axis of the octonions. -/
noncomputable def octConjugation : EuclideanSpace ℝ (Fin 8) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 8) :=
  (ℝ ∙ octEuclidean 1).reflection

/-- The real octonion unit has Euclidean norm one. -/
private theorem octUnit_norm : ‖octEuclidean 1‖ = 1 := by
  have h := octEuclidean_norm 1
  norm_num [Octonion.normSq] at h
  exact h.resolve_right (by linarith [norm_nonneg (octEuclidean 1)])

/-- Octonion conjugation is precisely reflection in the real axis. -/
theorem octConjugation_apply (c : Octonion) : octConjugation (octEuclidean c) =
    octEuclidean (star c) := by
  have h : star c = (2 * c.fst.re) • 1 - c := by
    apply Octonion.ext
    · change star c.fst = (2 * c.fst.re) • (1 : Quaternion ℝ) - c.fst
      apply Quaternion.ext <;> simp <;> ring
    · change -c.snd = (2 * c.fst.re) • (0 : Quaternion ℝ) - c.snd
      simp
  rw [h, map_sub, map_smul]
  change (ℝ ∙ octEuclidean 1).reflection (octEuclidean c) = _
  rw [Submodule.reflection_singleton_apply, octUnit_norm, octEuclidean_inner]
  simp [octPair, two_smul]
  <;> module

/-- Conjugation negates all seven imaginary coordinates. -/
theorem octConjugation_det : LinearMap.det octConjugation.toLinearMap = -1 := by
  let V := ℝ ∙ octEuclidean 1
  have hn : octEuclidean 1 ≠ 0 := by intro h; simpa [h] using octUnit_norm
  have h := V.finrank_add_finrank_orthogonal
  rw [finrank_euclideanSpace_fin, show Module.finrank ℝ V = 1 from finrank_span_singleton hn] at h
  change LinearMap.det V.reflection.toLinearMap = -1
  rw [Submodule.det_reflection, show Module.finrank ℝ Vᗮ = 7 by omega]
  norm_num

end AlmostIdempotent.N2
