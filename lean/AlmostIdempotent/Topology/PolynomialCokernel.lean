/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskFactor
public import Mathlib.LinearAlgebra.FreeModule.Finite.Quotient
public import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
public import Mathlib.RingTheory.AdjoinRoot
import Mathlib.Analysis.Complex.Polynomial.Basic

/-!
# Dimension of the interior part of a polynomial matrix cokernel

## Implementation notes

We present the cokernel modulo a scalar polynomial by adjoining its multiples to
the image before taking the quotient. In Smith coordinates these two sets of
relations generate the greatest common divisor in each coordinate.
-/

@[expose] public section

open Module Polynomial
open scoped Pointwise

namespace Matrix

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Relations for the cokernel of a polynomial matrix reduced modulo a scalar. -/
noncomputable def polyRelations (M : Matrix ι ι ℂ[X]) (q : ℂ[X]) :
    Submodule ℂ[X] (ι → ℂ[X]) := LinearMap.range M.mulVecLin ⊔ q • ⊤

/-- The diagonal entries giving the image ideal in Smith coordinates have product
associated to the determinant of the presenting matrix. -/
private theorem exists_smith_coordinates (M : Matrix ι ι ℂ[X]) (hM : M.det ≠ 0) :
    ∃ (b : Basis ι ℂ[X] (ι → ℂ[X])) (a : ι → ℂ[X]),
      Associated M.det (∏ i, a i) ∧ (∀ i, a i ≠ 0) ∧
      ∀ x, x ∈ LinearMap.range M.mulVecLin ↔ ∀ i, a i ∣ b.equivFun x i := by
  classical
  let N := LinearMap.range M.mulVecLin
  have hi := M.mulVec_injective_of_det_ne_zero hM
  have he : finrank ℂ[X] N = finrank ℂ[X] (ι → ℂ[X]) :=
    LinearMap.finrank_range_of_inj hi
  obtain ⟨b, a, c, hc⟩ := Submodule.exists_smith_normal_form_of_rank_eq
    (Pi.basisFun ℂ[X] ι) he
  let e := b.equiv c (Equiv.refl ι)
  let f := N.subtype.comp e.toLinearMap
  have hf : LinearMap.toMatrix b b f = diagonal a := by
    apply Matrix.ext
    intro i j
    by_cases h : i = j <;> simp [f, e, LinearMap.toMatrix_apply, hc, h]
  have hass := LinearMap.associated_det_comp_equiv N.subtype
    (LinearEquiv.ofInjective M.mulVecLin hi) e
  have hcomp : N.subtype.comp (LinearEquiv.ofInjective M.mulVecLin hi).toLinearMap =
      M.mulVecLin := rfl
  change Associated (LinearMap.det (N.subtype.comp _)) (LinearMap.det f) at hass
  rw [hcomp, ← LinearMap.det_toMatrix b f, hf, det_diagonal] at hass
  refine ⟨b, a, (LinearMap.det_toLin' M) ▸ hass, fun i h => c.ne_zero i ?_, fun x => ?_⟩
  · exact Subtype.val_injective (by simpa [h] using hc i)
  · rw [c.mem_submodule_iff']
    simp_rw [hc, ← mul_smul]
    constructor
    · rintro ⟨v, rfl⟩ i
      exact ⟨v i, by change b.repr _ i = _; rw [b.repr_sum_self, mul_comm]⟩
    · intro h
      choose v hv using h
      exact ⟨v, b.ext_elem (fun i => (hv i).trans (by rw [b.repr_sum_self, mul_comm]))⟩

/-- The greatest common divisor with an interior modulus selects precisely the interior roots. -/
private theorem unitDiskFactor_associated_gcd {a f : ℂ[X]} (hf : f ≠ 0) (ha : a ∣ f) :
    Associated a.unitDiskFactor (GCDMonoid.gcd a f.unitDiskFactor) := by
  classical
  have ha₀ : a ≠ 0 := ne_zero_of_dvd_ne_zero hf ha
  have hg := GCDMonoid.gcd_dvd_left a f.unitDiskFactor
  have hg' := GCDMonoid.gcd_dvd_right a f.unitDiskFactor
  have hne := ne_zero_of_dvd_ne_zero ha₀ hg
  have hin : a.unitDiskFactor ∣ f.unitDiskFactor := by
    rw [IsAlgClosed.dvd_iff_roots_le_roots a.monic_unitDiskFactor.ne_zero
      f.monic_unitDiskFactor.ne_zero, roots_unitDiskFactor, roots_unitDiskFactor]
    exact Multiset.filter_le_filter _ (roots.le_of_dvd hf ha)
  refine associated_of_dvd_dvd (GCDMonoid.dvd_gcd a.unitDiskFactor_dvd hin) ?_
  rw [IsAlgClosed.dvd_iff_roots_le_roots hne a.monic_unitDiskFactor.ne_zero,
    roots_unitDiskFactor, unitDiskRoots]
  apply Multiset.le_filter.mpr
  refine ⟨roots.le_of_dvd ha₀ hg, fun z hz => ?_⟩
  have hz' := Multiset.mem_of_le (roots.le_of_dvd f.monic_unitDiskFactor.ne_zero hg') hz
  rw [roots_unitDiskFactor, unitDiskRoots, Multiset.mem_filter] at hz'
  exact hz'.2

omit [DecidableEq ι] in
/-- Interior multiplicities add over a finite product of nonzero polynomials. -/
private theorem unitDiskRoots_card_prod (a : ι → ℂ[X]) (ha : ∀ i, a i ≠ 0) :
    (∏ i, a i).unitDiskRoots.card = ∑ i, (a i).unitDiskRoots.card := by
  classical
  suffices ∀ I : Finset ι, (∏ i ∈ I, a i).unitDiskRoots.card =
      ∑ i ∈ I, (a i).unitDiskRoots.card from this _
  intro I
  induction I using Finset.induction_on with
  | empty => simp [unitDiskRoots]
  | insert i I hi ih =>
    simp [hi, unitDiskRoots_mul (ha i) (Finset.prod_ne_zero_iff.mpr fun j _ => ha j), ih]

/-- Reducing a polynomial matrix modulo the interior factor retains exactly the
interior multiplicity of its determinant, also when the modulus comes from a
larger determinant divisible by this one. -/
theorem finrank_quotient_polyRelations (M : Matrix ι ι ℂ[X]) {f : ℂ[X]} (hf : f ≠ 0)
    (hM : M.det ∣ f) :
    finrank ℂ ((ι → ℂ[X]) ⧸ M.polyRelations f.unitDiskFactor) = M.det.unitDiskRoots.card := by
  classical
  obtain ⟨b, a, hass, ha, hr⟩ :=
    M.exists_smith_coordinates (ne_zero_of_dvd_ne_zero hf hM)
  let q := f.unitDiskFactor
  let I (i : ι) : Ideal ℂ[X] := Ideal.span {(a i).unitDiskFactor}
  have hg (i : ι) := unitDiskFactor_associated_gcd hf
    (((Finset.dvd_prod_of_mem a (Finset.mem_univ i)).trans hass.dvd').trans hM)
  have hmem (x : ι → ℂ[X]) :
      x ∈ M.polyRelations q ↔ ∀ i, b.equivFun x i ∈ I i := by
    simp only [I, Ideal.mem_span_singleton]
    simp_rw [(hg _).dvd_iff_dvd_left, gcd_dvd_iff_exists]
    constructor
    · intro hx i
      obtain ⟨y, hy, z, hz, rfl⟩ := Submodule.mem_sup.mp hx
      obtain ⟨w, _, rfl⟩ := (Submodule.mem_smul_pointwise_iff_exists _ _ _).mp hz
      obtain ⟨v, hv⟩ := (hr y).mp hy i
      exact ⟨v, b.equivFun w i, by
        simp only [map_add, map_smul, Pi.add_apply, Pi.smul_apply, smul_eq_mul, hv, q]⟩
    · intro hx
      choose u v huv using hx
      let y := b.equivFun.symm fun i => a i * u i
      let z := b.equivFun.symm v
      refine Submodule.mem_sup.mpr ⟨y, (hr y).mpr (fun i => ⟨u i,
        by simp only [y, LinearEquiv.apply_symm_apply]⟩),
        q • z, Submodule.smul_mem_pointwise_smul _ _ _ Submodule.mem_top, ?_⟩
      exact b.equivFun.injective (by
        funext i
        simpa only [map_add, map_smul, Pi.add_apply, Pi.smul_apply, smul_eq_mul, y, z, q,
          LinearEquiv.apply_symm_apply] using (huv i).symm)
  have he : (M.polyRelations q).map b.equivFun.toLinearMap = Submodule.pi Set.univ I := by
    ext x
    simp only [Submodule.mem_map_equiv, hmem, LinearEquiv.apply_symm_apply, Submodule.mem_pi,
      Set.mem_univ, forall_const]
  let e := (Submodule.Quotient.equiv _ _ b.equivFun he).trans (Submodule.quotientPi I)
  have (i : ι) : Module.Finite ℂ (ℂ[X] ⧸ I i) := (a i).monic_unitDiskFactor.finite_quotient
  rw [(e.restrictScalars ℂ).finrank_eq, Module.finrank_pi_fintype]
  simp only [I, finrank_quotient_span_eq_natDegree, natDegree_unitDiskFactor]
  rw [← unitDiskRoots_card_prod a ha]
  simp [unitDiskRoots, hass.roots_eq]

end Matrix
