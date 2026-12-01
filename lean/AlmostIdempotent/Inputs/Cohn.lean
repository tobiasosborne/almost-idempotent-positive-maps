/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Algebra.Basic
public import Mathlib.Basic.Real.Basic

/-!
# Three-generator reversible words

## Implementation notes
Polynomial identities are represented by evaluations for arbitrary real associative algebras.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

/-- Bracketed Jordan monomials, as used in `t3-linear-general` ⟨1⟩3–4. -/
inductive Monomial (ι : Type*) where
  | var (i : ι)
  | fork (l r : Monomial ι)

/-- Number of generator occurrences. -/
def Monomial.degree {ι : Type*} : Monomial ι → ℕ
  | .var _ => 1
  | .fork l r => l.degree + r.degree

/-- Interpretation for an explicit binary product. -/
def Monomial.eval {ι A : Type*} (m : A → A → A) (a : ι → A) : Monomial ι → A
  | .var i => a i
  | .fork l r => m (l.eval m a) (r.eval m a)

/-- Reversal-sum identity in free letters after evaluation in an associative real algebra. -/
def Represents {ι : Type} (w : List ι) (ts : List (ℝ × Monomial ι)) : Prop :=
  ∀ (A : Type) [Ring A] [Algebra ℝ A] (a : ι → A),
    (w.map a).prod + (w.reverse.map a).prod =
      (ts.map fun t ↦ t.1 • t.2.eval (fun x y ↦ (2⁻¹ : ℝ) • (x * y + y * x)) a).sum

-- The qualitative statements of Cohn's Thm 4.2 (all word lengths) and Scholium 4.3 (the tetrad)
-- were removed (orchestrator, 2026-12-01): no proof uses them. The project uses only the
-- quantitative form for words of length ≤ 11 (`Factorization.boundedReversal`), which is proved
-- from `Jordan/Polynomial/Cohn.lean`.

end AlmostIdempotent.Inputs
