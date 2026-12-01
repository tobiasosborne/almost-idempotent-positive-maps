/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.GridRule
public import Mathlib.Analysis.InnerProductSpace.Adjoint
public import Mathlib.Analysis.InnerProductSpace.PiL2
public import Mathlib.LinearAlgebra.Eigenspace.Basic

/-!
# Dimension of a linked triangle (t2-approx-hurwitz)

## Implementation notes

Use three separate coordinate maps from the same real Euclidean space. Their targets keep
the ambient submodule norm. Each coordinate map fixes the order of its edge projection even
when that edge occurs with its endpoints reversed in a product. The polar identification of
the output with the second input is a subsequent Euclidean isometry.

The correction family uses zero-based indices: operator `J i` corrects axis `i + 1` with
the paper's error `100 ^ (i + 2) * u`. Only its first three entries are ever constrained.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ApproxHurwitz

/-- Euclidean coordinates for one edge of real dimension `n`. -/
abbrev V (n : ℕ) := EuclideanSpace ℝ (Fin n)

/-- Real endomorphisms with their Euclidean operator norm. -/
abbrev Op (n : ℕ) := V n →L[ℝ] V n

/-- Bilinear norm bound after conversion to Euclidean edge coordinates (1.1). -/
def productBound : ℝ := 5

/-- Euclidean inverse error in units of the edge error (1.1). -/
def inverseFactor : ℝ := 1000

/-- Maximum norm-composition error admitted by the polar argument (1). -/
noncomputable def radius : ℝ := (10 : ℝ) ^ (-49 : ℤ)

/-- Error coefficient in the approximate skew identity (2.2). -/
def skewFactor : ℝ := 6

/-- Error coefficient in the approximate anticommutator (2.2). -/
def antiFactor : ℝ := 26

/-- Growth factor per corrected axis (3). -/
def growth : ℝ := 100

/-- Error coefficient for the skew projection at the next axis (3.1). -/
def projectionFactor : ℝ := 5

/-- Effective interval at the insertion point implies the polar error test (1). -/
theorem tensorSmall {h : ℝ} (h₀ : 0 ≤ h) (hs : h ≤ workingDefect n2Threshold) :
    0 ≤ tensorError h ∧ tensorError h ≤ radius := by
  sorry

section Edges

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- An ordered pair of endpoints with either orientation of the indicated edge. -/
def Orders (p : Fin r × Fin r) (i j : Fin r) : Prop := p = (i, j) ∨ p = (j, i)

/-- Range of the projection for a fixed choice of ordered endpoints. -/
noncomputable abbrev Edge (p : Fin r × Fin r) := d.E {p.1} {p.2}

/-- Square form and ambient square estimate supplied by `edgeForm` (effective (4)). -/
def HasEdgeForm (p : Fin r × Fin r) : Prop :=
  ∃ g : Edge d p →ₗ[ℝ] Edge d p →ₗ[ℝ] ℝ, (∀ x y, g x y = g y x) ∧
    ∀ x, (x ≠ 0 → 0 < g x x) ∧ |g x x - ‖x‖ ^ 2| ≤ edgeError h * ‖x‖ ^ 2 ∧
      ‖m x x - ‖x‖ ^ 2 • (d.p {p.1} + d.p {p.2})‖ ≤ edgeError h * ‖x‖ ^ 2

/-- Chart from the Euclidean model onto the ordered edge with its ambient norm. -/
abbrev Chart (p : Fin r × Fin r) (n : ℕ) := V n ≃ₗ[ℝ] Edge d p

/-- Norm comparison in coordinates of the square form. -/
def Adapted {p : Fin r × Fin r} {n : ℕ} (f : Chart d p n) : Prop :=
  ∀ x, |‖x‖ ^ 2 - ‖f x‖ ^ 2| ≤ edgeError h * ‖f x‖ ^ 2

/-- Choose orthonormal coordinates for (4) without changing the ambient norm instance. -/
theorem existsChart (p : Fin r × Fin r) {n : ℕ} (hd : d.mixedDim {p.1} {p.2} = n)
    (hf : HasEdgeForm d p) : ∃ f : Chart d p n, Adapted d f := by
  sorry

/-- Doubled product projected onto the designated output edge, in the three given charts. -/
noncomputable def tensor {p q s : Fin r × Fin r} {n : ℕ}
    (f : Chart d p n) (g : Chart d q n) (k : Chart d s n) : Product (V n) :=
  (2 : ℝ) • ((m.compl₁₂ ((Edge d p).subtype ∘ₗ f.toLinearMap)
    ((Edge d q).subtype ∘ₗ g.toLinearMap)).compr₂
      (k.symm.toLinearMap ∘ₗ (d.H {s.1} {s.2}).rangeRestrict))

/-- Effective 2.1, estimates preceding (5) and (5), with all three orderings fixed.
The input square estimate and grid word bounds apply in both endpoint orders. -/
theorem orderedCancellation {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    {p q s : Fin r × Fin r} (hp : Orders p i j) (hq : Orders q j k) (hs : Orders s i k)
    (hf : HasEdgeForm d p) (x : Edge d p) (y : Edge d q) :
    let z := (2 : ℝ) • d.H {s.1} {s.2} (m x y)
    ‖z - (2 : ℝ) • m x y‖ ≤ mixedProductBound * grid h * ‖x‖ * ‖y‖ ∧
      ‖(2 : ℝ) • d.H {q.1} {q.2} (m x z) - ‖x‖ ^ 2 • (y : A)‖ ≤
        inverseEdgeBound * edgeError h * ‖x‖ ^ 2 * ‖y‖ := by
  sorry

/-- Convert the two ambient product estimates to Euclidean coordinates (1.1). -/
theorem coordinateEstimates {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    {p q s : Fin r × Fin r} (hp : Orders p i j) (hq : Orders q j k) (hs : Orders s i k)
    (hf : HasEdgeForm d p) {n : ℕ} {f : Chart d p n} {g : Chart d q n} {v : Chart d s n}
    (af : Adapted d f) (ag : Adapted d g) (av : Adapted d v) (x y : V n) :
    let w := tensor d f g v x y
    ‖w‖ ≤ productBound * ‖x‖ * ‖y‖ ∧
      ‖tensor d f v g x w - ‖x‖ ^ 2 • y‖ ≤ inverseFactor * edgeError h * ‖x‖ ^ 2 * ‖y‖ := by
  sorry

/-- Compose the three inverse estimates around the triangle on Euclidean unit vectors (1.2). -/
theorem unitComposition {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    (hf : ∀ a b : Fin r, a ≠ b → HasEdgeForm d (a, b)) {n : ℕ}
    {f : Chart d (i, j) n} {g : Chart d (j, k) n} {v : Chart d (i, k) n}
    (af : Adapted d f) (ag : Adapted d g) (av : Adapted d v) (x y : V n)
    (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) : |‖tensor d f g v x y‖ ^ 2 - 1| ≤ tensorError h := by
  sorry

end Edges

variable {n : ℕ} {u : ℝ}

/-- Standard coordinate vector with natural index. Only indices below `n` are used. -/
noncomputable def axis (n i : ℕ) : V n :=
  if hi : i < n then EuclideanSpace.single ⟨i, hi⟩ 1 else 0

/-- Near-isometries with the first multiplier close to the identity (2.1). -/
structure PolarBounds (L : V n →ₗ[ℝ] Op n) (u : ℝ) : Prop where
  /-- The polar identification normalizes the distinguished multiplier. -/
  first : ‖L (axis n 0) - 1‖ ≤ u
  /-- The Gram operator is within the composition error of the identity. -/
  gram : ∀ a, ‖a‖ = 1 → ‖(L a).adjoint * L a - 1‖ ≤ u

/-- Identify the output by the polar isometry of the first unit multiplier (2.1). -/
theorem polarCoordinates (hn : 0 < n) (hu : 0 ≤ u) (hs : u ≤ radius) (B : Product (V n))
    (hb : ∀ x y, ‖x‖ = 1 → ‖y‖ = 1 → |‖B x y‖ ^ 2 - 1| ≤ u) :
    ∃ (O : V n ≃ₗᵢ[ℝ] V n) (L : V n →ₗ[ℝ] Op n),
      (∀ a v, L a v = O (B a v)) ∧ PolarBounds L u := by
  sorry

/-- Skewness and anticommutator estimates on the first axis's orthogonal complement. -/
structure ImaginaryBounds (L : V n →ₗ[ℝ] Op n) (u : ℝ) : Prop where
  /-- Approximate skewness of a single imaginary multiplier. -/
  skew : ∀ a, ‖a‖ = 1 → inner ℝ a (axis n 0) = 0 → ‖L a + (L a).adjoint‖ ≤ skewFactor * u
  /-- Approximate anticommutation in two orthogonal imaginary directions. -/
  anti : ∀ a b, ‖a‖ = 1 → ‖b‖ = 1 → inner ℝ a (axis n 0) = 0 → inner ℝ b (axis n 0) = 0 →
    inner ℝ a b = 0 → ‖L a * L b + L b * L a‖ ≤ antiFactor * u

/-- Polarize the Gram bound at the sum and difference of orthonormal vectors (2.2). -/
theorem imaginaryBounds {L : V n →ₗ[ℝ] Op n} (hu : 0 ≤ u) (hs : u ≤ radius)
    (hp : PolarBounds L u) : ImaginaryBounds L u := by
  sorry

/-- Exact skew orthogonal operator in the real Euclidean coordinates. -/
def SkewOrthogonal (T : Op n) : Prop := T.adjoint = -T ∧ T.adjoint * T = 1

/-- Two operators anticommute. -/
def Anti (T S : Op n) : Prop := T * S = -(S * T)

/-- Induction invariant for the first `k` corrected imaginary directions (3). -/
structure Corrected (L : V n →ₗ[ℝ] Op n) (u : ℝ) (J : ℕ → Op n) (k : ℕ) : Prop where
  /-- Each corrected multiplier is exactly skew and orthogonal. -/
  orth : ∀ i < k, SkewOrthogonal (J i)
  /-- Distinct corrected multipliers anticommute. -/
  anti : ∀ i j, i < j → j < k → Anti (J i) (J j)
  /-- The correction grows geometrically with the axis index. -/
  close : ∀ i < k, ‖J i - L (axis n (i + 1))‖ ≤ growth ^ (i + 2) * u

/-- Project the skew part onto the simultaneous anticommuting subspace (3.1). -/
theorem skewProjection {L : V n →ₗ[ℝ] Op n} {J : ℕ → Op n} {k : ℕ} (hk : k < 3)
    (hn : k + 1 < n) (hu : 0 ≤ u) (hs : u ≤ radius) (hp : PolarBounds L u)
    (hi : ImaginaryBounds L u) (hc : Corrected L u J k) :
    ∃ S : Op n, S.adjoint = -S ∧ (∀ i < k, Anti S (J i)) ∧
      ‖S - L (axis n (k + 1))‖ ≤ projectionFactor * growth ^ (k + 1) * u := by
  sorry

/-- Polar correction of one projected skew operator preserves every earlier relation (3.2). -/
theorem correctNext {L : V n →ₗ[ℝ] Op n} {J : ℕ → Op n} {k : ℕ} (hk : k < 3)
    (hn : k + 1 < n) (hu : 0 ≤ u) (hs : u ≤ radius) (hp : PolarBounds L u)
    (hc : Corrected L u J k) {S : Op n} (hsk : S.adjoint = -S) (ha : ∀ i < k, Anti S (J i))
    (hd : ‖S - L (axis n (k + 1))‖ ≤ projectionFactor * growth ^ (k + 1) * u) :
    ∃ T : Op n, Corrected L u (Function.update J k T) (k + 1) := by
  sorry

/-- The triple product of skew orthogonal anticommuting multipliers is a symmetric involution
(4.1). -/
theorem tripleInvolution {L : V n →ₗ[ℝ] Op n} {J : ℕ → Op n} (hc : Corrected L u J 3) :
    let K := J 0 * J 1 * J 2
    K.adjoint = K ∧ K * K = 1 := by
  sorry

/-- Embed the remaining coordinate directions into the smaller eigenspace by applying
their projected multipliers to a single unit vector in the larger eigenspace (4.2). -/
theorem tailEmbedding {L : V n →ₗ[ℝ] Op n} {J : ℕ → Op n} (hn : 5 ≤ n)
    (hu : 0 ≤ u) (hs : u ≤ radius) (hp : PolarBounds L u) (hi : ImaginaryBounds L u)
    (hc : Corrected L u J 3) :
    let K : Module.End ℝ (V n) := (J 0 * J 1 * J 2).toLinearMap
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ 2 * Module.finrank ℝ (K.eigenspace σ) ≤ n ∧
      ∃ f : V (n - 4) →ₗ[ℝ] K.eigenspace σ, Function.Injective f := by
  sorry

/-- Decompose into invariant four-planes for two anticommuting complex structures (5). -/
theorem fourDvd {P Q : Op n} (hp : SkewOrthogonal P) (hq : SkewOrthogonal Q)
    (ha : Anti P Q) : 4 ∣ n := by
  sorry

/-- Run the polar induction only while the next imaginary coordinate exists (3). -/
theorem correctedFamily {L : V n →ₗ[ℝ] Op n} (hu : 0 ≤ u) (hs : u ≤ radius)
    (hp : PolarBounds L u) (hi : ImaginaryBounds L u) (k : ℕ) (hk : k ≤ 3) (hn : k < n) :
    ∃ J : ℕ → Op n, Corrected L u J k := by
  induction k with
  | zero => exact ⟨0, ⟨by simp, by simp, by simp⟩⟩
  | succ k ih =>
    obtain ⟨J, hc⟩ := ih (by omega) (by omega)
    obtain ⟨S, hsk, ha, hd⟩ := skewProjection (by omega) hn hu hs hp hi hc
    obtain ⟨T, ht⟩ := correctNext (by omega) hn hu hs hp hc hsk ha hd
    exact ⟨_, ht⟩

/-- Topology-free approximate Hurwitz theorem on a Euclidean space (QED). -/
theorem dimensions (hn : 0 < n) (hu : 0 ≤ u) (hs : u ≤ radius) (B : Product (V n))
    (hb : ∀ x y, ‖x‖ = 1 → ‖y‖ = 1 → |‖B x y‖ ^ 2 - 1| ≤ u) : n ∈ [1, 2, 4, 8] := by
  obtain ⟨_, L, _, hp⟩ := polarCoordinates hn hu hs B hb
  have hi := imaginaryBounds hu hs hp
  have hd : 3 ≤ n → 4 ∣ n := by
    intro h₃
    obtain ⟨J, hc⟩ := correctedFamily hu hs hp hi 2 (by decide) (by omega)
    exact fourDvd (hc.orth 0 (by decide)) (hc.orth 1 (by decide)) (hc.anti 0 1 (by decide)
      (by decide))
  have h₈ : n ≤ 8 := by
    by_contra! h
    obtain ⟨J, hc⟩ := correctedFamily hu hs hp hi 3 (by decide) (by omega)
    obtain ⟨σ, _, hσ, f, hf⟩ := tailEmbedding (by omega) hu hs hp hi hc
    have hh := LinearMap.finrank_le_finrank_of_injective hf
    rw [finrank_euclideanSpace_fin] at hh
    omega
  simp only [List.mem_cons, List.not_mem_nil, or_false]
  omega

/-- Apply the dimension theorem to the requested edge of a clique using the pre-dimension
results (4) and triangle closure. This is the interface for `N2.triangleDimensions`. -/
theorem cliqueDimensions {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)
    (forms : ∀ i j : Fin r, i ≠ j → HasEdgeForm d (i, j))
    (closure : ∀ i j k : Fin r, i ≠ j → j ≠ k → i ≠ k → d.Linked i j → d.Linked j k →
      d.Linked i k ∧ d.mixedDim {i} {j} = d.mixedDim {j} {k} ∧
        d.mixedDim {j} {k} = d.mixedDim {i} {k})
    (S : Finset (Fin r)) (hc : ∀ i ∈ S, ∀ j ∈ S, d.Linked i j) (hs : 3 ≤ S.card)
    {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    d.mixedDim {i} {j} ∈ [1, 2, 4, 8] := by
  have he : ¬ S ⊆ {i, j} := by
    intro hsub
    have := (Finset.card_le_card hsub).trans Finset.card_le_two
    omega
  obtain ⟨k, hk, hk'⟩ := Finset.not_subset.mp he
  simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hk'
  have hik' : i ≠ k := Ne.symm hk'.1
  have hjk' : j ≠ k := Ne.symm hk'.2
  have hl := hc i hi j hj
  obtain ⟨_, hjk, hik⟩ := closure i j k hne hjk' hik' hl (hc j hj k hk)
  obtain ⟨f, af⟩ := existsChart d (i, j) rfl (forms i j hne)
  obtain ⟨g, ag⟩ := existsChart d (j, k) hjk.symm (forms j k hjk')
  obtain ⟨v, av⟩ := existsChart d (i, k) (hjk.trans hik).symm (forms i k hik')
  have hn := Submodule.one_le_finrank_iff.mpr (hl.resolve_left hne)
  obtain ⟨hu, hr⟩ := tensorSmall d.nonneg d.small
  exact dimensions hn hu hr (tensor d f g v)
    (unitComposition d hne hjk' hik' forms af ag av)

end AlmostIdempotent.N2.ApproxHurwitz
