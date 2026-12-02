/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Matrix.NormalSpectrum
public import AlmostIdempotent.Resets.Matrix.ComplexPhases
public import AlmostIdempotent.Resets.Matrix.Commutators
public import AlmostIdempotent.Resets.Matrix.PairBlocks
public import Mathlib.Analysis.Real.Pi.Bounds
public import Mathlib.Analysis.SpecialFunctions.Exponential

/-!
# Two commutators for a complex diagonal logarithm

## Implementation notes

The cyclic difference of a bounded path is the sum of two differences that are
antisymmetric under reflections of the index cycle. Each reflection gives disjoint
Hermitian two-by-two blocks and costs at most half the height of the path.
-/

@[expose] public section

noncomputable section

open scoped Matrix
open Matrix

namespace AlmostIdempotent.N2

variable {n : ℕ}

/-- Control the Jordan norm by bounding one entry on each two-cycle. -/
private theorem complex_pair_norm {p : Fin n → Fin n} (hp : Function.Involutive p)
    (u : Fin n → ℂ) {r : ℝ} (hr : 0 ≤ r) (hu : ∀ i, ‖u i‖ ≤ r) :
    ‖pairedMatrix p hp u‖ ≤ r := by
  apply pairedMatrix_norm_le (fun z : ℂ ↦ ‖z‖ ^ 2) (fun z ↦ ?_) (by simp) (by simp)
    (fun _ ↦ sq_nonneg _) hp _ hr (fun i ↦ pow_le_pow_left₀ (norm_nonneg _) (hu i) 2)
  change z * (starRingEnd ℂ z) = ((‖z‖ ^ 2 : ℝ) : ℂ)
  rw [Complex.ofReal_pow, Complex.mul_conj']

/-- An antisymmetric phase on the two-cycles of a reflection is one commutator. -/
private theorem complex_matching_log (p : Fin n → Fin n) (hp : Function.Involutive p)
    (t : Fin n → ℝ) (ht : ∀ i, t (p i) = -t i) {r : ℝ} (hr : 0 ≤ r)
    (hb : ∀ i, |t i| ≤ r) : ∃ a b : HermMat ℂ n, ‖a‖ * ‖b‖ ≤ r / 2 ∧
      a.val * b.val - b.val * a.val = diagonal (fun i ↦ (t i : ℂ) * Complex.I) := by
  let u := fun (_ : Fin n) ↦ (1 : ℂ)
  let v := fun i ↦ ((-t i / 2 : ℝ) : ℂ) * Complex.I
  refine ⟨pairedMatrix p hp u, pairedMatrix p hp v, ?_, ?_⟩
  · have h₁ := complex_pair_norm hp u zero_le_one (by simp [u])
    have h₂ := complex_pair_norm hp v (r := r / 2) (by positivity) (fun i ↦ by
      simpa [v, norm_mul, abs_div] using
        (div_le_div_of_nonneg_right (hb i) (by norm_num : (0 : ℝ) ≤ 2)))
    exact (mul_le_mul h₁ h₂ (norm_nonneg _) zero_le_one).trans_eq (one_mul _)
  · rw [pairedMatrix_mul, pairedMatrix_mul, diagonal_sub]
    congr 1
    funext i
    rcases lt_trichotomy i (p i) with h | h | h
    · simp [matchingWeight, h, u, v]; ring
    · have h0 : t i = 0 := by have := ht i; rw [← h] at this; linarith
      simp [matchingWeight, ← h, h0]
    · simp [matchingWeight, h, h.asymm, u, v, ht]; ring

/-- A complex diagonal unitary is, up to a common unitary scalar, the exponential
of two Hermitian commutators of total cost at most two pi (t2-reset-bijective 3.2). -/
theorem complexDiagonalLog (hn : 2 ≤ n) (d : Fin n → ℂ) (hd : diagonal d ∈ unitary _) :
    ∃ (S : List (HermMat ℂ n × HermMat ℂ n)) (c : unitary ℂ),
      (S.map fun ab ↦ ‖ab.1‖ * ‖ab.2‖).sum ≤ 50 ∧
        NormedSpace.exp (commutatorLog S) = c.val • diagonal d := by
  have : NeZero n := ⟨by omega⟩
  obtain ⟨c, w, h0, hlast, hbound, hphase⟩ := complexPhaseIncrements (by omega) d hd
  let f := fun i : Fin n ↦ w i.castSucc
  have hsucc (i : Fin n) : f (i + 1) = w i.succ := by
    by_cases h : i.val + 1 < n
    · apply congrArg w (Fin.ext ?_)
      change ((i + 1 : Fin n) : ℕ) = i.val + 1
      exact Fin.val_add_one_of_lt' h
    · have ha : i + 1 = 0 := by
        apply Fin.ext
        have hlast : i.val + 1 = n := by have := i.isLt; omega
        simp [Fin.val_add, Nat.mod_eq_of_lt (by omega : 1 < n), hlast]
      have hb : i.succ = Fin.last n := Fin.ext (by have := i.isLt; simp; omega)
      rw [ha, hb, hlast]
      exact h0
  let t := fun i : Fin n ↦ f (-i) - f i
  let s := fun i : Fin n ↦ f (i+1) - f (-i)
  have diff (i j : Fin n) : |f i - f j| ≤ 2 * Real.pi := by
    apply abs_le.mpr
    dsimp only [f]
    constructor <;> linarith [(hbound i.castSucc).1, (hbound i.castSucc).2,
      (hbound j.castSucc).1, (hbound j.castSucc).2]
  obtain ⟨a, b, hab, hlog⟩ := complex_matching_log (fun i ↦ -i) neg_neg t
    (by simp [t]) (by positivity : 0 ≤ 2 * Real.pi) (fun i ↦ diff _ _)
  have hq (i : Fin n) : -(-i-1)-1 = i := by abel
  obtain ⟨a', b', hab', hlog'⟩ := complex_matching_log (fun i ↦ -i-1) hq s
    (fun i ↦ by simp [s, add_comm]) (by positivity : 0 ≤ 2 * Real.pi) (fun i ↦ diff _ _)
  refine ⟨[(a,b), (a',b')], c, ?_, ?_⟩
  · simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
    linarith [Real.pi_lt_four]
  · simp only [commutatorLog, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
      add_zero, hlog, hlog', diagonal_add, Matrix.exp_diagonal, ← diagonal_smul]
    congr 1
    funext i
    rw [Pi.coe_exp, ← Complex.exp_eq_exp_ℂ]
    change Complex.exp ((t i : ℂ) * Complex.I + (s i : ℂ) * Complex.I) = c.val * d i
    rw [← add_mul, ← Complex.ofReal_add, show t i + s i = w i.succ - w i.castSucc by
      dsimp only [t, s]; rw [hsucc]; dsimp only [f]; ring]
    exact hphase i

/-- Transport the diagonal logarithm of a normal complex unitary back to the original
basis. A scalar unitary multiplying its exponential cancels in the conjugation. -/
theorem complexBoundedMatrixLogs {n : ℕ} (hn : 2 ≤ n) :
    BoundedMatrixLogs (matrixActionGroup ℂ n).carrier := by
  intro g hg
  obtain ⟨U, hU, hU', hg⟩ := hg
  have hu : U ∈ unitary _ := ⟨hU', hU⟩
  have : IsStarNormal U := isStarNormal_of_mem_unitary hu
  obtain ⟨Q, d, he⟩ := Matrix.exists_unitary_diagonalization_of_isStarNormal U
  have hd : Matrix.diagonal d ∈ unitary _ := he ▸
    (unitary _).mul_mem ((unitary _).mul_mem (Unitary.star_mem Q.2) hu) Q.2
  obtain ⟨S, c, hc, hS⟩ := complexDiagonalLog hn d hd
  obtain ⟨S', hc', hS'⟩ := conjugateCommutatorLog Q S
  refine ⟨S', hc'.trans_le hc, fun x ↦ ?_⟩
  have he' : Q.val * Matrix.diagonal d * Q.val.conjTranspose = U := by
    rw [← he, ← Matrix.mul_assoc, ← Matrix.mul_assoc,
      show Q.val * Q.val.conjTranspose = 1 from Unitary.coe_mul_star_self Q,
      one_mul, Matrix.mul_assoc,
      show Q.val * Q.val.conjTranspose = 1 from Unitary.coe_mul_star_self Q,
      mul_one]
  rw [hS', hS, mul_smul_comm, smul_mul_assoc, he', hg]
  rw [Matrix.conjTranspose_smul, smul_mul_assoc, smul_mul_assoc, mul_smul_comm, smul_smul,
    c.prop.2, one_smul]

end AlmostIdempotent.N2
