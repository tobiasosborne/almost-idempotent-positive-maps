/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.Edges
public import AlmostIdempotent.Resets.AlbertRotations.Triality

/-!
# The related triple of a frame stabilizer

## Implementation notes

Squaring an edge gives the norm condition and multiplying incident edges gives
the octonion product constraint. The kernel on one edge is therefore at most two.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Coordinate action on an oriented edge. -/
noncomputable def edgeAction (g : Albert ≃ₗ[ℝ] Albert) (i j : Fin 3) : Octonion →ₗ[ℝ] Octonion :=
  (albertEntry i j).comp (g.toLinearMap.comp (albertEdgeMap i j))

/-- Frame fixing preserves the squared octonion length on each edge. -/
theorem edgeAction_normSq (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) (i j : Fin 3) (hij : i ≠ j) (c : Octonion) :
    (edgeAction g i j c).normSq = c.normSq := by
  let s := albertAtom i + albertAtom j
  have hs : g s = s := by simp only [s, albertAtom, map_add, hfix]
  have h := hg (albertEdge i j c) (albertEdge i j c)
  rw [albertEdge_sq i j hij, map_smul, hs] at h
  have e : g (albertEdge i j c) = albertEdge i j (edgeAction g i j c) :=
    albertAut_edge g hg hfix i j hij c
  rw [e, albertEdge_sq i j hij] at h
  have ht := congrArg (fun x ↦ albertEntries x i) h
  simpa [s, albertAtom, Pi.single_apply, hij, hij.symm] using ht.symm

/-- Multiplication of incident edges yields a related triple. -/
theorem edgeAction_mul (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) (x y : Octonion) :
    edgeAction g 0 2 (x * y) = edgeAction g 0 1 x * edgeAction g 1 2 y := by
  have h := hg (albertEdge 0 1 x) (albertEdge 1 2 y)
  have he (i j : Fin 3) (hij : i ≠ j) (c : Octonion) :
      g (albertEdge i j c) = albertEdge i j (edgeAction g i j c) :=
    albertAut_edge g hg hfix i j hij c
  rw [albertEdge_pair _ _ _ (by decide) (by decide) (by decide), map_smul, he 0 2 (by decide),
    he 0 1 (by decide), he 1 2 (by decide),
    albertEdge_pair _ _ _ (by decide) (by decide) (by decide)] at h
  have ht := congrArg (albertEntry 0 2) h
  simp only [map_smul] at ht
  have hi : Function.Injective (fun c : Octonion ↦ (2⁻¹ : ℝ) • c) :=
    smul_right_injective _ (by norm_num)
  have hh := hi ht
  change (albertEdge 0 2 _).val 0 2 = (albertEdge 0 2 _).val 0 2 at hh
  simpa only [albertEdge_entry 0 2 (by decide)] using hh

/-- The inverse frame stabilizer induces the inverse action on each edge. -/
noncomputable def edgeActionEquiv (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) (i j : Fin 3) (hne : i ≠ j) :
    Octonion ≃ₗ[ℝ] Octonion := by
  have inv (f : Albert ≃ₗ[ℝ] Albert) (hf : ∀ a b, f (a * b) = f a * f b)
      (hd : ∀ v, f (albertDiag v) = albertDiag v) (c : Octonion) :
      edgeAction f.symm i j (edgeAction f i j c) = c := by
    change (f.symm (albertEdge i j ((f (albertEdge i j c)).val i j))).val i j = c
    rw [← albertAut_edge f hf hd i j hne c, f.symm_apply_apply, albertEdge_entry i j hne]
  have hi (a b : Albert) : g.symm (a * b) = g.symm a * g.symm b := by
    apply g.injective
    simp [hg]
  have hd (v : Diag 3) : g.symm (albertDiag v) = albertDiag v := by
    apply g.injective
    rw [g.apply_symm_apply, hfix]
  exact { edgeAction g i j with
    invFun := edgeAction g.symm i j, left_inv := inv g hg hfix, right_inv := inv g.symm hi hd }

/-- The first edge of a frame stabilizer cannot act by octonion conjugation. -/
theorem albertFrame_not_conj (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) (h₁ : ∀ c, edgeAction g 0 1 c = star c) :
    False := by
  apply albertTriality_not_conj (edgeActionEquiv g hg hfix 1 2 (by decide))
    (edgeActionEquiv g hg hfix 0 2 (by decide))
  intro x y
  change edgeAction g 0 2 (x * y) = star x * edgeAction g 1 2 y
  rw [edgeAction_mul g hg hfix, h₁]

/-- Fixing the first edge pointwise leaves only one common sign on the other two. -/
theorem albertFrame_kernel (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) (h₁ : ∀ x, edgeAction g 0 1 x = x) :
    ∃ r : ℝ, (r = 1 ∨ r = -1) ∧ (∀ x, edgeAction g 1 2 x = r • x) ∧
      ∀ x, edgeAction g 0 2 x = r • x := by
  apply albertTriality_kernel
  · intro x y
    simpa [h₁] using edgeAction_mul g hg hfix x y
  · rw [edgeAction_normSq g hg hfix 1 2 (by decide)]
    simp [Octonion.normSq]

end AlmostIdempotent.N2
