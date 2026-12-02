/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.SignedLegs
public import Mathlib.Analysis.LocallyConvex.HahnBanach
public import Mathlib.Analysis.Normed.Module.Seminorm.Norm

/-!
# Repair of signed states

## Implementation notes
Apply Hahn–Banach to the subspace of pairs `(X + t • 1, -X + t • 1)` with the maximum norm.
The extension takes its full norm at `(1, 1)`, so the two coordinate functionals are positive.
Their difference is the original functional, and normalizing the first one gives the repair.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped NNReal

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- Shifting both signs of a hermitian operator captures the sum of the two norms. -/
private theorem shift_norm_le [Nontrivial (Op E)] (X : SA E) (t : ℝ) :
    ‖X‖ + |t| ≤ max ‖X + t • 1‖ ‖-X + t • 1‖ := by
  obtain ⟨l, hl, hn⟩ : ∃ l ∈ spectrum ℝ (X : Op E), |l| = ‖X‖ := by
    rcases CStarAlgebra.norm_or_neg_norm_mem_spectrum (X : Op E) X.prop with h | h
    · exact ⟨_, h, abs_of_nonneg (norm_nonneg _)⟩
    · exact ⟨_, h, by simp⟩
  have hneg : -l ∈ spectrum ℝ (-(X : Op E)) := by
    rw [← spectrum.neg_eq]
    simpa using hl
  have shift (Y : SA E) (z : ℝ) (hz : z ∈ spectrum ℝ (Y : Op E)) :
      |z + t| ≤ ‖Y + t • 1‖ := by
    have hmem := (spectrum.add_mem_add_iff (s := t)).mpr hz
    have hn' := spectrum.norm_le_norm_of_mem hmem
    simpa [Real.norm_eq_abs, Algebra.algebraMap_eq_smul_one, add_comm] using hn'
  have hp := (shift X l hl).trans (le_max_left _ ‖-X + t • 1‖)
  have hm := (shift (-X) (-l) hneg).trans (le_max_right ‖X + t • 1‖ _)
  rw [← hn]
  rcases le_total 0 l with h | h <;> rcases le_total 0 t with ht | ht
  · rw [abs_of_nonneg h, abs_of_nonneg ht]
    exact (le_abs_self _).trans hp
  · rw [abs_of_nonneg h, abs_of_nonpos ht]
    linarith [(neg_le_abs (-l + t)).trans hm]
  · rw [abs_of_nonpos h, abs_of_nonneg ht]
    exact (le_abs_self _).trans hm
  · rw [abs_of_nonpos h, abs_of_nonpos ht]
    linarith [(neg_le_abs (l + t)).trans hp]

/-- Order intervals bounded by scalar multiples of the unit bound positive functionals. -/
private theorem positive_norm_bound (g : SA E →ₗ[ℝ] ℝ) (hg : ∀ X, 0 ≤ X → 0 ≤ g X)
    (X : SA E) : |g X| ≤ g 1 * ‖X‖ := by
  have monotone_g : Monotone g := by
    intro x y hxy
    simpa only [map_sub, sub_nonneg] using hg (y - x) (sub_nonneg.mpr hxy)
  have hupper : X ≤ ‖X‖ • (1 : SA E) := by
    change (X : Op E) ≤ ‖X‖ • (1 : Op E)
    rw [← Algebra.algebraMap_eq_smul_one]
    exact X.prop.le_algebraMap_norm_self
  have hlower : -(‖X‖ • (1 : SA E)) ≤ X := by
    change -(‖X‖ • (1 : Op E)) ≤ (X : Op E)
    rw [← Algebra.algebraMap_eq_smul_one]
    exact X.prop.neg_algebraMap_norm_le_self
  have hl := monotone_g hlower
  have hh := monotone_g hupper
  simp only [map_neg, map_smul, smul_eq_mul] at hl hh
  rw [mul_comm]
  exact abs_le.mpr ⟨hl, hh⟩

/-- Decompose the signed functional into positive coordinate restrictions of a norm-preserving
extension on a pair of hermitian spaces. -/
private theorem positive_decomposition (f : SA E →ₗ[ℝ] ℝ) (hu : f 1 = 1) {a : ℝ}
    (ha : 0 ≤ a) (hf : ∀ X, |f X| ≤ (1 + a) * ‖X‖) :
    ∃ gp gm : SA E →ₗ[ℝ] ℝ, f = gp - gm ∧ gp 1 = 1 + a / 2 ∧ gm 1 = a / 2 ∧
      (∀ X, 0 ≤ X → 0 ≤ gp X) ∧ (∀ X, 0 ≤ X → 0 ≤ gm X) := by
  have h1 : (1 : SA E) ≠ 0 := by
    intro hz
    rw [hz, map_zero] at hu
    norm_num at hu
  let : Nontrivial (Op E) := ⟨⟨1, 0, fun h ↦ h1 (Subtype.ext h)⟩⟩
  let d : SA E × ℝ →ₗ[ℝ] SA E × SA E :=
    { toFun := fun x ↦ (x.1 + x.2 • 1, -x.1 + x.2 • 1)
      map_add' := by
        intro x y
        ext <;> simp only [Prod.fst_add, Prod.snd_add, add_smul, neg_add] <;> abel_nf
      map_smul' := by
        intro t x
        simp [smul_add, smul_smul, smul_neg] }
  have hd : Function.Injective d := by
    rintro ⟨X, t⟩ ⟨Y, u⟩ h
    have hleft : X + t • (1 : SA E) = Y + u • 1 := congrArg Prod.fst h
    have hright : -X + t • (1 : SA E) = -Y + u • 1 := congrArg Prod.snd h
    have hs : (t - u) • (1 : SA E) = 0 := by
      have hsum := congrArg₂ (· + ·) hleft hright
      have heq : (2 : ℝ) • ((t - u) • (1 : SA E)) = 0 := by
        calc
          _ = (X + t • 1 + (-X + t • 1)) - (Y + u • 1 + (-Y + u • 1)) := by module
          _ = 0 := sub_eq_zero.mpr hsum
      exact (smul_eq_zero.mp heq).resolve_left (by norm_num)
    have htu : t = u := sub_eq_zero.mp ((smul_eq_zero.mp hs).resolve_right h1)
    exact Prod.ext (add_right_cancel (by simpa only [htu] using hleft)) htu
  let e := LinearEquiv.ofInjective d hd
  let l : SA E × ℝ →ₗ[ℝ] ℝ :=
    f.comp (LinearMap.fst ℝ (SA E) ℝ) + (1 + a) • LinearMap.snd ℝ (SA E) ℝ
  have hl (x : SA E × ℝ) : |l x| ≤ (1 + a) * ‖d x‖ := by
    change |f x.1 + (1 + a) * x.2| ≤ (1 + a) * max ‖x.1 + x.2 • 1‖ ‖-x.1 + x.2 • 1‖
    calc
      _ ≤ |f x.1| + |(1 + a) * x.2| := abs_add_le _ _
      _ ≤ (1 + a) * (‖x.1‖ + |x.2|) := by
        rw [mul_add, abs_mul, abs_of_nonneg (by positivity : 0 ≤ 1 + a)]
        exact add_le_add (hf x.1) le_rfl
      _ ≤ _ := mul_le_mul_of_nonneg_left (shift_norm_le x.1 x.2) (by positivity)
  let c₀ : ℝ≥0 := ⟨1 + a, by positivity⟩
  have hl' (x : LinearMap.range d) :
      (l.comp e.symm.toLinearMap) x ≤ (c₀ • normSeminorm ℝ (SA E × SA E)) x := by
    change l (e.symm x) ≤ (1 + a) * ‖(x : SA E × SA E)‖
    have hle := (le_abs_self _).trans (hl (e.symm x))
    simpa only [LinearEquiv.ofInjective_symm_apply, e] using hle
  obtain ⟨g, hg, hgb⟩ := Module.Dual.exists_extension_of_le_seminorm_real
    (LinearMap.range d) (l.comp e.symm.toLinearMap) hl'
  have hext (x : SA E × ℝ) : g (d x) = l x := by
    simpa only [LinearEquiv.ofInjective_apply, LinearMap.comp_apply, LinearEquiv.coe_coe,
      LinearEquiv.symm_apply_apply, e] using hg (e x)
  have hgu : g (1, 1) = 1 + a := by simpa [d, l] using hext (0, 1)
  have hgd (X : SA E) : g (X, -X) = f X := by simpa [d, l] using hext (X, 0)
  have hpos (X Y : SA E) (hX : 0 ≤ X) (hY : 0 ≤ Y) : 0 ≤ g (X, Y) := by
    let c := max ‖X‖ ‖Y‖
    have hc : 0 ≤ c := (norm_nonneg X).trans (le_max_left _ _)
    have hdiff (Z : SA E) (hZ : 0 ≤ Z) (hZ' : ‖Z‖ ≤ c) : ‖c • (1 : SA E) - Z‖ ≤ c := by
      change ‖c • (1 : Op E) - (Z : Op E)‖ ≤ c
      rw [← Algebra.algebraMap_eq_smul_one]
      have hz := (CStarAlgebra.norm_le_iff_le_algebraMap (Z : Op E) hc hZ).mp hZ'
      exact (CStarAlgebra.norm_le_iff_le_algebraMap _ hc (sub_nonneg.mpr hz)).mpr
        (sub_le_self _ hZ)
    have hn : ‖c • ((1, 1) : SA E × SA E) - (X, Y)‖ ≤ c :=
      max_le (hdiff X hX (le_max_left _ _)) (hdiff Y hY (le_max_right _ _))
    have hb := (le_abs_self _).trans (hgb (c • (1, 1) - (X, Y)))
    change g (c • (1, 1) - (X, Y)) ≤ (1 + a) * ‖c • ((1, 1) : SA E × SA E) - (X, Y)‖ at hb
    have hb' := hb.trans (mul_le_mul_of_nonneg_left hn (by positivity : 0 ≤ 1 + a))
    rw [map_sub, map_smul, smul_eq_mul, hgu, mul_comm c] at hb'
    linarith
  let gp := g.comp (LinearMap.inl ℝ (SA E) (SA E))
  let gm := g.comp (LinearMap.inr ℝ (SA E) (SA E))
  have hsum : gp 1 + gm 1 = 1 + a := by
    simpa [gp, gm] using ((map_add g ((1, 0) : SA E × SA E) (0, 1)).symm.trans
      (show g ((1, 0) + (0, 1)) = 1 + a by simpa using hgu))
  have hsub (X : SA E) : gp X - gm X = f X := by
    simpa [gp, gm] using ((map_sub g (X, 0) (0, X)).symm.trans
      (show g ((X, 0) - (0, X)) = f X by simpa using hgd X))
  refine ⟨gp, gm, LinearMap.ext fun X ↦ (hsub X).symm, ?_, ?_,
    fun X hX ↦ hpos X 0 hX le_rfl, fun X hX ↦ hpos 0 X le_rfl hX⟩ <;>
    linarith [hsub 1, hu]

/-- Repair a unital real functional of norm at most 1+a at cost a.
`t3-repair-sums` ⟨1⟩4 ⟨2⟩1 and `t3-repair-comm` decoder step. -/
theorem stateRepair (f : SA E →ₗ[ℝ] ℝ) (hu : f 1 = 1) {a : ℝ} (ha : 0 ≤ a)
    (hf : ∀ X, |f X| ≤ (1 + a) * ‖X‖) :
    ∃ σ : SA E →ₗ[ℝ] ℝ, σ 1 = 1 ∧ (∀ X, 0 ≤ X → 0 ≤ σ X) ∧ Close a σ f := by
  obtain ⟨gp, gm, hf', hp1, hm1, hp, hm⟩ := positive_decomposition f hu ha hf
  have hc : 0 < 1 + a / 2 := by positivity
  let σ : SA E →ₗ[ℝ] ℝ := (1 + a / 2)⁻¹ • gp
  have hσ1 : σ 1 = 1 := by
    change (1 + a / 2)⁻¹ * gp 1 = 1
    rw [hp1, inv_mul_cancel₀ hc.ne']
  have hσpos (X : SA E) (hX : 0 ≤ X) : 0 ≤ σ X :=
    mul_nonneg (inv_nonneg.mpr hc.le) (hp X hX)
  refine ⟨σ, hσ1, hσpos, fun X ↦ ?_⟩
  have heq : σ X - f X = gm X - (a / 2) * σ X := by
    have hg : (1 + a / 2) * σ X = gp X := by
      change (1 + a / 2) * ((1 + a / 2)⁻¹ * gp X) = gp X
      rw [← mul_assoc, mul_inv_cancel₀ hc.ne', one_mul]
    rw [hf']
    change σ X - (gp X - gm X) = _
    linarith
  rw [heq, Real.norm_eq_abs]
  calc
    _ ≤ |gm X| + |(a / 2) * σ X| := abs_sub _ _
    _ ≤ a / 2 * ‖X‖ + a / 2 * ‖X‖ := by
      rw [abs_mul, abs_of_nonneg (by positivity : 0 ≤ a / 2)]
      have hgm := positive_norm_bound gm hm X
      have hs := positive_norm_bound σ hσpos X
      rw [hm1] at hgm
      rw [hσ1, one_mul] at hs
      exact add_le_add hgm (mul_le_mul_of_nonneg_left hs (by positivity))
    _ = _ := by ring

end AlmostIdempotent.Factorization
