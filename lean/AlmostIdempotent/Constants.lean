/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Basic.Real.Basic
public import Mathlib.Algebra.Order.Field.Power

/-!
# The explicit constants of the main theorems

Each constant is a named definition with its numerical value, as in `summary/summary.tex` and
the nodes cited. Modules export their own constants by name together with the inequality they
satisfy; only the headline values live here.
-/

@[expose] public section

namespace AlmostIdempotent

/-- N1: the Jordan-defect constant, `ε ≤ 485 η` (node `n1-jordan`). -/
def n1Const : ℝ := 485

/-- N1: the threshold `η ≤ 1/16` (node `n1-spectral`). -/
noncomputable def n1Threshold : ℝ := 1 / 16

/-- N2: the reset constant `R_B = 4096 · 10⁷` (nodes `t2-reset-bijective`, `t2-effective`). -/
def resetConstB : ℝ := 4096 * 10 ^ 7

/-- N2: the threshold `ε_* = 10⁻¹¹⁰⁵` (node `t2-effective`). -/
noncomputable def n2Threshold : ℝ := (10 : ℝ) ^ (-1105 : ℤ)

/-- N3: the threshold `η_* = 10⁻¹¹⁰⁸` (nodes `t2-effective`, `t3-linear-general`). -/
noncomputable def n3Threshold : ℝ := (10 : ℝ) ^ (-1108 : ℤ)

/-- N3: the constant `3 · 10⁶⁹ (5 + 485 R_B)` (node `t3-linear-general`). -/
def n3Const : ℝ := 3 * 10 ^ 69 * (5 + 485 * resetConstB)

/-- N3 lower bound: the larger composition error is at least `‖Φ² - Φ‖ / 8`. -/
def n3LowerConst : ℝ := 8

end AlmostIdempotent
