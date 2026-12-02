/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexTransport.Product
public import Mathlib.Analysis.InnerProductSpace.JointEigenspace

/-!
# Spectral witnesses and joint eigenspaces for a Jordan subspace

## Implementation notes

The spectral projections are polynomials in a hermitian operator. Their action on an eigenbasis
gives both the projection identities and the spectral expansion without choosing an ordering
on the spectrum.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- The concrete Jordan associator of three hermitians, `s-simplex` ⟨1⟩4. -/
noncomputable def assoc {d : ℕ} (x y z : Herm d) :=
  jordanMul (jordanMul x y) z - jordanMul x (jordanMul y z)

/-- For a fixed eigenbasis, Jordan multiplication multiplies diagonal coefficients. -/
private theorem jordan_on_eigenvector {d : ℕ} (a b : Herm d) {x : Hilb d} {s t : ℝ}
    (ha : a.val x = (s : ℂ) • x) (hb : b.val x = (t : ℂ) • x) :
    (jordanMul a b).val x = ((s * t : ℝ) : ℂ) • x := by
  simp only [coe_jordanMul, smul_apply, add_apply, mul_apply_eq_comp,
    hb, ha, map_smul, smul_smul, ← add_smul, ← Complex.coe_smul, Complex.ofReal_mul]
  congr 1
  push_cast
  ring

/-- Build each spectral projection inside the Jordan subspace by multiplying normalized
linear factors on an eigenbasis. -/
private theorem noncommuting_projection {d : ℕ} (C : Submodule ℝ (Herm d)) (h₁ : 1 ∈ C)
    (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C) (a b : C)
    (hc : ¬ Commute a.val.val b.val.val) :
    ∃ p : C, p.val.val * p.val.val = p.val.val ∧ ¬ Commute p.val.val b.val.val := by
  classical
  let hs := ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp a.val.2
  let v := hs.eigenvectorBasis rfl
  let r := hs.eigenvalues rfl
  let s := Finset.univ.image r
  let e : C := ⟨1, h₁⟩
  have prod (μ : ℝ) (t : Finset ℝ) : ∃ q : C, ∀ i,
      q.val.val (v i) = ((∏ z ∈ t, (r i - z) / (μ - z) : ℝ) : ℂ) • v i := by
    induction t using Finset.induction_on with
    | empty => exact ⟨e, by simp [e]⟩
    | @insert z t hz ih =>
      obtain ⟨q, hq⟩ := ih
      let f : C := (μ - z)⁻¹ • (a - z • e)
      refine ⟨DiagonalPair.prod hm f q, fun i ↦ ?_⟩
      rw [Finset.prod_insert hz]
      refine jordan_on_eigenvector f.val q.val ?_ (hq i)
      change (μ - z)⁻¹ • (a.val.val (v i) - z • v i) = _
      rw [show a.val.val (v i) = (r i : ℂ) • v i from hs.apply_eigenvectorBasis rfl i]
      simp only [← Complex.coe_smul, ← sub_smul, smul_smul, Complex.ofReal_mul,
        Complex.ofReal_inv, Complex.ofReal_sub, div_eq_inv_mul]
  have proj (z : ℝ) : ∃ q : C, ∀ i, q.val.val (v i) = if r i = z then v i else 0 := by
    obtain ⟨q,hq⟩ := prod z (s.erase z)
    refine ⟨q, fun i ↦ ?_⟩
    rw [hq]
    by_cases h : r i = z
    · have hprod : ∏ t ∈ s.erase z, (z - t) / (z - t) = 1 :=
        Finset.prod_eq_one fun t ht ↦ div_self (sub_ne_zero.mpr (Finset.ne_of_mem_erase ht).symm)
      simp [h, hprod]
    · have hmem : r i ∈ s.erase z := Finset.mem_erase.mpr ⟨h, Finset.mem_image_of_mem _ (by simp)⟩
      have hh := Finset.prod_eq_zero hmem (f := fun t ↦ (r i - t) / (z - t)) (by simp)
      simp [hh, h]
  choose q hq using proj
  have ext' (A B : Mat d) (he : ∀ i, A (v i) = B (v i)) : A = B :=
    ContinuousLinearMap.coe_injective (v.toBasis.ext he)
  have heq : ∑ z ∈ s, z • (q z).val.val = a.val.val := by
    apply ext'
    intro i
    rw [show a.val.val (v i) = (r i : ℂ) • v i from hs.apply_eigenvectorBasis rfl i]
    rw [_root_.sum_apply, Finset.sum_eq_single (r i)]
    · simp [smul_apply, hq]
    · intro z _ hne
      simp [smul_apply, hq, hne.symm]
    · exact fun hn ↦ (hn (Finset.mem_image_of_mem r (Finset.mem_univ i))).elim
  by_contra! hcon
  apply hc
  rw [← heq]
  apply Commute.sum_left
  intro z _
  apply Commute.smul_left
  apply hcon
  apply ext'
  intro i
  by_cases hi : r i = z <;> simp [mul_apply_eq_comp, hq, hi]

/-- A noncommuting pair yields a norm-one associator, `s-simplex` ⟨1⟩5. -/
theorem assocWitness {d : ℕ} (C : Submodule ℝ (Herm d)) (h₁ : 1 ∈ C)
    (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C)
    (hn : ∃ a b : C, ¬ Commute (a.val : Mat d) (b.val : Mat d)) :
    ∃ u z : C, ‖u‖ ≤ 1 ∧ ‖z‖ ≤ 1 ∧ ‖assoc u.val u.val z.val‖ = 1 := by
  obtain ⟨a, b, hab⟩ := hn
  obtain ⟨p, hp, hpb⟩ := noncommuting_projection C h₁ hm a b hab
  let u : C := (2 : ℝ) • p - ⟨1, h₁⟩
  let U := u.val.val
  let B := b.val.val
  have hu : U * U = 1 := by
    change ((2 : ℝ) • p.val.val - 1) * ((2 : ℝ) • p.val.val - 1) = 1
    simp only [sub_mul, mul_sub, Algebra.mul_smul_comm, Algebra.smul_mul_assoc, hp, mul_one,
      one_mul]
    module
  have hnorm : ‖u‖ ≤ 1 := by
    have hh := u.val.2.norm_mul_self
    change ‖U * U‖ = ‖u‖ ^ 2 at hh
    rw [hu] at hh
    nlinarith [show ‖(1 : Mat d)‖ ≤ 1 from ContinuousLinearMap.norm_id_le, norm_nonneg u]
  let m := DiagonalPair.prod hm
  let c := (2 : ℝ) • (b - m u (m u b))
  have hc : c.val.val = B - U * B * U := by
    change (2 : ℝ) • (B - 2⁻¹ • (U * ((2⁻¹ : ℝ) • (U * B + B * U)) +
      ((2⁻¹ : ℝ) • (U * B + B * U)) * U)) = _
    simp only [Algebra.mul_smul_comm, Algebra.smul_mul_assoc, mul_add, add_mul, smul_add,
      ← mul_assoc U U, mul_assoc B U U, hu, one_mul, mul_one, mul_assoc, smul_smul]
    module
  have hne : c ≠ 0 := by
    intro hz
    have hh : B = U * B * U := sub_eq_zero.mp (hc.symm.trans (congrArg (fun w : C ↦ w.val.val) hz))
    have hUB : B * U = U * B := by simpa [mul_assoc, hu] using congrArg (· * U) hh
    change B * ((2 : ℝ) • p.val.val - 1) = ((2 : ℝ) • p.val.val - 1) * B at hUB
    simp only [mul_sub, sub_mul, Algebra.mul_smul_comm, Algebra.smul_mul_assoc, one_mul, mul_one,
      sub_left_inj] at hUB
    exact hpb (show p.val.val * B = B * p.val.val from
      (smul_right_injective (Mat d) (by norm_num : (2 : ℝ) ≠ 0) hUB).symm)
  let z := ‖c‖⁻¹ • c
  have hz : ‖z‖ = 1 := by simp [z, norm_smul, norm_inv, hne]
  have huz : jordanMul u.val z.val = 0 := by
    apply Subtype.ext
    have he : U * c.val.val + c.val.val * U = 0 := by
      rw [hc]
      rw [mul_sub, sub_mul, ← mul_assoc U (U * B) U, ← mul_assoc U U B,
        mul_assoc (U * B) U U, hu, one_mul, mul_one]
      abel
    change (2⁻¹ : ℝ) • (U * (‖c‖⁻¹ • c.val.val) + (‖c‖⁻¹ • c.val.val) * U) = 0
    simp only [Algebra.mul_smul_comm, Algebra.smul_mul_assoc, ← smul_add, he, smul_zero]
  have huu : jordanMul u.val u.val = 1 :=
    Subtype.ext ((DiagonalPair.coe_prod_self hm u).trans hu)
  refine ⟨u, z, hnorm, hz.le, ?_⟩
  rw [assoc, huu, huz]
  have hval : jordanMul 1 z.val - jordanMul u.val 0 = z.val := by
    apply Subtype.ext
    simp only [AddSubgroup.coe_sub, coe_jordanMul, selfAdjoint.val_one, one_mul, mul_one,
      AddSubgroup.coe_zero, mul_zero, zero_mul, add_zero, smul_zero, sub_zero]
    module
  rwa [hval]

/-- Joint diagonalization bounds the real dimension, `s-simplex` QED. -/
theorem commutingDimension {d : ℕ} (C : Submodule ℝ (Herm d))
    (h : ∀ a b : C, Commute (a.val : Mat d) (b.val : Mat d)) : Module.finrank ℝ C ≤ d := by
  classical
  let T (a : C) := a.val.val.toLinearMap
  have hs (a : C) : (T a).IsSymmetric :=
    ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp a.val.2
  have hc : Pairwise (fun a b ↦ Commute (T a) (T b)) :=
    fun a b _ ↦ (h a b).map ContinuousLinearMap.toLinearMapRingHom
  let E (χ : C → ℂ) := ⨅ a, Module.End.eigenspace (T a) (χ a)
  have he : ⨆ χ, E χ = ⊤ := LinearMap.IsSymmetric.iSup_iInf_eq_top_of_commute hs hc
  let S := ⋃ χ, (E χ : Set (Hilb d))
  have hS : ⊤ ≤ Submodule.span ℂ S := by
    simp [S, Submodule.span_iUnion, he]
  let b := Module.Basis.ofSpan hS
  let ι : Type := ↥((linearIndepOn_empty ℂ id).extend (Set.empty_subset S))
  have : Finite ι := Module.Finite.finite_basis b
  let := Fintype.ofFinite ι
  have eigen (i : ι) (a : C) : ∃ t : ℝ, T a (b i) = (t : ℂ) • b i := by
    obtain ⟨χ, hχ⟩ := Set.mem_iUnion.mp (Module.Basis.ofSpan_subset hS (Set.mem_range_self i))
    have hm := (Submodule.mem_iInf _).mp hχ a
    have hr := (hs a).conj_eigenvalue_eq_self (Module.End.hasEigenvalue_of_hasEigenvector
      ⟨hm, b.ne_zero i⟩)
    refine ⟨(χ a).re, ?_⟩
    rw [Complex.conj_eq_iff_re.mp hr]
    exact Module.End.mem_eigenspace_iff.mp hm
  let L : C →ₗ[ℝ] (ι → ℝ) :=
    { toFun := fun a i ↦ (b.repr (T a (b i)) i).re
      map_add' := fun a a' ↦ by
        funext i
        change (b.repr (T a (b i) + T a' (b i)) i).re = _
        exact congrArg (fun u : ι →₀ ℂ ↦ (u i).re) (map_add b.repr _ _)
      map_smul' := fun t a ↦ by
        funext i
        change (b.repr (t • T a (b i)) i).re = t * (b.repr (T a (b i)) i).re
        rw [← Complex.coe_smul t, map_smul, Finsupp.smul_apply, smul_eq_mul,
          Complex.re_ofReal_mul] }
  have inj : Function.Injective L := by
    apply (injective_iff_map_eq_zero _).2
    intro a ha
    suffices T a = 0 by
      exact Subtype.ext (Subtype.ext (ContinuousLinearMap.coe_injective this))
    apply b.ext
    intro i
    obtain ⟨t, ht⟩ := eigen i a
    have hz := congrFun ha i
    change (b.repr (T a (b i)) i).re = 0 at hz
    rw [ht, map_smul, Finsupp.smul_apply, b.repr_self, Finsupp.single_eq_same,
      smul_eq_mul, mul_one, Complex.ofReal_re] at hz
    simp [ht, hz]
  calc
    _ ≤ Module.finrank ℝ (ι → ℝ) := LinearMap.finrank_le_finrank_of_injective inj
    _ = Fintype.card ι := Module.finrank_pi _
    _ = Module.finrank ℂ (Hilb d) := (Module.finrank_eq_card_basis b).symm
    _ = d := finrank_euclideanSpace_fin

end AlmostIdempotent.SideResult
