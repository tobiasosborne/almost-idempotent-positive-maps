/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.LinearAlgebra.Eigenspace.Basic
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional
public import Mathlib.Tactic.Module
public import Mathlib.Tactic.NormNum

/-!
# Dimension bound for even families of anticommuting involutions

## Implementation notes

The imaginary product of the first pair splits the space into two isomorphic
sign spaces. Both are preserved by the remaining involutions.
-/

@[expose] public section

namespace Module.End

variable {V : Type*} [AddCommGroup V] [Module ℂ V]

/-- The two sign spaces of an involution are complementary. -/
private theorem signSpaces (T : Module.End ℂ V) (hs : ∀ x, T (T x) = x) :
    IsCompl (T.eigenspace 1) (T.eigenspace (-1)) := by
  constructor
  · rw [disjoint_iff_inf_le]
    intro x hx
    have h₁ := Module.End.mem_eigenspace_iff.mp hx.1
    have h₂ := Module.End.mem_eigenspace_iff.mp hx.2
    simp only [one_smul, neg_one_smul] at h₁ h₂
    change x = 0
    apply smul_right_injective V (by norm_num : (2 : ℂ) ≠ 0)
    change (2 : ℂ) • x = (2 : ℂ) • (0 : V)
    rw [smul_zero, two_smul]
    exact add_eq_zero_iff_eq_neg.mpr (h₁.symm.trans h₂)
  · apply codisjoint_iff_le_sup.mpr
    intro x _
    apply Submodule.mem_sup.mpr
    refine ⟨(2⁻¹ : ℂ) • (x + T x), ?_, (2⁻¹ : ℂ) • (x - T x), ?_, ?_⟩
    · simp [hs, add_comm]
    · simp [hs, neg_sub]
    · module

/-- An anticommuting involution exchanges the two sign spaces linearly. -/
private noncomputable def signFlip (T A : Module.End ℂ V) (hs : ∀ x, A (A x) = x)
    (ha : ∀ x, T (A x) = -A (T x)) : T.eigenspace 1 ≃ₗ[ℂ] T.eigenspace (-1) where
  toFun x := ⟨A x, by
    have hx := Module.End.mem_eigenspace_iff.mp x.property
    simp [ha, hx]⟩
  invFun x := ⟨A x, by
    have hx := Module.End.mem_eigenspace_iff.mp x.property
    simp [ha, hx]⟩
  left_inv x := Subtype.ext (hs x)
  right_inv x := Subtype.ext (hs x)
  map_add' x y := Subtype.ext (map_add A _ _)
  map_smul' c x := Subtype.ext (map_smul A _ _)

variable [FiniteDimensional ℂ V]

/-- Removing one generator pair halves the dimension and leaves a Clifford family
on the positive sign space of its imaginary product. -/
theorem two_pow_le_finrank_of_anticommuting (k : ℕ) (C : Fin (2 * k) → Module.End ℂ V)
    (hs : ∀ i x, C i (C i x) = x)
    (ha : ∀ i j, i ≠ j → ∀ x, C i (C j x) = -C j (C i x))
    (hd : 0 < Module.finrank ℂ V) : 2 ^ k ≤ Module.finrank ℂ V := by
  induction k generalizing V with
  | zero => simp only [pow_zero]; omega
  | succ k ih =>
    let a : Fin (2 * (k + 1)) := ⟨0, by omega⟩
    let b : Fin (2 * (k + 1)) := ⟨1, by omega⟩
    let f (i : Fin (2 * k)) : Fin (2 * (k + 1)) := ⟨i.val + 2, by omega⟩
    have hba : b ≠ a := by simp [a, b]
    let T : Module.End ℂ V := Complex.I • (C a).comp (C b)
    have hT (x : V) : T x = Complex.I • C a (C b x) := rfl
    have ht (x : V) : T (T x) = x := by
      simp only [hT, map_smul, smul_smul, Complex.I_mul_I, neg_one_smul,
        ha b a hba, map_neg, hs, neg_neg]
    have hflip (x : V) : T (C a x) = -(C a (T x)) := by
      simp only [hT, ha b a hba, map_neg, hs, smul_neg, map_smul]
    have hd' := Submodule.finrank_add_eq_of_isCompl (signSpaces T ht)
    rw [← (signFlip T (C a) (hs a) hflip).finrank_eq] at hd'
    have hcomm (i : Fin (2 * k)) (x : V) : T (C (f i) x) = C (f i) (T x) := by
      have hb : b ≠ f i := by simp [f, b, Fin.ext_iff]
      have hac : a ≠ f i := by simp [f, a, Fin.ext_iff]
      simp only [hT, ha b _ hb, map_neg, ha a _ hac, neg_neg, map_smul]
    let D (i : Fin (2 * k)) : Module.End ℂ (T.eigenspace 1) := (C (f i)).restrict
      (fun x hx ↦ Module.End.mem_eigenspace_iff.mpr (by
        rw [hcomm, Module.End.mem_eigenspace_iff.mp hx, map_smul]))
    have h := ih D (fun i x ↦ Subtype.ext (hs (f i) x.val)) (fun i j hij x ↦
      Subtype.ext (ha (f i) (f j) (fun h ↦ hij (Fin.ext (by
        have := congrArg Fin.val h
        simpa [f] using this))) x.val)) (by omega)
    rw [pow_succ]
    omega

end Module.End
