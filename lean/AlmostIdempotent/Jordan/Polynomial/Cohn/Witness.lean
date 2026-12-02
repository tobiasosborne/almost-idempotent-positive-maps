/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Polynomial.Glennie
public import Mathlib.Tactic.Linarith

/-!
# Degree and mass certificates for reversal sums

## Implementation notes

The rotation uses the anticommutator, while endpoint exchange uses the polarized sandwich.
Both operations add one leaf for each new letter and multiply the previous mass by a fixed
factor. Subtraction of a previously represented word adds its mass.
-/

@[expose] public section

namespace AlmostIdempotent.JordanPolynomial.Cohn

variable {ι : Type*}

/-- A homogeneous expansion of an element of the free algebra with a prescribed mass budget. -/
def Witness (k : ℕ) (M : ℝ) (x : FreeAlgebra ℝ ι) : Prop :=
  ∃ p : JordanPolynomial ι, p.IsHomogeneous k ∧ p.coeffMass ≤ M ∧ p.expand = x

namespace Witness

variable {k : ℕ} {M N : ℝ} {x y : FreeAlgebra ℝ ι}

/-- Increasing a budget preserves the certificate. -/
theorem mono (h : Witness k M x) (hMN : M ≤ N) : Witness k N x := by
  obtain ⟨p, hd, hm, he⟩ := h
  exact ⟨p, hd, hm.trans hMN, he⟩

/-- A generator has a one-leaf certificate of mass one. -/
theorem letter (i : ι) : Witness 1 1 (FreeAlgebra.ι ℝ i) :=
  ⟨var i, isHomogeneous_var i, (coeffMass_var i).le, eval_var _ _ _⟩

/-- Scaling a certificate scales its budget by the absolute coefficient. -/
theorem scale (h : Witness k M x) (c : ℝ) : Witness k (|c| * M) (c • x) := by
  obtain ⟨p, hd, hm, he⟩ := h
  refine ⟨c • p, hd.smul _, ?_, (eval_smul _ _ _ _).trans (congrArg (c • ·) he)⟩
  rw [coeffMass_smul]
  exact mul_le_mul_of_nonneg_left hm (abs_nonneg c)

/-- Subtract the second expansion from a certificate for a sum. -/
theorem cancel (hs : Witness k M (x + y)) (hy : Witness k N y) : Witness k (M + N) x := by
  obtain ⟨p, hd, hm, he⟩ := hs
  obtain ⟨q, hd', hm', he'⟩ := hy
  refine ⟨p + (-1 : ℝ) • q, hd.add (hd'.smul _), ?_, ?_⟩
  · simpa using add_le_add hm hm'
  · change (p + (-1 : ℝ) • q).eval _ _ = _
    rw [eval_add, eval_smul]
    change p.expand + (-1 : ℝ) • q.expand = x
    simp [he, he']

/-- An anticommutator with a generator costs twice the previous mass. -/
theorem pair (h : Witness k M x) (i : ι) :
    Witness (k + 1) (2 * M) (FreeAlgebra.ι ℝ i * x + x * FreeAlgebra.ι ℝ i) := by
  obtain ⟨p, hd, hm, he⟩ := h
  refine ⟨(2 : ℝ) • (var i * p), ?_, ?_, ?_⟩
  · simpa [Nat.add_comm] using ((isHomogeneous_var i).mul hd).smul (2 : ℝ)
  · simpa using mul_le_mul_of_nonneg_left hm (by norm_num : (0 : ℝ) ≤ 2)
  · change ((2 : ℝ) • (var i * p)).eval _ _ = _
    rw [eval_smul, eval_mul, eval_var, ← expand, he, symmMul_apply, smul_smul]
    norm_num

/-- A polarized sandwich with generator endpoints costs six times the previous mass. -/
theorem sandwich (h : Witness k M x) (i j : ι) :
    Witness (k + 2) (6 * M)
      (FreeAlgebra.ι ℝ i * x * FreeAlgebra.ι ℝ j +
        FreeAlgebra.ι ℝ j * x * FreeAlgebra.ι ℝ i) := by
  obtain ⟨p, hd, hm, he⟩ := h
  refine ⟨triple (var i) p (var j), ?_, ?_, ?_⟩
  · have hi := isHomogeneous_var i
    have hj := isHomogeneous_var j
    have h₁ : (var i * (p * var j)).IsHomogeneous (k + 2) := by
      convert hi.mul (hd.mul hj) using 1
      omega
    have h₂ : (var j * (var i * p)).IsHomogeneous (k + 2) := by
      convert hj.mul (hi.mul hd) using 1
      omega
    exact ((h₁.add h₂).add ((hd.mul (hi.mul hj)).smul (-1))).smul 2
  · simp [triple]
    linarith
  · unfold expand
    rw [eval_triple_symmMul]
    simp only [eval_var]
    rw [← expand, he]

end Witness
end AlmostIdempotent.JordanPolynomial.Cohn
