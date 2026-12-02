/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.Coordinates

/-!
# Hermitian matrices supported on disjoint coordinate pairs

## Implementation notes

Squaring a paired Hermitian matrix gives a real diagonal. The Jordan square norm
then bounds the original matrix by the largest coefficient norm.
-/

@[expose] public section

noncomputable section

open scoped Matrix
open Matrix

namespace AlmostIdempotent.N2

variable {K : Type} [Ring K] [StarRing K] {n : ℕ}

/-- Row weights for a direct sum of Hermitian two-by-two off-diagonal blocks. -/
def matchingWeight (p : Fin n → Fin n) (u : Fin n → K) (i : Fin n) : K :=
  if i < p i then u i else if p i < i then star (u (p i)) else 0

/-- The nonzero entry in the opposite row is the conjugate of the original weight. -/
lemma matchingWeight_star {p : Fin n → Fin n} (hp : Function.Involutive p)
    (u : Fin n → K) (i : Fin n) : star (matchingWeight p u (p i)) = matchingWeight p u i := by
  rcases lt_trichotomy i (p i) with h | h | h
  · simp [matchingWeight, hp i, h, h.asymm]
  · simp [matchingWeight, ← h]
  · simp [matchingWeight, hp i, h, h.asymm]

/-- The Hermitian matrix supported on the two-cycles of an involution. -/
def pairedMatrix (p : Fin n → Fin n) (hp : Function.Involutive p) (u : Fin n → K) :
    HermMat K n where
  val := of fun i j ↦ if p i = j then matchingWeight p u i else 0
  isHermitian := by
    apply IsHermitian.ext
    intro i j
    by_cases h : p i = j
    · subst j
      simp [hp i, matchingWeight_star hp]
    · have h' : p j ≠ i := fun e ↦ h (by rw [← e, hp j])
      simp [h, h']

/-- Two matrices supported on the same matching have diagonal product. -/
lemma pairedMatrix_mul {p : Fin n → Fin n} (hp : Function.Involutive p)
    (u v : Fin n → K) :
    (pairedMatrix p hp u).val * (pairedMatrix p hp v).val =
      diagonal (fun i ↦ matchingWeight p u i * star (matchingWeight p v i)) := by
  apply Matrix.ext
  intro i j
  have hw : matchingWeight p v (p i) = star (matchingWeight p v i) := by
    rw [← matchingWeight_star hp v i, star_star]
  rw [Matrix.mul_apply, Finset.sum_eq_single (p i)]
  · simp [pairedMatrix, Matrix.diagonal, hp i, hw, mul_ite]
  · intro l _ hl
    simp [pairedMatrix, Ne.symm hl]
  · simp

variable [Algebra ℝ K] [StarModule ℝ K]

/-- In a square the symmetrized matrix product reduces to the ordinary square. -/
lemma hermitian_square_val (a : HermMat K n) : (a * a).val = a.val * a.val := by
  rw [HermMat.mul_val, ← two_smul ℝ, smul_smul]
  norm_num

/-- Bound the Jordan norm of a matching using the diagonal of its square. The
coefficient function is the squared absolute value of a real, complex or quaternionic entry. -/
theorem pairedMatrix_norm_le [HermMat.StandardCase K n] (q : K → ℝ)
    (hq : ∀ a, a * star a = algebraMap ℝ K (q a)) (hz : q 0 = 0)
    (hstar : ∀ a, q (star a) = q a) (hnn : ∀ a, 0 ≤ q a)
    {p : Fin n → Fin n} (hp : Function.Involutive p) (u : Fin n → K)
    {r : ℝ} (hr : 0 ≤ r) (hu : ∀ i, q (u i) ≤ r ^ 2) : ‖pairedMatrix p hp u‖ ≤ r := by
  let f := fun i ↦ q (matchingWeight p u i)
  have he : pairedMatrix p hp u * pairedMatrix p hp u = scalarDiagonal K n f := by
    apply HermMat.ext
    rw [hermitian_square_val, pairedMatrix_mul]
    change diagonal _ = diagonal (fun i ↦ algebraMap ℝ K (q (matchingWeight p u i)))
    congr 1
    funext i
    exact hq _
  have h := scalarDiagonal_norm_le (K := K) f (sq_nonneg r) (by
    intro i
    dsimp only [f]
    rw [abs_of_nonneg (hnn _)]
    unfold matchingWeight
    split_ifs <;> simp [hu, hstar, hz, sq_nonneg])
  have hsq : ‖pairedMatrix p hp u‖ ^ 2 ≤ r ^ 2 := calc
    _ = ‖pairedMatrix p hp u * pairedMatrix p hp u‖ :=
      (HermMat.unitalJBLaws.toIsJBNorm.norm_sq (pairedMatrix p hp u)).symm
    _ = ‖scalarDiagonal K n f‖ := congrArg (‖·‖) he
    _ ≤ _ := h
  nlinarith [norm_nonneg (pairedMatrix p hp u)]

end AlmostIdempotent.N2
