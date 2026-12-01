/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Maximal
public import AlmostIdempotent.Structure.Composition

/-!
# Triangle closure and link dimensions (t2-effective 2–3)

The two-vertex case has no restriction on its mixed dimension.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Euclidean square form on an actual mixed range (t2-effective 2, equation 4). -/
theorem edgeForm (hm : d.Maximal) (i j : Fin r) (hij : i ≠ j) :
    ∃ g : d.E {i} {j} →ₗ[ℝ] d.E {i} {j} →ₗ[ℝ] ℝ, (∀ x y, g x y = g y x) ∧
      ∀ x, (x ≠ 0 → 0 < g x x) ∧ |g x x - ‖x‖ ^ 2| ≤ edgeError h * ‖x‖ ^ 2 ∧
        ‖m x x - ‖x‖ ^ 2 • (d.p {i} + d.p {j})‖ ≤ edgeError h * ‖x‖ ^ 2 := by
  sorry

/-- Actual ordered triangle tensor on the selected ranges (t2-effective 2.1). -/
noncomputable def edgeTensor (i j k : Fin r) :
    d.E {i} {j} →ₗ[ℝ] d.E {j} {k} →ₗ[ℝ] d.E {i} {k} :=
  (2 : ℝ) • ((m.compl₁₂ (d.E {i} {j}).subtype (d.E {j} {k}).subtype).compr₂
    (d.H {i} {k}).rangeRestrict)

/-- Doubled incident product agrees with its mixed component, with quantitative inverse
in the reverse direction on the same ordered ranges (t2-effective 2.1, equations 4–5). -/
theorem edgeCancellation (hm : d.Maximal) (i j k : Fin r) (hij : i ≠ j) (hjk : j ≠ k)
    (hik : i ≠ k) (x : d.E {i} {j}) (y : d.E {j} {k}) (hx : ‖x‖ = 1) :
    let z := edgeTensor d i j k x y
    ‖(z : A) - (2 : ℝ) • m x y‖ ≤ mixedProductBound * grid h * ‖y‖ ∧
      ‖(2 : ℝ) • d.H {j} {k} (m x z) - (y : A)‖ ≤ inverseEdgeBound * edgeError h * ‖y‖ := by
  sorry

/-- Multiplication by a unit edge vector identifies the other two spaces (t2-effective 2.1). -/
theorem triangleClosure (hm : d.Maximal) (i j k : Fin r) (hij : i ≠ j) (hjk : j ≠ k)
    (hik : i ≠ k) (a : d.Linked i j) (b : d.Linked j k) :
    d.Linked i k ∧ d.mixedDim {i} {j} = d.mixedDim {j} {k} ∧
      d.mixedDim {j} {k} = d.mixedDim {i} {k} := by
  sorry

/-- Equivalence relation needed by the finite assembly (t2-effective 1.2, 2.1). -/
theorem linkEquivalence (hm : d.Maximal) : Equivalence d.Linked := by
  sorry

/-- All distinct pairs in a clique are linked (t2-links (b)). -/
def Clique (S : Finset (Fin r)) : Prop := ∀ i ∈ S, ∀ j ∈ S, d.Linked i j

/-- Adams dimension test on a triangle (t2-effective 2.2). -/
theorem triangleDimensions (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S)
    (hs : 3 ≤ S.card) {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    d.mixedDim {i} {j} ∈ [1, 2, 4, 8] := by
  exact ApproxHurwitz.cliqueDimensions d (edgeForm d hm) (triangleClosure d hm) S hc hs hi hj hne

/-- Four vertices force a small associator; the octonion witness excludes eight
(t2-effective 3.2). -/
theorem quartetExcludesEight (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S)
    (hs : 4 ≤ S.card) {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    d.mixedDim {i} {j} ≠ 8 := by
  sorry

end AlmostIdempotent.N2
