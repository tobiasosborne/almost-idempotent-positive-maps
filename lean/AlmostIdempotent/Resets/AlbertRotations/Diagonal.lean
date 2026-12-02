/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.JordanRequirements
public import AlmostIdempotent.Jordan.Models.Instances
import Mathlib.Tactic.Module
import Mathlib.Tactic.FinCases

/-!
# Weighted diagonal traces on the Albert algebra

## Implementation notes

For the weight vector `(0,1,2)`, pairing the commutator direction
`[L_diag,L_x]x` with the diagonal weights gives a positive combination of
the three off-diagonal squared octonion norms.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- The real part of an octonion, as a linear functional. -/
def octReal : Octonion →ₗ[ℝ] ℝ where
  toFun x := x.fst.re
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- The real diagonal entries of an Albert matrix. -/
def albertEntries : Albert →ₗ[ℝ] Diag 3 where
  toFun x i := (x.val i i).fst.re
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- Embed three real scalars along the diagonal. -/
noncomputable def albertDiag : Diag 3 →ₗ[ℝ] Albert where
  toFun v := ⟨Matrix.diagonal (fun i ↦ v i • (1 : Octonion)),
    Matrix.isHermitian_diagonal_of_self_adjoint _ (by
      funext i
      change star (v i • (1 : Octonion)) = _
      rw [star_smul, star_trivial, star_one])⟩
  map_add' x y := by
    apply HermMat.ext
    simp [Matrix.diagonal_add, add_smul]
  map_smul' r x := by
    apply HermMat.ext
    change Matrix.diagonal _ = _ • Matrix.diagonal _
    rw [← Matrix.diagonal_smul]
    simp [Pi.smul_def, smul_smul]

/-- Diagonal multiplication weights an entry by the mean of its endpoint values. -/
theorem albertDiag_mul_val (v : Diag 3) (x : Albert) (i j : Fin 3) :
    (albertDiag v * x).val i j = ((v i + v j) / 2) • x.val i j := by
  simp only [HermMat.mul_val, Matrix.smul_apply, Matrix.add_apply, albertDiag,
    LinearMap.coe_mk, AddHom.coe_mk, Matrix.diagonal_mul, Matrix.mul_diagonal,
    smul_mul_assoc, mul_smul_comm, one_mul, mul_one]
  module

/-- The squared length of an entry can be computed in either orientation. -/
theorem albertEntry_normSq_symm (x : Albert) (i j : Fin 3) :
    (x.val i j).normSq = (x.val j i).normSq := by
  conv_lhs => rw [← x.isHermitian.apply i j]
  simp [Octonion.normSq]

/-- A zero squared octonion norm forces both quaternion components to vanish. -/
theorem octNormSq_eq_zero {x : Octonion} (hx : x.normSq = 0) : x = 0 := by
  have h := (add_eq_zero_iff_of_nonneg Quaternion.normSq_nonneg Quaternion.normSq_nonneg).mp hx
  exact Octonion.ext (Quaternion.normSq_eq_zero.mp h.1) (Quaternion.normSq_eq_zero.mp h.2)

/-- The product of opposite entries has real part the squared octonion length. -/
private theorem opposite_mul (x : Albert) (i j : Fin 3) :
    octReal (x.val i j * x.val j i) = (x.val i j).normSq := by
  conv_lhs => rw [← x.isHermitian.apply j i, Octonion.self_mul_star]
  rw [map_smul]
  change _ * (1 : ℝ) = _
  rw [mul_one]

/-- The diagonal of a square is the sum of the squared lengths in its row. -/
theorem albertSquare_entry (x : Albert) (i : Fin 3) :
    albertEntries (x * x) i = ∑ j, (x.val i j).normSq := by
  change octReal ((x * x).val i i) = _
  simp only [HermMat.mul_val, Matrix.smul_apply, Matrix.add_apply, Matrix.mul_apply, map_smul,
    map_add, map_sum, smul_eq_mul, opposite_mul]
  ring

/-- A zero diagonal entry of an idempotent forces the entire row to vanish. -/
theorem albertRow_zero {p : Albert} (hp : p * p = p) {i : Fin 3} (hi : albertEntries p i = 0)
    (j : Fin 3) : p.val i j = 0 := by
  have h := albertSquare_entry p i
  rw [hp, hi] at h
  apply octNormSq_eq_zero
  exact (Finset.sum_eq_zero_iff_of_nonneg fun _ _ ↦
    add_nonneg Quaternion.normSq_nonneg Quaternion.normSq_nonneg).mp h.symm j (Finset.mem_univ _)

/-- Real diagonal of the commutator with a diagonal multiplier and the element itself. -/
private theorem commutator_entry (v : Diag 3) (x : Albert) (i : Fin 3) :
    albertEntries (albertDiag v * (x * x) - x * (albertDiag v * x)) i =
      ∑ j, (v i - v j) / 2 * (x.val i j).normSq := by
  change octReal ((albertDiag v * (x * x) - x * (albertDiag v * x)).val i i) = _
  simp only [HermMat.sub_val, Matrix.sub_apply, map_sub, albertDiag_mul_val]
  rw [show (x * x).val i i = (2⁻¹ : ℝ) •
    ((∑ j, x.val i j * x.val j i) + ∑ j, x.val i j * x.val j i) by
      simp only [HermMat.mul_val, Matrix.smul_apply, Matrix.add_apply, Matrix.mul_apply]]
  rw [show (x * (albertDiag v * x)).val i i = (2⁻¹ : ℝ) •
    ((∑ j, x.val i j * (albertDiag v * x).val j i) +
      ∑ j, (albertDiag v * x).val i j * x.val j i) by
        rfl]
  simp only [map_smul, map_add, map_sum, smul_eq_mul]
  -- Expanding the second matrix product leaves the same opposite-entry products as the first.
  change _ - 2⁻¹ * ((∑ j, octReal (x.val i j * (albertDiag v * x).val j i)) +
    ∑ j, octReal ((albertDiag v * x).val i j * x.val j i)) = _
  simp only [albertDiag_mul_val, mul_smul_comm, smul_mul_assoc, map_smul,
    smul_eq_mul, opposite_mul, Fin.sum_univ_three]
  ring

/-- Vanishing of the weighted diagonal derivative forces every edge to vanish. -/
theorem albert_stationary_diagonal (x : Albert)
    (h : ∀ a b : Albert,
      let z := albertEntries (a * (b * x) - b * (a * x))
      z 1 + 2 * z 2 = 0) : ∀ i j, i ≠ j → x.val i j = 0 := by
  let v : Diag 3 := ![0, 1, 2]
  have e := h (albertDiag v) x
  dsimp only at e
  simp only [commutator_entry, Fin.sum_univ_three] at e
  norm_num [v, albertEntry_normSq_symm x 2 1] at e
  have hn (i j : Fin 3) : 0 ≤ (x.val i j).normSq :=
    add_nonneg Quaternion.normSq_nonneg Quaternion.normSq_nonneg
  have h₁ : (x.val 1 0).normSq = 0 := by linarith [hn 1 0, hn 2 0, hn 1 2]
  have h₂ : (x.val 2 0).normSq = 0 := by linarith [hn 1 0, hn 2 0, hn 1 2]
  have h₃ : (x.val 1 2).normSq = 0 := by linarith [hn 1 0, hn 2 0, hn 1 2]
  intro i j hij
  apply octNormSq_eq_zero
  fin_cases i <;> fin_cases j
  all_goals first
    | exact (hij rfl).elim
    | exact h₁
    | exact h₂
    | exact h₃
    | exact (albertEntry_normSq_symm x _ _).trans h₁
    | exact (albertEntry_normSq_symm x _ _).trans h₂
    | exact (albertEntry_normSq_symm x _ _).trans h₃

end AlmostIdempotent.N2
