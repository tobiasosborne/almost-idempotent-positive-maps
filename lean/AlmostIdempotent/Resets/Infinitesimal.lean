/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Linearization

/-!
# Linearized Jordan and derivation identities (t2-reset-bijective 1–2)

Use the actual first coefficients as real bilinear maps and endomorphisms.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Real bilinear coboundary for an explicit product (t2-reset-bijective 1). -/
def differential (m : Product A) (T : Module.End ℝ A) : Product A :=
  m.compr₂ T - m.comp T - m.compl₂ T

/-- Linearization of the Jordan polynomial in a chosen product (t2-reset-bijective 1). -/
def jordanVariation (m B : Product A) (x y : A) :=
  B x (m (m x x) y) + m x (B (m x x) y) + m x (m (B x x) y) -
    (B (m x x) (m x y) + m (B x x) (m x y) + m (m x x) (B x y))

/-- Gauge invariance and the six single insertions (t2-reset-bijective 1). -/
theorem linearizedJordan {m : Product A} {e : A} (ha : IsNormApproxJB 0 m e)
    (B : Product A) (T : Module.End ℝ A) {b : ℝ} (hb : ∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖) :
    ∀ x y, jordanVariation m (B + differential m T) x y = jordanVariation m B x y ∧
      ‖jordanVariation m B x y‖ ≤ 6 * b * ‖x‖ ^ 3 * ‖y‖ := by
  sorry

/-- The first variation of an inner derivation has controlled Leibniz defect
(t2-reset-bijective 2). -/
theorem linearizedDerivation {m : Product A} {e : A} (ha : IsNormApproxJB 0 m e)
    (B : Product A) (hs : ∀ x y, B x y = B y x) {D : ℝ}
    (hD : ∀ x y, ‖jordanVariation m B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) (a b c z : A) :
    let E := m a * m b - m b * m a
    let V := B a * m b + m a * B b - B b * m a - m b * B a
    ‖E (B c z) - B (E c) z - B c (E z) + differential m V c z‖ ≤
      derivationFactor * D * ‖a‖ * ‖b‖ * ‖c‖ * ‖z‖ := by
  sorry

end AlmostIdempotent.N2
