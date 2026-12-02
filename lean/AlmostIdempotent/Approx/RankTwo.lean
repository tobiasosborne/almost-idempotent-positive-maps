/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.RankTwo.Recognition
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.Bilinear
import Mathlib.Tactic.Module

/-!
# Spin factor recognition (t2-rank2)

The endpoint dimensions concern the spectral ranges, including when the middle range is zero.

## Implementation notes

The vector form is first constructed on the product of the symmetry coordinate and the
middle range. Its image in the ambient space gives the complement in `rankTwoForm`.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e p : A} {ε δ : ℝ}

/-- Unique scalar, symmetry and half-space coordinates (t2-rank2 1–2). -/
theorem rankTwoCoordinates (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1) :
    ∃ c : A ≃ₗ[ℝ] (ℝ × ℝ × (halfCluster (m p)).range), ∀ x,
      x = (c x).1 • e + (c x).2.1 • ((2 : ℝ) • p - e) + ((c x).2.2 : A) ∧
      |(c x).1| + |(c x).2.1| ≤ 6 * ‖x‖ ∧ ‖(c x).2.2‖ ≤ 3 * ‖x‖ := by
  let W := (halfCluster (m p)).range
  let f : (ℝ × ℝ × W) →ₗ[ℝ] A :=
    { toFun := fun y ↦ y.1 • e + y.2.1 • RankTwo.symm e p + (y.2.2 : A)
      map_add' := by intros; simp [add_smul]; abel
      map_smul' := by intros; simp [smul_add, smul_smul] }
  have hf : Function.Injective f := by
    apply LinearMap.ker_eq_bot.mp
    rw [LinearMap.ker_eq_bot']
    rintro ⟨a, b, w⟩ h
    obtain ⟨hab, hw⟩ := RankTwo.synthesis_bounds H hz ho a b w
    change a • e + b • RankTwo.symm e p + (w : A) = 0 at h
    simp only [h, norm_zero, mul_zero] at hab hw
    have ha := abs_eq_zero.mp (le_antisymm (by linarith [abs_nonneg b]) (abs_nonneg a))
    have hb := abs_eq_zero.mp (le_antisymm (by linarith [abs_nonneg a]) (abs_nonneg b))
    simp [ha, hb, norm_le_zero_iff.mp hw]
  have hdim := f.finrank_le_finrank_of_injective hf
  have hupper := RankTwo.finrank_le (m p)
  rw [hz, ho] at hupper
  have heq : Module.finrank ℝ (ℝ × ℝ × W) = Module.finrank ℝ A := by
    refine le_antisymm hdim ?_
    simpa [Module.finrank_prod, W] using hupper
  let u := LinearEquiv.ofBijective f
    ⟨hf, (LinearMap.injective_iff_surjective_of_finrank_eq_finrank heq).mp hf⟩
  refine ⟨u.symm, fun x ↦ ?_⟩
  obtain ⟨y, rfl⟩ := u.surjective x
  simp only [u.symm_apply_apply]
  exact ⟨rfl, RankTwo.synthesis_bounds H hz ho y.1 y.2.1 y.2.2⟩

/-- The vector form in the coordinates used to synthesize the spin isomorphism. The
first-coordinate estimate also supplies a norm test on the two signed directions. -/
private theorem rankTwoFrame (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1) :
    let V := ℝ × (halfCluster (m p)).range
    ∃ (u : (ℝ × V) ≃ₗ[ℝ] A) (g : V →ₗ[ℝ] V →ₗ[ℝ] ℝ),
      u (1, 0) = e ∧ (∀ a v, |a| ≤ 6 * ‖u (a, v)‖) ∧
      (∀ x y, g x y = g y x) ∧ (∀ x, x ≠ 0 → 0 < g x x) ∧ ∀ x : V,
        |g x x - ‖u (0, x)‖ ^ 2| ≤ spinFormBound * (ε + δ) * ‖u (0, x)‖ ^ 2 ∧
        ‖m (u (0, x)) (u (0, x)) - g x x • e‖ ≤
          spinSquareBound * (ε + δ) * ‖u (0, x)‖ ^ 2 := by
  let W := (halfCluster (m p)).range
  let V := ℝ × W
  obtain ⟨c, hc⟩ := rankTwoCoordinates H hz ho
  let l : A →ₗ[ℝ] ℝ := (LinearMap.fst ℝ ℝ V).comp c.toLinearMap
  have hl (x : A) : ∃ (b : ℝ) (z : W), x = l x • e + b • RankTwo.symm e p + (z : A) :=
    ⟨_, _, (hc x).1⟩
  have hu (a : ℝ) (b : ℝ) (w : W) :
      c.symm (a, b, w) = a • e + b • RankTwo.symm e p + (w : A) := by
    simpa only [c.apply_symm_apply] using (hc (c.symm (a, b, w))).1
  let t := LinearMap.fst ℝ ℝ W
  let w := W.subtype.comp (LinearMap.snd ℝ ℝ W)
  let g : V →ₗ[ℝ] V →ₗ[ℝ] ℝ :=
    (LinearMap.mul ℝ ℝ).compl₁₂ t t + (m.compl₁₂ w w).compr₂ l
  have hg (x y : V) : g x y = x.1 * y.1 + l (m (x.2 : A) y.2) := rfl
  have hs (x : V) : ‖m (c.symm (0, x)) (c.symm (0, x)) - g x x • e‖ ≤
      spinSquareBound * (ε + δ) * ‖c.symm (0, x)‖ ^ 2 := by
    rcases x with ⟨b, w⟩
    simpa only [hu, zero_smul, zero_add, hg] using RankTwo.vector_square H hz ho l hl b w
  refine ⟨c.symm, g, ?_, ?_, ?_, ?_, ?_⟩
  · change c.symm (1, 0, (0 : W)) = e
    simpa using hu 1 0 0
  · intro a v
    have hh := (hc (c.symm (a, v))).2.1
    rw [c.apply_symm_apply] at hh
    linarith [abs_nonneg v.1]
  · intro x y
    rw [hg, hg, mul_comm, H.algebra.comm]
  · intro x hx
    apply (RankTwo.square_value H _ _ (hs x)).1
    simpa using hx
  · intro x
    exact ⟨(RankTwo.square_value H _ _ (hs x)).2, hs x⟩

/-- Near-scalar squares on the codimension-one vector part (t2-rank2 3–4).
The positive form gives an exact Euclidean structure with controlled squared length. -/
theorem rankTwoForm (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1) :
    ∃ (V : Submodule ℝ A) (g : V →ₗ[ℝ] V →ₗ[ℝ] ℝ), IsCompl (Submodule.span ℝ {e}) V ∧
      (∀ x y, g x y = g y x) ∧ (∀ x, x ≠ 0 → 0 < g x x) ∧ ∀ x : V,
        |g x x - ‖x‖ ^ 2| ≤ spinFormBound * (ε + δ) * ‖x‖ ^ 2 ∧
          ‖m x x - g x x • e‖ ≤ spinSquareBound * (ε + δ) * ‖x‖ ^ 2 := by
  let V := ℝ × (halfCluster (m p)).range
  obtain ⟨u, g, hu, _, hg, hp, hs⟩ := rankTwoFrame H hz ho
  let f : V →ₗ[ℝ] A := u.toLinearMap.comp (LinearMap.inr ℝ ℝ V)
  let v := LinearEquiv.ofInjective f (u.injective.comp LinearMap.inr_injective)
  refine ⟨f.range, g.compl₁₂ v.symm.toLinearMap v.symm.toLinearMap, ?_, ?_, ?_, ?_⟩
  · constructor
    · rw [Submodule.disjoint_def]
      intro x hx hV
      obtain ⟨a, rfl⟩ := Submodule.mem_span_singleton.mp hx
      obtain ⟨y, hy⟩ := hV
      have hh : u (0, y) = u (a, 0) := by
        change u (0, y) = a • e at hy
        rw [← hu, ← map_smul] at hy
        simpa only [Prod.smul_mk, smul_eq_mul, mul_one, smul_zero] using hy
      have ha := congrArg Prod.fst (u.injective hh)
      change 0 = a at ha
      simp [← ha]
    · rw [codisjoint_iff, eq_top_iff]
      intro x _
      obtain ⟨⟨a, y⟩, rfl⟩ := u.surjective x
      apply Submodule.mem_sup.mpr
      refine ⟨a • e, Submodule.smul_mem _ _ (Submodule.subset_span (by simp)), f y, ⟨y, rfl⟩, ?_⟩
      rw [← hu, ← map_smul]
      change u (a • (1, 0)) + u (0, y) = _
      rw [← map_add]
      simp
  · exact fun x y ↦ hg (v.symm x) (v.symm y)
  · exact fun x hx ↦ hp (v.symm x) (by simpa using hx)
  · intro x
    obtain ⟨y, rfl⟩ := v.surjective x
    simp only [LinearMap.compl₁₂_apply, LinearEquiv.coe_coe, v.symm_apply_apply]
    have heq : (v y : A) = u (0, y) := LinearEquiv.ofInjective_apply ..
    change _ ∧ ‖m (v y : A) (v y) - _‖ ≤ _
    simpa only [Submodule.norm_coe, ← heq] using hs y

/-- Polarize the half-space square and identify the spin norm (t2-rank2 3–5). -/
theorem rankTwo (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1) :
    Models (SpinFactor (1 + Module.finrank ℝ (halfCluster (m p)).range))
      (spinFactorBound * (ε + δ)) m e := by
  let V := ℝ × (halfCluster (m p)).range
  let n := Module.finrank ℝ V
  have hn : n = 1 + Module.finrank ℝ (halfCluster (m p)).range := by
    simp [n, V, Module.finrank_prod]
  rw [← hn]
  obtain ⟨u, g, hu, hc, hg, hp, hs⟩ := rankTwoFrame H hz ho
  obtain ⟨U, hU⟩ := g.exists_euclideanEquiv_of_posDef hg hp
  let P : SpinFactor n ≃ₗ[ℝ] (ℝ × EuclideanSpace ℝ (Fin n)) :=
    { SpinFactor.equivProd n with
      map_add' := fun _ _ ↦ rfl
      map_smul' := fun _ _ ↦ rfl }
  let F := (P.trans ((LinearEquiv.refl ℝ ℝ).prodCongr U)).trans u
  let T : EuclideanSpace ℝ (Fin n) →ₗ[ℝ] A :=
    u.toLinearMap.comp ((LinearMap.inr ℝ ℝ V).comp U.toLinearMap)
  have heq (a : ℝ) (x : EuclideanSpace ℝ (Fin n)) :
      u (a, U x) = a • e + T x := by
    rw [← hu, ← map_smul]
    change _ = u (a • (1, 0)) + u (0, U x)
    rw [← map_add]
    simp
  have hF (x : SpinFactor n) : F x = x.scalar • e + T x.vec := heq ..
  have hvec (x : EuclideanSpace ℝ (Fin n)) := hs (U x)
  simp only [hU, real_inner_self_eq_norm_sq] at hvec
  have hbound := RankTwo.euclidean_bounds H T (fun x ↦ (hvec x).1) (fun x ↦ (hvec x).2)
  have hscalar (a : ℝ) (x : EuclideanSpace ℝ (Fin n)) : |a| ≤ 6 * ‖a • e + T x‖ := by
    simpa only [heq] using hc a (U x)
  have hnorm := RankTwo.spin_norm H T hscalar hbound
  refine ⟨F, ?_, ?_, ?_, ?_⟩
  · change F 1 = e
    simp [hF]
  · intro x
    change (1 - spinFactorBound * (ε + δ)) * (|x.scalar| + ‖x.vec‖) ≤ ‖F x‖
    rw [hF]
    exact (hnorm x.scalar x.vec).1
  · intro x
    change ‖F x‖ ≤ (1 + spinFactorBound * (ε + δ)) * (|x.scalar| + ‖x.vec‖)
    rw [hF]
    exact (hnorm x.scalar x.vec).2
  · intro x y
    change ‖m (F x) (F y) - F (x * y)‖ ≤ _
    have hid : m (F x) (F y) - F (x * y) =
        m (T x.vec) (T y.vec) - inner ℝ x.vec y.vec • e := by
      simp only [hF, SpinFactor.mul_scalar, SpinFactor.mul_vec, map_add, map_smul,
        LinearMap.add_apply, LinearMap.smul_apply, H.unit _, H.algebra.comm (T x.vec) e]
      module
    rw [hid]
    refine (RankTwo.vector_product H T (fun z ↦ (hbound z).2) x.vec y.vec).trans ?_
    have hnon : 0 ≤ spinFactorBound * (ε + δ) := by
      unfold spinFactorBound
      have hh := add_nonneg (RankTwo.defects H).1 (RankTwo.defects H).2.1
      positivity
    change _ ≤ spinFactorBound * (ε + δ) * (|x.scalar| + ‖x.vec‖) * (|y.scalar| + ‖y.vec‖)
    gcongr <;> linarith [abs_nonneg x.scalar, abs_nonneg y.scalar]

end AlmostIdempotent.N2
