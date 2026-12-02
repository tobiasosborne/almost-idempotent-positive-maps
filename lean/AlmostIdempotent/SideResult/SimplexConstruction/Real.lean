/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexConstruction.Defs

/-!
# Hermitian restrictions of the simplex legs and competing projections

## Implementation notes
Hermitian inputs have real readout coordinates. On real diagonal inputs the Gram formula
bounds the error by summing the differences with the other coordinates in each row.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped CStarAlgebra ComplexOrder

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

/-- The restriction of a positive idempotent to hermitians, with codomain its fixed space. -/
noncomputable def fixedProjection {n : ℕ} {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P) :
    Herm n →ₗ[ℝ] fixed P where
  toFun x := ⟨⟨P x, h.positive.isSelfAdjoint_map x.2⟩, h.idem x⟩
  map_add' x y := Subtype.ext (Subtype.ext (map_add P (x : Mat n) (y : Mat n)))
  map_smul' a x := Subtype.ext (Subtype.ext (P.map_smul_of_tower a (x : Mat n)))

end AlmostIdempotent.SideResult
