/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Algebra.Basic
public import Mathlib.Algebra.Star.Module
import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.Module
import Mathlib.Tactic.Linarith

/-!
# Projection onto anticommuting multipliers

Conjugation by a skew orthogonal generator is an involution. Averaging with
its negative projects onto the anticommutation relation and has norm at most one.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Clifford

variable {R : Type*} [NormedRing R] [NormedAlgebra ℝ R] [StarRing R] [StarModule ℝ R]

/-- The properties used of a previously corrected generator. -/
structure Generator (J : R) : Prop where
  /-- Skew-adjointness. -/
  skew : star J = -J
  /-- A skew orthogonal endomorphism squares to minus one. -/
  square : J * J = -1
  /-- The generator acts contractively on each side. -/
  norm_le : ‖J‖ ≤ 1

/-- Linear projection onto the operators anticommuting with the generator. -/
noncomputable def project (J X : R) : R := (1 / 2 : ℝ) • (X + J * X * J)

omit [StarModule ℝ R] in
/-- The projected operator anticommutes with the generator. -/
theorem project_anti {J : R} (hJ : Generator J) (X : R) :
    J * project J X = -(project J X * J) := by
  simp only [project, mul_smul_comm, smul_mul_assoc, ← smul_neg]
  congr 1
  have hl : J * (J * X * J) = -(X * J) := calc
    _ = (J * J) * (X * J) := by simp only [mul_assoc]
    _ = _ := by rw [hJ.square, neg_one_mul]
  have hr : (J * X * J) * J = -(J * X) := by rw [mul_assoc (J * X), hJ.square, mul_neg_one]
  rw [mul_add, add_mul, hl, hr]
  abel

omit [StarRing R] [StarModule ℝ R] in
/-- Projection preserves an anticommutation relation already shared by both inputs. -/
theorem project_preserves {I J X : R} (hJ : I * J = -(J * I)) (hX : I * X = -(X * I)) :
    I * project J X = -(project J X * I) := by
  simp only [project, mul_smul_comm, smul_mul_assoc, ← smul_neg]
  congr 1
  rw [mul_add, add_mul, hX, ← mul_assoc I, ← mul_assoc I, hJ]
  simp only [neg_mul, mul_assoc, hJ, hX, mul_neg, neg_neg]
  abel

omit [StarModule ℝ R] in
/-- Projection is a contraction in the operator norm. -/
theorem norm_project {J : R} (hJ : Generator J) (X : R) : ‖project J X‖ ≤ ‖X‖ := by
  have hh : ‖J * X * J‖ ≤ ‖X‖ := calc
    _ ≤ (‖J‖ * ‖X‖) * ‖J‖ :=
      (norm_mul_le ..).trans (mul_le_mul_of_nonneg_right (norm_mul_le ..) (norm_nonneg _))
    _ ≤ 1 * ‖X‖ * 1 := by gcongr <;> exact hJ.norm_le
    _ = _ := by ring
  rw [project, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
  linarith [norm_add_le X (J * X * J)]

omit [StarModule ℝ R] in
/-- The projection moves an operator by at most half its anticommutator norm. -/
theorem project_move {J : R} (hJ : Generator J) (X : R) :
    ‖project J X - X‖ ≤ (1 / 2 : ℝ) * ‖J * X + X * J‖ := by
  have he : project J X - X = (1 / 2 : ℝ) • (J * (J * X + X * J)) := by
    rw [project, mul_add, ← mul_assoc J J, hJ.square, neg_one_mul, ← mul_assoc]
    module
  rw [he, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
  apply mul_le_mul_of_nonneg_left _ (by norm_num)
  exact (norm_mul_le ..).trans (mul_le_of_le_one_left (norm_nonneg _) hJ.norm_le)

/-- Project successively onto the relations imposed by a list of generators. -/
noncomputable def impose (l : List R) (X : R) : R := l.foldr project X

omit [StarModule ℝ R] in
/-- Successive projections accumulate their displacements on the original input. -/
theorem impose_move (l : List R) (X : R) {s : ℝ} (hg : ∀ J ∈ l, Generator J)
    (hs : ∀ J ∈ l, ‖J * X + X * J‖ ≤ s) :
    ‖impose l X - X‖ ≤ l.length * (s / 2) := by
  induction l with
  | nil => simp [impose]
  | cons J l ih =>
    have hJ := hg J (by simp)
    have htail := ih (fun K hK ↦ hg K (by simp [hK])) (fun K hK ↦ hs K (by simp [hK]))
    have he : project J (impose l X) - X =
        project J (impose l X - X) + (project J X - X) := by
      simp only [project, mul_sub, sub_mul, smul_add, smul_sub]
      abel
    change ‖project J (impose l X) - X‖ ≤ _
    rw [he]
    apply (norm_add_le ..).trans
    simp only [List.length_cons, Nat.cast_add, Nat.cast_one]
    linarith [norm_project hJ (impose l X - X), project_move hJ X, hs J (by simp)]

omit [StarRing R] [StarModule ℝ R] in
/-- A relation shared with the generators survives all successive projections. -/
theorem impose_preserves {I X : R} (l : List R) (hg : ∀ J ∈ l, I * J = -(J * I))
    (hx : I * X = -(X * I)) : I * impose l X = -(impose l X * I) := by
  induction l with
  | nil => exact hx
  | cons J l ih =>
    exact project_preserves (hg J (by simp)) (ih fun K hK ↦ hg K (by simp [hK]))

omit [StarModule ℝ R] in
/-- Every imposed relation holds on the output. -/
theorem impose_anti (l : List R) (X : R) (hg : ∀ J ∈ l, Generator J)
    (hp : l.Pairwise fun I J ↦ I * J = -(J * I)) :
    ∀ J ∈ l, J * impose l X = -(impose l X * J) := by
  induction l with
  | nil => simp
  | cons I l ih =>
    rw [List.pairwise_cons] at hp
    intro J hj
    rcases List.mem_cons.mp hj with rfl | hj
    · exact project_anti (hg J (by simp)) _
    · apply project_preserves
      · rw [hp.1 J hj, neg_neg]
      · exact ih (fun K hK ↦ hg K (by simp [hK])) hp.2 J hj

/-- Skew adjoints are preserved at every projection. -/
theorem impose_skew (l : List R) (X : R) (hg : ∀ J ∈ l, Generator J) (hx : star X = -X) :
    star (impose l X) = -impose l X := by
  induction l with
  | nil => exact hx
  | cons J l ih =>
    change star (project J (impose l X)) = -project J (impose l X)
    simp [project, (hg J (by simp)).skew, ih (fun K hK ↦ hg K (by simp [hK])), mul_assoc,
      ← smul_neg, neg_add_rev, add_comm]

end AlmostIdempotent.N2.Clifford
