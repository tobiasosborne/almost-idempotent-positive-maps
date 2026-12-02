/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.GridRule
public import AlmostIdempotent.Structure.ApproxHurwitz.Estimates
public import AlmostIdempotent.Structure.ApproxHurwitz.Dimension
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
  exact tensorInterval h₀ hs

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
  change Module.finrank ℝ (Edge d p) = n at hd
  subst n
  obtain ⟨g, gs, hg⟩ := hf
  obtain ⟨f, hform⟩ := g.exists_euclideanEquiv_of_posDef gs (fun x ↦ (hg x).1)
  refine ⟨f, fun x ↦ ?_⟩
  have H := (hg (f x)).2.1
  rw [hform x x, real_inner_self_eq_norm_sq] at H
  exact H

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
  apply cancelOnEdges d hij hjk hik hp hq hs _ x y
  obtain ⟨_, _, hform⟩ := hf
  intro t ht
  have H := (hform t).2.2
  rw [ht, one_pow, one_smul, mul_one] at H
  rcases hp with rfl | rfl
  · exact H
  · simpa only [add_comm (d.p {i}) (d.p {j})] using H

/-- Convert the two ambient product estimates to Euclidean coordinates (1.1). -/
theorem coordinateEstimates {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    {p q s : Fin r × Fin r} (hp : Orders p i j) (hq : Orders q j k) (hs : Orders s i k)
    (hf : HasEdgeForm d p) {n : ℕ} {f : Chart d p n} {g : Chart d q n} {v : Chart d s n}
    (af : Adapted d f) (ag : Adapted d g) (av : Adapted d v) (x y : V n) :
    let w := tensor d f g v x y
    ‖w‖ ≤ productBound * ‖x‖ * ‖y‖ ∧
      ‖tensor d f v g x w - ‖x‖ ^ 2 • y‖ ≤ inverseFactor * edgeError h * ‖x‖ ^ 2 * ‖y‖ := by
  let w := tensor d f g v x y
  let z : Edge d s := v w
  have hv : (z : A) = (2 : ℝ) • d.H {s.1} {s.2} (m (f x) (g y)) := by
    simp [z, w, tensor]
  obtain ⟨c₁, c₂⟩ := orderedCancellation d hij hjk hik hp hq hs hf (f x) (g y)
  rw [← hv] at c₁ c₂
  obtain ⟨hl, hl', hc⟩ := edgeScales d.nonneg d.small
  have cmp {a : Fin r × Fin r} {F : Chart d a n} (hF : Adapted d F) (t : V n) :=
    normComparison (norm_nonneg t) (norm_nonneg (F t)) hl' (hF t)
  have nx := (cmp af x).2
  have ny := (cmp ag y).2
  change ‖w‖ ≤ _ ∧ _
  constructor
  · have H := norm_add_le ((z : A) - (2 : ℝ) • m (f x) (g y)) ((2 : ℝ) • m (f x) (g y))
    rw [sub_add_cancel, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at H
    have hz : ‖(z : A)‖ ≤ 3 * ‖f x‖ * ‖g y‖ := by
      calc
        _ ≤ (mixedProductBound * grid h + 2 * (1 + h)) * ‖f x‖ * ‖g y‖ := by
          have hm : ‖m (f x) (g y)‖ ≤ (1 + h) * ‖f x‖ * ‖g y‖ := d.algebra.norm_mul_le ..
          exact (H.trans (add_le_add c₁ (mul_le_mul_of_nonneg_left hm (by norm_num)))).trans_eq
            (by ring)
        _ ≤ _ := by gcongr
    calc
      _ ≤ 1.1 * ‖(z : A)‖ := (cmp av w).1
      _ ≤ 1.1 * (3 * (1.1 * ‖x‖) * (1.1 * ‖y‖)) := by
        exact mul_le_mul_of_nonneg_left (hz.trans (by gcongr)) (by norm_num)
      _ ≤ _ := by unfold productBound; nlinarith [mul_nonneg (norm_nonneg x) (norm_nonneg y)]
  · let t := tensor d f v g x w - ‖x‖ ^ 2 • y
    have ht : (g t : A) = (2 : ℝ) • d.H {q.1} {q.2} (m (f x) z) - ‖x‖ ^ 2 • (g y : A) := by
      simp [t, z, tensor]
    have he := (af x)
    have hcorr : ‖(‖f x‖ ^ 2 - ‖x‖ ^ 2) • (g y : A)‖ ≤ edgeError h * ‖f x‖ ^ 2 * ‖g y‖ := by
      rw [norm_smul, Real.norm_eq_abs, abs_sub_comm]
      exact mul_le_mul_of_nonneg_right he (norm_nonneg _)
    rw [sub_smul] at hcorr
    have H := norm_add_le ((2 : ℝ) • d.H {q.1} {q.2} (m (f x) z) - ‖f x‖ ^ 2 • (g y : A))
      ((‖f x‖ ^ 2 - ‖x‖ ^ 2) • (g y : A))
    rw [sub_smul, sub_add_sub_cancel, ← ht] at H
    have hz : ‖g t‖ ≤ 201 * edgeError h * ‖f x‖ ^ 2 * ‖g y‖ := by
      unfold inverseEdgeBound at c₂
      change ‖(g t : A)‖ ≤ _
      exact (H.trans (add_le_add c₂ hcorr)).trans_eq (by ring)
    calc
      ‖t‖ ≤ 1.1 * ‖g t‖ := (cmp ag t).1
      _ ≤ 1.1 * (201 * edgeError h * (1.1 * ‖x‖) ^ 2 * (1.1 * ‖y‖)) := by
        exact mul_le_mul_of_nonneg_left (hz.trans (by gcongr)) (by norm_num)
      _ ≤ _ := by
        unfold inverseFactor
        nlinarith [mul_nonneg (mul_nonneg hl (sq_nonneg ‖x‖)) (norm_nonneg y)]

/-- Compose the three inverse estimates around the triangle on Euclidean unit vectors (1.2). -/
theorem unitComposition {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    (hf : ∀ a b : Fin r, a ≠ b → HasEdgeForm d (a, b)) {n : ℕ}
    {f : Chart d (i, j) n} {g : Chart d (j, k) n} {v : Chart d (i, k) n}
    (af : Adapted d f) (ag : Adapted d g) (av : Adapted d v) (x y : V n)
    (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) : |‖tensor d f g v x y‖ ^ 2 - 1| ≤ tensorError h := by
  let w := tensor d f g v x y
  have comm {a b c : Fin r × Fin r} (F : Chart d a n) (G : Chart d b n) (K : Chart d c n)
      (t z : V n) : tensor d F G K t z = tensor d G F K z t := by
    simp [tensor, d.algebra.comm (F t) (G z)]
  obtain ⟨hw, hwy⟩ := coordinateEstimates d hij hjk hik (Or.inl rfl) (Or.inl rfl) (Or.inl rfl)
    (hf i j hij) af ag av x y
  have hyx := (coordinateEstimates d hjk.symm hij.symm hik.symm (Or.inr rfl) (Or.inr rfl)
    (Or.inr rfl) (hf j k hjk) ag af av y x).2
  have hww := (coordinateEstimates d hik hjk.symm hij (Or.inl rfl) (Or.inr rfl) (Or.inl rfl)
    (hf i k hik) av ag af w y).2
  have hmul := (coordinateEstimates d hik.symm hij hjk.symm (Or.inr rfl) (Or.inl rfl)
    (Or.inr rfl) (hf i k hik) av af ag w (tensor d v g f w y - x)).1
  rw [comm g f v] at hyx
  change ‖tensor d g v f y w - _‖ ≤ _ at hyx
  rw [comm g v f, hy, hx] at hyx
  rw [hx, hy] at hw hwy
  rw [← comm v f g] at hwy
  simp only [one_pow, one_smul, mul_one, hy, productBound, inverseFactor] at hw hwy hyx hww hmul
  change ‖tensor d v f g w x - y‖ ≤ 1000 * edgeError h at hwy
  have hl := (edgeScales d.nonneg d.small).1
  have hw' : ‖w‖ ≤ 5 := hw
  have h₁ : ‖tensor d v g f w y - x‖ ≤ 1000 * edgeError h := hyx
  have h₂ : ‖tensor d v f g w (tensor d v g f w y - x)‖ ≤ 5 * 5 * (1000 * edgeError h) := by
    exact hmul.trans (by gcongr)
  have h₃ : ‖tensor d v f g w (tensor d v g f w y) - ‖w‖ ^ 2 • y‖ ≤
      1000 * edgeError h * 5 ^ 2 := hww.trans (by gcongr)
  rw [map_sub] at h₂
  have H := norm_sub_le_norm_sub_add_norm_sub y (tensor d v f g w x) (‖w‖ ^ 2 • y)
  have H' := norm_sub_le_norm_sub_add_norm_sub (tensor d v f g w x)
    (tensor d v f g w (tensor d v g f w y)) (‖w‖ ^ 2 • y)
  rw [norm_sub_rev y (tensor d v f g w x)] at H
  rw [norm_sub_rev (tensor d v f g w x) (tensor d v f g w (tensor d v g f w y))] at H'
  have he : |‖w‖ ^ 2 - 1| = ‖y - ‖w‖ ^ 2 • y‖ := by
    conv_rhs => arg 1; lhs; rw [← one_smul ℝ y]
    rw [← sub_smul, norm_smul, Real.norm_eq_abs, hy, mul_one, abs_sub_comm]
  change |‖w‖ ^ 2 - 1| ≤ _
  rw [he]
  unfold tensorError tensorFactor
  linarith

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
  let : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  let T (a : V n) := (B a).toContinuousLinearMap
  have he : ‖axis n 0‖ = 1 := by simp [axis, hn]
  obtain ⟨O, ho⟩ := polarBasis (T (axis n 0)) hu (hs.trans_lt (by norm_num [radius]))
    (fun y hy ↦ hb _ y he hy)
  let L : V n →ₗ[ℝ] Op n := LinearMap.toContinuousLinearMap.toLinearMap.comp
    (B.compr₂ O.toLinearEquiv.toLinearMap)
  refine ⟨O, L, fun _ _ ↦ rfl, ho, fun a ha ↦ gramOfSphere (L a) hu ?_⟩
  intro v hv
  change |‖O (B a v)‖ ^ 2 - 1| ≤ _
  simpa using hb a v ha hv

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
  by_cases hn : n = 0
  · subst n
    constructor
    · intro a ha
      simp [Subsingleton.elim a 0] at ha
    · intro a b ha
      simp [Subsingleton.elim a 0] at ha
  have he : ‖axis n 0‖ = 1 := by simp [axis, Nat.pos_of_ne_zero hn]
  have small : u ≤ 1 := hs.trans (by norm_num [radius])
  have bound (a : V n) (ha : ‖a‖ = 1) := multiplierBound (hp.gram a ha) small
  have skew (a : V n) (ha : ‖a‖ = 1) (h : inner ℝ a (axis n 0) = 0) :=
    skewBound (bound a ha) hp.first (gramCross hp.gram ha he h)
  exact ⟨skew, fun a b ha hb h₁ h₂ hab ↦ antiBound hu (bound a ha) (bound b hb)
    (skew a ha h₁) (skew b hb h₂) (gramCross hp.gram ha hb hab)⟩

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
  let B := L (axis n (k + 1))
  let X : Op n := (2⁻¹ : ℝ) • (B - star B)
  let d := growth ^ (k + 1) * u
  have ax (j : ℕ) (hj : j < n) : ‖axis n j‖ = 1 := by simp [axis, hj]
  have orth (i j : ℕ) (hi : i < n) (hj : j < n) (hne : i ≠ j) :
      inner ℝ (axis n i) (axis n j) = 0 := by
    simp [axis, hi, hj, EuclideanSpace.inner_single_left, hne, Fin.ext_iff]
  have hB := Dimension.norm_le_two (hp.gram _ (ax _ hn)) (hs.trans (by norm_num [radius]))
  change ‖B‖ ≤ 2 at hB
  have hx : star X = -X := by simp [X, star_smul, ← smul_neg]
  have hX : ‖X - B‖ ≤ 3 * u := by
    have he : X - B = -(2⁻¹ : ℝ) • (B + star B) := by dsimp [X]; module
    rw [he, norm_smul]
    have hb := hi.skew _ (ax _ hn) (orth _ _ hn (by omega) (by omega))
    change ‖B + star B‖ ≤ 6 * u at hb
    norm_num
    linarith
  have hd : 100 * u ≤ d := by
    dsimp [d, growth]
    gcongr
    exact le_self_pow₀ (by norm_num) (by omega)
  have hj i (h : i < k) := hc.orth i h
  have he (i : ℕ) (h : i < k) : ‖X * J i + J i * X‖ ≤ 32 * u + 4 * d := by
    let C := L (axis n (i + 1))
    have hin : i + 1 < n := by omega
    have hz : 0 < n := by omega
    have hC := hi.anti _ _ (ax _ hn) (ax _ hin)
      (orth (k + 1) 0 hn hz (by omega)) (orth (i + 1) 0 hin hz (by omega))
      (orth (k + 1) (i + 1) hn hin (by omega))
    change ‖B * C + C * B‖ ≤ 26 * u at hC
    have hcl : ‖J i - C‖ ≤ d := (hc.close i h).trans (by
      exact mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num [growth]) (show i + 2 ≤ k + 1 by omega)) hu)
    have hJ := Dimension.norm_le_one (hj i h).2
    have h₁ := Dimension.norm_anti_perturb B C (J i)
    have h₂ := Dimension.norm_anti_perturb (J i) B X
    rw [add_comm (J i * X), add_comm (J i * B)] at h₂
    have hb : ‖B‖ * ‖J i - C‖ ≤ 2 * d := by gcongr
    have hx' : ‖J i‖ * ‖X - B‖ ≤ 1 * (3 * u) := by gcongr
    linarith
  obtain ⟨S, hS, hanti, herr⟩ := Dimension.project_family J X hx k
    (fun i h ↦ ⟨(hj i h).1, Dimension.mul_self_eq_neg_one (hj i h).1 (hj i h).2,
      Dimension.norm_le_one (hj i h).2⟩) hc.anti he
  refine ⟨S, hS, hanti, (norm_sub_le_norm_sub_add_norm_sub S X B).trans ?_⟩
  rw [projectionFactor, mul_assoc]
  change ‖S - X‖ + ‖X - B‖ ≤ 5 * d
  have hn₂ : (k : ℝ) ≤ 2 := by exact_mod_cast (show k ≤ 2 by omega)
  have hd₀ : 0 ≤ d := by dsimp [d, growth]; positivity
  have hh : (k : ℝ) * (1 / 2 * (32 * u + 4 * d)) ≤ 2 * (1 / 2 * (32 * u + 4 * d)) := by
    gcongr
  linarith

/-- Polar correction of one projected skew operator preserves every earlier relation (3.2). -/
theorem correctNext {L : V n →ₗ[ℝ] Op n} {J : ℕ → Op n} {k : ℕ} (hk : k < 3)
    (hn : k + 1 < n) (hu : 0 ≤ u) (hs : u ≤ radius) (hp : PolarBounds L u)
    (hc : Corrected L u J k) {S : Op n} (hsk : S.adjoint = -S) (ha : ∀ i < k, Anti S (J i))
    (hd : ‖S - L (axis n (k + 1))‖ ≤ projectionFactor * growth ^ (k + 1) * u) :
    ∃ T : Op n, Corrected L u (Function.update J k T) (k + 1) := by
  let B := L (axis n (k + 1))
  let d := growth ^ (k + 1) * u
  have hb := hp.gram (axis n (k + 1)) (by simp [axis, hn])
  have hud : u ≤ d := by
    dsimp [d, growth]
    simpa using mul_le_mul_of_nonneg_right (one_le_pow₀ (by norm_num : (1 : ℝ) ≤ 100)) hu
  have hsmall : d ≤ 1 / 1000 := by
    dsimp [d, growth]
    calc
      _ ≤ 100 ^ 3 * radius := by gcongr <;> norm_num; omega
      _ ≤ _ := by norm_num [radius]
  obtain ⟨T, ht, horth, hclose, hanti⟩ :=
    Dimension.polar_skew (B := B) hb hud hsmall hsk (by
      simpa only [d, B, projectionFactor, mul_assoc] using hd)
  refine ⟨T, ?_⟩
  constructor
  · intro i hi
    rcases Nat.lt_succ_iff_lt_or_eq.mp hi with hi | rfl
    · simpa [Function.update_of_ne hi.ne] using hc.orth i hi
    · simpa using (show SkewOrthogonal T from ⟨ht, horth⟩)
  · intro i j hij hj
    rcases Nat.lt_succ_iff_lt_or_eq.mp hj with hj | rfl
    · simpa [Function.update_of_ne (hij.trans hj).ne, Function.update_of_ne hj.ne] using
        hc.anti i j hij hj
    · simpa [Anti, Function.update_of_ne hij.ne] using congrArg Neg.neg (hanti _ (ha i hij)).symm
  · intro i hi
    rcases Nat.lt_succ_iff_lt_or_eq.mp hi with hi | rfl
    · simpa [Function.update_of_ne hi.ne] using hc.close i hi
    · simpa [d, B, growth, pow_succ _ (i + 1), mul_assoc, mul_comm, mul_left_comm] using hclose

/-- The triple product of skew orthogonal anticommuting multipliers is a symmetric involution
(4.1). -/
theorem tripleInvolution {L : V n →ₗ[ℝ] Op n} {J : ℕ → Op n} (hc : Corrected L u J 3) :
    let K := J 0 * J 1 * J 2
    K.adjoint = K ∧ K * K = 1 := by
  dsimp only
  have hsk (i : ℕ) (h : i < 3) : star (J i) = -J i := (hc.orth i h).1
  have ho (i : ℕ) (h : i < 3) : star (J i) * J i = 1 := (hc.orth i h).2
  have h₀₁ := hc.anti 0 1 (by decide) (by decide)
  have h₀₂ := hc.anti 0 2 (by decide) (by decide)
  have h₁₂ := hc.anti 1 2 (by decide) (by decide)
  unfold Anti at h₀₁ h₀₂ h₁₂
  change star (J 0 * J 1 * J 2) = _ ∧ _
  have hstar : star (J 0 * J 1 * J 2) = J 0 * J 1 * J 2 := by
    simp only [star_mul, hsk 0 (by decide), hsk 1 (by decide), hsk 2 (by decide)]
    linear_combination (norm := noncomm_ring) -J 2 * h₀₁ + h₀₂ * J 1 - J 0 * h₁₂
  refine ⟨hstar, ?_⟩
  conv_lhs => lhs; rw [← hstar]
  simp only [star_mul, mul_assoc]
  rw [← mul_assoc (star (J 0)), ho 0 (by decide), one_mul,
    ← mul_assoc (star (J 1)), ho 1 (by decide), one_mul, ho 2 (by decide)]

/-- Embed the remaining coordinate directions into the smaller eigenspace by applying
their projected multipliers to a single unit vector in the larger eigenspace (4.2). -/
theorem tailEmbedding {L : V n →ₗ[ℝ] Op n} {J : ℕ → Op n} (hn : 5 ≤ n)
    (hu : 0 ≤ u) (hs : u ≤ radius) (hp : PolarBounds L u) (hi : ImaginaryBounds L u)
    (hc : Corrected L u J 3) :
    let K : Module.End ℝ (V n) := (J 0 * J 1 * J 2).toLinearMap
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ 2 * Module.finrank ℝ (K.eigenspace σ) ≤ n ∧
      ∃ f : V (n - 4) →ₗ[ℝ] K.eigenspace σ, Function.Injective f := by
  let K := J 0 * J 1 * J 2
  obtain ⟨_, hK⟩ := tripleInvolution hc
  have hn' : 0 < Module.finrank ℝ (V n) := by simpa using (show 0 < n by omega)
  obtain ⟨s, hs', hsmall, v, hv, hKv⟩ :=
    Dimension.choose_sign K.toLinearMap (congrArg ContinuousLinearMap.toLinearMap hK) hn'
  rw [finrank_euclideanSpace_fin] at hsmall
  refine ⟨-s, by rcases hs' with rfl | rfl <;> simp, hsmall, ?_⟩
  let eval : V (n - 4) →ₗ[ℝ] V n := (ContinuousLinearMap.apply ℝ (V n) v).toLinearMap ∘ₗ
    L ∘ₗ Dimension.tailMap n
  let f := ((K.toLinearMap - s • LinearMap.id) ∘ₗ eval).codRestrict
    (Module.End.eigenspace K.toLinearMap (-s)) (by
      intro x
      rw [Module.End.mem_eigenspace_iff]
      have hh : K (K (eval x)) = eval x := congrArg (fun T : Op n ↦ T (eval x)) hK
      change K (K (eval x) - s • eval x) = -s • (K (eval x) - s • eval x)
      rcases hs' with rfl | rfl <;> simp [hh]; abel)
  refine ⟨f, (injective_iff_map_eq_zero _).mpr ?_⟩
  intro x hx
  by_contra hne
  let a := Dimension.tailMap n x
  have ha : a ≠ 0 := fun h ↦ hne (Dimension.tail_injective n (h.trans (map_zero _).symm))
  let b := ‖a‖⁻¹ • a
  have hb : ‖b‖ = 1 := norm_smul_inv_norm ha
  have hxe : K (eval x) = s • eval x := sub_eq_zero.mp (congrArg Subtype.val hx)
  change K (L a v) = s • L a v at hxe
  have he : K (L b v) = s • L b v := by
    change K (L (‖a‖⁻¹ • a) v) = s • L (‖a‖⁻¹ • a) v
    rw [map_smul, smul_apply, map_smul, smul_comm s, ← hxe]
  have h₀ (j : ℕ) (hj : j < 4) : inner ℝ b (axis n j) = 0 := by
    have hjn : j < n := by omega
    simp [b, a, axis, hjn, EuclideanSpace.inner_single_right,
      Dimension.tail_apply_zero x (⟨j, hjn⟩ : Fin n) hj]
  have hB := Dimension.norm_le_two (hp.gram b hb) (hs.trans (by norm_num [radius]))
  let e := (26 + 4 * (100 : ℝ) ^ 4) * u
  have he' (i : ℕ) (hi' : i < 3) : ‖L b * J i + J i * L b‖ ≤ e := by
    let C := L (axis n (i + 1))
    have hjn : i + 1 < n := by omega
    have hanti := hi.anti b (axis n (i + 1)) hb (by simp [axis, hjn]) (h₀ 0 (by decide)) (by
      simp [axis, hjn, show 0 < n by omega, EuclideanSpace.inner_single_left,
        Fin.ext_iff]) (h₀ (i + 1) (by omega))
    change ‖L b * C + C * L b‖ ≤ 26 * u at hanti
    have hcl : ‖J i - C‖ ≤ 100 ^ 4 * u := (hc.close i hi').trans (by
      dsimp [growth]; gcongr <;> norm_num; omega)
    have hprod : ‖L b‖ * ‖J i - C‖ ≤ 2 * (100 ^ 4 * u) := by gcongr
    dsimp [e]
    linarith [Dimension.norm_anti_perturb (L b) C (J i)]
  have hJ (i : ℕ) (h : i < 3) := Dimension.norm_le_one (hc.orth i h).2
  have htr := Dimension.anti_triple_le (hJ 0 (by decide)) (hJ 1 (by decide)) (hJ 2 (by decide))
    (he' 0 (by decide)) (he' 1 (by decide)) (he' 2 (by decide))
  apply Dimension.impossible_eigen_image hs' hv hKv he (hp.gram _ hb)
    (hs.trans (by norm_num [radius])) (htr.trans ?_)
  dsimp [e]
  norm_num [radius] at hs ⊢
  linarith

/-- Decompose into invariant four-planes for two anticommuting complex structures (5). -/
theorem fourDvd {P Q : Op n} (hp : SkewOrthogonal P) (hq : SkewOrthogonal Q)
    (ha : Anti P Q) : 4 ∣ n := by
  have hP := Dimension.mul_self_eq_neg_one hp.1 hp.2
  have hQ := Dimension.mul_self_eq_neg_one hq.1 hq.2
  simpa using Dimension.four_dvd_finrank (P := P.toLinearMap) (Q := Q.toLinearMap)
    (congrArg ContinuousLinearMap.toLinearMap hP) (congrArg ContinuousLinearMap.toLinearMap hQ)
    (congrArg ContinuousLinearMap.toLinearMap ha)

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
