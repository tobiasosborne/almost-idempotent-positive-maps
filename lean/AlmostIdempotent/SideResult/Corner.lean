/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Corner.Kadison
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.Compression
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.PositiveTrace

/-!
# Faithful compression of a positive projection

## Implementation notes
The ambient dimension of the concrete representation is bounded explicitly. The codomain unit is
the corner identity.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- Hilbert space in `s-corner`, definitionally Main.Cn. -/
abbrev Hilb (n : ℕ) := EuclideanSpace ℂ (Fin n)

/-- Full operator algebra in the side nodes. -/
abbrev Mat (n : ℕ) := Hilb n →L[ℂ] Hilb n

/-- Real space of hermitian operators. -/
abbrev Herm (n : ℕ) := ↥(selfAdjoint (Mat n))

/-- The hermitian range of a projection, expressed as fixed elements. -/
noncomputable def fixed {n : ℕ} (P : Mat n →ₗ[ℂ] Mat n) : Submodule ℝ (Herm n) where
  carrier := {x | P x = (x : Mat n)}
  zero_mem' := map_zero P
  add_mem' {_ _} hx hy := (map_add P _ _).trans (congrArg₂ (· + ·) hx hy)
  smul_mem' t x hx := ((P.restrictScalars ℝ).map_smul t (x : Mat n)).trans (congrArg (t • ·) hx)

/-- Unitality forces the null subspace to have a nonzero orthogonal complement. -/
private theorem support_ne_zero {n : ℕ} (hn : 0 < n) {P : Mat n →ₗ[ℂ] Mat n}
    (h : Inputs.Projection P) {e : Mat n} (he : Inputs.Support P e) : e ≠ 0 := by
  let : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  rintro rfl
  simpa [h.unital] using he.killed

/-- Matrix support from the normalized trace composed with P, `s-corner` ⟨1⟩1. -/
theorem supportExists {n : ℕ} (hn : 0 < n) {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P) :
    ∃ e : Mat n, Inputs.Support P e ∧ e ≠ 0 ∧ ∀ x, P (e * x * e) = P x := by
  have he := nullSubspace_support h
  exact ⟨_, he, support_ne_zero hn h he, map_nullSubspace_compression h⟩

open scoped ComplexOrder in
/-- The state tr∘P has the largest support among invariant states, `s-corner` ⟨1⟩1.
A state is supported on e exactly when it factors through x ↦ exe. -/
theorem largestInvariant {n : ℕ} (hn : 0 < n) {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P) :
    ∃ (e : Mat n) (τ : Mat n →ₗ[ℂ] ℂ), Inputs.Support P e ∧
      (∀ X, τ X = LinearMap.trace ℂ (Hilb n) (P X).toLinearMap / n) ∧
      τ 1 = 1 ∧ (∀ X, 0 ≤ X → 0 ≤ (τ X).re ∧ (τ X).im = 0) ∧ (∀ X, τ (P X) = τ X) ∧
      (∀ q : Mat n, IsSelfAdjoint q → q * q = q → (τ q = 0 ↔ q ≤ 1 - e)) ∧
      ∀ ρ : Mat n →ₗ[ℂ] ℂ, ρ 1 = 1 → (∀ X, 0 ≤ X → 0 ≤ (ρ X).re ∧ (ρ X).im = 0) →
        (∀ X, ρ (P X) = ρ X) → ∀ X, ρ (e * X * e) = ρ X := by
  classical
  obtain ⟨e, he, _, hcomp⟩ := supportExists hn h
  let T := (LinearMap.trace ℂ (Hilb n)).comp ((ContinuousLinearMap.coeLM ℂ).comp P)
  let τ := (n : ℂ)⁻¹ • T
  have heval (x : Mat n) : τ x = LinearMap.trace ℂ (Hilb n) (P x).toLinearMap / n := by
    simp [τ, T, div_eq_inv_mul]
  have hn' : (n : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr hn.ne'
  refine ⟨e, τ, he, heval, ?_, ?_, ?_, ?_, ?_⟩
  · rw [heval, h.unital, ContinuousLinearMap.toLinearMap_one, LinearMap.trace_one,
      finrank_euclideanSpace_fin, div_self hn']
  · intro x hx
    have hpos := ContinuousLinearMap.nonneg_iff_isPositive.mp (h.positive _ hx)
    obtain ⟨hr, hi⟩ := Complex.nonneg_iff.mp hpos.toLinearMap.trace_nonneg
    rw [heval, Complex.div_natCast_re, Complex.div_natCast_im, ← hi, zero_div]
    exact ⟨div_nonneg hr (Nat.cast_nonneg _), rfl⟩
  · intro x
    rw [heval, heval, h.idem]
  · intro q hq hqq
    have hpos := (show IsStarProjection q from ⟨hqq, hq⟩).nonneg
    have hPq := (ContinuousLinearMap.nonneg_iff_isPositive.mp (h.positive q hpos)).toLinearMap
    have hz : (P q).toLinearMap = 0 ↔ P q = 0 := by
      exact ContinuousLinearMap.coe_inj (f := P q) (g := (0 : Mat n))
    rw [heval, div_eq_zero_iff, or_iff_left hn', hPq.trace_eq_zero_iff, hz]
    exact ⟨he.greatest q hq hqq, fun hle =>
      le_antisymm ((h.positive.monotone hle).trans_eq he.killed) (h.positive _ hpos)⟩
  · intro ρ _ _ hρ x
    rw [← hρ (e * x * e), hcomp, hρ]

/-- Isometric unital concrete representation of the projected range product.
Effros–Størmer Thm 1.4(1), with the dimension bound from `s-corner` ⟨1⟩2–3. -/
structure Corner {n : ℕ} (P : Mat n →ₗ[ℂ] Mat n) (d : ℕ) where
  /-- The represented real subspace. -/
  image : Submodule ℝ (Herm d)
  /-- Real linear coordinates on the projected range. -/
  equiv : fixed P ≃ₗ[ℝ] image
  /-- The ambient identity belongs to the range. -/
  unit_mem : (1 : Herm n) ∈ fixed P
  /-- The range unit becomes the corner identity. -/
  unit : (equiv ⟨1, unit_mem⟩ : Herm d) = 1
  /-- Faithful compression preserves the operator norm. -/
  isometry : ∀ x, ‖equiv x‖ = ‖x‖
  /-- The unique projected product is carried to the concrete Jordan product. -/
  product : ∀ x y : fixed P, ∃ z : fixed P,
    (z.val : Mat n) = P (jordanMul x.val y.val) ∧
    (equiv z : Herm d) = jordanMul (equiv x) (equiv y)

/-- The concrete image contains its identity, `s-corner` ⟨1⟩2. -/
theorem Corner.one_mem {n d : ℕ} {P : Mat n →ₗ[ℂ] Mat n} (C : Corner P d) : 1 ∈ C.image :=
  C.unit ▸ (C.equiv ⟨1, C.unit_mem⟩).property

/-- The concrete image is closed under the operator Jordan product, `s-corner` QED. -/
theorem Corner.mul_mem {n d : ℕ} {P : Mat n →ₗ[ℂ] Mat n} (C : Corner P d)
    (x : Herm d) (hx : x ∈ C.image) (y : Herm d) (hy : y ∈ C.image) :
    jordanMul x y ∈ C.image := by
  obtain ⟨a, ha⟩ := C.equiv.surjective ⟨x, hx⟩
  obtain ⟨b, hb⟩ := C.equiv.surjective ⟨y, hy⟩
  obtain ⟨z, _, hz⟩ := C.product a b
  rw [ha, hb] at hz
  exact hz ▸ (C.equiv z).property

open ContinuousLinearMap in
/-- In coordinates on the support, the compressed Jordan product is the ordinary one. -/
private theorem compress_product {n d : ℕ} {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P)
    (V : Hilb d →L[ℂ] Hilb n) (hV : V.adjoint ∘L V = 1)
    (he : V ∘L V.adjoint = (nullSubspace P)ᗮ.starProjection) (x y : fixed P) :
    let j := jordanMul x.val y.val
    compressHerm V ⟨P j, h.positive.isSelfAdjoint_map j.property⟩ =
      jordanMul (compressHerm V x.val) (compressHerm V y.val) := by
  let e := (nullSubspace P)ᗮ.starProjection
  have hVV (v : Hilb d) : V.adjoint (V v) = v := DFunLike.congr_fun hV v
  have heV (v : Hilb d) : e (V v) = V v := by
    change (nullSubspace P)ᗮ.starProjection (V v) = _
    rw [← he, comp_apply, hVV]
  have hfix (a : fixed P) (v : Hilb d) :
      V (V.adjoint ((a.val : Mat n) (V v))) = (a.val : Mat n) (V v) := by
    change (V ∘L V.adjoint) _ = _
    rw [he]
    have hh := DFunLike.congr_fun (fixed_preserves_support h a.val.property a.property) (V v)
    change e ((a.val : Mat n) (e (V v))) = (a.val : Mat n) (e (V v)) at hh
    rwa [heV] at hh
  apply Subtype.ext
  apply ContinuousLinearMap.ext
  intro v
  have hj := DFunLike.congr_fun (fixed_jordan_support h x.val y.val x.property y.property) (V v)
  change P (jordanMul x.val y.val) (e (V v)) = (jordanMul x.val y.val : Mat n) (e (V v)) at hj
  rw [heV] at hj
  change V.adjoint (P (jordanMul x.val y.val) (V v)) = _
  rw [hj]
  simp only [coe_jordanMul, smul_apply, add_apply, mul_apply_eq_comp,
    map_smul_of_tower, map_add, compressHerm, LinearMap.coe_mk, AddHom.coe_mk, comp_apply, hfix]

open ContinuousLinearMap in
/-- Unital positivity bounds the norm after recovery, giving isometry on fixed elements. -/
private theorem norm_compress_fixed {n d : ℕ} {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P)
    (V : Hilb d →L[ℂ] Hilb n) (hE : V ∘L V.adjoint = (nullSubspace P)ᗮ.starProjection)
    (hnormV : ‖V‖ ≤ 1) (x : fixed P) : ‖compressHerm V x.val‖ = ‖x‖ := by
  have hnormW : ‖V.adjoint‖ ≤ 1 := (adjoint.norm_map V).le.trans hnormV
  let e := (nullSubspace P)ᗮ.starProjection
  have he := nullSubspace_support h
  change ‖V.adjoint ∘L (x.val : Mat n) ∘L V‖ = ‖(x.val : Mat n)‖
  refine le_antisymm (norm_comp_comp_le_of_contracting V _ hnormV hnormW _) ?_
  have hcomp : P (e * (x.val : Mat n) * e) = (x.val : Mat n) :=
    (map_nullSubspace_compression h (x.val : Mat n)).trans x.property
  have hlift : V ∘L (V.adjoint ∘L (x.val : Mat n) ∘L V) ∘L V.adjoint =
      e * (x.val : Mat n) * e := by
    change _ = (nullSubspace P)ᗮ.starProjection * _ * (nullSubspace P)ᗮ.starProjection
    rw [← hE]
    rfl
  calc
    ‖(x.val : Mat n)‖ = ‖P (e * (x.val : Mat n) * e)‖ := congrArg norm hcomp.symm
    _ ≤ ‖e * (x.val : Mat n) * e‖ := h.positive.norm_map_le_of_isSelfAdjoint h.unital
      (x.val.property.conjugate_self he.selfAdjoint)
    _ ≤ _ := by
      rw [← hlift]
      exact norm_comp_comp_le_of_contracting V.adjoint V hnormW hnormV _

open ContinuousLinearMap in
/-- The range of the coordinate compression carries the transported Jordan product. -/
private theorem corner_of_coordinates {n d : ℕ} {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P)
    (V : Hilb d →L[ℂ] Hilb n) (hV : V.adjoint ∘L V = 1)
    (hE : V ∘L V.adjoint = (nullSubspace P)ᗮ.starProjection) (hN : ‖V‖ ≤ 1) :
    Nonempty (Corner P d) := by
  let L := (compressHerm V).comp (fixed P).subtype
  have hnorm (x : fixed P) : ‖L x‖ = ‖x‖ := norm_compress_fixed h V hE hN x
  have hinj : Function.Injective L := (injective_iff_map_eq_zero L).mpr
    (fun x hx => norm_eq_zero.mp (by rw [← hnorm, hx, norm_zero]))
  refine ⟨⟨L.range, LinearEquiv.ofInjective L hinj, h.unital, ?_, hnorm, ?_⟩⟩
  · apply Subtype.ext
    exact hV
  · intro x y
    let j := jordanMul x.val y.val
    refine ⟨⟨⟨P j, h.positive.isSelfAdjoint_map j.property⟩, h.idem j⟩, rfl, ?_⟩
    exact compress_product h V hV hE x y

open ContinuousLinearMap in
/-- Choose coordinates on the support space, `s-corner` QED. -/
theorem cornerExists {n : ℕ} (hn : 0 < n) {P : Mat n →ₗ[ℂ] Mat n} (h : Inputs.Projection P) :
    ∃ d, 0 < d ∧ d ≤ n ∧ Nonempty (Corner P d) := by
  classical
  let U := (nullSubspace P)ᗮ
  let d := Module.finrank ℂ U
  have he := nullSubspace_support h
  have hne := support_ne_zero hn h he
  have hd : 0 < d := by
    apply Module.finrank_pos_iff_exists_ne_zero.mpr
    by_contra! hz
    exact hne (ContinuousLinearMap.ext fun v => congrArg Subtype.val
      (hz (U.orthogonalProjectionOnto v)))
  let B : U ≃ₗᵢ[ℂ] Hilb d := (stdOrthonormalBasis ℂ U).repr
  let V : Hilb d →L[ℂ] Hilb n := U.subtypeL ∘L (B.symm : Hilb d →L[ℂ] U)
  have hadj : V.adjoint = (B : U →L[ℂ] Hilb d) ∘L U.orthogonalProjectionOnto := by
    dsimp only [V]
    rw [adjoint_comp, U.adjoint_subtypeL]
    exact congrArg (fun T : U →L[ℂ] Hilb d => T ∘L U.orthogonalProjectionOnto)
      B.symm.adjoint_eq_symm
  have hV : V.adjoint ∘L V = 1 := by
    rw [hadj]
    exact ContinuousLinearMap.ext fun v => by simp [V]
  have hE : V ∘L V.adjoint = U.starProjection := by
    rw [hadj]
    exact ContinuousLinearMap.ext fun v => by simp [V]
  have hnormV : ‖V‖ ≤ 1 :=
    (U.subtypeₗᵢ.comp B.symm.toLinearIsometry).norm_toContinuousLinearMap_le
  refine ⟨d, hd, ?_, corner_of_coordinates h V hV hE hnormV⟩
  simpa only [finrank_euclideanSpace_fin] using U.finrank_le

/-- Spin separation on the hermitian unit sphere, `s-spin` ⟨1⟩4–6. -/
noncomputable def spinGap : ℝ := 1 / 3

/-- Simplex separation on the hermitian unit sphere, `s-simplex` ⟨1⟩3–5. -/
noncomputable def simplexGap : ℝ := 1 / 64

/-- A unit hermitian input witnessing separation, dictionary map norms. -/
def Separated {n : ℕ} (c : ℝ) (f g : Mat n → Mat n) :=
  ∃ X, IsSelfAdjoint X ∧ ‖X‖ = 1 ∧ c ≤ ‖f X - g X‖

/-- Pointwise upper bound on the hermitian distance, `s-spin` ⟨1⟩4 and `s-simplex` ⟨1⟩3. -/
def Near {n : ℕ} (t : ℝ) (f g : Mat n → Mat n) :=
  ∀ X : Herm n, ‖f X - g X‖ ≤ t * ‖X‖

/-- Compactness of the finite-dimensional hermitian unit sphere supplies the witness. -/
theorem near_of_not_separated {n : ℕ} (hn : 0 < n) {c : ℝ} (f g : Mat n →ₗ[ℂ] Mat n)
    (h : ¬ Separated c f g) : ∃ t, 0 ≤ t ∧ t < c ∧ Near t f g := by
  let : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  let L : Herm n →ₗ[ℝ] Mat n := ((f - g).restrictScalars ℝ).comp
    (selfAdjoint.submodule ℝ (Mat n)).subtype
  let : FiniteDimensional ℝ (Herm n) := FiniteDimensional.of_injective
    (selfAdjoint.submodule ℝ (Mat n)).subtype Subtype.val_injective
  let S := Metric.sphere (0 : Herm n) 1
  have hone : (1 : Herm n) ∈ S := mem_sphere_zero_iff_norm.mpr
    (show ‖(1 : Mat n)‖ = 1 from norm_one)
  obtain ⟨x, hx, hmax⟩ := (isCompact_sphere (0 : Herm n) 1).exists_isMaxOn
    (Set.nonempty_of_mem hone) L.continuous_of_finiteDimensional.norm.continuousOn
  refine ⟨‖L x‖, norm_nonneg _, lt_of_not_ge (fun hc => h
    ⟨x, x.property, mem_sphere_zero_iff_norm.mp hx, hc⟩), ?_⟩
  intro y
  change ‖L y‖ ≤ ‖L x‖ * ‖y‖
  by_cases hy : y = 0
  · simp [hy]
  have hy' := norm_pos_iff.mpr hy
  have hm := hmax (mem_sphere_zero_iff_norm.mpr (norm_smul_inv_norm (𝕜 := ℝ) hy))
  change ‖L (‖y‖⁻¹ • y)‖ ≤ ‖L x‖ at hm
  rwa [map_smul, norm_smul, Real.norm_eq_abs, abs_of_nonneg (by positivity),
    inv_mul_eq_div, div_le_iff₀ hy'] at hm

end AlmostIdempotent.SideResult
