/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Albert.DiagonalNorm
public import AlmostIdempotent.Resets.AlbertRotations.Orbit

/-!
# Extending a permutation-equivariant map by the Albert trace

## Implementation notes

The first column of a permutation-equivariant matrix determines every column.
Its two off-diagonal entries agree by the transposition fixing the column index.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- An equivariant endomorphism of the diagonal extends equivariantly to the Albert algebra. -/
theorem albertExtend (U : Diag 3 →ₗ[ℝ] Diag 3)
    (hU : ∀ (π : Equiv.Perm (Fin 3)) x, U (x ∘ π) = (U x) ∘ π) :
    ∃ V : Albert →ₗ[ℝ] Albert, (∀ x, V (albertDiag x) = albertDiag (U x)) ∧
      ∀ (g : Albert ≃ₗ[ℝ] Albert), (∀ x y, g (x * y) = g x * g y) →
        ∀ x, V (g x) = g (V x) := by
  let p (i : Fin 3) : Diag 3 := Pi.single i 1
  have hp (π : Equiv.Perm (Fin 3)) (i : Fin 3) : p i ∘ π = p (π.symm i) := by
    funext j
    simp [p, Pi.single_apply, Equiv.eq_symm_apply]
  have hcol (π : Equiv.Perm (Fin 3)) (i j : Fin 3) :
      U (p (π.symm i)) j = U (p i) (π j) := by
    rw [← hp, hU]; rfl
  have same := hcol (Equiv.swap 1 2) 0 1
  norm_num [Equiv.swap_apply_def] at same
  let β := U (p 0) 1
  let α := U (p 0) 0 - β
  have entry (i j : Fin 3) : U (p i) j = α * p i j + β := by
    have h := hcol (Equiv.swap 0 i) 0 j
    fin_cases i <;> fin_cases j <;> norm_num [α, β, p, Equiv.swap_apply_def, Pi.single_apply] at h ⊢
      <;> linarith
  let tr : Albert →ₗ[ℝ] ℝ := (∑ i : Fin 3, (LinearMap.proj i : Diag 3 →ₗ[ℝ] ℝ)).comp albertEntries
  have tr_apply (x : Albert) : tr x = ∑ i, (x.val i i).fst.re := by simp [tr]; rfl
  let V : Albert →ₗ[ℝ] Albert := α • LinearMap.id + β • tr.smulRight 1
  have V_apply (x : Albert) : V x = α • x + β • (tr x • 1) := rfl
  refine ⟨V, fun x ↦ ?_, fun g hg x ↦ ?_⟩
  · have decomp : ∑ i, x i • p i = x := by ext j; simp [p, Pi.single_apply]
    have ux (j : Fin 3) : U x j = α * x j + β * ∑ i, x i := by
      conv_lhs => rw [← decomp, map_sum]
      simp only [Finset.sum_apply, map_smul, Pi.smul_apply, smul_eq_mul, entry]
      simpa [p, Pi.single_apply, mul_add, Finset.sum_add_distrib, mul_comm] using
        (Finset.sum_mul Finset.univ x β).symm
    rw [V_apply, ← albertDiag_one, ← map_smul, ← map_smul, ← map_smul, ← map_add]
    apply congrArg albertDiag
    ext j
    simp [ux, tr, albertEntries_diag]
  · simp only [V_apply, map_add, map_smul, albertAut_one g hg, tr_apply, albertTrace g hg]

end AlmostIdempotent.N2
