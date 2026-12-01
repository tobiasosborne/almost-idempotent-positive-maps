/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations
public import AlmostIdempotent.Resets.Averaging
public import AlmostIdempotent.Resets.Albert.Integral
public import AlmostIdempotent.Resets.Albert.DiagonalNorm
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Coboundary estimates along a word of Albert rotations

## Implementation notes

Composing with a new rotation transports the previous correction by conjugation.
Its norm is unchanged, and the two residuals add by the triangle inequality.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- The correction for a specified group element, tested on the transported arguments. -/
def AlbertControlled (B : Product Albert) (b D c : ℝ) (g : Albert ≃ₗ[ℝ] Albert) :=
  ∃ T : Albert →ₗ[ℝ] Albert, T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ 4 * c * b * ‖x‖) ∧
    ∀ x y, ‖B (g x) (g y) + coboundary T (g x) (g y) - g (B x y)‖ ≤
      derivationFactor * c * D * ‖x‖ * ‖y‖

/-- Transporting the first witness and adding the second gives additive cost. -/
private theorem AlbertControlled.trans {B : Product Albert} {b D c d : ℝ}
    {g h : Albert ≃ₗ[ℝ] Albert}
    (hh : ∀ x y, h (x * y) = h x * h y) (u : AlbertControlled B b D c g)
    (hg : ∀ x y, g (x * y) = g x * g y) (v : AlbertControlled B b D d h) :
    AlbertControlled B b D (d + c) (g.trans h) := by
  obtain ⟨U, hUe, hUb, hUr⟩ := u
  obtain ⟨V, hVe, hVb, hVr⟩ := v
  let W := V + h.toLinearMap.comp (U.comp h.symm.toLinearMap)
  have w (x : Albert) : W (h x) = V (h x) + h (U x) := by simp [W]
  refine ⟨W, ?_, ?_, ?_⟩
  · rw [← albertAut_one h hh, w, hUe, map_zero, add_zero, albertAut_one h hh, hVe]
  · intro x
    obtain ⟨x, rfl⟩ := h.surjective x
    rw [w]
    refine (norm_add_le _ _).trans ?_
    have hu := (albertAut_norm h hh (U x)).le.trans (hUb x)
    refine (add_le_add (hVb (h x)) hu).trans_eq ?_
    rw [albertAut_norm h hh x]
    ring
  · intro x y
    have eq (a z : Albert) : coboundary W (h a) (h z) =
        coboundary V (h a) (h z) + h (coboundary U a z) := by
      simp only [coboundary, ← hh, w, map_sub, add_mul, mul_add]
      simp only [hh]
      abel
    change ‖B (h (g x)) (h (g y)) + coboundary W (h (g x)) (h (g y)) - h (g (B x y))‖ ≤ _
    rw [eq]
    let r := B (g x) (g y) + coboundary U (g x) (g y) - g (B x y)
    have rearr : B (h (g x)) (h (g y)) + (coboundary V (h (g x)) (h (g y)) +
        h (coboundary U (g x) (g y))) - h (g (B x y)) =
        (B (h (g x)) (h (g y)) + coboundary V (h (g x)) (h (g y)) - h (B (g x) (g y))) + h r := by
      simp only [r, map_sub, map_add]; abel
    rw [rearr]
    refine (norm_add_le _ _).trans ?_
    have hu : ‖h r‖ ≤ derivationFactor * c * D * ‖x‖ * ‖y‖ :=
      (albertAut_norm h hh r).le.trans (hUr x y)
    refine (add_le_add (hVr (g x) (g y)) hu).trans_eq ?_
    rw [albertAut_norm g hg x, albertAut_norm g hg y]
    ring


/-- The canonical Albert product satisfies the zero-defect axioms. -/
private theorem exactProduct (m : Product Albert) (hm : ∀ x y, m x y = x * y) :
    IsNormApproxJB 0 m 1 where
  finiteDimensional := albertFinite
  comm x y := by simpa only [hm] using mul_comm x y
  norm_mul_le x y := by
    simpa [hm] using (HermMat.unitalJBLaws (𝕜 := Octonion) (n := 3)).norm_mul_le x y
  norm_sq_ge x := by simp [hm, (HermMat.unitalJBLaws (𝕜 := Octonion) (n := 3)).norm_sq]
  norm_sq_le_norm_add x y := by
    simpa [hm] using (HermMat.unitalJBLaws (𝕜 := Octonion) (n := 3)).norm_sq_le x y
  jordan x y := by
    simp only [hm, zero_mul]
    rw [mul_comm ((x * x) * y) x, mul_comm y x, IsJordan.lmul_lmul_comm_lmul, sub_self, norm_zero]
  unit x := by simp [hm]
  norm_unit := by
    have h := albertDiag_norm (1 : Diag 3)
    rw [albertDiag_one] at h
    have hn : ‖(1 : Diag 3)‖ = 1 := by simp [Pi.one_def, pi_norm_const]
    have hu : ‖(1 : Albert)‖ = 1 := h.trans hn
    exact (show |‖(1 : Albert)‖ - 1| ≤ 0 by rw [hu, sub_self, abs_zero])


/-- The four varied multiplier terms each cost at most the bilinear norm times
the three input norms. -/
private theorem fourTerms (B : Product Albert) {b : ℝ} (hb : 0 ≤ b)
    (hBn : ∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖) (a z x : Albert) :
    ‖B a (z * x) + a * B z x - B z (a * x) - z * B a x‖ ≤ (4 * b * ‖a‖ * ‖z‖) * ‖x‖ := by
  have jb (u v : Albert) : ‖u * v‖ ≤ ‖u‖ * ‖v‖ :=
    (HermMat.unitalJBLaws (𝕜 := Octonion) (n := 3)).norm_mul_le u v
  have h₁ (u v : Albert) := (hBn u (v * x)).trans
    (mul_le_mul_of_nonneg_left (jb v x) (mul_nonneg hb (norm_nonneg u)))
  have h₂ (u v : Albert) := (jb u (B v x)).trans
    (mul_le_mul_of_nonneg_left (hBn v x) (norm_nonneg u))
  have h := (norm_sub_le (B a (z * x) + a * B z x - B z (a * x)) (z * B a x)).trans
    (add_le_add_left ((norm_sub_le (B a (z * x) + a * B z x) (B z (a * x))).trans
      (add_le_add_left (norm_add_le (B a (z * x)) (a * B z x)) _)) _)
  have hh := add_le_add (add_le_add (add_le_add (h₁ a z) (h₂ a z)) (h₁ z a)) (h₂ z a)
  exact (h.trans hh).trans_eq (by ring)

/-- Express the linearized derivation bound with the actual Jordan multiplication. -/
private theorem tangentBound {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] [Mul J] [One J]
    (B m : Product J) {e : J} (ha : IsNormApproxJB 0 m e) (hm : ∀ x y, m x y = x * y)
    (hs : ∀ x y, B x y = B y x) {D : ℝ}
    (hDn : ∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) (a z x y : J) :
    let E := m a * m z - m z * m a
    let V := B a * m z + m a * B z - B z * m a - m z * B a
    ‖E (B x y) - B (E x) y - B x (E y) + (V (x * y) - V x * y - x * V y)‖ ≤
      derivationFactor * D * ‖a‖ * ‖z‖ * ‖x‖ * ‖y‖ := by
  have h (u v : J) : ‖jordanVariation m B u v‖ ≤ D * ‖u‖ ^ 3 * ‖v‖ := by
    simpa only [jordanVariation, firstVariation, hm] using hDn u v
  have de (T : Module.End ℝ J) (u v : J) :
      differential m T u v = T (u * v) - T u * v - u * T v := by
    change T (m u v) - m (T u) v - m u (T v) = _
    rw [hm, hm, hm]
  simpa only [de] using linearizedDerivation (m := m) (e := e) ha B hs h a z x y

/-- Integrating the first variation along a single exponential gives the elementary cost bound
(t2-reset-bijective 4 and t2-albert-reset-structural 5.1). -/
private theorem integratedRotation (B : Product Albert) {b D : ℝ}
    (hb : 0 ≤ b) (hs : ∀ x y, B x y = B y x) (he : ∀ x, B 1 x = 0)
    (hBn : ∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖)
    (hDn : ∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    (m : Product Albert) (hm : ∀ x y, m x y = x * y) (r : Rotation) :
    AlbertControlled B b D (|r.angle| * ‖r.a‖ * ‖r.b‖) (r.equiv m) := by
  let := albertFinite
  let a := r.a
  let z := r.b
  let E₀ := m a * m z - m z * m a
  let V₀ := B a * m z + m a * B z - B z * m a - m z * B a
  let E := LinearMap.toContinuousLinearMap E₀
  let V := LinearMap.toContinuousLinearMap V₀
  let P := B.mkContinuous₂ b hBn
  have E_apply (x : Albert) : E x = a * (z * x) - z * (a * x) := by
    change m a (m z x) - m z (m a x) = _
    simp only [hm]
  have V_apply (x : Albert) : V x = B a (z * x) + a * B z x - B z (a * x) - z * B a x := by
    change B a (m z x) + m a (B z x) - B z (m a x) - m z (B a x) = _
    simp only [hm]
  have Eder (u v : Albert) : E (u * v) = E u * v + u * E v := by
    simpa only [E_apply] using albertCommutator_leibniz a z u v
  have Ve : V 1 = 0 := by simp [V_apply, hs _ 1, he, hs z a]
  have Vn (x : Albert) : ‖V x‖ ≤ (4 * b * ‖a‖ * ‖z‖) * ‖x‖ := by
    rw [V_apply]
    exact fourTerms B hb hBn a z x
  have hd (x y : Albert) : ‖orbitTangent P E x y + coboundary V.toLinearMap x y‖ ≤
      derivationFactor * D * ‖a‖ * ‖z‖ * ‖x‖ * ‖y‖ :=
    tangentBound B m (exactProduct m hm) hm hs hDn a z x y
  obtain ⟨T, ht, h₁, h₂⟩ := albertIntegrate P E V Eder Ve Vn hd r.angle
  refine ⟨T, ht, fun x ↦ (h₁ x).trans_eq (by dsimp [a, z]; ring), fun x y ↦ ?_⟩
  let g := r.equiv m
  have normg := albertAut_norm g (r.equiv_mul m hm)
  have h := h₂ (g x) (g y)
  have cancel (u : Albert) : NormedSpace.exp (-r.angle • E) (g u) = u := by
    change NormedSpace.exp (-r.angle • E) (NormedSpace.exp (r.angle • E) u) = u
    simpa only [neg_neg] using albertFlow_cancel E (-r.angle) u
  rw [cancel, cancel, normg, normg] at h
  exact h.trans_eq (by dsimp [a, z]; ring)

/-- Each cochain in the automorphism orbit has a correction of cost at most thirty. -/
theorem albertOrbitCorrection (B : Product Albert) {b D : ℝ}
    (hb : 0 ≤ b) (hD : 0 ≤ D) (hs : ∀ x y, B x y = B y x) (he : ∀ x, B 1 x = 0)
    (hBn : ∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖)
    (hDn : ∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y) :
    AlbertControlled B b D albertAverageCost g := by
  obtain ⟨m, hm⟩ := albertBilinear
  let cost (r : Rotation) := |r.angle| * ‖r.a‖ * ‖r.b‖
  have word (L : List Rotation) : ∃ h : Albert ≃ₗ[ℝ] Albert,
      (∀ a b, h (a * b) = h a * h b) ∧ (∀ x, h x = (L.map (Rotation.op m)).prod x) ∧
      AlbertControlled B b D (L.map cost).sum h := by
    induction L with
    | nil =>
      refine ⟨LinearEquiv.refl ℝ Albert, fun _ _ ↦ rfl, fun _ ↦ rfl, 0, rfl, ?_, ?_⟩ <;>
        simp [coboundary, show ‖(0 : Albert)‖ = 0 from norm_zero]
    | cons r rs ih =>
      obtain ⟨h, hh, hv, hc⟩ := ih
      refine ⟨h.trans (r.equiv m), fun a z ↦ (congrArg (r.equiv m) (hh a z)).trans
        (r.equiv_mul m hm _ _), fun x ↦ congrArg (r.op m) (hv x), ?_⟩
      exact hc.trans (r.equiv_mul m hm) hh (integratedRotation B hb hs he hBn hDn m hm r)
  obtain ⟨L, hL, hLg⟩ := albertRotations m hm g hg
  obtain ⟨h, _, hv, hc⟩ := word L
  have eq : h = g := LinearEquiv.ext fun x ↦ (hv x).trans (hLg x)
  subst h
  have bound : (L.map cost).sum ≤ albertAverageCost := by
    exact hL.trans (by unfold albertAverageCost; linarith [Real.pi_lt_d2])
  obtain ⟨T, ht, h₁, h₂⟩ := hc
  refine ⟨T, ht, fun x ↦ (h₁ x).trans (by gcongr), fun x y ↦ (h₂ x y).trans ?_⟩
  unfold derivationFactor
  gcongr

end AlmostIdempotent.N2
