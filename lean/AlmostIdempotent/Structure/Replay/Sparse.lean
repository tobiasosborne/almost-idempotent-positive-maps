/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Replay.Polarization
import Mathlib.Tactic.Module
import Mathlib.Tactic.Positivity

/-!
# Sparse integer combinations for table replay

The same operations collect basis coefficients and unordered pair residuals. Evaluating a
combination into a real normed space commutes with collecting equal keys.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- A list of terms of an integer linear combination. -/
abbrev Sparse (B : Type*) := List (B × ℤ)

namespace Sparse

variable {B C : Type*} {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Evaluate a combination by replacing each formal key with a vector. -/
def eval (V : B → A) (xs : Sparse B) : A := (xs.map fun (i, c) ↦ (c : ℝ) • V i).sum

@[simp] theorem eval_nil (V : B → A) : eval V [] = 0 := rfl

@[simp] theorem eval_cons (V : B → A) (i : B × ℤ) (xs : Sparse B) :
    eval V (i :: xs) = (i.2 : ℝ) • V i.1 + eval V xs := rfl

/-- Evaluation sends concatenation to addition. -/
theorem eval_append (V : B → A) (xs ys : Sparse B) :
    eval V (xs ++ ys) = eval V xs + eval V ys := by
  simp [eval, List.sum_append]

/-- Multiply every coefficient by an integer. -/
def scale (c : ℤ) (xs : Sparse B) : Sparse B := xs.map fun (i, d) ↦ (i, c * d)

/-- Scaling the coefficients scales the evaluation. -/
theorem eval_scale (V : B → A) (c : ℤ) (xs : Sparse B) :
    eval V (scale c xs) = (c : ℝ) • eval V xs := by
  induction xs with
  | nil => simp [scale]
  | cons x xs ih =>
    change eval V ((x.1, c * x.2) :: scale c xs) = _
    simp [smul_add, smul_smul, ih]

/-- Substitute a combination for each formal key. -/
def subst (F : B → Sparse C) (xs : Sparse B) : Sparse C :=
  xs.flatMap fun (i, c) ↦ scale c (F i)

/-- Evaluation after substitution composes the two evaluations. -/
theorem eval_subst (V : C → A) (F : B → Sparse C) (xs : Sparse B) :
    eval V (subst F xs) = eval (fun b ↦ eval V (F b)) xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    change eval V (scale x.2 (F x.1) ++ subst F xs) = _
    simp [eval_append, eval_scale, ih]

/-- Insert one coefficient, collecting it with the first matching key and removing zero. -/
def insert [DecidableEq B] (i : B) (c : ℤ) : Sparse B → Sparse B
  | [] => if c = 0 then [] else [(i, c)]
  | (j, d) :: xs =>
    if i = j then
      if c + d = 0 then xs else (j, c + d) :: xs
    else (j, d) :: insert i c xs

/-- The insertion preserves the represented vector plus the inserted term. -/
theorem eval_insert [DecidableEq B] (V : B → A) (i : B) (c : ℤ) (xs : Sparse B) :
    eval V (insert i c xs) = (c : ℝ) • V i + eval V xs := by
  induction xs with
  | nil => by_cases hc : c = 0 <;> simp [insert, hc]
  | cons x xs ih =>
    rcases x with ⟨j, d⟩
    by_cases hij : i = j
    · subst j
      by_cases hcd : c + d = 0
      · have h : (c : ℝ) + (d : ℝ) = 0 := by exact_mod_cast hcd
        simp [insert, hcd, ← add_assoc, ← add_smul, h]
      · simp [insert, hcd, add_smul, add_assoc]
    · simp [insert, hij, ih, add_left_comm]

/-- Collect all repeated keys and remove zero coefficients. -/
def collect [DecidableEq B] : Sparse B → Sparse B
  | [] => []
  | (i, c) :: xs => insert i c (collect xs)

/-- Collection preserves the represented vector. -/
theorem eval_collect [DecidableEq B] (V : B → A) (xs : Sparse B) :
    eval V (collect xs) = eval V xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [collect, eval_insert, ih]

/-- Sum of absolute coefficients weighted by individual norm bounds. -/
def cost (w : B → ℕ) (xs : Sparse B) : ℕ :=
  (xs.map fun (i, c) ↦ c.natAbs * w i).sum

/-- Triangle inequality for an integer combination at a common nonnegative scale. -/
theorem norm_eval_le (V : B → A) (w : B → ℕ) {xs : Sparse B} {s : ℝ}
    (hV : ∀ i ∈ xs, ‖V i.1‖ ≤ (w i.1 : ℝ) * s) :
    ‖eval V xs‖ ≤ (cost w xs : ℝ) * s := by
  induction xs with
  | nil => simp [cost]
  | cons x xs ih =>
    have hx := hV x (by simp)
    have hxs := ih (fun i hi ↦ hV i (List.mem_cons_of_mem _ hi))
    have hcast : |(x.2 : ℝ)| = (x.2.natAbs : ℝ) := by
      rw [← Int.cast_abs, ← Int.natCast_natAbs, Int.cast_natCast]
    rw [eval_cons]
    calc
      _ ≤ ‖(x.2 : ℝ) • V x.1‖ + ‖eval V xs‖ := norm_add_le _ _
      _ ≤ (x.2.natAbs : ℝ) * ((w x.1 : ℝ) * s) + (cost w xs : ℝ) * s := by
        rw [norm_smul, Real.norm_eq_abs, hcast]
        gcongr
      _ = _ := by simp [cost, add_mul, mul_assoc]

/-- All bilinear pairs of formal keys, with their product coefficients. -/
def pairs (pair : B → B → C) (xs ys : Sparse B) : Sparse C :=
  xs.flatMap fun (a, c) ↦ ys.map fun (b, d) ↦ (pair a b, c * d)

/-- Evaluation of formal pairs is the actual bilinear product of the evaluations. -/
theorem eval_pairs (V : B → A) (W : C → A) (p : Product A) (pair : B → B → C)
    (hp : ∀ i j, W (pair i j) = p (V i) (V j)) (xs ys : Sparse B) :
    eval W (pairs pair xs ys) = p (eval V xs) (eval V ys) := by
  have hright (a : B) (c : ℤ) (zs : Sparse B) :
      eval W (zs.map fun (b, d) ↦ (pair a b, c * d)) =
        p ((c : ℝ) • V a) (eval V zs) := by
    induction zs with
    | nil => simp
    | cons x zs ih =>
      simp [hp, map_add, map_smul, LinearMap.smul_apply, smul_smul, ih, mul_comm]
  induction xs with
  | nil => simp [pairs]
  | cons x xs ih =>
    change eval W ((ys.map fun (b, d) ↦ (pair x.1 b, x.2 * d)) ++ pairs pair xs ys) = _
    simp [eval_append, hright, ih, map_add, LinearMap.add_apply]

end Sparse
end AlmostIdempotent.N2
