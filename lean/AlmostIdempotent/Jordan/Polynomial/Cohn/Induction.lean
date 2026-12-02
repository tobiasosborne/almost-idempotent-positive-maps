/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Polynomial.Cohn.Route
public import AlmostIdempotent.Jordan.Polynomial.Cohn.Witness
public import Mathlib.Tactic.Abel
public import Mathlib.Tactic.Positivity

/-!
# Induction for three-generator reversal sums

## Implementation notes

A repeated letter among the first four positions gives a route to equal endpoints.
The equal-endpoint sandwich and each of the at most five moves cost at most six times
the largest budget for shorter words. This proves the bound uniformly in the length.
-/

@[expose] public section

namespace AlmostIdempotent.JordanPolynomial

variable {ι : Type*}

/-- Evaluate an associative word in its listed order, with the empty word evaluating to one. -/
def wordEval {A : Type*} [Monoid A] (v : ι → A) (w : List ι) : A :=
  (w.map v).prod

/-- The empty word evaluates to the multiplicative identity. -/
@[simp]
theorem wordEval_nil {A : Type*} [Monoid A] (v : ι → A) : wordEval v [] = 1 := rfl

/-- Prepending a letter is left multiplication by the corresponding entry. -/
@[simp]
theorem wordEval_cons {A : Type*} [Monoid A] (v : ι → A) (i : ι) (w : List ι) :
    wordEval v (i :: w) = v i * wordEval v w := rfl

/-- Concatenation of words evaluates to the ordinary associative product. -/
@[simp]
theorem wordEval_append {A : Type*} [Monoid A] (v : ι → A) (w u : List ι) :
    wordEval v (w ++ u) = wordEval v w * wordEval v u := by
  simp [wordEval]

/-- Substitution in a free associative word evaluates it in the target algebra. -/
theorem lift_wordEval {A : Type*} [Ring A] [Algebra ℝ A] (v : ι → A) (w : List ι) :
    FreeAlgebra.lift ℝ v (wordEval (FreeAlgebra.ι ℝ) w) = wordEval v w := by
  induction w with
  | nil => simp
  | cons i w ih => simp only [wordEval_cons, map_mul, FreeAlgebra.lift_ι_apply, ih]

/-- On words, the star of the free algebra reverses the order of the letters. -/
theorem star_wordEval (w : List ι) :
    star (wordEval (FreeAlgebra.ι ℝ) w) = wordEval (FreeAlgebra.ι ℝ) w.reverse := by
  induction w with
  | nil => simp
  | cons i w ih => simp [List.reverse_cons, ih]

/-- The base for the exponential coefficient-mass estimate in the sandwich argument. -/
def cohnCoeffBase : ℝ := 4000

namespace Cohn

/-- The sum of a free word and its reversal. -/
def revSum (w : List (Fin 3)) : FreeAlgebra ℝ (Fin 3) :=
  wordEval (FreeAlgebra.ι ℝ) w + wordEval (FreeAlgebra.ι ℝ) w.reverse

/-- The anticommutator of one generator with a reversal sum accounts for one rotation. -/
private theorem rotate_eq (a : Fin 3) (u : List (Fin 3)) :
    FreeAlgebra.ι ℝ a * revSum u + revSum u * FreeAlgebra.ι ℝ a =
      revSum (a :: u) + revSum (u ++ [a]) := by
  simp [revSum, List.reverse_cons, mul_add, add_mul]
  abel

/-- The polarized sandwich of a reversal sum accounts for endpoint exchange. -/
private theorem swap_eq (a b : Fin 3) (u : List (Fin 3)) :
    FreeAlgebra.ι ℝ a * revSum u * FreeAlgebra.ι ℝ b +
      FreeAlgebra.ι ℝ b * revSum u * FreeAlgebra.ι ℝ a =
      revSum (a :: (u ++ [b])) + revSum (b :: (u ++ [a])) := by
  simp [revSum, List.reverse_cons, mul_add, add_mul, mul_assoc]
  abel

/-- With a common budget for the shorter words, each route move costs at most six budgets. -/
private theorem route_witness {k : ℕ} (hk : 4 ≤ k) {M : ℝ} (hM : 0 ≤ M)
    (ih : ∀ u : List (Fin 3), 0 < u.length → u.length < k → Witness u.length M (revSum u))
    {w : List (Fin 3)} {n : ℕ} (r : Route w n) (hlen : w.length = k) :
    Witness k ((n + 1 : ℝ) * (6 * M)) (revSum w) := by
  induction r with
  | stop a u =>
    have hu : u.length + 2 = k := by simpa [Nat.add_assoc] using hlen
    have hs := (ih u (by omega) (by omega)).sandwich a a
    rw [swap_eq, hu] at hs
    have half := hs.scale (2⁻¹ : ℝ)
    rw [← two_smul ℝ, smul_smul] at half
    norm_num at half ⊢
    exact half.mono (by linarith)
  | @rotate a u n _ next =>
    have hu : u.length + 1 = k := by simpa using hlen
    have hs := (ih u (by omega) (by omega)).pair a
    rw [rotate_eq, hu] at hs
    have hnext := next (by simpa using hu)
    apply (hs.cancel hnext).mono
    push_cast
    linarith
  | @swap a b u n _ next =>
    have hu : u.length + 2 = k := by simpa [Nat.add_assoc] using hlen
    have hs := (ih u (by omega) (by omega)).sandwich a b
    rw [swap_eq, hu] at hs
    have hnext := next (by simpa [Nat.add_assoc] using hu)
    apply (hs.cancel hnext).mono
    push_cast
    linarith

/-- Strong induction on length, with direct certificates through degree three. -/
theorem bounded {cutoff : ℕ} (w : List (Fin 3)) (hw : 0 < w.length) (hmax : w.length ≤ cutoff) :
    Witness w.length (cohnCoeffBase ^ w.length) (revSum w) := by
  induction w using (measure List.length).wf.induction with
  | h w ih =>
    match w with
    | [] => simp at hw
    | [a] =>
      have h := (Witness.letter a).scale (2 : ℝ)
      simp [two_smul] at h
      simpa [revSum, List.reverse_cons, cohnCoeffBase] using
        h.mono (by norm_num : (2 : ℝ) ≤ 4000)
    | [a, b] =>
      have h := (Witness.letter b).pair a
      simpa [revSum, List.reverse_cons, cohnCoeffBase] using
        h.mono (by norm_num : (2 : ℝ) * 1 ≤ 4000 ^ 2)
    | [a, b, c] =>
      have h := (Witness.letter b).sandwich a c
      simpa [revSum, List.reverse_cons, mul_assoc, cohnCoeffBase] using
        h.mono (by norm_num : (6 : ℝ) * 1 ≤ 4000 ^ 3)
    | a :: b :: c :: d :: u =>
      let k := (a :: b :: c :: d :: u).length
      have hk : 4 ≤ k := by
        change 4 ≤ u.length + 1 + 1 + 1 + 1
        omega
      obtain ⟨n, hn, r⟩ := short_route a b c d u
      have hM : 0 ≤ cohnCoeffBase ^ (k - 1) := by unfold cohnCoeffBase; positivity
      have hr := route_witness hk hM (fun v hv hlt ↦
        (ih v (show v.length < k from hlt) hv (hlt.le.trans hmax)).mono
          (pow_le_pow_right₀ (by norm_num [cohnCoeffBase]) (by omega))) r rfl
      apply hr.mono
      change ((n : ℝ) + 1) * (6 * cohnCoeffBase ^ (k - 1)) ≤ cohnCoeffBase ^ k
      have hpow : cohnCoeffBase ^ k = cohnCoeffBase ^ (k - 1) * 4000 := by
        calc
          _ = cohnCoeffBase ^ ((k - 1) + 1) := congrArg (cohnCoeffBase ^ ·) (by omega)
          _ = _ := pow_succ _ _
      rw [hpow]
      have hn' : (n : ℝ) ≤ 5 := by exact_mod_cast hn
      nlinarith [mul_nonneg (sub_nonneg.mpr hn') hM]

end Cohn

end AlmostIdempotent.JordanPolynomial
