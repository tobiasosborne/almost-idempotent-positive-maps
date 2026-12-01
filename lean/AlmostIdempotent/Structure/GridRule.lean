/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.MixedProjection

/-!
# Word calculus on three disjoint blocks (t2-effective 1.1)

A support is a subset of the three positions, so the estimate stays independent of diagonal size.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Letters tested in a grid word (t2-effective 1.1). -/
inductive GridLetter where
  /-- Ambient multiplication at a partial sum. -/
  | multiplier (support : Finset (Fin 3))
  /-- Dictionary one-projection. -/
  | corner (support : Finset (Fin 3))
  /-- Ordered mixed projection on disjoint positions. -/
  | mixed (left right : Finset (Fin 3)) (disjoint : Disjoint left right)

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}

/-- Operator evaluation of a grid letter (t2-effective 1.1). -/
noncomputable def GridLetter.eval (d : Diagonal m e h r) (blocks : Fin 3 → Finset (Fin r)) :
    GridLetter → Module.End ℝ A
  | .multiplier S => m (d.p (S.biUnion blocks))
  | .corner S => d.Q (S.biUnion blocks)
  | .mixed S T _ => d.H (S.biUnion blocks) (T.biUnion blocks)

/-- Scalar evaluation at a retained joint spectral value (t2-effective 1.1). -/
noncomputable def GridLetter.symbol (a : Fin 3 → Fin 3) : GridLetter → ℝ :=
  let v := fun S : Finset (Fin 3) ↦ ∑ i ∈ S, (a i).val / (2 : ℝ)
  fun L ↦ match L with
    | .multiplier S => v S
    | .corner S => 2 * v S ^ 2 - v S
    | .mixed S T _ => 4 * v S * v T

/-- Zero-symbol word comparisons for arbitrary dictionary choices (t2-effective 1.1).
Replace the rightmost letter first on the retained products of spectral projections. -/
theorem gridRule (d : Diagonal m e h r) (blocks : Fin 3 → Finset (Fin r))
    (hb : Pairwise (fun i j ↦ Disjoint (blocks i) (blocks j)))
    (terms : List (ℝ × List GridLetter)) (hw : ∀ t ∈ terms, t.2.length ≤ 3)
    (hc : (terms.map (fun q ↦ |q.1|)).sum ≤ 20)
    (hz : ∀ a : Fin 3 → Fin 3, (∑ i, (a i).val) ≤ 2 →
      (terms.map (fun q ↦ q.1 * (q.2.map (GridLetter.symbol a)).prod)).sum = 0) :
    ∀ x : A, ‖(terms.map (fun q ↦ q.1 • (q.2.map (GridLetter.eval d blocks)).prod)).sum x‖ ≤
      grid h * ‖x‖ := by
  sorry

end AlmostIdempotent.N2
