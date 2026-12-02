/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.JordanRequirements
import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Dimension of the rank-three matrix models

The three upper entries are independent coordinates. Each diagonal entry
lies on the real unit line, including in the exceptional model.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped Quaternion

/-- Count the real diagonal and coefficient-valued upper triangular entries. -/
private theorem hermThreeDimension {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K]
    [StarModule ℝ K] [FiniteDimensional ℝ K] (re : K →ₗ[ℝ] ℝ) (hu : re 1 = 1)
    (hfix : ∀ a : K, star a = a → re a • (1 : K) = a) :
    Module.finrank ℝ (HermMat K 3) = 3 + 3 * Module.finrank ℝ K := by
  let f : HermMat K 3 →ₗ[ℝ] ((Fin 3 → ℝ) × (Fin 3 → K)) :=
    { toFun := fun x ↦ (fun i ↦ re (x.val i i), ![x.val 0 1, x.val 0 2, x.val 1 2])
      map_add' := fun x y ↦ by
        apply Prod.ext
        · funext i; exact map_add re _ _
        · funext i; fin_cases i <;> rfl
      map_smul' := fun c x ↦ by
        apply Prod.ext
        · funext i; exact map_smul re _ _
        · funext i; fin_cases i <;> rfl }
  have inj : Function.Injective f := by
    intro x y heq
    have d (i : Fin 3) : x.val i i = y.val i i := calc
      _ = re (x.val i i) • 1 := (hfix _ (x.isHermitian.apply i i)).symm
      _ = re (y.val i i) • 1 := by rw [show re (x.val i i) = re (y.val i i) from
        congrArg (fun z : (Fin 3 → ℝ) × (Fin 3 → K) ↦ z.1 i) heq]
      _ = _ := hfix _ (y.isHermitian.apply i i)
    have edge (i : Fin 3) := congrArg (fun z : (Fin 3 → ℝ) × (Fin 3 → K) ↦ z.2 i) heq
    have h₀₁ : x.val 0 1 = y.val 0 1 := edge 0
    have h₀₂ : x.val 0 2 = y.val 0 2 := edge 1
    have h₁₂ : x.val 1 2 = y.val 1 2 := edge 2
    have flip (i j : Fin 3) (h : x.val i j = y.val i j) : x.val j i = y.val j i := by
      rw [← x.isHermitian.apply, ← y.isHermitian.apply, h]
    apply HermMat.ext
    funext i j
    fin_cases i <;> fin_cases j <;> first | exact d _ | assumption | apply flip; assumption
  have onto : Function.Surjective f := by
    rintro ⟨d, v⟩
    let M : Matrix (Fin 3) (Fin 3) K :=
      ![![d 0 • 1, v 0, v 1], ![star (v 0), d 1 • 1, v 2], ![star (v 1), star (v 2), d 2 • 1]]
    have hm : M.IsHermitian := by
      apply Matrix.IsHermitian.ext
      intro i j
      fin_cases i <;> fin_cases j <;> simp [M]
    refine ⟨⟨M, hm⟩, Prod.ext ?_ ?_⟩
    · funext i; fin_cases i <;> simp [f, M, hu]
    · funext i; fin_cases i <;> rfl
  simpa [Module.finrank_pi_fintype] using (LinearEquiv.ofBijective f ⟨inj, onto⟩).finrank_eq

/-- Rank-three presentation over each of the four possible coefficient algebras. -/
theorem matrixThreeDimension {k : ℕ} (hk : k ∈ [1, 2, 4, 8]) :
    Module.finrank ℝ (JBModel (matrixSpec k 3)) = 3 + 3 * k := by
  have real := hermThreeDimension (K := ℝ) LinearMap.id rfl (fun _ _ ↦ mul_one _)
  have complex := hermThreeDimension Complex.reCLM.toLinearMap (by simp) (fun a ha ↦ by
    apply Complex.ext
    · simp
    · have h := congrArg Complex.im ha
      change -a.im = a.im at h
      simp
      linarith)
  let re := QuaternionAlgebra.reₗ (R := ℝ) (-1) 0 (-1)
  have fixed (a : ℍ[ℝ]) (ha : star a = a) : re a • (1 : ℍ[ℝ]) = a := by
    exact (show re a • (1 : ℍ[ℝ]) = (a.re : ℍ[ℝ]) by ext <;> simp [re]).trans
      (Quaternion.star_eq_self.mp ha).symm
  have quat := hermThreeDimension re rfl fixed
  let eq : Octonion ≃ₗ[ℝ] ℍ[ℝ] × ℍ[ℝ] :=
    { Octonion.equivProd with map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  let := FiniteDimensional.of_injective eq.toLinearMap eq.injective
  let ro := re.comp ((LinearMap.fst ℝ ℍ[ℝ] ℍ[ℝ]).comp eq.toLinearMap)
  have oct := hermThreeDimension ro rfl (fun a ha ↦ by
    have hf := congrArg Octonion.fst ha
    have hs := congrArg Octonion.snd ha
    change -a.snd = a.snd at hs
    have hneg (t : ℝ) (h : -t = t) : t = 0 := by linarith
    have hz : a.snd = 0 := by
      ext
      · exact hneg _ (congrArg QuaternionAlgebra.re hs)
      · exact hneg _ (congrArg QuaternionAlgebra.imI hs)
      · exact hneg _ (congrArg QuaternionAlgebra.imJ hs)
      · exact hneg _ (congrArg QuaternionAlgebra.imK hs)
    apply Octonion.ext
    · exact fixed _ hf
    · simp [hz])
  have odim := eq.finrank_eq
  simp only [Module.finrank_prod, Quaternion.finrank_eq_four] at odim
  obtain ⟨hr, hc, hq, ho⟩ := matrixModelCoords 3
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hk
  rcases hk with rfl | rfl | rfl | rfl
  · obtain ⟨f, _⟩ := hr
    simpa using f.toLinearEquiv.finrank_eq.symm.trans real
  · obtain ⟨f, _⟩ := hc
    simpa using f.toLinearEquiv.finrank_eq.symm.trans complex
  · obtain ⟨f, _⟩ := hq
    simpa [Quaternion.finrank_eq_four] using f.toLinearEquiv.finrank_eq.symm.trans quat
  · obtain ⟨f, _⟩ := ho
    simpa [odim] using f.toLinearEquiv.finrank_eq.symm.trans oct

end AlmostIdempotent.N2
