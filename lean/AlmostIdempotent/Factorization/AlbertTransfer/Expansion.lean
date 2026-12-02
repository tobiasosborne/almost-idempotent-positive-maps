/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Inputs.Cohn
public import AlmostIdempotent.Inputs.McCrimmon
public import Mathlib.LinearAlgebra.BilinearMap

/-!
# Signed bracket expansion of Glennie's identity

## Implementation notes

A negative sign is a Boolean flag. Repeated terms are retained so that list length directly
bounds the absolute coefficient mass.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.GlennieExpansion

/-- A bracket tree in the three generators. -/
abbrev Word := Inputs.Monomial (Fin 3)
/-- A signed bracket tree, negative when its flag is true. -/
abbrev Term := Bool × Inputs.Monomial (Fin 3)

/-- Negate every coefficient. -/
def neg (s : List Term) := s.map fun (b,w) ↦ (!b,w)

/-- Distribute a bracket over two signed sums. -/
def prod (s t : List Term) :=
  s.flatMap fun (b,w) ↦ t.map fun (c,v) ↦ (xor b c, Inputs.Monomial.fork w v)

/-- Ordinary bracket expansion, following the two octads in McCrimmon's formula. -/
def terms : List Term :=
  let twice (s : List Term) := s ++ s
  let U a b := twice (prod a (prod a b)) ++ neg (prod (prod a a) b)
  let triple a b c := twice (prod a (prod b c) ++ prod c (prod a b) ++ neg (prod b (prod a c)))
  let z : List Term := [(false, .var 2)]
  let H a b := triple (U a (U b z)) z (twice (prod a b)) ++ neg (U a (U b (U z (twice (prod a b)))))
  let x : List Term := [(false, .var 0)]
  let y : List Term := [(false, .var 1)]
  H x y ++ neg (H y x)

-- Reduction traverses the 324-term expansion before testing the degrees.
set_option maxRecDepth 4096 in
/-- Every signed occurrence is homogeneous of degree eight. -/
theorem degree_eq (t : Term) (ht : t ∈ terms) : t.2.degree = 8 := by
  have h : terms.all (fun a ↦ a.2.degree == 8) = true := by decide +kernel
  simpa using List.all_eq_true.mp h t ht

-- The nested Cartesian products expand to a 324-element list.
set_option maxRecDepth 4096 in
/-- Count the signed occurrences before cancellation. -/
theorem length_eq : terms.length = 324 := by decide +kernel

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- Apply a sign to a coefficient. -/
def signed {A : Type*} [Neg A] (b : Bool) (x : A) := if b then -x else x

/-- Evaluate a signed list, allowing arbitrary interpretations for its trees. -/
def eval {A : Type*} [AddCommGroup A] (f : Word → A) (s : List Term) :=
  (s.map fun t ↦ signed t.1 (f t.2)).sum

variable (m : V →ₗ[ℝ] V →ₗ[ℝ] V) (a : Fin 3 → V)

private abbrev interpret := eval (Inputs.Monomial.eval (fun x y ↦ m x y) a)

/-- Concatenation adds the two evaluations. -/
private theorem eval_append (s t : List Term) :
    interpret m a (s ++ t) = interpret m a s + interpret m a t := by simp [interpret, eval]

/-- Negating the list negates its value. -/
private theorem eval_neg (s : List Term) : interpret m a (neg s) = - interpret m a s := by
  induction s with
  | nil => simp [interpret, eval, neg]
  | cons t s ih =>
    rcases t with ⟨b,w⟩
    cases b <;> simpa [interpret, eval, neg, signed, add_comm] using ih

/-- Evaluation distributes over the Cartesian product of the lists. -/
private theorem eval_prod (s t : List Term) :
    interpret m a (prod s t) = m (interpret m a s) (interpret m a t) := by
  have row (b : Bool) (w : Word) (l : List Term) :
      interpret m a (l.map fun (c,v) ↦ (xor b c, Inputs.Monomial.fork w v)) =
        m (signed b (w.eval (fun x y ↦ m x y) a)) (interpret m a l) := by
    induction l with
    | nil => simp [interpret, eval]
    | cons v l ih =>
      rcases v with ⟨c,v⟩
      change signed (xor b c) (m (w.eval _ a) (v.eval _ a)) +
        interpret m a (l.map _) = m _ (signed c (v.eval _ a) + interpret m a l)
      rw [ih, map_add]
      cases b <;> cases c <;> simp [signed]
  induction s with
  | nil => simp [prod, interpret, eval]
  | cons t' s ih =>
    rcases t' with ⟨b,w⟩
    change interpret m a (_ ++ prod s t) = m (_ + _) _
    rw [eval_append, row, ih, map_add, LinearMap.add_apply]
    rfl

/-- The signed expansion evaluates to precisely the fixed Glennie polynomial. -/
theorem eval_terms : eval (Inputs.Monomial.eval (fun x y ↦ m x y) a) terms =
    Inputs.glennie (fun x y ↦ m x y) (a 0) (a 1) (a 2) := by
  change interpret m a terms = _
  simp only [terms, Inputs.glennie, eval_append, eval_neg, eval_prod, two_nsmul, sub_eq_add_neg]
  simp [interpret, eval, signed, Inputs.Monomial.eval]

end AlmostIdempotent.Factorization.GlennieExpansion
