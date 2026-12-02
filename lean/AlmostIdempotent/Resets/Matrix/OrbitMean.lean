/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Convex.IsometricFixedPoint
public import AlmostIdempotent.Resets.Matrix.OrbitIntegration

/-!
# An invariant mean in the closed convex hull of a corrected orbit

## Implementation notes

Keep the correction as a second coordinate while taking the closed convex hull.
All the pointwise estimates are closed convex constraints on this pair. The first
coordinate of the hull contains a common fixed point for the group of automorphisms.
-/

@[expose] public section

noncomputable section

open Set

namespace AlmostIdempotent.N2

variable {J : Type*} [UnitalJBAlgebra J] [FiniteDimensional ℝ J]

/-- The finite-dimensional normed space in which the cochain orbit is averaged. -/
private abbrev Cochains (J : Type*) [NormedAddCommGroup J] [NormedSpace ℝ J] :=
  J →L[ℝ] J →L[ℝ] J

/-- The cochain action as a continuous linear map. -/
private def pushCochain (g : J ≃ₗ[ℝ] J) : Cochains J →L[ℝ] Cochains J :=
  LinearMap.toContinuousLinearMap {
    toFun := fun C ↦ (orbitCochain g C.toLinearMap₁₂).toContinuousBilinearMap
    map_add' := fun C D ↦ by
      ext x y
      change g (_ + _) = g _ + g _
      exact map_add g _ _
    map_smul' := fun t C ↦ by
      ext x y
      change g (t • _) = t • g _
      exact map_smul g _ _ }

/-- Formula for the pushforward on the two arguments. -/
private theorem pushCochain_apply (g : J ≃ₗ[ℝ] J) (C : Cochains J) (x y : J) :
    pushCochain g C x y = g (C (g.symm x) (g.symm y)) := rfl

/-- Invariant averaging of the corrected orbit (t2-reset-bijective 4). -/
theorem averageOfOrbitCorrections (G : Subgroup (J ≃ₗ[ℝ] J))
    (hG : ∀ g ∈ G, g 1 = 1 ∧ (∀ x y, g (x * y) = g x * g y) ∧ ∀ x, ‖g x‖ = ‖x‖)
    (h : ∀ (B : Product J) (b D : ℝ), 0 ≤ b → 0 ≤ D →
      (∀ x y, B x y = B y x) → (∀ x, B 1 x = 0) →
      (∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖) →
      (∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) →
      ∀ g ∈ G, ∃ T : Module.End ℝ J, T 1 = 0 ∧
        (∀ x, ‖T x‖ ≤ 4 * classicalRotationCost * b * ‖x‖) ∧ ∀ x y,
          ‖B x y + coboundary T x y - orbitCochain g B x y‖ ≤
            derivationFactor * classicalRotationCost * D * ‖x‖ * ‖y‖) :
    AverageEstimate (J := J) (G : Set (J ≃ₗ[ℝ] J)) classicalRotationCost := by
  intro B b D hb hD hs he hB hF
  let u := fun g : G ↦ pushCochain g.val B.toContinuousBilinearMap
  choose T hT hnT hr using fun g : G ↦ h B b D hb hD hs he hB hF g.val g.prop
  let v := fun g : G ↦ LinearMap.toContinuousLinearMap (T g)
  have hn (g : G) : ∀ x, ‖g.val x‖ = ‖x‖ := (hG _ g.prop).2.2
  have hn' (g : G) : ∀ x, ‖g.val.symm x‖ = ‖x‖ := hn g⁻¹
  have hp (g k : G) (C : Cochains J) :
      pushCochain g.val (pushCochain k.val C) = pushCochain (g * k).val C := rfl
  have hle (g : G) (C : Cochains J) : ‖pushCochain g.val C‖ ≤ ‖C‖ := by
    apply ContinuousLinearMap.opNorm_le_bound₂ _ (norm_nonneg _)
    intro x y
    simpa only [pushCochain_apply, hn, hn'] using C.le_opNorm₂ (g.val.symm x) (g.val.symm y)
  have hnorm (g : G) (C : Cochains J) : ‖pushCochain g.val C‖ = ‖C‖ := by
    apply le_antisymm (hle g C)
    have hone : pushCochain (1 : G).val C = C := by ext x y; rfl
    simpa only [hp, inv_mul_cancel, hone] using hle g⁻¹ (pushCochain g.val C)
  obtain ⟨z, hz, hfix⟩ := Convex.exists_fixed_in_lifted_closedHull
    (fun g : G ↦ pushCochain g.val) u v
    (fun g ↦ (hle g _).trans (B.toContinuousBilinearMap.opNorm_le_bound₂ hb hB))
    (fun g ↦ (v g).opNorm_le_bound (by unfold classicalRotationCost; positivity) (hnT g))
    hnorm (fun g k ↦ ⟨g * k, ContinuousLinearMap.ext (hp g k)⟩)
    (fun g k ↦ ⟨g * k, hp g k _⟩)
  let Z := Cochains J × (J →L[ℝ] J)
  let e (x y : J) : Z →ₗ[ℝ] J :=
    { toFun := fun p ↦ p.1 x y, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  let l (x : J) : Z →ₗ[ℝ] J :=
    { toFun := fun p ↦ p.2 x, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  let m := LinearMap.mul ℝ J
  have bound (L : Z →ₗ[ℝ] J) (w : J) {r : ℝ} (H : ∀ g : G, ‖L (u g, v g) - w‖ ≤ r) :
      ‖L z - w‖ ≤ r :=
    Convex.norm_sub_le_on_closedHull (s := range fun g : G ↦ (u g, v g)) L w
      (fun _ ⟨g, hg⟩ ↦ hg ▸ H g) hz
  have zeroBound (L : Z →ₗ[ℝ] J) {r : ℝ} (H : ∀ g : G, ‖L (u g, v g)‖ ≤ r) : ‖L z‖ ≤ r := by
    simpa only [sub_zero] using bound L 0 (fun g ↦ by simpa only [sub_zero] using H g)
  have vanish (L : Z →ₗ[ℝ] J) (H : ∀ g : G, L (u g, v g) = 0) : L z = 0 :=
    norm_le_zero_iff.mp (zeroBound L (fun g ↦ by rw [H, norm_zero]))
  have hval (g : G) (x y : J) : u g x y = g.val (B (g.val.symm x) (g.val.symm y)) := rfl
  refine ⟨z.1.toLinearMap₁₂, z.2.toLinearMap, vanish (l 1) hT, fun x ↦ zeroBound (l x) (fun g ↦
    hnT g x), fun x y ↦ ?_, fun x y ↦ ?_, fun x ↦ ?_, fun x y ↦ ?_, fun x y ↦ ?_, ?_⟩
  · let k := l (x * y) - (m y).comp (l x) - (m x).comp (l y)
    have hk (p : Z) : k p = coboundary p.2.toLinearMap x y := by
      change p.2 (x * y) - y * p.2 x - x * p.2 y = _
      rw [mul_comm y, coboundary]
      rfl
    have hn' (p : Z) : ‖(e x y - k) p - B x y‖ =
        ‖B x y + coboundary p.2.toLinearMap x y - p.1 x y‖ := by
      rw [← norm_neg]
      congr 1
      change -(p.1 x y - k p - B x y) = _
      rw [hk]
      abel
    simpa only [hn', ContinuousLinearMap.toLinearMap₁₂_apply_apply_apply] using
      bound (e x y - k) (B x y) (fun g ↦ by
      rw [hn']
      simp only [v, LinearMap.coe_toContinuousLinearMap, hval]
      exact hr g x y)
  · apply sub_eq_zero.mp
    apply vanish (e x y - e y x)
    intro g
    simp only [LinearMap.sub_apply, e, LinearMap.coe_mk, AddHom.coe_mk, hval, hs (g.val.symm x),
      sub_self]
  · apply vanish (e 1 x)
    intro g
    change g.val (B (g.val.symm 1) (g.val.symm x)) = 0
    rw [show g.val.symm 1 = 1 from (hG _ (g⁻¹).prop).1, he, map_zero]
  · apply zeroBound (e x y)
    intro g
    change ‖g.val (B (g.val.symm x) (g.val.symm y))‖ ≤ _
    simpa only [hn, hn'] using hB (g.val.symm x) (g.val.symm y)
  · let F := e x ((x * x) * y) + (m x).comp (e (x * x) y) +
      (m x).comp ((m y).comp (e x x)) -
      (e (x * x) (x * y) + (m (x * y)).comp (e x x) + (m (x * x)).comp (e x y))
    have hF' (p : Z) : F p = firstVariation p.1.toLinearMap₁₂ x y := by
      simp only [F, m, e, firstVariation, LinearMap.add_apply, LinearMap.sub_apply,
        LinearMap.comp_apply, LinearMap.mul_apply', LinearMap.coe_mk, AddHom.coe_mk,
        ContinuousLinearMap.toLinearMap₁₂_apply_apply_apply, mul_comm y (p.1 x x),
        mul_comm (x * y) (p.1 x x)]
    rw [← hF' z]
    apply zeroBound F
    intro g
    have hm := (hG _ g.prop).2.1
    have hi : ∀ a b, g.val.symm (a * b) = g.val.symm a * g.val.symm b := (hG _ (g⁻¹).prop).2.1
    rw [hF']
    have hv : firstVariation (u g).toLinearMap₁₂ x y =
        g.val (firstVariation B (g.val.symm x) (g.val.symm y)) := by
      simp only [firstVariation, ContinuousLinearMap.toLinearMap₁₂_apply_apply_apply, hval, hi,
        map_sub, map_add, hm, LinearEquiv.apply_symm_apply]
    rw [hv, hn]
    simpa only [hn'] using hF (g.val.symm x) (g.val.symm y)
  · intro g hg x y
    exact (congrArg (fun C : Cochains J ↦ C (g x) (g y)) (hfix ⟨g, hg⟩)).symm.trans (by
      simp [pushCochain_apply])

end AlmostIdempotent.N2
