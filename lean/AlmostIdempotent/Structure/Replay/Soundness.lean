/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Replay.Checker
import Mathlib.Tactic.Abel
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Soundness of the arithmetic table checker

The analytic proof uses the real norm bounds. The table and every numerical cost used in
a replay are passed as executable integer data.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ReplayChecker

open Sparse

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Evaluate a raw product tree in the target. -/
def Tree.eval (p : Product A) (V : ℕ → A) : Tree → A
  | .leaf i => V i
  | .node x y => p (x.eval p V) (y.eval p V)

/-- The residual of a pair after substituting its exact expansion. -/
def defect (p : Product A) (V : ℕ → A) (table : Table) (key : Pair) : A :=
  p (V key.1) (V key.2) - Sparse.eval V (table key)

/-- All costs present in the lookup are valid norm estimates. -/
def Valid (p : Product A) (V : ℕ → A) (table : Table) (s : ℝ) (costs : Costs) : Prop :=
  ∀ key d, costs key = some d → ‖defect p V table key‖ ≤ (d : ℝ) * s

variable {p : Product A} {V : ℕ → A} {table : Table} {s : ℝ} {costs : Costs}

/-- Charging succeeds only with sufficient aggregate cost. -/
theorem charge_sound (hcosts : Valid p V table s costs) {xs : Sparse Pair} {d : ℕ}
    (hd : charge costs xs = some d) : ‖Sparse.eval (defect p V table) xs‖ ≤ (d : ℝ) * s := by
  induction xs generalizing d with
  | nil =>
    simp [charge] at hd
    subst d
    simp
  | cons x xs ih =>
    rcases x with ⟨key, c⟩
    simp only [charge, Option.bind_eq_bind, Option.bind_eq_some_iff, Option.pure_def,
      Option.some.injEq] at hd
    obtain ⟨x, hx, tail, htail, rfl⟩ := hd
    have hc : |(c : ℝ)| = (c.natAbs : ℝ) := by
      rw [← Int.cast_abs, ← Int.natCast_natAbs, Int.cast_natCast]
    rw [Sparse.eval_cons]
    calc
      _ ≤ ‖(c : ℝ) • defect p V table key‖ + ‖Sparse.eval (defect p V table) xs‖ :=
        norm_add_le _ _
      _ ≤ (c.natAbs : ℝ) * ((x : ℝ) * s) + (tail : ℝ) * s := by
        rw [norm_smul, Real.norm_eq_abs, hc]
        gcongr
        · exact hcosts _ _ hx
        · exact ih htail
      _ = _ := by push_cast; ring

/-- Validity for both numerical bounds of a proper subtree. -/
def Reduction.Valid (V : ℕ → A) (s : ℝ) (x : A) (R : Reduction) : Prop :=
  ‖x‖ ≤ R.rawNorm ∧ ‖x - Sparse.eval V R.exact‖ ≤ (R.error : ℝ) * s

/-- Validity for the substitution part of the norm bound at a root. -/
def Root.Valid (p : Product A) (V : ℕ → A) (table : Table) (s : ℝ) (x : A) (R : Root) : Prop :=
  ‖x - (Sparse.eval V R.exact + Sparse.eval (defect p V table) R.residuals)‖ ≤ (R.error : ℝ) * s

/-- The product of two exact expansions is its table value plus the residuals. -/
private theorem join_eq (hcomm : ∀ a b, p a b = p b a) (X Y : Reduction) :
    p (Sparse.eval V X.exact) (Sparse.eval V Y.exact) =
      Sparse.eval V (join table X Y).exact +
        Sparse.eval (defect p V table) (join table X Y).residuals := by
  let R := collect (pairs pair X.exact Y.exact)
  have he (f g : Pair → A) (xs : Sparse Pair) :
      Sparse.eval f xs + Sparse.eval g xs = Sparse.eval (fun key ↦ f key + g key) xs := by
    induction xs with
    | nil => simp
    | cons x xs ih => simp only [Sparse.eval_cons, smul_add, ← ih]; abel
  have hp (i j : ℕ) :
      Sparse.eval V (table (pair i j)) + defect p V table (pair i j) = p (V i) (V j) := by
    unfold pair defect
    split <;> simp [hcomm]
  change _ = Sparse.eval V (collect (subst table R)) + Sparse.eval (defect p V table) R
  rw [eval_collect, eval_subst, he, show R = _ from rfl, eval_collect, eval_pairs V _ p pair hp]

/-- Replace the two inputs in order and charge exactly the two substitution terms. -/
private theorem join_sound (hcomm : ∀ a b, p a b = p b a)
    (hprod : ∀ a b, ‖p a b‖ ≤ 4 * ‖a‖ * ‖b‖) (hV : ∀ i, ‖V i‖ ≤ 128)
    {x y : A} {X Y : Reduction} (hX : Reduction.Valid V s x X)
    (hY : Reduction.Valid V s y Y) : Root.Valid p V table s (p x y) (join table X Y) := by
  unfold Root.Valid
  rw [← join_eq hcomm]
  have hx_nonneg : 0 ≤ (X.error : ℝ) * s := (norm_nonneg _).trans hX.2
  let x₀ := Sparse.eval V X.exact
  let y₀ := Sparse.eval V Y.exact
  have hx₀ : ‖x₀‖ ≤ 128 * (cost (fun _ ↦ 1) X.exact : ℝ) := by
    have hb := norm_eval_le V (fun _ ↦ 1) (xs := X.exact) (s := 128)
      (fun i _ ↦ by simpa using hV i.1)
    simpa [x₀, mul_comm] using hb
  calc
    ‖p x y - p x₀ y₀‖ = ‖p (x - x₀) y + p x₀ (y - y₀)‖ := by
      simp only [map_sub, LinearMap.sub_apply]; congr 1; abel
    _ ≤ ‖p (x - x₀) y‖ + ‖p x₀ (y - y₀)‖ := norm_add_le _ _
    _ ≤ 4 * ((X.error : ℝ) * s) * Y.rawNorm +
        4 * (128 * (cost (fun _ ↦ 1) X.exact : ℝ)) * ((Y.error : ℝ) * s) := by
      refine add_le_add ((hprod _ _).trans ?_) ((hprod _ _).trans ?_)
      · gcongr <;> first | exact hX.2 | exact hY.1
      · gcongr
        exact hY.2
    _ = _ := by simp only [join, Nat.cast_mul, Nat.cast_add, Nat.cast_ofNat]; ring

/-- Proper subexpressions are valid whenever their checked reduction succeeds. -/
theorem reduce_sound (hcomm : ∀ a b, p a b = p b a) (hprod : ∀ a b, ‖p a b‖ ≤ 4 * ‖a‖ * ‖b‖)
    (hV : ∀ i, ‖V i‖ ≤ 128) (hcosts : Valid p V table s costs)
    {x : Tree} {R : Reduction} (hr : reduce table costs x = some R) :
    Reduction.Valid V s (x.eval p V) R := by
  induction x generalizing R with
  | leaf i =>
    obtain rfl : _ = R := Option.some.inj hr
    simpa [Reduction.Valid, Tree.eval] using hV i
  | node x y ihX ihY =>
    simp only [reduce, Option.bind_eq_bind, Option.bind_eq_some_iff, Option.pure_def,
      Option.some.injEq] at hr
    obtain ⟨X, hX, Y, hY, extra, hExtra, rfl⟩ := hr
    have hx := ihX hX
    have hy := ihY hY
    have hj := join_sound hcomm hprod hV hx hy (table := table)
    refine ⟨(hprod _ _).trans ?_, ?_⟩
    · simp only [Nat.cast_mul, Nat.cast_ofNat]
      gcongr <;> first | exact hx.1 | exact hy.1
    · have hcharge := charge_sound hcosts hExtra
      let J := join table X Y
      change ‖p (x.eval p V) (y.eval p V) - Sparse.eval V J.exact‖ ≤
        ((J.error + extra : ℕ) : ℝ) * s
      rw [show p (x.eval p V) (y.eval p V) - Sparse.eval V J.exact =
        (p (x.eval p V) (y.eval p V) -
          (Sparse.eval V J.exact + Sparse.eval (defect p V table) J.residuals)) +
          Sparse.eval (defect p V table) J.residuals by abel]
      simpa only [Nat.cast_add, add_mul] using (norm_add_le _ _).trans (add_le_add hj hcharge)

/-- A root substitutes only its two proper reductions. -/
private theorem reduceRoot_sound (hcomm : ∀ a b, p a b = p b a)
    (hprod : ∀ a b, ‖p a b‖ ≤ 4 * ‖a‖ * ‖b‖) (hV : ∀ i, ‖V i‖ ≤ 128)
    (hcosts : Valid p V table s costs) {x y : Tree} {R : Root}
    (hr : reduceRoot table costs x y = some R) :
    Root.Valid p V table s (p (x.eval p V) (y.eval p V)) R := by
  simp only [reduceRoot, Option.bind_eq_bind, Option.bind_eq_some_iff, Option.pure_def,
    Option.some.injEq] at hr
  obtain ⟨X, hX, Y, hY, rfl⟩ := hr
  exact join_sound hcomm hprod hV (reduce_sound hcomm hprod hV hcosts hX)
    (reduce_sound hcomm hprod hV hcosts hY)

/-- The bounds of a positive and a negative root add. -/
private theorem cyclicRoots_sound (hcomm : ∀ a b, p a b = p b a)
    (hprod : ∀ a b, ‖p a b‖ ≤ 4 * ‖a‖ * ‖b‖) (hV : ∀ i, ‖V i‖ ≤ 128)
    (hcosts : Valid p V table s costs) {a b c v : ℕ} {R : Root}
    (hr : cyclicRoots table costs a b c v = some R) :
    Root.Valid p V table s
      (p (V a) (p (p (V b) (V c)) (V v)) - p (p (V b) (V c)) (p (V a) (V v))) R := by
  simp only [cyclicRoots, Option.bind_eq_bind, Option.bind_eq_some_iff, Option.pure_def,
    Option.some.injEq] at hr
  obtain ⟨X, hX, Y, hY, rfl⟩ := hr
  have hx := reduceRoot_sound hcomm hprod hV hcosts hX
  have hy := reduceRoot_sound hcomm hprod hV hcosts hY
  simp only [Root.Valid, Tree.eval] at hx hy
  simp only [Root.Valid, eval_append, eval_scale, Int.cast_neg, Int.cast_one, neg_smul, one_smul,
    Nat.cast_add, add_mul]
  convert (norm_sub_le _ _).trans (add_le_add hx hy) using 2
  abel

/-- Bounds for all six substitutions in the row. -/
private theorem relation_sound (hcomm : ∀ a b, p a b = p b a)
    (hprod : ∀ a b, ‖p a b‖ ≤ 4 * ‖a‖ * ‖b‖) (hV : ∀ i, ‖V i‖ ≤ 128)
    (hcosts : Valid p V table s costs) {r : Row} {R : Root}
    (hr : relation table costs r = some R) :
    Root.Valid p V table s (polarized p (V r.a) (V r.b) (V r.c) (V r.v)) R := by
  simp only [relation, Option.bind_eq_bind, Option.bind_eq_some_iff, Option.pure_def,
    Option.some.injEq] at hr
  obtain ⟨X, hX, Y, hY, Z, hZ, rfl⟩ := hr
  have hx := cyclicRoots_sound hcomm hprod hV hcosts hX
  have hy := cyclicRoots_sound hcomm hprod hV hcosts hY
  have hz := cyclicRoots_sound hcomm hprod hV hcosts hZ
  unfold Root.Valid at hx hy hz
  simp only [Root.Valid, polarized, eval_collect, eval_append, Nat.cast_add, add_mul]
  convert ((norm_add_le _ _).trans (add_le_add (norm_add_le _ _) le_rfl)).trans
    (add_le_add (add_le_add hx hy) hz) using 2
  abel

/-- Split the evaluation into the distinguished pair and all other terms. -/
private theorem eval_coeff (W : Pair → A) (target : Pair) (xs : Sparse Pair) :
    Sparse.eval W xs =
      (coeff target xs : ℝ) • W target + Sparse.eval W (xs.filter fun term ↦ term.1 != target) := by
  induction xs with
  | nil => simp [coeff]
  | cons x xs ih =>
    rcases x with ⟨key, c⟩
    by_cases h : key = target
    · subst key
      simp [coeff, ih, add_smul, add_assoc]
    · simp [coeff, h, ih, add_left_comm]

/-- Soundness of the integer ceiling formula used by the checker. -/
private theorem ceil_mul (error c : ℕ) (hc : 0 < c) : error ≤ ((error + c - 1) / c) * c := by
  have hs := Nat.mod_add_div (error + c - 1) c
  rw [Nat.mul_comm c] at hs
  have hm := Nat.mod_lt (error + c - 1) hc
  omega

/-- A successful row bounds its distinguished residual by its checked cost. -/
theorem check_sound {m : Product A} {e : A} {h : ℝ} (ha : IsNormApproxJB h m e)
    (hh : h ≤ 1) (hs : h ≤ s) (hV : ∀ i, ‖V i‖ ≤ 128)
    (hcosts : Valid (doubled m) V table s costs)
    {r : Row} {d : ℕ} (hr : check table costs r = some d) :
    ‖defect (doubled m) V table r.target‖ ≤ (d : ℝ) * s := by
  have hs₀ : 0 ≤ s := ((abs_nonneg _).trans ha.norm_unit).trans hs
  have hcomm (x y : A) : doubled m x y = doubled m y x := by simp [doubled, ha.comm x y]
  have hprod (x y : A) : ‖doubled m x y‖ ≤ 4 * ‖x‖ * ‖y‖ := by
    simp only [doubled, LinearMap.smul_apply, norm_smul,
      Real.norm_of_nonneg (by norm_num : 0 ≤ (2 : ℝ))]
    calc
      _ ≤ 2 * ((1 + h) * ‖x‖ * ‖y‖) := by gcongr; exact ha.norm_mul_le x y
      _ = (2 * (1 + h)) * ‖x‖ * ‖y‖ := by ring
      _ ≤ _ := by gcongr; linarith
  unfold check at hr
  split at hr
  · contradiction
  · simp only [Option.bind_eq_bind, Option.bind_eq_some_iff] at hr
    obtain ⟨R, hR, h⟩ := hr
    split at h
    · rename_i hgood
      simp only [Option.bind_eq_some_iff, Option.pure_def,
        Option.some.injEq] at h
      obtain ⟨extra, hExtra, rfl⟩ := h
      have hb := relation_sound hcomm hprod hV hcosts hR
      have hp := polarized_bound ha hs (hV r.a) (hV r.b) (hV r.c) (hV r.v)
      have hd := charge_sound hcosts hExtra
      unfold Root.Valid at hb
      rw [hgood.1, eval_nil, zero_add, eval_coeff _ r.target] at hb
      let W := defect (doubled m) V table
      let c := coeff r.target R.residuals
      let L := Sparse.eval W (R.residuals.filter fun term ↦ term.1 != r.target)
      let P := polarized (doubled m) (V r.a) (V r.b) (V r.c) (V r.v)
      have hc : 0 < c.natAbs := hgood.2
      have hnorm : (c.natAbs : ℝ) * ‖W r.target‖ ≤
          ((108 * 128 ^ 4 + R.error + extra : ℕ) : ℝ) * s := by
        have hcast : |(c : ℝ)| = (c.natAbs : ℝ) := by
          rw [← Int.cast_abs, ← Int.natCast_natAbs, Int.cast_natCast]
        rw [← hcast, ← Real.norm_eq_abs, ← norm_smul]
        rw [show (c : ℝ) • W r.target = P - (P - ((c : ℝ) • W r.target + L)) - L by abel]
        have hsum : ‖P - (P - ((c : ℝ) • W r.target + L)) - L‖ ≤
            ‖P‖ + ‖P - ((c : ℝ) • W r.target + L)‖ + ‖L‖ :=
          (norm_sub_le _ _).trans (add_le_add (norm_sub_le _ _) le_rfl)
        exact hsum.trans (by push_cast; nlinarith only [hp, hb, hd])
      apply le_of_mul_le_mul_left _ (Nat.cast_pos.mpr hc : 0 < (c.natAbs : ℝ))
      refine hnorm.trans ?_
      have hcdiv := ceil_mul (108 * 128 ^ 4 + R.error + extra) c.natAbs hc
      have hcdiv' : ((108 * 128 ^ 4 + R.error + extra : ℕ) : ℝ) ≤
          (((108 * 128 ^ 4 + R.error + extra + c.natAbs - 1) / c.natAbs : ℕ) : ℝ) *
            (c.natAbs : ℝ) := by exact_mod_cast hcdiv
      simpa only [mul_left_comm, mul_comm, mul_assoc] using mul_le_mul_of_nonneg_right hcdiv' hs₀
    · contradiction

end AlmostIdempotent.N2.ReplayChecker
