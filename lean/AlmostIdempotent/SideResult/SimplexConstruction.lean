/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexConstruction.Defs

/-!
# The simplex measure-and-prepare channel

## Implementation notes
The legs are completely positive maps into and out of the complex diagonal algebra.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped CStarAlgebra ComplexOrder

/-- Obtain A and B from the regular simplex frame, `s-simplex` ⟨1⟩1 ⟨2⟩1. -/
theorem simplexLegs (n : ℕ) (hn : 256 ≤ n) : Nonempty (SimplexLegs n) := by
  sorry

/-- Amplified defect estimate for AB by the absolute row sums of I−BA, ⟨2⟩2. -/
theorem simplexChannel {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n) :
    ∃ Ψ : Mat (n - 1) →CP Mat (n - 1), (∀ X, Ψ X = p.A (p.B X)) ∧ Ψ 1 = 1 ∧
      ∀ (k : ℕ) (M : CStarMatrix (Fin k) (Fin k) (Mat (n - 1))),
        ‖M.map (fun X ↦ Ψ (Ψ X) - Ψ X)‖ ≤ 2 / (n : ℝ) * ‖M‖ := by
  sorry

namespace SimplexLegs

variable {n : ℕ} (p : SimplexLegs n)

/-- Real restriction of the preparation leg. -/
noncomputable def prepare : (Fin n → ℝ) →ₗ[ℝ] Herm (n - 1) :=
  let J : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℂ) :=
    LinearMap.pi fun i : Fin n ↦ Complex.ofRealAm.toLinearMap.comp (LinearMap.proj i)
  ((p.A.toLinearMap.restrictScalars ℝ).comp J).codRestrict (selfAdjoint.submodule ℝ _) fun a ↦
    (show IsSelfAdjoint (fun i ↦ (a i : ℂ)) by ext; simp [Pi.star_apply]).map' p.A

/-- Real readout of a hermitian input. -/
noncomputable def readout : Herm (n - 1) →ₗ[ℝ] (Fin n → ℝ) :=
  let L := (p.B.toLinearMap.restrictScalars ℝ).comp (selfAdjoint.submodule ℝ (Mat (n - 1))).subtype
  LinearMap.pi fun i ↦ Complex.reLm.comp (((LinearMap.proj i : (Fin n → ℂ) →ₗ[ℝ] ℂ)).comp L)

/-- Every readout coordinate on a hermitian input is real. -/
theorem ofReal_readout (x : Herm (n - 1)) (i : Fin n) : (p.readout x i : ℂ) = p.B x i :=
  RCLike.conj_eq_iff_re.mp (congrFun (x.2.map' p.B).star_eq i)

/-- The real legs compute the original channel on hermitians. -/
theorem prepare_readout (x : Herm (n - 1)) : (p.prepare (p.readout x) : Mat _) = p.A (p.B x) :=
  congrArg p.A (funext (p.ofReal_readout x))

/-- The diagonal round trip restricted to real inputs. -/
theorem gram_real (a : Fin n → ℝ) (i : Fin n) : p.readout (p.prepare a) i =
    (1 - 1 / ((n : ℝ)-1)) * a i + (∑ j, a j) / ((n : ℝ) * (n - 1)) := by
  apply Complex.ofReal_injective
  rw [p.ofReal_readout]
  change p.B (p.A _) i = _
  rw [p.gram]
  push_cast
  rfl

/-- Write a row of the Gram error as a sum of the differences with the other coordinates. -/
theorem gram_error (hn : 256 ≤ n) (a : Fin n → ℝ) :
    ‖p.readout (p.prepare a) - a‖ ≤ 2 / (n : ℝ) * ‖a‖ := by
  have hn' : 256 ≤ (n : ℝ) := by exact_mod_cast hn
  have hn₀ : 0 < (n : ℝ) := by linarith
  have hpos : 0 < (n : ℝ) * (n - 1) := mul_pos hn₀ (by linarith)
  apply (pi_norm_le_iff_of_nonneg (by positivity)).mpr
  intro i
  let s := Finset.univ.erase i
  have hi : i ∈ (Finset.univ : Finset (Fin n)) := Finset.mem_univ _
  have hcard : (s.card : ℝ) = n - 1 := by
    simp [s, Finset.card_erase_of_mem hi, Nat.cast_sub (show 1 ≤ n by omega)]
  have heq : p.readout (p.prepare a) i - a i =
      (∑ j ∈ s, (a j - a i)) / ((n : ℝ) * (n - 1)) := by
    rw [p.gram_real, ← Finset.sum_erase_add _ _ hi, Finset.sum_sub_distrib,
      Finset.sum_const, nsmul_eq_mul, hcard]
    field_simp [ne_of_gt (show 0 < (n : ℝ) by linarith),
      ne_of_gt (show 0 < (n : ℝ)-1 by linarith)]
    ring
  change ‖p.readout (p.prepare a) i - a i‖ ≤ _
  rw [heq, norm_div, Real.norm_of_nonneg hpos.le, div_le_iff₀ hpos]
  calc
    _ ≤ ∑ j ∈ s, ‖a j - a i‖ := norm_sum_le _ _
    _ ≤ ∑ _j ∈ s, (‖a‖ + ‖a‖) := Finset.sum_le_sum fun j _ ↦
      (norm_sub_le _ _).trans (add_le_add (norm_le_pi_norm a j) (norm_le_pi_norm a i))
    _ = _ := by
      rw [Finset.sum_const, nsmul_eq_mul, hcard]
      field_simp
      ring

/-- Unital positivity bounds each real leg on the self-adjoint unit ball. -/
private theorem norm_real_leg {A B : Type*} [CStarAlgebra A] [PartialOrder A] [StarOrderedRing A]
    [CStarAlgebra B] [PartialOrder B] [StarOrderedRing B]
    (T : A →CP B) (hT : T 1 = 1) (h₁ : ‖(1 : B)‖ ≤ 1) {x : A} (hx : IsSelfAdjoint x) :
    ‖T x‖ ≤ ‖x‖ := by
  have hscalar : T (algebraMap ℝ A ‖x‖) = ‖x‖ • (1 : B) := by
    rw [Algebra.algebraMap_eq_smul_one]
    exact (T.toLinearMap.map_smul_of_tower _ _).trans (congrArg (‖x‖ • ·) hT)
  have hlo := OrderHomClass.mono T hx.neg_algebraMap_norm_le_self
  have hhi := OrderHomClass.mono T hx.le_algebraMap_norm_self
  rw [map_neg, hscalar] at hlo
  rw [hscalar] at hhi
  have hh := IsSelfAdjoint.norm_le_max_of_le_of_le hlo hhi (hx.map' T)
  simp only [norm_neg, max_self, norm_smul, norm_norm] at hh
  exact hh.trans ((mul_le_mul_of_nonneg_left h₁ (norm_nonneg _)).trans_eq (mul_one _))

/-- Preparation contracts the real diagonal norm. -/
theorem norm_prepare (a : Fin n → ℝ) : ‖p.prepare a‖ ≤ ‖a‖ := by
  apply (norm_real_leg p.A p.A_unit ContinuousLinearMap.norm_id_le
    (show IsSelfAdjoint (fun i ↦ (a i : ℂ)) by ext; simp [Pi.star_apply])).trans
  exact (pi_norm_le_iff_of_nonneg (norm_nonneg _)).mpr fun i ↦
    (Complex.norm_real _).le.trans (norm_le_pi_norm a i)

/-- Readout contracts the hermitian norm, including on an empty diagonal. -/
theorem norm_readout (x : Herm (n - 1)) : ‖p.readout x‖ ≤ ‖x‖ := by
  have h₁ : ‖(1 : Fin n → ℂ)‖ ≤ 1 :=
    (pi_norm_le_iff_of_nonneg zero_le_one).mpr fun _ ↦ (norm_one (α := ℂ)).le
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).mpr
  exact fun i ↦ (Complex.abs_re_le_norm _).trans
    ((norm_le_pi_norm (p.B x) i).trans (norm_real_leg p.B p.B_unit h₁ x.2))

end SimplexLegs

/-- AD⁻¹B on hermitians is a rank-n idempotent near AB, `s-simplex` ⟨1⟩2. -/
theorem simplexProjection {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n) :
    ∃ Q : Herm (n - 1) →ₗ[ℝ] Herm (n - 1), (∀ x, Q (Q x) = Q x) ∧
      Module.finrank ℝ (LinearMap.range Q) = n ∧
      ∀ x, ‖(Q x : Mat (n - 1)) - p.A (p.B x)‖ ≤ 2 / ((n : ℝ) - 2) * ‖x‖ := by
  let D := p.readout.comp p.prepare
  have hn' : 256 ≤ (n : ℝ) := by exact_mod_cast hn
  have hn₀ : 0 < (n : ℝ) := by linarith
  have hsmall : 2 / (n : ℝ) < 1 := (div_lt_iff₀ hn₀).mpr (by linarith)
  have inj : Function.Injective D := by
    apply (injective_iff_map_eq_zero _).2
    intro a ha
    by_contra hne
    have H := p.gram_error hn a
    change ‖D a - a‖ ≤ _ at H
    rw [ha, zero_sub, norm_neg] at H
    exact (not_lt_of_ge H) (by simpa using mul_lt_mul_of_pos_right hsmall (norm_pos_iff.mpr hne))
  let e := LinearEquiv.ofInjectiveEndo D inj
  let Q := p.prepare.comp (e.symm.toLinearMap.comp p.readout)
  have fix (a : Fin n → ℝ) : Q (p.prepare a) = p.prepare a :=
    congrArg p.prepare (e.symm_apply_apply a)
  refine ⟨Q, fun x ↦ fix _, ?_, ?_⟩
  · have eqr : LinearMap.range Q = LinearMap.range p.prepare := by
      ext x
      constructor
      · rintro ⟨y, rfl⟩
        exact ⟨_, rfl⟩
      · rintro ⟨a, rfl⟩
        exact ⟨_, fix a⟩
    rw [eqr, LinearMap.finrank_range_of_inj (show Function.Injective p.prepare from
      fun x y h ↦ inj (congrArg p.readout h))]
    exact Module.finrank_pi ℝ
  · intro x
    let a := e.symm (p.readout x)
    have ha : D a = p.readout x := e.apply_symm_apply _
    have H := p.gram_error hn a
    change ‖D a - a‖ ≤ _ at H
    rw [ha, norm_sub_rev] at H
    have bound := norm_sub_le_norm_sub_add_norm_sub a (p.readout x) 0
    simp only [sub_zero] at bound
    rw [← p.prepare_readout]
    change ‖p.prepare a - p.prepare (p.readout x)‖ ≤ _
    rw [← map_sub]
    apply (p.norm_prepare _).trans
    rw [div_mul_eq_mul_div, le_div_iff₀ (by linarith : 0 < (n : ℝ)-2)]
    rw [div_mul_eq_mul_div, le_div_iff₀ hn₀] at H
    nlinarith [mul_le_mul_of_nonneg_right bound hn₀.le,
      mul_le_mul_of_nonneg_right (p.norm_readout x) (show (0:ℝ) ≤ 2 by norm_num)]

end AlmostIdempotent.SideResult
