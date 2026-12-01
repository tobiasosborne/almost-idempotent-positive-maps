/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Instances
public import AlmostIdempotent.Resets.DirectSum.Coordinate
public import AlmostIdempotent.Resets.Spin
public import AlmostIdempotent.Resets.Matrix
public import AlmostIdempotent.Resets.Albert
import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Central coordinate corrections (t2-reset-bijective 7–8)

## Implementation notes

Reindex the five families as a single dependent product. Each corrected row
has the same bounds, so assembling the rows in the supremum norm preserves
the constant even when some families are empty.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped Quaternion

/-- All simple coordinates, including any trivial rank-zero matrix factors. -/
private abbrev Index (s : ModelSpec) := Fin s.spin.length ⊕ Fin s.real.length ⊕
  Fin s.complex.length ⊕ Fin s.quaternion.length ⊕ Fin s.albert

/-- The factor indexed by one of the five lists of the model. -/
private abbrev Factor (s : ModelSpec) : Index s → Type
  | .inl i => SpinFactor (s.spin.get i)
  | .inr (.inl i) => HermMat ℝ (s.real.get i)
  | .inr (.inr (.inl i)) => HermMat ℂ (s.complex.get i)
  | .inr (.inr (.inr (.inl i))) => HermMat ℍ[ℝ] (s.quaternion.get i)
  | .inr (.inr (.inr (.inr _))) => Albert

/-- Use the canonical unital JB structure of the selected summand. -/
private noncomputable instance (s : ModelSpec) (i : Index s) : UnitalJBAlgebra (Factor s i) := by
  rcases i with i | i | i | i | i
  · exact inferInstanceAs (UnitalJBAlgebra (SpinFactor (s.spin.get i)))
  · exact inferInstanceAs (UnitalJBAlgebra (HermMat ℝ (s.real.get i)))
  · exact inferInstanceAs (UnitalJBAlgebra (HermMat ℂ (s.complex.get i)))
  · exact inferInstanceAs (UnitalJBAlgebra (HermMat ℍ[ℝ] (s.quaternion.get i)))
  · exact inferInstanceAs (UnitalJBAlgebra Albert)

/-- Finite dimensionality of a classical block by its real-linear matrix entries. -/
private theorem matrixFinite (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    [FiniteDimensional ℝ K] (n : ℕ) : FiniteDimensional ℝ (HermMat K n) := by
  let f : HermMat K n →ₗ[ℝ] (Fin n → Fin n → K) :=
    { toFun := HermMat.val, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  exact FiniteDimensional.of_injective f HermMat.val_injective

/-- Each selected summand is finite-dimensional over the reals. -/
private noncomputable instance (s : ModelSpec) (i : Index s) :
    FiniteDimensional ℝ (Factor s i) := by
  rcases i with i | i | i | i | i
  · let n := s.spin.get i
    let e : SpinFactor n ≃ₗ[ℝ] ℝ × EuclideanSpace ℝ (Fin n) :=
      { SpinFactor.equivProd n with map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
    exact e.symm.finiteDimensional
  · exact matrixFinite ℝ _
  · exact matrixFinite ℂ _
  · exact matrixFinite ℍ[ℝ] _
  · exact albertFinite

/-- Increase the common correction constant without changing the map. -/
private theorem linearEstimate_mono {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J]
    [Mul J] [One J] {k l : ℝ} (h : LinearEstimate J k) (hkl : k ≤ l) : LinearEstimate J l := by
  intro B b D hb hD hs hu hB hF
  obtain ⟨T, hTu, hT, hR⟩ := h B b D hb hD hs hu hB hF
  exact ⟨T, hTu, fun x ↦ (hT x).trans (by gcongr), fun x y ↦ (hR x y).trans (by gcongr)⟩

/-- Every coordinate has the classical estimate constant, also for a scalar or Albert block. -/
private theorem factorEstimate (s : ModelSpec) (i : Index s) :
    LinearEstimate (Factor s i) matrixK := by
  rcases i with i | i | i | i | i
  · exact linearEstimate_mono (spinEstimate _) (by norm_num [spinK, matrixK])
  · exact (classicalEstimate _).1
  · exact (classicalEstimate _).2.1
  · exact (classicalEstimate _).2.2
  · exact linearEstimate_mono albertEstimate (by norm_num [albertK, matrixK])

/-- Unpack the nested product into a single family of simple coordinates. -/
private def unpack (s : ModelSpec) (x : JBModel s) : ∀ i, Factor s i
  | .inl i => x.1 i
  | .inr (.inl i) => x.2.1 i
  | .inr (.inr (.inl i)) => x.2.2.1 i
  | .inr (.inr (.inr (.inl i))) => x.2.2.2.1 i
  | .inr (.inr (.inr (.inr i))) => x.2.2.2.2 i

/-- The coordinate rearrangement preserves the supremum norm, including empty lists. -/
private theorem unpack_norm (s : ModelSpec) (x : JBModel s) : ‖unpack s x‖ = ‖x‖ := by
  apply le_antisymm
  · apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2
    intro i
    rcases i with i | i | i | i | i
    · exact (norm_le_pi_norm x.1 i).trans (norm_fst_le x)
    · exact (norm_le_pi_norm x.2.1 i).trans ((norm_fst_le _).trans (norm_snd_le x))
    · exact (norm_le_pi_norm x.2.2.1 i).trans ((norm_fst_le _).trans
        ((norm_snd_le _).trans (norm_snd_le x)))
    · exact (norm_le_pi_norm x.2.2.2.1 i).trans ((norm_fst_le _).trans ((norm_snd_le _).trans
        ((norm_snd_le _).trans (norm_snd_le x))))
    · exact (norm_le_pi_norm x.2.2.2.2 i).trans ((norm_snd_le _).trans ((norm_snd_le _).trans
        ((norm_snd_le _).trans (norm_snd_le x))))
  · refine norm_prod_le_iff.mpr ⟨?_, norm_prod_le_iff.mpr ⟨?_, norm_prod_le_iff.mpr
      ⟨?_, norm_prod_le_iff.mpr ⟨?_, ?_⟩⟩⟩⟩
    all_goals apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2; intro i
    · exact norm_le_pi_norm (unpack s x) (.inl i)
    · exact norm_le_pi_norm (unpack s x) (.inr (.inl i))
    · exact norm_le_pi_norm (unpack s x) (.inr (.inr (.inl i)))
    · exact norm_le_pi_norm (unpack s x) (.inr (.inr (.inr (.inl i))))
    · exact norm_le_pi_norm (unpack s x) (.inr (.inr (.inr (.inr i))))

/-- Collect all coordinate maps into the model, with inverse given by evaluation on each list. -/
private noncomputable def coordinates (s : ModelSpec) : JBModel s ≃ₗᵢ[ℝ] (∀ i, Factor s i) where
  toFun := unpack s
  invFun x := ⟨fun i ↦ x (.inl i), fun i ↦ x (.inr (.inl i)), fun i ↦ x (.inr (.inr (.inl i))),
    fun i ↦ x (.inr (.inr (.inr (.inl i)))), fun i ↦ x (.inr (.inr (.inr (.inr i))))⟩
  left_inv _ := rfl
  right_inv x := by funext i; rcases i with i | i | i | i | i <;> rfl
  map_add' x y := by funext i; rcases i with i | i | i | i | i <;> rfl
  map_smul' t x := by funext i; rcases i with i | i | i | i | i <;> rfl
  norm_map' := unpack_norm s

/-- The supremum norm combines all the coordinate corrections at the same constant. -/
private theorem familyEstimate {ι : Type*} [Fintype ι] {X : ι → Type*}
    [∀ i, UnitalJBAlgebra (X i)] [∀ i, FiniteDimensional ℝ (X i)]
    (h : ∀ i, LinearEstimate (X i) matrixK) : LinearEstimate (∀ i, X i) sumK := by
  intro B b D hb hD hs hu hB hF
  have h1 : ‖(1 : ∀ i, X i)‖ ≤ 1 := by
    apply (pi_norm_le_iff_of_nonneg zero_le_one).2
    intro i
    have H := IsJBNorm.norm_sq (1 : X i)
    rw [one_mul] at H
    change ‖(1 : X i)‖ ≤ 1
    nlinarith
  choose T hTu hT hR using fun i ↦ coordinateCorrection i (h i) B hb hD hs hu hB hF h1
  refine ⟨LinearMap.pi T, funext hTu, fun x ↦ ?_, fun x y ↦ ?_⟩
  · exact (pi_norm_le_iff_of_nonneg (by unfold sumK; positivity)).2 fun i ↦ hT i x
  · exact (pi_norm_le_iff_of_nonneg (by unfold sumK; positivity)).2 fun i ↦ hR i x y

/-- Pull a linear estimate back through a unital isometric product equivalence. -/
private theorem transportEstimate {J L : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J]
    [NormedAddCommGroup L] [NormedSpace ℝ L] [Mul J] [Mul L] [One J] [One L]
    (f : J ≃ₗᵢ[ℝ] L) (hf : ∀ x y, f (x * y) = f x * f y) (hfu : f 1 = 1)
    {k : ℝ} (h : LinearEstimate L k) : LinearEstimate J k := by
  have hi (x y) : f.symm (x * y) = f.symm x * f.symm y := by apply f.injective; simp [hf]
  have hiu : f.symm 1 = 1 := f.symm_apply_eq.mpr hfu.symm
  intro B b D hb hD hs hu hB hF
  let C := (B.compl₁₂ f.symm.toLinearEquiv.toLinearMap f.symm.toLinearEquiv.toLinearMap).compr₂
    f.toLinearEquiv.toLinearMap
  have hC (x y) : C x y = f (B (f.symm x) (f.symm y)) := rfl
  have hCn (x y) : ‖C x y‖ ≤ b * ‖x‖ * ‖y‖ := by
    rw [hC, f.norm_map]; simpa using hB (f.symm x) (f.symm y)
  have hCs (x y) : C x y = C y x := congrArg f (hs _ _)
  have hCu (x) : C 1 x = 0 := by simp [hC, hiu, hu]
  have hCv (x y) : ‖firstVariation C x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖ := by
    have H : firstVariation C x y = f (firstVariation B (f.symm x) (f.symm y)) := by
      simp only [firstVariation, hC, hi, map_add, map_sub, hf, f.apply_symm_apply]
    rw [H, f.norm_map]
    simpa using hF (f.symm x) (f.symm y)
  obtain ⟨V, hVu, hV, hR⟩ := h C b D hb hD hCs hCu hCn hCv
  refine ⟨f.symm.toLinearEquiv.toLinearMap ∘ₗ V ∘ₗ f.toLinearEquiv.toLinearMap, ?_, ?_, ?_⟩
  · change f.symm (V (f 1)) = 0
    rw [hfu, hVu, map_zero]
  · intro x
    change ‖f.symm (V (f x))‖ ≤ _
    rw [f.symm.norm_map]
    simpa using hV (f x)
  · intro x y
    change ‖B x y + f.symm (V (f (x * y))) - f.symm (V (f x)) * y - x * f.symm (V (f y))‖ ≤ _
    rw [← f.norm_map, map_sub, map_sub, map_add, hf, hf, hf, f.apply_symm_apply,
      f.apply_symm_apply, f.apply_symm_apply]
    simpa only [hC, f.symm_apply_apply, f.norm_map] using hR (f x) (f y)

/-- Uniform cochain correction for arbitrary finite model specifications (t2-reset-bijective 8). -/
theorem modelEstimate (s : ModelSpec) : LinearEstimate (JBModel s) sumK := by
  refine transportEstimate (coordinates s) ?_ ?_ (familyEstimate (factorEstimate s))
  · intro x y; funext i; rcases i with i | i | i | i | i <;> rfl
  · funext i; rcases i with i | i | i | i | i <;> rfl

end AlmostIdempotent.N2
