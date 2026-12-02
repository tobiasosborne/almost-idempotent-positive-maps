/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.JordanRequirements
public import Mathlib.LinearAlgebra.Lagrange
public import Mathlib.RingTheory.IntegralClosure.Algebra.Basic

/-!
# Detecting model squares in a special realization

## Implementation notes

On the finite real spectrum of a positive matrix, a polynomial interpolates the
square-root function. All its powers lift to the model through the Jordan product.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open Polynomial

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec}

/-- Evaluate a polynomial in a single model element inside a special realization. -/
private theorem polynomialLift (j : JBModel s →ₗ[ℝ] SA E) (hu : j 1 = 1)
    (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y)) (x : JBModel s) (q : ℝ[X]) :
    ∃ y : JBModel s, (j y : Op E) = aeval (j x : Op E) q := by
  have hp (k : ℕ) : ∃ y, (j y : Op E) = (j x : Op E) ^ k := by
    induction k with
    | zero => exact ⟨1, by simp [hu]⟩
    | succ k ih =>
      obtain ⟨u, hju⟩ := ih
      refine ⟨u * x, ?_⟩
      rw [hm, coe_jordanMul, hju, ← pow_succ, ← pow_succ', ← two_smul ℝ, smul_smul]
      norm_num
  induction q using Polynomial.induction_on with
  | C r =>
    refine ⟨r • 1, ?_⟩
    rw [map_smul, hu, aeval_C, Algebra.algebraMap_eq_smul_one]
    rfl
  | add q r hq hr =>
    obtain ⟨a, ha⟩ := hq
    obtain ⟨b, hb⟩ := hr
    exact ⟨a + b, by rw [map_add, map_add]; exact congrArg₂ (· + ·) ha hb⟩
  | monomial n r _ =>
    obtain ⟨y, hy⟩ := hp (n + 1)
    refine ⟨r • y, ?_⟩
    rw [map_smul, map_mul, aeval_C, map_pow, aeval_X, Algebra.algebraMap_eq_smul_one,
      smul_mul_assoc, one_mul]
    exact congrArg (r • ·) hy

/-- A special unital isometric Jordan realization reflects the cone of squares. -/
theorem square_iff_realization_nonneg (j : JBModel s →ₗ[ℝ] SA E) (hu : j 1 = 1)
    (hn : ∀ x, ‖j x‖ = ‖x‖) (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y))
    (x : JBModel s) : Square x ↔ 0 ≤ j x := by
  classical
  have hsquare (y) : (j (y * y) : Op E) = (j y : Op E) * j y := by
    rw [hm, coe_jordanMul, ← two_smul ℝ, smul_smul]
    norm_num
  constructor
  · rintro ⟨y, rfl⟩
    change 0 ≤ (j (y * y) : Op E)
    rw [hsquare]
    simpa only [(j y).property.star_eq] using star_mul_self_nonneg (j y : Op E)
  intro hx
  let a := (j x : Op E)
  have ha : IsSelfAdjoint a := (j x).property
  have hi : Function.Injective j := by
    intro b c hbc
    apply sub_eq_zero.mp
    apply norm_eq_zero.mp
    rw [← hn, map_sub, hbc, sub_self, norm_zero]
  rcases subsingleton_or_nontrivial (Op E) with htriv | hnontriv
  · exact ⟨0, hi (Subsingleton.elim _ _)⟩
  let p := minpoly ℝ a
  let t := p.roots.toFinset
  have ht {r : ℝ} (hr : r ∈ spectrum ℝ a) : r ∈ t := by
    apply Multiset.mem_toFinset.mpr
    apply (Polynomial.mem_roots (minpoly.ne_zero (IsIntegral.of_finite ℝ a))).mpr
    have hh := spectrum.subset_polynomial_aeval a p (Set.mem_image_of_mem _ hr)
    simpa [p, Polynomial.IsRoot] using hh
  let q := Lagrange.interpolate t id Real.sqrt
  have hq : (spectrum ℝ a).EqOn q.eval Real.sqrt :=
    fun r hr ↦ Lagrange.eval_interpolate_at_node Real.sqrt Function.injective_id.injOn (ht hr)
  obtain ⟨y, hy⟩ := polynomialLift j hu hm x q
  have hysq : (j y : Op E) = cfc Real.sqrt a := by
    rw [hy, ← cfc_polynomial q a ha]
    exact cfc_congr hq
  refine ⟨y, hi (Subtype.ext ?_)⟩
  rw [hsquare, hysq, ← cfc_mul Real.sqrt Real.sqrt a]
  exact ((cfc_congr fun r hr ↦ Real.mul_self_sqrt (spectrum_nonneg_of_nonneg
    (show 0 ≤ a from hx) hr)).trans (cfc_id' ℝ a ha)).symm

end AlmostIdempotent.Factorization
