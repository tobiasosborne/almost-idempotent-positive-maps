/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.StateRepair

/-!
# The weighted trace comparison for small blocks

## Implementation notes
Use the unnormalized ambient trace. The signed functional being repaired is a model trace state
composed with the signed decoder.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Trace comparison coefficient in (5). -/
def tracePairConst : ℝ := 300

/-- Trace commutator coefficient in (4). -/
def commutatorConst : ℝ := 24

/-- Real part of the unnormalized ambient trace in `t3-repair-sums` (4)–(6). -/
noncomputable def realTrace (a : Op E) := (LinearMap.trace ℂ E a.toLinearMap).re

/-- Hilbert–Schmidt norm used in `t3-repair-sums` (4). -/
noncomputable def hsNorm (a : Op E) := Real.sqrt (realTrace (star a * a))

/-- A trace state on a model, satisfied by the normalized real trace on a block. -/
structure TraceState (f : JBModel s →ₗ[ℝ] ℝ) : Prop where
  /-- The trace functional is nonnegative on squares. -/
  positive : ∀ a, 0 ≤ f (a * a)
  /-- Normalization at the global unit. -/
  unit : f 1 = 1
  /-- Associativity of the induced bilinear pairing. -/
  trace : ∀ a b c, f ((a * b) * c) = f (a * (b * c))

/-- Selecting a density close to fT, `t3-repair-sums` ⟨1⟩4 ⟨2⟩1. -/
theorem densityRepair (h : Small v η δ) (p : Signed v) (f : JBModel s →ₗ[ℝ] ℝ)
    (hf : TraceState f) :
    ∃ d : Op E, 0 ≤ d ∧ realTrace d = 1 ∧
      Close (2 * budget η δ) (fun X : SA E ↦ realTrace (d * X.val)) (fun X ↦ f (p.T X)) := by
  sorry

/-- Commutator estimate (4), `t3-repair-sums` ⟨1⟩5 ⟨2⟩1–2. -/
theorem traceCommutator (h : Small v η δ) (p : Signed v) (f : JBModel s →ₗ[ℝ] ℝ)
    (hf : TraceState f) (d : Op E) (hd : 0 ≤ d) (hu : realTrace d = 1)
    (hc : Close (2 * budget η δ) (fun X : SA E ↦ realTrace (d * X.val)) (fun X ↦ f (p.T X)))
    (y : JBModel s) :
    hsNorm (CFC.sqrt d * (p.D y).val - (p.D y).val * CFC.sqrt d) ≤
      commutatorConst * Real.sqrt (budget η δ) * ‖y‖ := by
  sorry

/-- Polarized trace estimate (5), `t3-repair-sums` ⟨1⟩5 ⟨2⟩3. -/
theorem tracePair (h : Small v η δ) (p : Signed v) (f : JBModel s →ₗ[ℝ] ℝ)
    (hf : TraceState f) (d : Op E) (hd : 0 ≤ d) (hu : realTrace d = 1)
    (hc : Close (2 * budget η δ) (fun X : SA E ↦ realTrace (d * X.val)) (fun X ↦ f (p.T X)))
    (a y : JBModel s) :
    |realTrace (CFC.sqrt d * (p.D a).val * CFC.sqrt d * (p.D y).val) - f (a * y)| ≤
      tracePairConst * budget η δ * ‖a‖ * ‖y‖ := by
  sorry

end AlmostIdempotent.Factorization
